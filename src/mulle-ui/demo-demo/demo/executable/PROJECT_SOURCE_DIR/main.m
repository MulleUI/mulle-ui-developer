//
// Demo template — see: mulle-sde howto cat MulleUIOS/coder/mulle-ui-game
// App construction: mulle-sde howto cat MulleUIApplication/coder/mulle-ui-app-construction
//
// ARCHITECTURE OVERVIEW:
//
// This is the simplest possible MulleUI animated demo. It uses a single
// draw callback on the window — no UIView subclasses, no CALayer subclasses,
// no frame callback, no content view setup. The draw callback is called
// each frame by the window's render pipeline.
//
// For more complex projects with views, layers, event handling, and
// quadtree-based collision, see the game-developer template.
//
// Key mulle-objc differences from Apple ObjC:
//   - No dot syntax for properties, use [obj property] / [obj setProperty:]
//   - No blocks, no ARC, no @synthesize
//   - Use BOOL not bool, CGFloat not float for geometry
//   - TAO (Thread Affinity Optimization) enforces thread safety at runtime
//
// LIBRARY PROVENANCE:
//
//   MulleObjC          — BOOL
//   MulleUIApplication — UIApplication,
//                         UIWindowStyleMaskDefault, UIWindowStyleRetained
//   MulleUIWindow      — UIWindow
//   MulleCG            — CGContext, CGContextGlobalCompositeOperation,
//                         CGContextFillCircleWithColor, CGContextClearRect,
//                         CGCompositeOperationSourceOver, CGColor,
//                         CGColorMakeWithRGBA, CGGraphicsLayer
//   mulle-geometry     — CGRect, CGPoint, CGVector, CGFloat,
//                         CGRectMake, CGPointMake,
//                         CACircle, CACircleMakeWithCenterAndRadius,
//                         CACircleOverlapWithCircle, CACircleCollisionNormal
//
// Further reading:
//   mulle-sde howto cat MulleUIOS/coder/mulle-ui-game          — game loop patterns
//   mulle-sde howto cat MulleUIApplication/coder/mulle-ui-app-construction — app/window setup
//   mulle-sde api list                         — available API docs
//   mulle-sde howto show --keyword styleguide  — coding conventions
//
#import "import.h"

#include <math.h>

#define NUM_BALLS    3
#define RADIUS       60.0
#define WINDOW_W     800.0
#define WINDOW_H     600.0


//
// GAME STATE — simple globals for this minimal demo.
//
static CGPoint    ballPositions[ NUM_BALLS];
static CGVector   ballVelocities[ NUM_BALLS];
static CGColor    ballColors[ NUM_BALLS];


//
// PHYSICS — move balls and bounce off walls.
//
// CGVector (mulle-geometry) has dx/dy fields for direction/velocity.
// CGPoint (mulle-geometry) has x/y fields for position.
//
static void   moveBalls( void)
{
   int        i;
   CGPoint    pos;
   CGVector   vel;

   for( i = 0; i < NUM_BALLS; i++)
   {
      pos = ballPositions[i];
      vel = ballVelocities[i];

      pos.x += vel.dx;
      pos.y += vel.dy;

      if( pos.x - RADIUS < 0)
      {
         pos.x  = RADIUS;
         vel.dx = -vel.dx;
      }
      if( pos.x + RADIUS > WINDOW_W)
      {
         pos.x  = WINDOW_W - RADIUS;
         vel.dx = -vel.dx;
      }
      if( pos.y - RADIUS < 0)
      {
         pos.y  = RADIUS;
         vel.dy = -vel.dy;
      }
      if( pos.y + RADIUS > WINDOW_H)
      {
         pos.y  = WINDOW_H - RADIUS;
         vel.dy = -vel.dy;
      }

      ballPositions[i]  = pos;
      ballVelocities[i] = vel;
   }
}


