#import "Game.h"
#import "BallView.h"
#import "PlayerView.h"
#import "PlayerLayer.h"
#import "GameView.h"
#import "SoundManager.h"

#include <math.h>
#include <stdio.h>
#include <string.h>


static CGPoint   s_ballStart[ NUM_BALLS] =
{
   { 200.0, 450.0 },
   { 400.0, 420.0 },
   { 600.0, 450.0 }
};


static void   drawGoal( CGContext *context, CGRect goal)
{
   CGFloat   spacing;
   CGFloat   x;
   CGFloat   y;

   spacing = 18.0;
   CGContextFillRectWithColor( context, goal,
                              CGColorMakeWithRGBA( 0.02, 0.08, 0.04, 0.45));

   for( x = goal.origin.x + spacing; x < CGRectGetMaxX( goal); x += spacing)
      CGContextStrokeLineWithColor( context,
                                    CGPointMake( x, goal.origin.y),
                                    CGPointMake( x, CGRectGetMaxY( goal)),
                                    1.0,
                                    CGColorMakeWithRGBA( 0.7, 1.0, 0.7, 0.25));

   for( y = goal.origin.y + spacing; y < CGRectGetMaxY( goal); y += spacing)
      CGContextStrokeLineWithColor( context,
                                    CGPointMake( goal.origin.x, y),
                                    CGPointMake( CGRectGetMaxX( goal), y),
                                    1.0,
                                    CGColorMakeWithRGBA( 0.7, 1.0, 0.7, 0.25));

   CGContextStrokeRectWithColor( context, goal, 4.0,
                                CGColorMakeWithRGBA( 0.7, 1.0, 0.7, 0.95));
}


@implementation Game

+ (instancetype) gameWithWindow:(UIWindow *) window
{
   return( [[[self alloc] initWithWindow:window] autorelease]);
}


- (instancetype) initWithWindow:(UIWindow *) window
{
   CGGradient   *gradient;

   self = [super initWithWindow:window];
   if( self)
   {
      _sounds = [SoundManager new];

      [window setFrameRateHz:60.0];

      _gameView = [GameView viewWithFrame:CGRectMake( 0, 0, WINDOW_W, WINDOW_H)];
      [window setContentView:_gameView];

      gradient = [CGGradient gradientWithStartColor:CGColorMakeWithRGBA( 0.25, 0.25, 0.35, 1.0)
                                           endColor:CGColorMakeWithRGBA( 0.05, 0.05, 0.1, 1.0)];
      [_gameView setBackgroundPaint:gradient];
      [_gameView becomeFirstResponder];

      [self setupInView:_gameView];
      [self resetGame];
   }
   return( self);
}


- (void) dealloc
{
   [_sounds release];
   [super dealloc];
}


