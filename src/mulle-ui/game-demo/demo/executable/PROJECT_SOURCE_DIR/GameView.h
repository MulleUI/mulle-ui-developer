#import "import.h"


@interface GameView : UIView
{
   BOOL   _keyUp;
   BOOL   _keyDown;
   BOOL   _keyLeft;
   BOOL   _keyRight;
   BOOL   _keyFire;
}

- (BOOL) keyUp;
- (BOOL) keyDown;
- (BOOL) keyLeft;
- (BOOL) keyRight;
- (BOOL) keyFire;

@end
