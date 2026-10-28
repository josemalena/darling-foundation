#import <Foundation/NSObject.h>
#import <Foundation/NSGeometry.h>
#import <Foundation/NSArray.h>
#import <Foundation/NSDictionary.h>
#import <Foundation/NSValue.h>

// Fork: las apps enlazan NSLayoutConstraint contra Foundation (Calculator.app
// de 10.15 lo hace), así que la clase vive aquí y AppKit solo agrega lo suyo.

typedef float NSLayoutPriority;

typedef NS_ENUM(NSInteger, NSLayoutRelation) {
    NSLayoutRelationLessThanOrEqual = -1,
    NSLayoutRelationEqual = 0,
    NSLayoutRelationGreaterThanOrEqual = 1,
};

typedef NS_ENUM(NSInteger, NSLayoutAttribute) {
    NSLayoutAttributeLeft = 1,
    NSLayoutAttributeRight,
    NSLayoutAttributeTop,
    NSLayoutAttributeBottom,
    NSLayoutAttributeLeading,
    NSLayoutAttributeTrailing,
    NSLayoutAttributeWidth,
    NSLayoutAttributeHeight,
    NSLayoutAttributeCenterX,
    NSLayoutAttributeCenterY,
    NSLayoutAttributeLastBaseline,
    NSLayoutAttributeBaseline = NSLayoutAttributeLastBaseline,
    NSLayoutAttributeFirstBaseline,
    NSLayoutAttributeNotAnAttribute = 0
};

typedef NS_OPTIONS(NSUInteger, NSLayoutFormatOptions) {
    NSLayoutFormatAlignAllLeft = (1 << NSLayoutAttributeLeft),
    NSLayoutFormatAlignAllRight = (1 << NSLayoutAttributeRight),
    NSLayoutFormatAlignAllTop = (1 << NSLayoutAttributeTop),
    NSLayoutFormatAlignAllBottom = (1 << NSLayoutAttributeBottom),
    NSLayoutFormatAlignAllLeading = (1 << NSLayoutAttributeLeading),
    NSLayoutFormatAlignAllTrailing = (1 << NSLayoutAttributeTrailing),
    NSLayoutFormatAlignAllCenterX = (1 << NSLayoutAttributeCenterX),
    NSLayoutFormatAlignAllCenterY = (1 << NSLayoutAttributeCenterY),
    NSLayoutFormatAlignAllLastBaseline = (1 << NSLayoutAttributeLastBaseline),
    NSLayoutFormatAlignAllFirstBaseline = (1 << NSLayoutAttributeFirstBaseline),
    NSLayoutFormatAlignAllBaseline = NSLayoutFormatAlignAllLastBaseline,
    NSLayoutFormatAlignmentMask = 0xFFFF,
    NSLayoutFormatDirectionLeadingToTrailing = 0 << 16,
    NSLayoutFormatDirectionLeftToRight = 1 << 16,
    NSLayoutFormatDirectionRightToLeft = 2 << 16,
    NSLayoutFormatDirectionMask = 0x3 << 16,
};

// Fork: la restricción se guarda aquí (las apps la enlazan en Foundation, como
// en Monterey) y la resuelve el motor de AppKit (NSAutoLayout.subproj).
@interface NSLayoutConstraint : NSObject <NSCoding>

@property(readonly, assign) id firstItem;
@property(readonly) NSLayoutAttribute firstAttribute;
@property(readonly) NSLayoutRelation relation;
@property(readonly, assign) id secondItem;
@property(readonly) NSLayoutAttribute secondAttribute;
@property(readonly) CGFloat multiplier;
@property(nonatomic) CGFloat constant;
@property(nonatomic) NSLayoutPriority priority;
@property(getter=isActive) BOOL active;
@property BOOL shouldBeArchived;
@property(copy) NSString *identifier;

+ (instancetype) constraintWithItem: (id) view1
                          attribute: (NSLayoutAttribute) attr1
                          relatedBy: (NSLayoutRelation) relation
                             toItem: (id) view2
                          attribute: (NSLayoutAttribute) attr2
                         multiplier: (CGFloat) multiplier
                           constant: (CGFloat) c;

+ (NSArray<NSLayoutConstraint *> *) constraintsWithVisualFormat: (NSString *) format
                                                        options: (NSLayoutFormatOptions) opts
                                                        metrics: (NSDictionary<NSString *, NSNumber *> *) metrics
                                                          views: (NSDictionary<NSString *, id> *) views;

+ (void) activateConstraints: (NSArray<NSLayoutConstraint *> *) constraints;
+ (void) deactivateConstraints: (NSArray<NSLayoutConstraint *> *) constraints;

@end
