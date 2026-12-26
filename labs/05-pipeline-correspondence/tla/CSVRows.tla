----------------------------- MODULE CSVRows -----------------------------
EXTENDS Naturals, Sequences, FiniteSets

CONSTANTS Null, Cases, Mutation
VARIABLES source, phase, cursor, output, origins

vars == <<source, phase, cursor, output, origins>>
Terminal == {"Done", "RejectedHeader"}

ASSUME /\ Null \notin STRING
       /\ Cases # {}
       /\ Mutation \in {"correct", "drop-valid", "keep-null", "pad-short"}

FileV1 == [bucket |-> "study", key |-> "A.csv", version |-> "v1"]
FileV2 == [bucket |-> "study", key |-> "A.csv", version |-> "v2"]
OtherFile == [bucket |-> "other", key |-> "B.csv", version |-> "v1"]

BoundedSequences(values, bound) ==
  UNION {[1..n -> values] : n \in 0..bound}

\* Exhaustive product within these bounds, including invalid headers/widths.
BoundedCases ==
  [file : {FileV1, FileV2},
   header : BoundedSequences({"a", "b", "", Null}, 2),
   rows : BoundedSequences(BoundedSequences({Null, "", "x"}, 3), 2)]

\* Named supplements exercise opaque string preservation and a rejection
\* between two accepted rows. They are not a larger exhaustive alphabet.
TargetCases == {
  [file |-> OtherFile, header |-> <<"a", "b">>,
   rows |-> << <<"x", " x">>, <<"01", "1">> >>],
  [file |-> FileV1, header |-> <<"a", "b">>,
   rows |-> << <<"x,y", "line1\nline2">>,
               <<"say \"hi\"", "line1\r\nline2">> >>],
  [file |-> FileV2, header |-> <<"b", "a">>,
   rows |-> << <<"null", "\t">> >>],
  [file |-> FileV1, header |-> <<"a", "b">>,
   rows |-> << <<"x", "">>, <<"x">>, <<"", "x">> >>],
  [file |-> FileV1, header |-> <<"a">>,
   rows |-> << <<"x">>, <<"x">> >>],
  [file |-> FileV1, header |-> <<"a">>,
   rows |-> << <<Null>>, <<"">> >>],
  [file |-> FileV1, header |-> <<"a", "b">>,
   rows |-> << <<>>, <<Null, Null>> >>],
  [file |-> FileV1, header |-> <<"a", "a">>,
   rows |-> << <<"x", "x">> >>],
  [file |-> FileV1, header |-> <<>>,
   rows |-> << <<"x">> >>],
  [file |-> FileV1, header |-> <<"a", "b">>, rows |-> <<>>]
}

DropWitness ==
  {[file |-> FileV1, header |-> <<"a">>, rows |-> << <<"x">> >>]}
NullWitness ==
  {[file |-> FileV1, header |-> <<"a">>, rows |-> << <<Null>> >>]}
PaddingWitness ==
  {[file |-> FileV1, header |-> <<"a", "b">>, rows |-> << <<"x">> >>]}

HeaderValid(header) ==
  /\ Len(header) > 0
  /\ \A i \in 1..Len(header):
       header[i] \in STRING /\ header[i] # ""
  /\ \A i, j \in 1..Len(header):
       i # j => header[i] # header[j]

AllNull(row) == \A j \in 1..Len(row): row[j] = Null

\* Executable decision, with explicit, isolated mutations for negative checks.
ShouldEmit(row) ==
  CASE Mutation = "drop-valid" -> FALSE
    [] Mutation = "keep-null" -> Len(row) = Len(source.header)
    [] Mutation = "pad-short" ->
         Len(row) <= Len(source.header) /\ ~AllNull(row)
    [] OTHER -> Len(row) = Len(source.header) /\ ~AllNull(row)

\* The fallback is reachable only in the deliberately faulty padding mode.
MakePayload(row) ==
  [name \in {source.header[j] : j \in 1..Len(source.header)} |->
    LET j == CHOOSE k \in 1..Len(source.header): source.header[k] = name
    IN IF j <= Len(row) THEN row[j] ELSE Null]

\* Independent oracle: input positions, not the decision or mapping operators.
\* Positions preserve multiplicity even when accepted payloads are identical.
RECURSIVE ExpectedPositions(_)
ExpectedPositions(n) ==
  IF n = 0 THEN <<>>
  ELSE LET earlier == ExpectedPositions(n - 1)
           row == source.rows[n]
       IN IF HeaderValid(source.header)
             /\ Len(row) = Len(source.header)
             /\ (\E j \in 1..Len(row): row[j] # Null)
          THEN Append(earlier, n)
          ELSE earlier

Init ==
  /\ source \in Cases
  /\ phase = "Header"
  /\ cursor = 1
  /\ output = <<>>
  /\ origins = <<>>

ValidateHeader ==
  /\ phase = "Header"
  /\ phase' = IF HeaderValid(source.header) THEN "Rows" ELSE "RejectedHeader"
  /\ UNCHANGED <<source, cursor, output, origins>>

ProcessRow ==
  /\ phase = "Rows"
  /\ cursor <= Len(source.rows)
  /\ LET row == source.rows[cursor]
     IN /\ output' = IF ShouldEmit(row)
                     THEN Append(output, [file |-> source.file,
                                          payload |-> MakePayload(row)])
                     ELSE output
        /\ origins' = IF ShouldEmit(row) THEN Append(origins, cursor) ELSE origins
  /\ cursor' = cursor + 1
  /\ UNCHANGED <<source, phase>>

Finish ==
  /\ phase = "Rows"
  /\ cursor = Len(source.rows) + 1
  /\ phase' = "Done"
  /\ UNCHANGED <<source, cursor, output, origins>>

Next == ValidateHeader \/ ProcessRow \/ Finish
        \/ (phase \in Terminal /\ UNCHANGED vars)

TypeOK ==
  /\ source \in Cases
  /\ phase \in {"Header", "Rows", "Done", "RejectedHeader"}
  /\ cursor \in 1..(Len(source.rows) + 1)
  /\ origins \in Seq(1..Len(source.rows))
  /\ Len(output) = Len(origins)

SelectedExactly == origins = ExpectedPositions(cursor - 1)

\* Check the mapping directly against each header position. This does not
\* reuse MakePayload, so a faulty mapping cannot redefine its own oracle.
MappedExactly ==
  \A k \in 1..Len(output):
    LET row == source.rows[origins[k]]
    IN IF ~HeaderValid(source.header) \/ Len(row) # Len(source.header)
       THEN FALSE
       ELSE /\ output[k].file = source.file
            /\ DOMAIN output[k].payload =
                 {source.header[j] : j \in 1..Len(source.header)}
            /\ \A j \in 1..Len(source.header):
                 output[k].payload[source.header[j]] = row[j]

TerminalResult ==
  phase \in Terminal =>
    /\ (phase = "Done") = HeaderValid(source.header)
    /\ origins = ExpectedPositions(Len(source.rows))
    /\ (phase = "RejectedHeader" => output = <<>>)

Spec == Init /\ [][Next]_vars
FairSpec == Spec /\ WF_vars(Next)
Finished == <>(phase \in Terminal)
=============================================================================
