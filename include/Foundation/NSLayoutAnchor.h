/*
 This file is part of Darling.

 Copyright (C) 2025 Darling Developers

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

#import <Foundation/Foundation.h>
#import <Foundation/NSLayoutConstraint.h>

@class NSLayoutDimension, NSLayoutXAxisAnchor, NSLayoutYAxisAnchor;

// Fork: los anchors (10.11) solo arman restricciones con NSLayoutConstraint;
// no hay motor que las resuelva todavía. En macOS 12 los cinco (con los de eje
// X e Y) se definen en CoreAutoLayout y Foundation los reexporta; AppKit no
// define ninguno. Aquí van directo en Foundation.
@interface NSLayoutAnchor<AnchorType> : NSObject

- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor;
- (NSLayoutConstraint *) constraintGreaterThanOrEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor;
- (NSLayoutConstraint *) constraintLessThanOrEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor;
- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor
                                        constant: (CGFloat) c;
- (NSLayoutConstraint *) constraintGreaterThanOrEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor
                                                     constant: (CGFloat) c;
- (NSLayoutConstraint *) constraintLessThanOrEqualToAnchor: (NSLayoutAnchor<AnchorType> *) anchor
                                                  constant: (CGFloat) c;

@end

@interface NSLayoutDimension : NSLayoutAnchor<NSLayoutDimension *>

- (NSLayoutConstraint *) constraintEqualToConstant: (CGFloat) c;
- (NSLayoutConstraint *) constraintGreaterThanOrEqualToConstant: (CGFloat) c;
- (NSLayoutConstraint *) constraintLessThanOrEqualToConstant: (CGFloat) c;
- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutDimension *) anchor
                                      multiplier: (CGFloat) m;
- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutDimension *) anchor
                                      multiplier: (CGFloat) m
                                        constant: (CGFloat) c;

@end

@interface NSLayoutXAxisAnchor : NSLayoutAnchor<NSLayoutXAxisAnchor *>
@end

@interface NSLayoutYAxisAnchor : NSLayoutAnchor<NSLayoutYAxisAnchor *>
@end

// Para AppKit: arma el anchor de un atributo de una vista.
@interface NSLayoutAnchor (Darling)
+ (instancetype) _anchorWithItem: (id) item attribute: (NSLayoutAttribute) attribute;
@end
