#import "GameView.h"


@implementation GameView

- (instancetype) initWithFrame:(CGRect) frame
{
   self = [super initWithFrame:frame];
   [self setAutoresizingMask:UIViewAutoresizingScaleToFill];
   return( self);
}


- (BOOL) canBecomeFirstResponder
{
   return( YES);
}

- (UIInputEvent *) keyDown:(UIKeyboardEvent *) event
{
   switch( [event key])
   {
   case UIEventKeyW:
   case UIEventKeyUp:    _keyUp    = YES; break;
   case UIEventKeyS:
   case UIEventKeyDown:  _keyDown  = YES; break;
   case UIEventKeyA:
   case UIEventKeyLeft:  _keyLeft  = YES; break;
   case UIEventKeyD:
   case UIEventKeyRight: _keyRight = YES; break;
   case UIEventKeySpace: _keyFire  = YES; break;
   }
   return( nil);
}


- (UIInputEvent *) keyUp:(UIKeyboardEvent *) event
{
   switch( [event key])
   {
   case UIEventKeyW:
   case UIEventKeyUp:    _keyUp    = NO; break;
   case UIEventKeyS:
   case UIEventKeyDown:  _keyDown  = NO; break;
   case UIEventKeyA:
   case UIEventKeyLeft:  _keyLeft  = NO; break;
   case UIEventKeyD:
   case UIEventKeyRight: _keyRight = NO; break;
   case UIEventKeySpace: _keyFire  = NO; break;
   }
   return( nil);
}


- (BOOL) keyUp    { return( _keyUp); }
- (BOOL) keyDown  { return( _keyDown); }
- (BOOL) keyLeft  { return( _keyLeft); }
- (BOOL) keyRight { return( _keyRight); }
- (BOOL) keyFire  { return( _keyFire); }

@end