- (void) setupInView:(UIView *) view
{
   UITrackingArea                   *area;
   NSUInteger                       i;
   struct CABasicAnimationOptions   options;
   struct _mulle_objc_property      *property;
   CABasicAnimation                 *animation;
   PlayerLayer                      *layer;

   static CGColor colors[ NUM_BALLS] =
   {
      CGColorDataWithRGBA( 1.0, 0.2, 0.2, 0.6),
      CGColorDataWithRGBA( 0.2, 1.0, 0.2, 0.6),
      CGColorDataWithRGBA( 0.3, 0.3, 1.0, 0.6)
   };

   for( i = 0; i < NUM_BALLS; i++)
   {
      _balls[i] = [BallView viewWithFrame:CGRectMake( s_ballStart[i].x - RADIUS,
                                                      s_ballStart[i].y - RADIUS,
                                                      RADIUS * 2,
                                                      RADIUS * 2)];
      [_balls[i] setVelocity:CGVectorMake( 0.0, 0.0)];
      [_balls[i] setColor:colors[i]];

      area = [UITrackingArea trackingAreaWithRect:[_balls[i] contentRect]];
      [area setAutoresizingMask:UIViewAutoresizingScaleToFill];
      [area setUserInfo:_balls[i]];
      [_balls[i] addTrackingArea:area];

      [view addSubview:_balls[i]];
   }

   _player = [PlayerView viewWithFrame:CGRectMake( WINDOW_W / 2.0 - PLAYER_SIZE / 2.0,
                                                   WINDOW_H / 2.0 - PLAYER_SIZE / 2.0,
                                                   PLAYER_SIZE,
                                                   PLAYER_SIZE)];

   area = [UITrackingArea trackingAreaWithRect:[_player contentRect]];
   [area setAutoresizingMask:UIViewAutoresizingScaleToFill];
   [area setUserInfo:_player];
   [_player addTrackingArea:area];

   [view addSubview:_player];

   layer    = MULLE_OBJC_CLASS_CAST( PlayerLayer, [_player layer]);
   property = MulleObjCInstanceSearchProperty( layer, @selector( flame));
   assert( property);

   [layer setFlame:1.0];

   options  = CABasicAnimationOptionsMakeEaseInOut(
                 mulle_relativetimerange_make( 0, 0.12),
                 INFINITY,
                 YES);
   animation = [CABasicAnimation animationWithProperty:property
                                       startFloatValue:1.0
                                         endFloatValue:0.45
                                               options:&options];
   [animation setAnimationObject:layer];
   [layer addAnimation:animation];
}


- (void) movePlayer:(CGFloat) dtFrames
{
   [_player movePlayer:dtFrames
                 keyUp:[_gameView keyUp]
               keyDown:[_gameView keyDown]
               keyLeft:[_gameView keyLeft]
              keyRight:[_gameView keyRight]];
}


- (BallView *) ballAtIndex:(NSUInteger) i
{
   return( _balls[i]);
}


- (CGPoint) ballCenter:(NSUInteger) i
{
   CGRect   frame;

   frame = [_balls[i] frame];
   return( CGPointMake( CGRectGetMidX( frame), CGRectGetMidY( frame)));
}


- (void) updateAtTick:(uint64_t) tick
{
   CGFloat   dtFrames;
   CGFloat   seconds;

   dtFrames  = [self simulationStep] * 60.0;
   seconds   = [self simulationStep];
   _dtFrames = dtFrames;

   if( [_gameView keyFire])
   {
      if( ! _fireKeyWasDown)
      {
         _fireKeyWasDown = YES;
         [_sounds playKeyPress];

         if( _gameState != GameStatePlaying)
         {
            [self resetGame];
            return;
         }
      }
   }
   else
      _fireKeyWasDown = NO;

   if( _gameState != GameStatePlaying)
      return;

   _timeRemaining -= seconds;
   if( _timeRemaining <= 0.0)
   {
      _timeRemaining = 0.0;
      _gameState = GameStateLost;
      return;
   }

   [self moveBalls:dtFrames];
   [self movePlayer:dtFrames];

   [_window invalidateQuadTree];
   [self collideBalls];
   [self collidePlayer];
   [self checkTargets];
}


- (void) drawInContext:(CGContext *) context
{
   [self drawOverlayInContext:context];
}


