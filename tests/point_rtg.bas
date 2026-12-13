OPTION EXPLICIT
IMPORT OSIntuition

WINDOW 1, "AQB POINT regression", (28,30)-(315,179), AW_FLAG_ACTIVATE OR AW_FLAG_BORDERLESS OR AW_FLAG_SIMPLE_REFRESH
LINE (16,24)-(120,76),2,BF
LINE (32,36)-(102,66),3,BF
PSET (60,50),1

DIM image AS BITMAP_t PTR = BITMAP(48,32,2)
BITMAP OUTPUT image
LINE (0,0)-(47,31),2,BF
LINE (8,8)-(39,23),3,BF
DIM bitmapA AS INTEGER = POINT(1,1), bitmapB AS INTEGER = POINT(12,13)
WINDOW OUTPUT 1
PUT (166,32),image
VWAIT
VWAIT

DIM outerPen AS INTEGER = POINT(19,28), innerPen AS INTEGER = POINT(42,44)
DIM dotPen AS INTEGER = POINT(60,50)
DIM blitA AS INTEGER = POINT(167,33), blitB AS INTEGER = POINT(180,45)
DIM clipped AS INTEGER = POINT(-1,20)

WINDOW CLOSE 1
WINDOW OUTPUT 1
PRINT "Offscreen bitmap:"; bitmapA; bitmapB
PRINT "Workbench outer/inner/dot/blit outer/blit inner:"; outerPen; innerPen; dotPen; blitA; blitB
PRINT "Outside the window:"; clipped
ASSERT bitmapA = 2 AND bitmapB = 3
ASSERT outerPen = 2 AND innerPen = 3 AND dotPen = 1
ASSERT blitA = 2 AND blitB = 3
ASSERT clipped = -1
PRINT "POINT REGRESSION PASS"
