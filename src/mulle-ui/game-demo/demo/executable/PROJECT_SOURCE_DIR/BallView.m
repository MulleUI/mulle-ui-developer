#import "BallView.h"
#import "BallLayer.h"


@implementation BallView

@dynamic color;

+ (Class) layerClass
{
   return( [BallLayer class]);
}


- (void) mouseEntered:(UIMouseTrackingEvent *) event
{
   [super mouseEntered:event];

   [self setBorderColor:CGColorMakeWhite()];
   [self setBorderWidth:2.0];
   [self setNeedsDisplay];
}


- (void) mouseExited:(UIMouseTrackingEvent *) event
{
   [super mouseExited:event];

   [self setBorderColor:CGColorMakeWhite()];
   [self setBorderWidth:0.0];
   [self setNeedsDisplay];
}


- (UIEvent *) mouseDown:(UIEvent *) event
{
   [self setTrapped:YES];
   return( nil);
}


- (UIEvent *) mouseUp:(UIEvent *) event
{
   [self setTrapped:NO];
   return( nil);
}

@end