- (void) moveBalls:(CGFloat) dtFrames
{
   NSUInteger   i;
   CGPoint      pos;
   CGVector     vel;
   CGRect       frame;
   BOOL         bounced;

   for( i = 0; i < NUM_BALLS; i++)
   {
      if( [_balls[i] isTrapped] || [_balls[i] isHidden])
         continue;

      vel     = [_balls[i] velocity];
      bounced = NO;

      pos = [self ballCenter:i];
      pos.x += vel.dx * dtFrames;
      pos.y += vel.dy * dtFrames;

      if( pos.x - RADIUS < 0)
      {
         pos.x   = RADIUS;
         vel.dx  = -vel.dx;
         bounced = YES;
      }
      if( pos.x + RADIUS > WINDOW_W)
      {
         pos.x   = WINDOW_W - RADIUS;
         vel.dx  = -vel.dx;
         bounced = YES;
      }
      if( pos.y - RADIUS < 0)
      {
         pos.y   = RADIUS;
         vel.dy  = -vel.dy;
         bounced = YES;
      }
      if( pos.y + RADIUS > WINDOW_H)
      {
         pos.y   = WINDOW_H - RADIUS;
         vel.dy  = -vel.dy;
         bounced = YES;
      }

      if( bounced)
         [_sounds playWallHit];

      vel.dx *= BALL_DAMPING;
      vel.dy *= BALL_DAMPING;
      if( vel.dx < 0.01 && vel.dx > -0.01)
         vel.dx = 0.0;
      if( vel.dy < 0.01 && vel.dy > -0.01)
         vel.dy = 0.0;

      [_balls[i] setVelocity:vel];

      frame = CGRectMake( pos.x - RADIUS, pos.y - RADIUS,
                          RADIUS * 2, RADIUS * 2);
      [_balls[i] setFrame:frame];
   }
}


- (void) collideBalls
{
   UITrackingArea   *hits[NUM_BALLS];
   NSUInteger       n;
   CACircle         circleI;
   CACircle         circleK;
   CGVector         normal;
   CGVector         velI;
   CGVector         velK;
   CGFloat          overlap;
   CGFloat          dvn;
   BallView         *other;
   NSUInteger       i;
   NSUInteger       j;

   if( _gameState != GameStatePlaying)
      return;

   for( i = 0; i < NUM_BALLS; i++)
   {
      if( [_balls[i] isHidden])
         continue;

      n = [_window getTrackingAreasIntersectingRect:[_balls[i] frame]
                                             areas:hits
                                          maxAreas:NUM_BALLS];

      for( j = 0; j < n && j < NUM_BALLS; j++)
      {
         other = [hits[j] userInfo];
         if( ! other ||
             other <= _balls[i] ||
             ! [other isKindOfClass:[BallView class]] ||
             [other isHidden])
            continue;

         circleI = CACircleMakeWithCenterAndRadius( [self ballCenter:i], RADIUS);
         circleK = CACircleMakeWithCenterAndRadius( CGRectGetCenterPoint( [other frame]), RADIUS);

         overlap = CACircleOverlapWithCircle( circleI, circleK);
         if( overlap <= 0.0)
            continue;

         normal = CACircleCollisionNormal( circleI, circleK);

         velI = [_balls[i] velocity];
         velK = [other velocity];

         dvn = (velI.dx - velK.dx) * normal.dx
             + (velI.dy - velK.dy) * normal.dy;

         if( dvn > 0)
         {
            velI.dx -= dvn * normal.dx;
            velI.dy -= dvn * normal.dy;
            velK.dx += dvn * normal.dx;
            velK.dy += dvn * normal.dy;
            [_balls[i] setVelocity:velI];
            [other setVelocity:velK];
            [_sounds playBallHit];
         }

         overlap /= 2.0;
         [_balls[i] setFrame:CGRectMake( circleI.center.x - overlap * normal.dx - RADIUS,
                                         circleI.center.y - overlap * normal.dy - RADIUS,
                                         RADIUS * 2, RADIUS * 2)];
         [other setFrame:CGRectMake( circleK.center.x + overlap * normal.dx - RADIUS,
                                     circleK.center.y + overlap * normal.dy - RADIUS,
                                     RADIUS * 2, RADIUS * 2)];
      }
   }
}


