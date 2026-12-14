#import "import.h"
#import "GameConstants.h"

#import <MulleUIGame/UIGame.h>

@class BallView;
@class PlayerView;
@class GameView;
@class SoundManager;


typedef NS_ENUM( NSInteger, GameState)
{
   GameStatePlaying,
   GameStateWon,
   GameStateLost
};


@interface Game : UIGame
{
   SoundManager           *_sounds;
   BallView               *_balls[ NUM_BALLS];
   CGFloat                _dtFrames;
   BOOL                   _fireKeyWasDown;
   CGFloat                _timeRemaining;
   NSUInteger             _score;
   NSUInteger             _ballsDelivered;
   GameState              _gameState;
}

@property( assign, readonly) PlayerView   *player;
@property( assign, readonly) GameView     *gameView;

+ (instancetype) gameWithWindow:(UIWindow *) window;
- (instancetype) initWithWindow:(UIWindow *) window;
- (void) updateAtTick:(uint64_t) tick;
- (void) drawInContext:(CGContext *) context;
- (void) collideBalls;
- (void) collidePlayer;
- (void) checkTargets;
- (void) resetGame;
- (BOOL) setupScenario:(char *) name;
- (int) runSelfTest;
- (void) drawOverlayInContext:(CGContext *) context;
- (BallView *) ballAtIndex:(NSUInteger) i;

@end
