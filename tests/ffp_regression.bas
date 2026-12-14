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
' Check exact decimal-to-FFP rounding on both sides of a halfway value.
DIM decimalEdge AS SINGLE = 0.999999940395355224609375
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &HFFFFFF40
decimalEdge = 1.000000059604644775390625
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000041
decimalEdge = 1.00000005960464477539062500000000001
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000141
decimalEdge = 1.00000017881393432617187499999999999
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000141
decimalEdge = 1.000000178813934326171875
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000241
decimalEdge = 1.999999940395355224609375
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000042

decimalEdge = 5.42101086242752217003726400434970855712890625e-20
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000001
decimalEdge = VAL(STR$(decimalEdge))
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000001
decimalEdge = VAL("-5.421010862427522e-20")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000081
POKEL CAST(ULONG, VARPTR(decimalEdge)), &H80000101
decimalEdge = VAL(STR$(decimalEdge))
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000101
POKEL CAST(ULONG, VARPTR(decimalEdge)), &HFFFFFE7F
decimalEdge = VAL(STR$(decimalEdge))
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &HFFFFFE7F
decimalEdge = VAL(STR$(decimalEdge))
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000081
decimalEdge = VAL("6.25e-20")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H9392EF01
decimalEdge = VAL("0.625e-19")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H9392EF01
decimalEdge = VAL("1.000000178813934326171875")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &H80000241
decimalEdge = VAL("9223371487098961920")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &HFFFFFF7F
decimalEdge = VAL("-1e9999999999")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = &HFFFFFFFF
decimalEdge = VAL("-1e-9999999999")
ASSERT PEEKL(CAST(ULONG, VARPTR(decimalEdge))) = 0

operand = 10.0
POKEL CAST(ULONG, VARPTR(exponent)), &H980001C5
DIM fractionalPower AS SINGLE = operand ^ exponent
DIM powerWord AS ULONG = PEEKL(CAST(ULONG, VARPTR(fractionalPower)))
ASSERT (powerWord AND &HFF) = &H01
ASSERT powerWord >= &HEC1E0301 AND powerWord <= &HEC1E0B01

PRINT "FFP REGRESSION PASS"
