#ifndef AQB_DECIMAL_H
#define AQB_DECIMAL_H

#include <stdint.h>

/* A binary64 rounding boundary has at most 768 significant decimal digits.
 * The FFP caller can use smaller bounds for its exponent and precision. */
#ifndef AQ_DECIMAL_DIGITS
#define AQ_DECIMAL_DIGITS 768
#define AQ_DECIMAL_NEGATIVE_ORDER 324
#endif

/* log2(10) < 10/3. Leave space for the normalization and rounding shifts. */
#define AQ_DECIMAL_LIMBS ((AQ_DECIMAL_DIGITS + AQ_DECIMAL_NEGATIVE_ORDER) * 10 / 48 + 2)
#define AQ_DECIMAL_EXP_LIMIT (INT64_C(2147483647) + AQ_DECIMAL_DIGITS + 400)

typedef struct
{
    uint16_t limb[AQ_DECIMAL_LIMBS];
    unsigned size;
} AQ_decimalInt;

typedef struct
{
    AQ_decimalInt coefficient;
    unsigned digits;
    int64_t scale;
    int sticky;
} AQ_decimal;

typedef struct
{
    uint32_t high, low;
} AQ_decimalBits;

static inline void AQ_decimalInit(AQ_decimal *number)
{
    number->coefficient.size = 0;
    number->digits = 0;
    number->scale = 0;
    number->sticky = 0;
}

static inline void AQ_decimalMultiply(AQ_decimalInt *number, unsigned factor, unsigned carry)
{
    for (unsigned i = 0; i < number->size; i++)
    {
        uint32_t next = (uint32_t)number->limb[i] * factor + carry;
        number->limb[i] = next;
        carry = next >> 16;
    }
    if (carry)
        number->limb[number->size++] = carry;
}

static inline void AQ_decimalDigit(AQ_decimal *number, unsigned digit, int fractional)
{
    if (fractional)
        number->scale--;
    if (number->digits == AQ_DECIMAL_DIGITS)
    {
        number->scale++;
        number->sticky |= digit != 0;
    }
    else if (digit || number->digits)
    {
        AQ_decimalMultiply(&number->coefficient, 10, digit);
        number->digits++;
    }
}

static inline int64_t AQ_decimalExponentDigit(int64_t exponent, unsigned digit)
{
    if (exponent >= AQ_DECIMAL_EXP_LIMIT)
        return exponent;
    return exponent * 10 + digit;
}

static inline int AQ_decimalCompare(const AQ_decimalInt *left, const AQ_decimalInt *right)
{
    if (left->size != right->size)
        return left->size > right->size ? 1 : -1;
    for (unsigned i = left->size; i > 0; i--)
    {
        if (left->limb[i-1] != right->limb[i-1])
            return left->limb[i-1] > right->limb[i-1] ? 1 : -1;
    }
    return 0;
}

static inline void AQ_decimalSubtract(AQ_decimalInt *left, const AQ_decimalInt *right)
{
    uint32_t borrow = 0;
    for (unsigned i = 0; i < left->size; i++)
    {
        uint32_t subtrahend = borrow + (i < right->size ? right->limb[i] : 0);
        uint32_t limb = left->limb[i];
        left->limb[i] = limb - subtrahend;
        borrow = limb < subtrahend;
    }
    while (left->size && !left->limb[left->size-1])
        left->size--;
}

/* The caller bounds the decimal order before scaling. On return the quotient
 * of the coefficient and divisor lies in [1, 2), with the binary exponent
 * returned separately. Both integers retain exact decimal input digits. */
static inline int AQ_decimalNormalize(AQ_decimal *number, AQ_decimalInt *divisor)
{
    AQ_decimalInt *coefficient = &number->coefficient;
    divisor->size = 1;
    divisor->limb[0] = 1;
    int scale = number->scale;
    AQ_decimalInt *scaled = scale < 0 ? divisor : coefficient;
    for (unsigned i = 0, places = scale < 0 ? -scale : scale; i < places; i++)
        AQ_decimalMultiply(scaled, 10, 0);

    int exponent = 0;
    if (AQ_decimalCompare(coefficient, divisor) < 0)
    {
        do
        {
            AQ_decimalMultiply(coefficient, 2, 0);
            exponent--;
        }
        while (AQ_decimalCompare(coefficient, divisor) < 0);
        return exponent;
    }

    do
    {
        AQ_decimalMultiply(divisor, 2, 0);
        exponent++;
    }
    while (AQ_decimalCompare(coefficient, divisor) >= 0);

    unsigned carry = 0;
    for (unsigned i = divisor->size; i > 0; i--)
    {
        unsigned limb = divisor->limb[i-1];
        divisor->limb[i-1] = (limb >> 1) | carry;
        carry = (limb & 1) << 15;
    }
    if (!divisor->limb[divisor->size-1])
        divisor->size--;
    return exponent - 1;
}

static inline AQ_decimalBits AQ_decimalSignificand(AQ_decimal *number, const AQ_decimalInt *divisor,
                                                   unsigned precision, int roundToOdd)
{
    AQ_decimalInt *remainder = &number->coefficient;
    AQ_decimalBits bits = {0, 1};
    AQ_decimalSubtract(remainder, divisor);
    for (unsigned i = 1; i < precision; i++)
    {
        AQ_decimalMultiply(remainder, 2, 0);
        int one = AQ_decimalCompare(remainder, divisor) >= 0;
        if (one)
            AQ_decimalSubtract(remainder, divisor);
        bits.high = (bits.high << 1) | (bits.low >> 31);
        bits.low = (bits.low << 1) | one;
    }

    if (roundToOdd)
    {
        /* Keep an inexact wide approximation off any narrower midpoint. */
        bits.low |= remainder->size || number->sticky;
    }
    else
    {
        AQ_decimalMultiply(remainder, 2, 0);
        int halfway = AQ_decimalCompare(remainder, divisor);
        if (halfway > 0 || (halfway == 0 && (number->sticky || (bits.low & 1))))
        {
            if (++bits.low == 0)
                bits.high++;
        }
    }
    return bits;
}

#endif