- (void) collidePlayer
{
   CGRect       playerFrame;
   CGPoint      playerCenter;
   CGFloat      playerRadius;
   CACircle     playerCircle;
   CACircle     ballCircle;
   CGVector     normal;
   CGVector     vel;
   CGFloat      overlap;
   CGFloat      dvn;
   CGFloat      playerDx;
   CGFloat      playerDy;
   NSUInteger   i;

   if( _gameState != GameStatePlaying)
      return;

   playerFrame  = [_player frame];
   playerCenter = CGRectGetCenterPoint( playerFrame);
   playerRadius = PLAYER_SIZE / 2.0;
   playerCircle = CACircleMakeWithCenterAndRadius( playerCenter, playerRadius);

   playerDx = 0.0;
   playerDy = 0.0;
   if( [_gameView keyLeft])  playerDx -= PLAYER_SPEED * _dtFrames;
   if( [_gameView keyRight]) playerDx += PLAYER_SPEED * _dtFrames;
   if( [_gameView keyUp])    playerDy -= PLAYER_SPEED * _dtFrames;
   if( [_gameView keyDown])  playerDy += PLAYER_SPEED * _dtFrames;

   for( i = 0; i < NUM_BALLS; i++)
   {
      if( [_balls[i] isHidden])
         continue;

      ballCircle = CACircleMakeWithCenterAndRadius( [self ballCenter:i], RADIUS);
      overlap    = CACircleOverlapWithCircle( playerCircle, ballCircle);
      if( overlap <= 0.0)
         continue;

      normal = CACircleCollisionNormal( playerCircle, ballCircle);

      vel = [_balls[i] velocity];
      dvn = (vel.dx - playerDx) * normal.dx + (vel.dy - playerDy) * normal.dy;
      if( dvn < 0)
      {
         vel.dx -= 2.0 * dvn * normal.dx;
         vel.dy -= 2.0 * dvn * normal.dy;
         [_balls[i] setVelocity:vel];
         [_sounds playPlayerHit];
      }

      playerFrame.origin.x -= overlap * normal.dx;
      playerFrame.origin.y -= overlap * normal.dy;
      [_player setFrame:playerFrame];
      playerCenter = CGRectGetCenterPoint( playerFrame);
      playerCircle = CACircleMakeWithCenterAndRadius( playerCenter, playerRadius);
   }
}


- (void) checkTargets
{
   CGRect      target;
   CGPoint     center;
   NSUInteger  i;

   if( _gameState != GameStatePlaying)
      return;

   target = CGRectMake( TARGET_X, TARGET_Y, TARGET_WIDTH, TARGET_HEIGHT);
   for( i = 0; i < NUM_BALLS; i++)
   {
      if( [_balls[i] isHidden])
         continue;

      center = [self ballCenter:i];
      if( ! CGRectContainsPoint( target, center))
         continue;

      [_balls[i] setHidden:YES];
      [_balls[i] setVelocity:CGVectorMake( 0.0, 0.0)];
      _score += BALL_SCORE;
      ++_ballsDelivered;
      [_sounds playBallHit];

      if( _ballsDelivered == NUM_BALLS)
      {
         _gameState = GameStateWon;
         return;
      }
   }
}


- (void) resetGame
{
   NSUInteger  i;

   for( i = 0; i < NUM_BALLS; i++)
   {
      [_balls[i] setFrame:CGRectMake( s_ballStart[i].x - RADIUS,
                                      s_ballStart[i].y - RADIUS,
                                      RADIUS * 2,
                                      RADIUS * 2)];
      [_balls[i] setVelocity:CGVectorMake( 0.0, 0.0)];
      [_balls[i] setHidden:NO];
   }

   _timeRemaining = GAME_DURATION;
   _score = 0;
   _ballsDelivered = 0;
   _gameState = GameStatePlaying;
}


