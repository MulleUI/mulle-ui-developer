#import "import.h"
#import "GameConstants.h"


@interface PlayerView : UIView

- (void) movePlayer:(CGFloat) dt
              keyUp:(BOOL) up
            keyDown:(BOOL) down
            keyLeft:(BOOL) left
           keyRight:(BOOL) right;

@end
