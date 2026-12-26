include "CSVRows.dfy"

module Examples {
  import opened CSVRows

  method InvalidHeaders() {
    reveal HeaderValid, ValidResult;
    assert [Null][0] == Null;
    assert [Text("")][0] == Text("");
    assert [Text("a"), Text("a")][0] == [Text("a"), Text("a")][1];
    assert !HeaderValid([Null]);
    assert !HeaderValid([Text("")]);
    assert !HeaderValid([Text("a"), Text("a")]);
    var file := FileId("bucket", "input.csv", "v1");
    var missing, a := Extract(file, [], []);
    var nullName, b := Extract(file, [Null], [[Text("x")]]);
    var emptyName, c := Extract(file, [Text("")], [[Text("x")]]);
    var repeated, d := Extract(file, [Text("a"), Text("a")], [[Text("x"), Text("y")]]);
    assert missing == RejectedHeader && a == [];
    assert nullName == RejectedHeader && b == [];
    assert emptyName == RejectedHeader && c == [];
    assert repeated == RejectedHeader && d == [];
  }

  method HeaderOnly() {
    var result, origins := Extract(FileId("bucket", "input.csv", "v1"), [Text("a")], []);
    assert result == Accepted([]) && origins == [];
  }

  method FilteringAndMultiplicity() {
    reveal HeaderValid, ValidResult, ExpectedPositions, CorrectRecord, HeaderKeys;
    var file := FileId("bucket", "input.csv", "v1");
    var header := [Text("a"), Text("b")];
    var row := [Text("x"), Null];
    var rows := [row, [Text("short")], [], [Null, Null],
                 [Text("long"), Null, Null], row, [Text(""), Text("")]];
    assert HeaderValid(header);
    assert ExpectedPositions(header, rows, 0) == [];
    assert rows[0][0] != Null;
    assert ExpectedPositions(header, rows, 1) == [0];
    assert ExpectedPositions(header, rows, 2) == [0];
    assert ExpectedPositions(header, rows, 3) == [0];
    assert ExpectedPositions(header, rows, 4) == [0];
    assert ExpectedPositions(header, rows, 5) == [0];
    assert ExpectedPositions(header, rows, 6) == [0, 5];
    assert rows[6][0] != Null;
    assert ExpectedPositions(header, rows, 7) == [0, 5, 6];
    var result, origins := Extract(file, header, rows);
    assert origins == [0, 5, 6];
    assert HeaderKeys(header) == {"a", "b"};
    assert forall k :: 0 <= k < 3 ==>
      result.records[k].file == file && result.records[k].payload.Keys == {"a", "b"};
    assert forall k :: 0 <= k < 3 ==>
      result.records[k].payload["a"] == rows[origins[k]][0] &&
      result.records[k].payload["b"] == rows[origins[k]][1];
    var expected := [
      Record(file, map["a" := Text("x"), "b" := Null]),
      Record(file, map["a" := Text("x"), "b" := Null]),
      Record(file, map["a" := Text(""), "b" := Text("")])];
    assert forall k :: 0 <= k < 3 ==> result.records[k] == expected[k];
    assert result.records == expected;
  }

  method ValuesAndProvenance(file: FileId) {
    reveal HeaderValid, ValidResult, ExpectedPositions, CorrectRecord, HeaderKeys;
    var header := [Text(" A "), Text("a"), Text("b"), Text("c"), Text("d")];
    var row := [Text(" 01 "), Text("null"), Text("comma,quote\""),
                Text("line\nnext\r\nlast"), Null];
    assert HeaderValid(header);
    assert row[0] != Null;
    assert [row][0][0] != Null;
    assert ExpectedPositions(header, [row], 1) == [0];
    assert HeaderKeys(header[..1]) == {" A "};
    assert HeaderKeys(header[..2]) == {" A ", "a"};
    assert header[..3][..2] == header[..2] && header[..3][2] == header[2];
    assert HeaderKeys(header[..3]) == {" A ", "a", "b"};
    assert header[..4][..3] == header[..3] && header[..4][3] == header[3];
    assert HeaderKeys(header[..4]) == {" A ", "a", "b", "c"};
    assert HeaderKeys(header) == {" A ", "a", "b", "c", "d"};
    var result, origins := Extract(file, header, [row]);
    assert origins == [0];
    assert result.records[0].file == file;
    assert result.records[0].payload.Keys == {" A ", "a", "b", "c", "d"};
    assert forall j :: 0 <= j < |header| ==>
      result.records[0].payload[header[j].value] == row[j];
    assert result.records[0].payload[" A "] == row[0];
    assert result.records[0].payload["a"] == row[1];
    assert result.records[0].payload["b"] == row[2];
    assert result.records[0].payload["c"] == row[3];
    assert result.records[0].payload["d"] == row[4];
    assert |result.records| == 1;
    var expectedPayload := map[
      " A " := Text(" 01 "), "a" := Text("null"),
      "b" := Text("comma,quote\""), "c" := Text("line\nnext\r\nlast"), "d" := Null];
    assert forall name :: name in expectedPayload ==>
      name in result.records[0].payload &&
      result.records[0].payload[name] == expectedPayload[name];
    assert result.records[0].payload == expectedPayload;
    assert result.records[0] == Record(file, expectedPayload);
    assert result.records == [Record(file, map[
      " A " := Text(" 01 "), "a" := Text("null"),
      "b" := Text("comma,quote\""), "c" := Text("line\nnext\r\nlast"), "d" := Null])];
  }

  // Concrete bad outcomes violate the unchanged contract. These witnesses
  // establish defects independently of a generic mutation's failed proof.
  lemma MutationWitnesses() {
    reveal HeaderValid, ValidResult, ExpectedPositions;
    var file := FileId("bucket", "input.csv", "v1");
    assert HeaderValid([Text("a")]);
    assert HeaderValid([Text("a"), Text("b")]);
    assert [[Text("x")]][0][0] != Null;
    assert [[Null]][0][0] == Null;
    assert !ValidResult(file, [Text("a")], [[Text("x")]], Accepted([]), []);
    var nullRecord := Record(file, map["a" := Null]);
    assert forall j :: 0 <= j < |[[Null]][0]| ==> [[Null]][0][j] == Null;
    assert ExpectedPositions([Text("a")], [[Null]], 1) == [];
    assert !ValidResult(file, [Text("a")], [[Null]], Accepted([nullRecord]), [0]);
    var padded := Record(file, map["a" := Text("x"), "b" := Null]);
    assert |[[Text("x")]][0]| != |[Text("a"), Text("b")]|;
    assert ExpectedPositions([Text("a"), Text("b")], [[Text("x")]], 1) == [];
    assert !ValidResult(file, [Text("a"), Text("b")], [[Text("x")]], Accepted([padded]), [0]);
  }
}
