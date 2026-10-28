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

#import <Foundation/NSLayoutAnchor.h>

@interface NSLayoutAnchor ()
- (NSLayoutConstraint *) _constraintTo: (NSLayoutAnchor *) other
                              relation: (NSLayoutRelation) relation
                            multiplier: (CGFloat) m
                              constant: (CGFloat) c;
@end

@implementation NSLayoutAnchor {
    id _item; // la vista no se retiene, igual que en NSLayoutConstraint
    NSLayoutAttribute _attribute;
}

+ (instancetype) _anchorWithItem: (id) item attribute: (NSLayoutAttribute) attribute {
    NSLayoutAnchor *anchor = [[[self alloc] init] autorelease];
    anchor->_item = item;
    anchor->_attribute = attribute;
    return anchor;
}

- (NSLayoutConstraint *) _constraintTo: (NSLayoutAnchor *) other
                              relation: (NSLayoutRelation) relation
                            multiplier: (CGFloat) m
                              constant: (CGFloat) c
{
    return [NSLayoutConstraint
            constraintWithItem: _item
                     attribute: _attribute
                     relatedBy: relation
                        toItem: other != nil ? other->_item : nil
                     attribute: other != nil ? other->_attribute
                                             : NSLayoutAttributeNotAnAttribute
                    multiplier: m
                      constant: c];
}

- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutAnchor *) anchor {
    return [self _constraintTo: anchor relation: NSLayoutRelationEqual multiplier: 1 constant: 0];
}

- (NSLayoutConstraint *) constraintGreaterThanOrEqualToAnchor: (NSLayoutAnchor *) anchor {
    return [self _constraintTo: anchor relation: NSLayoutRelationGreaterThanOrEqual multiplier: 1 constant: 0];
}

- (NSLayoutConstraint *) constraintLessThanOrEqualToAnchor: (NSLayoutAnchor *) anchor {
    return [self _constraintTo: anchor relation: NSLayoutRelationLessThanOrEqual multiplier: 1 constant: 0];
}

- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutAnchor *) anchor constant: (CGFloat) c {
    return [self _constraintTo: anchor relation: NSLayoutRelationEqual multiplier: 1 constant: c];
}

- (NSLayoutConstraint *) constraintGreaterThanOrEqualToAnchor: (NSLayoutAnchor *) anchor constant: (CGFloat) c {
    return [self _constraintTo: anchor relation: NSLayoutRelationGreaterThanOrEqual multiplier: 1 constant: c];
}

- (NSLayoutConstraint *) constraintLessThanOrEqualToAnchor: (NSLayoutAnchor *) anchor constant: (CGFloat) c {
    return [self _constraintTo: anchor relation: NSLayoutRelationLessThanOrEqual multiplier: 1 constant: c];
}

@end

@implementation NSLayoutXAxisAnchor
@end

@implementation NSLayoutYAxisAnchor
@end

@implementation NSLayoutDimension

- (NSLayoutConstraint *) constraintEqualToConstant: (CGFloat) c {
    return [self _constraintTo: nil relation: NSLayoutRelationEqual multiplier: 1 constant: c];
}

- (NSLayoutConstraint *) constraintGreaterThanOrEqualToConstant: (CGFloat) c {
    return [self _constraintTo: nil relation: NSLayoutRelationGreaterThanOrEqual multiplier: 1 constant: c];
}

- (NSLayoutConstraint *) constraintLessThanOrEqualToConstant: (CGFloat) c {
    return [self _constraintTo: nil relation: NSLayoutRelationLessThanOrEqual multiplier: 1 constant: c];
}

- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutDimension *) anchor multiplier: (CGFloat) m {
    return [self _constraintTo: anchor relation: NSLayoutRelationEqual multiplier: m constant: 0];
}

- (NSLayoutConstraint *) constraintEqualToAnchor: (NSLayoutDimension *) anchor
                                      multiplier: (CGFloat) m
                                        constant: (CGFloat) c
{
    return [self _constraintTo: anchor relation: NSLayoutRelationEqual multiplier: m constant: c];
}

@end
