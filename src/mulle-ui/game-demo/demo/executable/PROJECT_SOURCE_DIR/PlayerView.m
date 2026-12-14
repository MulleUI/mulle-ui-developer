#import "PlayerView.h"
#import "PlayerLayer.h"


@implementation PlayerView

+ (Class) layerClass
{
   return( [PlayerLayer class]);
}


- (void) movePlayer:(CGFloat) dt
              keyUp:(BOOL) up
            keyDown:(BOOL) down
            keyLeft:(BOOL) left
           keyRight:(BOOL) right
{
   CGRect    frame;
   CGFloat   dx;
   CGFloat   dy;

   dx = 0.0;
   dy = 0.0;
   if( left)  dx -= PLAYER_SPEED * dt;
   if( right) dx += PLAYER_SPEED * dt;
   if( up)    dy -= PLAYER_SPEED * dt;
   if( down)  dy += PLAYER_SPEED * dt;

   if( dx == 0.0 && dy == 0.0)
      return;

   frame = [self frame];
   frame.origin.x += dx;
   frame.origin.y += dy;

   // clamp to window bounds
   if( frame.origin.x < 0.0)
      frame.origin.x = 0.0;
   if( frame.origin.y < 0.0)
      frame.origin.y = 0.0;
   if( frame.origin.x + frame.size.width > WINDOW_W)
      frame.origin.x = WINDOW_W - frame.size.width;
   if( frame.origin.y + frame.size.height > WINDOW_H)
      frame.origin.y = WINDOW_H - frame.size.height;

   [self setFrame:frame];
}

@end
