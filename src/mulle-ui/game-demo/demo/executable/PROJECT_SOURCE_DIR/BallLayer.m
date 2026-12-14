#import "BallLayer.h"


@implementation BallLayer

- (BOOL) drawInContext:(CGContext *) context
{
   CGColor   color;
   CGColor   strong;
   CGColor   white;
   CGPoint   center;
   CGFloat   radius;
   CGRect    canvas;

   canvas = [self canvas];
   radius = canvas.size.width;
   if( canvas.size.height < radius)
      radius = canvas.size.height;
   radius /= 2.0;

   center = CGPointMake( CGRectGetMidX( canvas), CGRectGetMidY( canvas));
   color  = [self color];
   strong = CGColorMakeWithRGBA( color.r, color.g, color.b, 1.0);
   white  = CGColorMakeWithRGBA( 0.94, 0.94, 0.90, 1.0);

   CGContextGlobalCompositeOperation( context, CGCompositeOperationSourceOver);
   CGContextFillCircleWithColor( context,
                                 CACircleMakeWithCenterAndRadius( center, radius),
                                 strong);
   CGContextFillCircleWithColor( context,
                                 CACircleMakeWithCenterAndRadius( center, radius * 0.70),
                                 white);
   CGContextFillCircleWithColor( context,
                                 CACircleMakeWithCenterAndRadius( center, radius * 0.40),
                                 strong);
   return( YES);
}

@end