//
// COLLISION — simple brute-force circle-circle elastic collision.
//
// Uses CACircle functions (mulle-geometry, CACircle.h):
//   - CACircleOverlapWithCircle(a, b) — overlap distance, 0 if none
//   - CACircleCollisionNormal(a, b)   — unit CGVector from a toward b
//
static void   collideBalls( void)
{
   int        i;
   int        k;
   CACircle   circleI;
   CACircle   circleK;
   CGVector   normal;
   CGVector   velI;
   CGVector   velK;
   CGFloat    overlap;
   CGFloat    dvn;

   for( i = 0; i < NUM_BALLS; i++)
   {
      for( k = i + 1; k < NUM_BALLS; k++)
      {
         circleI = CACircleMakeWithCenterAndRadius( ballPositions[i], RADIUS);
         circleK = CACircleMakeWithCenterAndRadius( ballPositions[k], RADIUS);

         overlap = CACircleOverlapWithCircle( circleI, circleK);
         if( overlap <= 0.0)
            continue;

         normal = CACircleCollisionNormal( circleI, circleK);

         velI = ballVelocities[i];
         velK = ballVelocities[k];

         dvn = (velI.dx - velK.dx) * normal.dx
             + (velI.dy - velK.dy) * normal.dy;

         if( dvn > 0)
         {
            velI.dx -= dvn * normal.dx;
            velI.dy -= dvn * normal.dy;
            velK.dx += dvn * normal.dx;
            velK.dy += dvn * normal.dy;
            ballVelocities[i] = velI;
            ballVelocities[k] = velK;
         }

         overlap /= 2.0;
         ballPositions[i].x -= overlap * normal.dx;
         ballPositions[i].y -= overlap * normal.dy;
         ballPositions[k].x += overlap * normal.dx;
         ballPositions[k].y += overlap * normal.dy;
      }
   }
}


//
// DRAW CALLBACK — called by the window's layer each frame.
//
// This is the simplest rendering setup: a C function set directly on the
// window via [window setDrawCallback:]. The function receives the window's
// CGGraphicsLayer (MulleCA) and a CGContext (MulleCG) to draw into.
//
// The layer's canvas ([layer canvas]) is always origin (0,0) based.
// Return YES if you drew something.
//
// CGContextClearRect (MulleCG) clears the background each frame.
// CGContextFillCircleWithColor (MulleCG) draws a filled circle.
// CACircleMakeWithCenterAndRadius (mulle-geometry) constructs the circle.
//
static BOOL   drawStuff( CGGraphicsLayer *layer, CGContext *context)
{
   CGRect   canvas;
   int      i;

   canvas = [layer canvas];

   moveBalls();
   collideBalls();

   // clear background
   CGContextClearRect( context, canvas);

   // draw balls
   CGContextGlobalCompositeOperation( context, CGCompositeOperationSourceOver);
   for( i = 0; i < NUM_BALLS; i++)
   {
      CGContextFillCircleWithColor( context,
                                    CACircleMakeWithCenterAndRadius( ballPositions[i], RADIUS),
                                    ballColors[i]);
   }
   return( YES);
}


//
// MAIN — application entry point.
//
// UIApplication is initialized before the window is constructed so the
// backend can initialize its graphics system in the correct order.
//
// [window setDrawCallback:] sets a C function on the window's own layer.
//   This is the simplest way to get custom drawing — no views needed.
//
// [window setFrameRateHz:] enables continuous callbacks at the given rate.
//   Without this, the draw callback only fires on events.
//
// Style mask: clearing UIWindowStyleRetained means the window doesn't
//   preserve previous frame content (we redraw everything each frame).
//
int   main( int argc, char *argv[])
{
   UIApplication   *app;       // from MulleUIApplication
   UIWindow        *window;    // from MulleUIWindow
   NSUInteger      styleMask;
   int             i;

   // initialize ball state
   static struct { CGPoint pos; CGVector vel; CGColor color; } init[ NUM_BALLS] =
   {
      { { 200, 300 }, { 6.0,  4.0 }, CGColorDataWithRGBA( 1.0, 0.2, 0.2, 0.6) },
      { { 400, 200 }, { -4.0, 6.0 }, CGColorDataWithRGBA( 0.2, 1.0, 0.2, 0.6) },
      { { 600, 400 }, { 4.0, -5.0 }, CGColorDataWithRGBA( 0.3, 0.3, 1.0, 0.6) }
   };

   for( i = 0; i < NUM_BALLS; i++)
   {
      ballPositions[i]  = init[i].pos;
      ballVelocities[i] = init[i].vel;
      ballColors[i]     = init[i].color;
   }

   app = [UIApplication sharedInstance];

   styleMask  = UIWindowStyleMaskDefault;
   styleMask &= ~UIWindowStyleRetained;

   window = [UIWindow windowWithFrame:CGRectMake( 0, 0, WINDOW_W, WINDOW_H)
                      titleUTF8String:"Demo"
                            styleMask:styleMask];
   [window setFrameRateHz:60.0];
   [window setDrawCallback:drawStuff];

   return( [app runWindow:window]);
}
