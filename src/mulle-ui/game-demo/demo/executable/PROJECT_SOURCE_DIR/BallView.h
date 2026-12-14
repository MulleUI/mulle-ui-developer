#import "import.h"


@interface BallView : UIView

@property( assign) CGVector                       velocity;
@property( assign, getter=isTrapped) BOOL         trapped;
@property( forward, assign, observable) CGColor   color;

@end
