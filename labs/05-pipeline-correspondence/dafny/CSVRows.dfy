module CSVRows {
  datatype Cell = Null | Text(value: string)
  datatype FileId = FileId(bucket: string, key: string, version: string)
  datatype Record = Record(file: FileId, payload: map<string, Cell>)
  datatype Result = RejectedHeader | Accepted(records: seq<Record>)

  predicate HeaderValid(header: seq<Cell>) {
    |header| > 0 &&
    (forall i :: 0 <= i < |header| ==>
      header[i].Text? && header[i].value != "") &&
    (forall i, j :: 0 <= i < j < |header| ==> header[i] != header[j])
  }

  predicate HasNonNull(row: seq<Cell>) {
    exists j :: 0 <= j < |row| && row[j] != Null
  }

  ghost function HeaderKeys(header: seq<Cell>): set<string>
    decreases |header|
  {
    if |header| == 0 then {}
    else (HeaderKeys(header[..|header| - 1]) +
      (if header[|header| - 1].Text? then {header[|header| - 1].value} else {}))
  }

  // Independent selection specification; positions are zero-based in Dafny.
  ghost function ExpectedPositions(header: seq<Cell>, rows: seq<seq<Cell>>, n: int): seq<int>
    requires 0 <= n <= |rows|
    decreases n
  {
    if n == 0 then []
    else if HeaderValid(header) && |rows[n - 1]| == |header| &&
      (exists j {:trigger rows[n - 1][j]} ::
        0 <= j < |rows[n - 1]| && rows[n - 1][j] != Null)
    then ExpectedPositions(header, rows, n - 1) + [n - 1]
    else ExpectedPositions(header, rows, n - 1)
  }

  ghost predicate CorrectRecord(file: FileId, header: seq<Cell>, row: seq<Cell>, record: Record) {
    HeaderValid(header) && |row| == |header| &&
    record.file == file && record.payload.Keys == HeaderKeys(header) &&
    (forall j :: 0 <= j < |header| ==>
      header[j].value in record.payload && record.payload[header[j].value] == row[j])
  }

  ghost predicate ValidResult(file: FileId, header: seq<Cell>, rows: seq<seq<Cell>>,
                              result: Result, origins: seq<int>) {
    if !HeaderValid(header) then result.RejectedHeader? && origins == []
    else (result.Accepted? &&
      origins == ExpectedPositions(header, rows, |rows|) &&
      |result.records| == |origins| &&
      (forall k :: 0 <= k < |origins| ==>
        0 <= origins[k] < |rows| &&
        CorrectRecord(file, header, rows[origins[k]], result.records[k])))
  }

  // A distinct column-mapping operation. The totalized null fallback matches
  // TLA+ MakePayload and supports the negative padding check. Extract's width
  // guard makes the fallback unreachable for accepted rows in the correct policy.
  method BuildPayload(header: seq<Cell>, row: seq<Cell>) returns (payload: map<string, Cell>)
    requires HeaderValid(header)
    ensures payload.Keys == HeaderKeys(header)
    ensures forall j :: 0 <= j < |header| ==>
      header[j].value in payload &&
      payload[header[j].value] == (if j < |row| then row[j] else Null)
  {
    payload := map[];
    var j := 0;
    while j < |header|
      invariant 0 <= j <= |header|
      invariant payload.Keys == HeaderKeys(header[..j])
      invariant forall k :: 0 <= k < j ==>
        header[k].value in payload &&
        payload[header[k].value] == (if k < |row| then row[k] else Null)
      decreases |header| - j
    {
      var name := header[j].value;
      var cell := if j < |row| then row[j] else Null;
      assert header[..j + 1][..j] == header[..j];
      assert header[..j + 1][j] == header[j];
      assert HeaderKeys(header[..j + 1]) == HeaderKeys(header[..j]) + {name};
      payload := payload[name := cell];
      j := j + 1;
    }
    assert header[..j] == header;
  }

  // No precondition assumes a valid header, a bounded input size, or eligible rows.
  // The ghost result is proof bookkeeping, not a required Python API or bronze key.
  method Extract(file: FileId, header: seq<Cell>, rows: seq<seq<Cell>>)
      returns (result: Result, ghost origins: seq<int>)
    ensures ValidResult(file, header, rows, result, origins)
  {
    origins := [];
    if !HeaderValid(header) {
      result := RejectedHeader;
      return;
    }

    var output: seq<Record> := [];
    var i := 0;
    while i < |rows|
      invariant 0 <= i <= |rows|
      invariant origins == ExpectedPositions(header, rows, i)
      invariant |output| == |origins|
      invariant forall k :: 0 <= k < |origins| ==>
        0 <= origins[k] < i &&
        CorrectRecord(file, header, rows[origins[k]], output[k])
      decreases |rows| - i
    {
      if |rows[i]| == |header| && HasNonNull(rows[i]) {
        var payload := BuildPayload(header, rows[i]);
        output := output + [Record(file, payload)];
        origins := origins + [i];
      }
      i := i + 1;
    }
    result := Accepted(output);
  }
}
