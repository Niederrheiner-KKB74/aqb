OPTION EXPLICIT

DIM SHARED failures AS INTEGER

SUB HandleError
    ASSERT ERR = ERR_BAD_FILE_NAME
    failures = failures + 1
    RESUME NEXT
END SUB

ON ERROR CALL HandleError

DIM root AS STRING = "QA:chdir-fixture"
CHDIR root
OPEN "parent.txt" FOR OUTPUT AS #1
PRINT #1, "parent"
CLOSE #1

CHDIR "child space"
OPEN "child.txt" FOR OUTPUT AS #1
PRINT #1, "child"
CLOSE #1

CHDIR "missing"
CHDIR "child.txt"
CHDIR ""
ASSERT failures = 3

DIM value AS STRING
OPEN "child.txt" FOR INPUT AS #1
LINE INPUT #1, value
CLOSE #1
ASSERT value = "child"

CHDIR "/"
OPEN "parent.txt" FOR INPUT AS #1
LINE INPUT #1, value
CLOSE #1
ASSERT value = "parent"

FOR i AS INTEGER = 1 TO 32
    CHDIR "child space"
    CHDIR "/"
NEXT i

CHDIR "empty"
ASSERT failures = 3
PRINT "CHDIR PASS"
