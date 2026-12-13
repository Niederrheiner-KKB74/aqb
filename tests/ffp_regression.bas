OPTION EXPLICIT

DIM operand AS SINGLE = -2.0, exponent AS SINGLE = 3.0
ASSERT operand ^ exponent = -8.0
exponent = 4.0
ASSERT operand ^ exponent = 16.0
exponent = -3.0
ASSERT operand ^ exponent = -0.125
exponent = -4.0
ASSERT operand ^ exponent = 0.0625
operand = 2.0
ASSERT operand ^ exponent = 0.0625

DIM half AS SINGLE = 0.5, adjacent AS SINGLE
ASSERT PEEKL(CAST(ULONG, VARPTR(half))) = &H80000040
DIM scaledHalf AS SINGLE = 5e-1, scaledOneHalf AS SINGLE = 15.0e-1
DIM scaledInt AS SINGLE = 3.14e+2
ASSERT PEEKL(CAST(ULONG, VARPTR(scaledHalf))) = &H80000040
ASSERT PEEKL(CAST(ULONG, VARPTR(scaledOneHalf))) = &HC0000041
ASSERT PEEKL(CAST(ULONG, VARPTR(scaledInt))) = &H9D000049
POKEL CAST(ULONG, VARPTR(adjacent)), &HFFFFFF3F
DIM delta AS SINGLE = half - adjacent
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = &H80000028
delta = adjacent - half
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = &H800000A8
delta = 0.5 - adjacent
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = &H80000028
delta = adjacent - 0.5
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = &H800000A8
delta = adjacent - adjacent
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = 0
DIM negativeHalf AS SINGLE = -0.5, negativeAdjacent AS SINGLE = -adjacent
delta = negativeHalf - negativeAdjacent
ASSERT PEEKL(CAST(ULONG, VARPTR(delta))) = &H800000A8
delta = half - negativeHalf
ASSERT delta = 1.0

DIM fraction AS SINGLE = 1.5
ASSERT STR$(fraction) = " 1.5"
ASSERT VAL(STR$(fraction)) = fraction
fraction = -12.375
ASSERT STR$(fraction) = "-12.375"
ASSERT VAL(STR$(fraction)) = fraction
fraction = 0.0
ASSERT STR$(fraction) = " 0"
fraction = 23.42
ASSERT ABS(VAL(STR$(fraction)) - fraction) < 0.0001
fraction = 0.0000000625
ASSERT ABS(VAL(STR$(fraction)) / fraction - 1.0) < 0.0001
fraction = 125000000.0
ASSERT ABS(VAL(STR$(fraction)) / fraction - 1.0) < 0.0001
PRINT "FFP REGRESSION PASS"