- (BOOL) setupScenario:(char *) name
{
   CGRect      target;
   NSUInteger  i;

   if( ! name ||
       ! strcmp( name, "default") ||
       ! strcmp( name, "demo"))
   {
      [self resetGame];
      return( YES);
   }

   target = CGRectMake( TARGET_X, TARGET_Y, TARGET_WIDTH, TARGET_HEIGHT);

   if( ! strcmp( name, "win"))
   {
      [self resetGame];
      for( i = 0; i < NUM_BALLS; i++)
         [_balls[i] setFrame:CGRectMake( CGRectGetMidX( target) - RADIUS,
                                         CGRectGetMidY( target) - RADIUS,
                                         RADIUS * 2.0,
                                         RADIUS * 2.0)];
      [self checkTargets];
      return( _gameState == GameStateWon);
   }

   if( ! strcmp( name, "lose"))
   {
      [self resetGame];
      _timeRemaining = 0.0;
      _gameState = GameStateLost;
      return( YES);
   }

   if( ! strcmp( name, "goal"))
   {
      [self resetGame];
      [_balls[0] setFrame:CGRectMake( CGRectGetMidX( target) - RADIUS,
                                      CGRectGetMaxY( target) + RADIUS + 2.0,
                                      RADIUS * 2.0,
                                      RADIUS * 2.0)];
      [_balls[0] setVelocity:CGVectorMake( 0.0, -4.0)];
      return( YES);
   }

   return( NO);
}


- (int) runSelfTest
{
   CGPoint     before;
   CGPoint     after;
   CGRect      target;
   CGVector    velocity;
   NSUInteger  i;

   // Exercise the fixed-step loop, not just the update hook.
   [self reset];
   if( [self tick] != 0 ||
       [self simulationTime] != 0.0)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL tick reset\n");
      return( 1);
   }

   [self advanceTicks:3];
   if( [self tick] != 3 ||
       fabs( [self simulationTime] -
             3.0 * [self simulationStep]) > 0.000001)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL tick advance\n");
      return( 1);
   }

   if( [self advanceToTick:2])
   {
      fprintf( stderr, "GAME SELFTEST: FAIL tick past\n");
      return( 1);
   }

   if( ! [self advanceToTick:4] ||
       [self tick] != 4)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL tick future\n");
      return( 1);
   }

   [self reset];
   if( _gameState != GameStatePlaying ||
       _score != 0 ||
       _ballsDelivered != 0)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL reset\n");
      return( 1);
   }

   before = [self ballCenter:0];
   [_balls[0] setVelocity:CGVectorMake( 2.0, 0.0)];
   [self advanceTicks:2];
   after = [self ballCenter:0];
   if( after.x <= before.x ||
       after.y != before.y)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL movement\n");
      return( 1);
   }

   [self reset];
   [_balls[0] setFrame:CGRectMake( WINDOW_W - RADIUS - 1.0,
                                   WINDOW_H / 2.0 - RADIUS,
                                   RADIUS * 2.0,
                                   RADIUS * 2.0)];
   [_balls[0] setVelocity:CGVectorMake( 10.0, 0.0)];
   [self advanceTicks:2];
   after = [self ballCenter:0];
   if( after.x > WINDOW_W - RADIUS + 0.001)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL bounds\n");
      return( 1);
   }

   [self reset];
   target = CGRectMake( TARGET_X, TARGET_Y, TARGET_WIDTH, TARGET_HEIGHT);
   [_balls[0] setFrame:CGRectMake( CGRectGetMidX( target) - RADIUS,
                                   CGRectGetMidY( target) - RADIUS,
                                   RADIUS * 2.0,
                                   RADIUS * 2.0)];
   [self checkTargets];
   if( _score != BALL_SCORE ||
       _ballsDelivered != 1 ||
       ! [_balls[0] isHidden])
   {
      fprintf( stderr, "GAME SELFTEST: FAIL target\n");
      return( 1);
   }

   [self reset];
   for( i = 0; i < NUM_BALLS; i++)
      [_balls[i] setFrame:CGRectMake( CGRectGetMidX( target) - RADIUS,
                                      CGRectGetMidY( target) - RADIUS,
                                      RADIUS * 2.0,
                                      RADIUS * 2.0)];
   [self checkTargets];
   if( _score != NUM_BALLS * BALL_SCORE ||
       _ballsDelivered != NUM_BALLS ||
       _gameState != GameStateWon)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL win\n");
      return( 1);
   }

   [self reset];
   for( i = 0; i < NUM_BALLS; i++)
   {
      velocity = [_balls[i] velocity];
      if( [_balls[i] isHidden] ||
          velocity.dx != 0.0 ||
          velocity.dy != 0.0)
      {
         fprintf( stderr, "GAME SELFTEST: FAIL restart\n");
         return( 1);
      }
   }

   if( ! [self setupScenario:"win"] ||
       _gameState != GameStateWon)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL scenario win\n");
      return( 1);
   }

   if( ! [self setupScenario:"lose"] ||
       _gameState != GameStateLost)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL scenario lose\n");
      return( 1);
   }

   if( ! [self setupScenario:"goal"])
   {
      fprintf( stderr, "GAME SELFTEST: FAIL scenario goal\n");
      return( 1);
   }
   velocity = [_balls[0] velocity];
   if( velocity.dy >= 0.0)
   {
      fprintf( stderr, "GAME SELFTEST: FAIL scenario goal velocity\n");
      return( 1);
   }

   if( [self setupScenario:"bogus"])
   {
      fprintf( stderr, "GAME SELFTEST: FAIL scenario unknown\n");
      return( 1);
   }

   [self reset];
   fprintf( stdout, "GAME SELFTEST: PASS\n");
   return( 0);
}


