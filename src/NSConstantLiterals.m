/*
This file is part of Darling.

Copyright (C) 2026 Jose Alberto de la Cruz Malena

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// Las clases de los literales constantes. Con mínimo macOS 11, clang emite
// @(1), @(1.5) y @[…] como objetos fijos en __DATA cuyo isa apunta a estas
// clases (CGObjCMac.cpp, EmitObjCCollectionLiteral y EmitObjCBoxedExpr), y
// dyld las busca en Foundation. Sin ellas la app ni arranca.
//
// El layout lo pone el compilador, no nosotros: los ivars tienen que quedar
// en el mismo orden y tamaño. NSValue, NSNumber y NSArray no tienen ivars.
// Los objetos no están en el heap: retain y release no hacen nada.
//
// NSConstantDictionary (@{…}) queda pendiente: no lo pide ninguna app probada
// y su layout no está verificado.

#import <Foundation/NSValue.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSString.h>
#import <Foundation/NSException.h>
#include <limits.h>
#include <string.h>

#define NS_CONSTANTE_SIN_CONTEO \
    - (id)retain { return self; } \
    - (oneway void)release { } \
    - (id)autorelease { return self; } \
    - (NSUInteger)retainCount { return UINT_MAX; } \
    - (void)dealloc { if (0) [super dealloc]; } \
    - (id)copyWithZone:(NSZone *)zone { return self; }

@interface NSConstantIntegerNumber : NSNumber
{
    // El @encode del tipo original: c, C, s, S, i, I, l, L, q, Q o B.
    const char *_encoding;
    long long _value;
}
@end

@interface NSConstantFloatNumber : NSNumber
{
    float _value;
}
@end

@interface NSConstantDoubleNumber : NSNumber
{
    double _value;
}
@end

@interface NSConstantArray : NSArray
{
    NSUInteger _count;
    const id *_objects;
}
@end

// Un sin signo de 64 bits viene guardado en el long long tal cual: se lee
// como unsigned para no volverlo negativo al pasarlo a double.
#define NS_ENTERO(tipo, nombre) \
    - (tipo)nombre { return (_encoding[0] == 'Q' || _encoding[0] == 'L') ? (tipo)(unsigned long long)_value : (tipo)_value; }

@implementation NSConstantIntegerNumber

NS_CONSTANTE_SIN_CONTEO

- (const char *)objCType
{
    return _encoding;
}

- (void)getValue:(void *)value
{
    switch (_encoding[0])
    {
        case 'c': case 'C': case 'B': *(char *)value = (char)_value; break;
        case 's': case 'S': *(short *)value = (short)_value; break;
        case 'i': case 'I': *(int *)value = (int)_value; break;
        default: *(long long *)value = _value; break;
    }
}

NS_ENTERO(char, charValue)
NS_ENTERO(unsigned char, unsignedCharValue)
NS_ENTERO(short, shortValue)
NS_ENTERO(unsigned short, unsignedShortValue)
NS_ENTERO(int, intValue)
NS_ENTERO(unsigned int, unsignedIntValue)
NS_ENTERO(long, longValue)
NS_ENTERO(unsigned long, unsignedLongValue)
NS_ENTERO(long long, longLongValue)
NS_ENTERO(unsigned long long, unsignedLongLongValue)
NS_ENTERO(NSInteger, integerValue)
NS_ENTERO(NSUInteger, unsignedIntegerValue)
NS_ENTERO(float, floatValue)
NS_ENTERO(double, doubleValue)

- (BOOL)boolValue
{
    return _value != 0;
}

- (NSString *)stringValue
{
    if (_encoding[0] == 'Q' || _encoding[0] == 'L')
        return [NSString stringWithFormat:@"%llu", (unsigned long long)_value];
    return [NSString stringWithFormat:@"%lld", _value];
}

- (NSString *)description
{
    return [self stringValue];
}

@end

#define NS_REAL(tipo, nombre) \
    - (tipo)nombre { return (tipo)_value; }

#define NS_REALES \
    NS_REAL(char, charValue) \
    NS_REAL(unsigned char, unsignedCharValue) \
    NS_REAL(short, shortValue) \
    NS_REAL(unsigned short, unsignedShortValue) \
    NS_REAL(int, intValue) \
    NS_REAL(unsigned int, unsignedIntValue) \
    NS_REAL(long, longValue) \
    NS_REAL(unsigned long, unsignedLongValue) \
    NS_REAL(long long, longLongValue) \
    NS_REAL(unsigned long long, unsignedLongLongValue) \
    NS_REAL(NSInteger, integerValue) \
    NS_REAL(NSUInteger, unsignedIntegerValue) \
    NS_REAL(float, floatValue) \
    NS_REAL(double, doubleValue) \
    - (BOOL)boolValue { return _value != 0; } \
    - (NSString *)stringValue { return [NSString stringWithFormat:@"%0.16g", (double)_value]; } \
    - (NSString *)description { return [self stringValue]; }

@implementation NSConstantFloatNumber

NS_CONSTANTE_SIN_CONTEO
NS_REALES

- (const char *)objCType
{
    return "f";
}

- (void)getValue:(void *)value
{
    *(float *)value = _value;
}

@end

@implementation NSConstantDoubleNumber

NS_CONSTANTE_SIN_CONTEO
NS_REALES

- (const char *)objCType
{
    return "d";
}

- (void)getValue:(void *)value
{
    *(double *)value = _value;
}

@end

@implementation NSConstantArray

NS_CONSTANTE_SIN_CONTEO

- (NSUInteger)count
{
    return _count;
}

- (id)objectAtIndex:(NSUInteger)index
{
    if (index >= _count)
        [NSException raise:NSRangeException format:@"*** -[NSConstantArray objectAtIndex:]: index %lu beyond bounds [0 .. %lu]",
            (unsigned long)index, (unsigned long)_count - 1];
    return _objects[index];
}

- (void)getObjects:(id *)objects range:(NSRange)range
{
    if (NSMaxRange(range) > _count)
        [NSException raise:NSRangeException format:@"*** -[NSConstantArray getObjects:range:]: range beyond bounds"];
    memcpy(objects, _objects + range.location, range.length * sizeof(id));
}

@end
