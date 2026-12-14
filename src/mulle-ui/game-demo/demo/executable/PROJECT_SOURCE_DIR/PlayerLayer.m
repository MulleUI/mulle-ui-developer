#import "PlayerLayer.h"


static void   fillTriangle( CGContext *context,
                            CGPoint a,
                            CGPoint b,
                            CGPoint c,
                            CGColor color)
{
   CGContextBeginPath( context);
   CGContextMoveTo( context, a);
   CGContextLineTo( context, b);
   CGContextLineTo( context, c);
   CGContextClosePath( context);
   CGContextFillColor( context, color);
   CGContextFill( context);
}


static void   drawShip( CGContext *context, CGPoint c, CGFloat s, CGFloat flame)
{
   CGPoint   a;
   CGPoint   b;
   CGPoint   tip;

   CGContextBeginPath( context);
   CGContextMoveTo( context, CGPointMake( c.x, c.y - 19.0 * s));
   CGContextLineTo( context, CGPointMake( c.x + 7.0 * s, c.y - 3.0 * s));
   CGContextLineTo( context, CGPointMake( c.x + 10.0 * s, c.y + 4.0 * s));
   CGContextLineTo( context, CGPointMake( c.x + 6.0 * s, c.y + 7.0 * s));
   CGContextLineTo( context, CGPointMake( c.x + 4.0 * s, c.y + 13.0 * s));
   CGContextLineTo( context, CGPointMake( c.x - 4.0 * s, c.y + 13.0 * s));
   CGContextLineTo( context, CGPointMake( c.x - 6.0 * s, c.y + 7.0 * s));
   CGContextLineTo( context, CGPointMake( c.x - 10.0 * s, c.y + 4.0 * s));
   CGContextLineTo( context, CGPointMake( c.x - 7.0 * s, c.y - 3.0 * s));
   CGContextClosePath( context);
   CGContextFillColor( context, CGColorMakeWithRGBA( 0.2, 0.8, 1.0, 0.95));
   CGContextFill( context);

   CGContextFillCircleWithColor( context,
                                 CACircleMakeWithCenterAndRadius(
                                    CGPointMake( c.x, c.y - 4.0 * s), 3.2 * s),
                                 CGColorMakeWithRGBA( 1.0, 1.0, 1.0, 0.95));

   if( flame > 0.01)
   {
      a   = CGPointMake( c.x - 3.5 * s, c.y + 12.0 * s);
      b   = CGPointMake( c.x + 3.5 * s, c.y + 12.0 * s);
      tip = CGPointMake( c.x, c.y + ( 12.0 + 10.0 * flame) * s);
      fillTriangle( context, a, b, tip,
                    CGColorMakeWithRGBA( 1.0, 0.55, 0.15, 0.85));

      a   = CGPointMake( c.x - 1.8 * s, c.y + 12.0 * s);
      b   = CGPointMake( c.x + 1.8 * s, c.y + 12.0 * s);
      tip = CGPointMake( c.x, c.y + ( 12.0 + 6.0 * flame) * s);
      fillTriangle( context, a, b, tip,
                    CGColorMakeWithRGBA( 1.0, 0.95, 0.6, 1.0));
   }
}


@implementation PlayerLayer

- (BOOL) drawInContext:(CGContext *) context
{
   CGRect   canvas;
   CGPoint  center;
   CGFloat  scale;

   canvas = [self canvas];
   CGContextGlobalCompositeOperation( context, CGCompositeOperationSourceOver);

   scale  = canvas.size.width / 34.0;
   if( canvas.size.height / 44.0 < scale)
      scale = canvas.size.height / 44.0;

   center = CGPointMake( CGRectGetMidX( canvas),
                         CGRectGetMidY( canvas) - 2.5 * scale);
   drawShip( context, center, scale, [self flame]);
   return( YES);
}

@end