- (void) drawOverlayInContext:(CGContext *) context
{
   char     *message;
   CGRect   target;
   int      seconds;

   CGContextGlobalCompositeOperation( context, CGCompositeOperationSourceOver);

   target = CGRectMake( TARGET_X, TARGET_Y, TARGET_WIDTH, TARGET_HEIGHT);
   drawGoal( context, target);

   CGContextTextColor( context, CGColorMakeWhite());
   CGContextFontSize( context, 18.0);
   CGContextTextAlignment( context, UITextAlignmentLeft);

   seconds = (int) (_timeRemaining + 0.999);
   CGContextFormat( context, CGPointMake( 10.0, 24.0), "TIME: %d", seconds);

   CGContextTextAlignment( context, UITextAlignmentRight);
   CGContextFormat( context, CGPointMake( WINDOW_W - 10.0, 24.0),
                    "SCORE: %lu",
                    (unsigned long) _score);

   CGContextTextAlignment( context, UITextAlignmentCenter);
   if( _gameState == GameStatePlaying)
   {
      CGContextFontSize( context, 16.0);
      CGContextFormat( context, CGPointMake( WINDOW_W / 2.0, WINDOW_H - 18.0),
                       "Push the balls into the goal");
   }
   else
   {
      if( _gameState == GameStateWon)
         message = "YOU WIN!";
      else
         message = "TIME UP";

      CGContextFillRectWithColor( context,
                                 CGRectMake( WINDOW_W / 2.0 - 220.0,
                                             WINDOW_H / 2.0 - 70.0,
                                             440.0,
                                             140.0),
                                 CGColorMakeWithRGBA( 0.0, 0.0, 0.0, 0.7));

      if( _gameState == GameStateWon)
         CGContextTextColor( context, CGColorMakeWithRGBA( 0.2, 1.0, 0.2, 1.0));
      else
         CGContextTextColor( context, CGColorMakeWithRGBA( 1.0, 0.3, 0.3, 1.0));

      CGContextFontSize( context, 48.0);
      CGContextFormat( context, CGPointMake( WINDOW_W / 2.0, WINDOW_H / 2.0 - 20.0),
                       message);

      CGContextFontSize( context, 20.0);
      CGContextTextColor( context, CGColorMakeWhite());
      CGContextFormat( context, CGPointMake( WINDOW_W / 2.0, WINDOW_H / 2.0 + 30.0),
                       "Press SPACE to restart");
   }

   CGContextTextAlignment( context, UITextAlignmentLeft);
}

@end
