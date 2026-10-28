/*
 This file is part of Darling.

 Copyright (C) 2019 Lubos Dolezel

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

#import <Foundation/NSLayoutConstraint.h>
#import <Foundation/NSString.h>

#warning TODO: $ld$hide$os 10.4 through 10.7, also METACLASS

@interface NSLayoutConstraint ()
@property(readwrite, assign) id firstItem;
@property(readwrite) NSLayoutAttribute firstAttribute;
@property(readwrite) NSLayoutRelation relation;
@property(readwrite, assign) id secondItem;
@property(readwrite) NSLayoutAttribute secondAttribute;
@property(readwrite) CGFloat multiplier;
@end

@implementation NSLayoutConstraint {
    BOOL _active;
    // «NSSpace» del nib: el espacio estándar, que solo AppKit sabe resolver
    // (8 entre hermanas, 20 hasta el borde de la madre).
    NSString *_symbolicConstant;
}

@synthesize firstItem = _firstItem;
@synthesize firstAttribute = _firstAttribute;
@synthesize relation = _relation;
@synthesize secondItem = _secondItem;
@synthesize secondAttribute = _secondAttribute;
@synthesize multiplier = _multiplier;
@synthesize constant = _constant;
@synthesize priority = _priority;
@synthesize shouldBeArchived = _shouldBeArchived;
@synthesize identifier = _identifier;

+ (instancetype) constraintWithItem: (id) view1
                          attribute: (NSLayoutAttribute) attr1
                          relatedBy: (NSLayoutRelation) relation
                             toItem: (id) view2
                          attribute: (NSLayoutAttribute) attr2
                         multiplier: (CGFloat) multiplier
                           constant: (CGFloat) c
{
    NSLayoutConstraint *result = [[[self alloc] init] autorelease];
    result.firstItem = view1;
    result.firstAttribute = attr1;
    result.relation = relation;
    result.secondItem = view2;
    result.secondAttribute = attr2;
    result.multiplier = multiplier;
    result.constant = c;
    return result;
}

// Fork: sin motor de Auto Layout no hay nada que interpretar todavía.
+ (NSArray<NSLayoutConstraint *> *) constraintsWithVisualFormat: (NSString *) format
                                                        options: (NSLayoutFormatOptions) opts
                                                        metrics: (NSDictionary<NSString *, NSNumber *> *) metrics
                                                          views: (NSDictionary<NSString *, id> *) views
{
    return [NSArray array];
}

+ (void) activateConstraints: (NSArray<NSLayoutConstraint *> *) constraints {
    for (NSLayoutConstraint *constraint in constraints)
        [constraint setActive: YES];
}

+ (void) deactivateConstraints: (NSArray<NSLayoutConstraint *> *) constraints {
    for (NSLayoutConstraint *constraint in constraints)
        [constraint setActive: NO];
}

- (instancetype) init {
    self = [super init];
    if (self != nil) {
        _multiplier = 1;
        _priority = 1000; // NSLayoutPriorityRequired
        _shouldBeArchived = YES;
    }
    return self;
}

// Las claves del nib. Los «V2» llegan desde 10.11 junto con las viejas; se
// prefieren cuando están. Sin NSRelation es igualdad, sin NSMultiplier 1 y
// sin NSPriority obligatoria.
- (instancetype) initWithCoder: (NSCoder *) coder {
    self = [self init];
    if (self == nil || ![coder allowsKeyedCoding])
        return self;
    _firstItem = [coder decodeObjectForKey: @"NSFirstItem"];
    _secondItem = [coder decodeObjectForKey: @"NSSecondItem"];
    _firstAttribute = [coder containsValueForKey: @"NSFirstAttributeV2"]
            ? [coder decodeIntegerForKey: @"NSFirstAttributeV2"]
            : [coder decodeIntegerForKey: @"NSFirstAttribute"];
    _secondAttribute = [coder containsValueForKey: @"NSSecondAttributeV2"]
            ? [coder decodeIntegerForKey: @"NSSecondAttributeV2"]
            : [coder decodeIntegerForKey: @"NSSecondAttribute"];
    _relation = [coder decodeIntegerForKey: @"NSRelation"];
    if ([coder containsValueForKey: @"NSMultiplier"])
        _multiplier = [coder decodeDoubleForKey: @"NSMultiplier"];
    _constant = [coder containsValueForKey: @"NSConstantV2"]
            ? [coder decodeDoubleForKey: @"NSConstantV2"]
            : [coder decodeDoubleForKey: @"NSConstant"];
    if ([coder containsValueForKey: @"NSPriority"])
        _priority = [coder decodeFloatForKey: @"NSPriority"];
    if ([coder containsValueForKey: @"NSShouldBeArchived"])
        _shouldBeArchived = [coder decodeBoolForKey: @"NSShouldBeArchived"];
    _identifier = [[coder decodeObjectForKey: @"NSLayoutIdentifier"] copy];
    _symbolicConstant = [[coder decodeObjectForKey: @"NSSymbolicConstant"] copy];
    return self;
}

- (void) encodeWithCoder: (NSCoder *) coder {
}

- (void) dealloc {
    [_identifier release];
    [_symbolicConstant release];
    [super dealloc];
}

- (NSString *) _symbolicConstant {
    return _symbolicConstant;
}

// La vista vuelve a resolver el layout cuando cambia una restricción activa.
- (void) _notifyItemsOfChange {
    SEL changed = @selector(_layoutConstraintsDidChange);
    if (!_active)
        return;
    if ([_firstItem respondsToSelector: changed])
        [_firstItem performSelector: changed];
    else if ([_secondItem respondsToSelector: changed])
        [_secondItem performSelector: changed];
}

- (void) setConstant: (CGFloat) constant {
    if (constant == _constant)
        return;
    _constant = constant;
    [_symbolicConstant release];
    _symbolicConstant = nil;
    [self _notifyItemsOfChange];
}

- (void) setPriority: (NSLayoutPriority) priority {
    if (priority == _priority)
        return;
    _priority = priority;
    [self _notifyItemsOfChange];
}

// Activar una restricción la agrega al ancestro común de sus vistas, como en
// AppKit, y desactivarla la quita. Foundation no conoce NSView, así que se le
// pregunta por mensajes: ancestorSharedWithView:, addConstraint:,
// removeConstraint:.
- (id) _containerView {
    SEL shared = @selector(ancestorSharedWithView:);
    SEL add = @selector(addConstraint:);
    id first = [_firstItem respondsToSelector: add] ? _firstItem : nil;
    id second = [_secondItem respondsToSelector: add] ? _secondItem : nil;
    if (first != nil && second != nil && [first respondsToSelector: shared])
        return [first performSelector: shared withObject: second];
    return first != nil ? first : second;
}

- (BOOL) isActive {
    return _active;
}

- (void) setActive: (BOOL) active {
    if (active == _active)
        return;
    _active = active;
    id container = [self _containerView];
    SEL change = active ? @selector(addConstraint:) : @selector(removeConstraint:);
    if ([container respondsToSelector: change])
        [container performSelector: change withObject: self];
}

// Lo llama NSView al agregar o quitar, sin volver a tocar la vista.
- (void) _setActiveFlag: (BOOL) active {
    _active = active;
}

@end
