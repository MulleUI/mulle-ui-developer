#import "import.h"
#import "Game.h"

#include <ctype.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>


static void   print_usage( char *name)
{
   fprintf( stderr,
            "Usage: %s [options]\n"
            "\n"
            "MulleUI capture modes:\n"
            "  wall-time : counted by mulle-sde run and UIPureWindow; uses\n"
            "              presented/rendered frames and the application clock.\n"
            "              Use --mulleui-frames, --mulleui-fast-forward,\n"
            "              --mulleui-dump-frame, or --mulleui-dump-frames.\n"
            "  tick      : counted by this executable; uses fixed simulation ticks.\n"
            "              Tick options are app arguments, so place them after --\n"
            "              when invoking through mulle-sde run.\n"
            "\n"
            "Tick options:\n"
            "  --mulleui-advance-ticks <n>  advance n ticks before capture\n"
            "  --mulleui-dump-tick <n>      capture one tick\n"
            "  --mulleui-dump-ticks <list>  capture ticks, e.g. 20,60,120\n"
            "  --mulleui-dump-path <prefix> write <prefix>-<tick>.png\n"
            "  --replay                     use the built-in tick replay script\n"
            "  --scenario <name>            run a named scenario\n"
            "  --selftest                   run the headless selftest\n"
            "  -h, --help, --mulleui-help   show this help\n"
            "\n"
            "Examples:\n"
            "  mulle-sde run -- --mulleui-dump-tick 120\n"
            "  mulle-sde run -- --mulleui-dump-ticks 20,60,120 --replay\n"
            "  mulle-sde run -- --mulleui-advance-ticks 120 --mulleui-dump-tick 120\n",
            name);
}


int   main( int argc, char *argv[])
{
   UIWindow            *window;
   UIApplication       *app;
   UIWindowStyleMask   styleMask;
   Game                *game;
   char                *dumpPath;
   char                *dumpTicks;
   char                *endptr;
   char                *p;
   char                 path[1024];
   char                *scenario;
   uint64_t             advanceTicks;
   uint64_t             tick;
   int                  i;
   BOOL                 didDump;
   BOOL                 replay;
   BOOL                 selftest;

   app        = [UIApplication sharedInstance];

   // Replay input timing is deterministic, but game randomness is not. A fixed
   // seed makes a replay reproducible; normal play uses a different seed each
   // run.
   advanceTicks = 0;
   scenario     = NULL;
   dumpPath     = NULL;
   dumpTicks    = NULL;
   replay       = NO;
   selftest     = NO;
   for( i = 1; i < argc; i++)
   {
      if( strcmp( argv[ i], "-h") == 0 ||
          strcmp( argv[ i], "--help") == 0 ||
          strcmp( argv[ i], "--mulleui-help") == 0)
      {
         print_usage( argv[ 0]);
         return( 0);
      }
      else if( strcmp( argv[ i], "--replay") == 0)
         replay = YES;
      else if( strcmp( argv[ i], "--selftest") == 0)
         selftest = YES;
      else if( strcmp( argv[ i], "--scenario") == 0)
      {
         if( i + 1 >= argc)
         {
            fprintf( stderr, "Missing argument to \"%s\"\n", argv[ i]);
            return( 1);
         }
         scenario = argv[ ++i];
      }
      else if( strcmp( argv[ i], "--mulleui-dump-tick") == 0 ||
               strcmp( argv[ i], "--mulleui-dump-ticks") == 0)
      {
         if( i + 1 >= argc)
         {
            fprintf( stderr, "Missing argument to \"%s\"\n", argv[ i]);
            return( 1);
         }
         dumpTicks = argv[ ++i];
      }
      else if( strcmp( argv[ i], "--mulleui-dump-path") == 0)
      {
         if( i + 1 >= argc)
         {
            fprintf( stderr, "Missing argument to \"%s\"\n", argv[ i]);
            return( 1);
         }
         dumpPath = argv[ ++i];
      }
      else if( strcmp( argv[ i], "--mulleui-advance-ticks") == 0)
      {
         if( i + 1 >= argc)
         {
            fprintf( stderr, "Missing argument to \"%s\"\n", argv[ i]);
            return( 1);
         }
         advanceTicks = strtoull( argv[ ++i], NULL, 10);
      }
      else
      {
         fprintf( stderr, "Unknown option \"%s\"\n", argv[ i]);
         print_usage( argv[ 0]);
         return( 1);
      }
   }

   srand( replay || selftest || scenario ? 1848
                                         : (unsigned int) (unsigned long long) (mulle_calendartime_now() * 1000000.0));

   // Non-retained is the simple single-threaded game path and the template
   // default. UIWindowDebugDumpFrameToFile works in both modes: volatile dumps
   // the freshly rendered back buffer, retained dumps the offscreen framebuffer.
   styleMask  = UIWindowStyleMaskNonRetained;
   if( selftest)
      styleMask |= UIWindowStyleNoDrawing;

   window     = [UIWindow windowWithFrame:CGRectMake( 0, 0, WINDOW_W, WINDOW_H)
                          titleUTF8String:"Game"
                                styleMask:styleMask];

   game = [Game gameWithWindow:window];

   if( scenario && ! selftest)
   {
      if( ! [game setupScenario:scenario])
      {
         fprintf( stderr, "Unknown scenario \"%s\"\n", scenario);
         return( 1);
      }
   }

   [app addWindow:window];

   if( selftest)
      return( [game runSelfTest]);

   if( replay)
   {
      if( ! [game startReplayWithUTF8String:
               "window 0\n"
               "tick 6 keyDown key=Left\n"
               "tick 30 keyUp key=Left\n"
               "tick 36 keyDown key=Up\n"
               "tick 60 keyUp key=Up\n"
               "tick 66 keyDown key=Right\n"
               "tick 90 keyUp key=Right\n"
               "tick 96 keyDown key=Down\n"
               "tick 120 keyUp key=Down\n"
               "tick 126 keyDown key=Space\n"
               "tick 132 keyUp key=Space\n"
               "tick 156 terminate\n"])
      {
         fprintf( stderr, "Could not start replay script\n");
         return( 1);
      }
   }

   if( advanceTicks)
      [game advanceTicks:advanceTicks];

   if( dumpTicks)
   {
      didDump = NO;
      p       = dumpTicks;
      while( *p)
      {
         while( *p && (isspace( (unsigned char) *p) || *p == ','))
            p++;
         if( ! *p)
            break;

         tick = strtoull( p, &endptr, 10);
         if( endptr == p)
         {
            fprintf( stderr, "Invalid tick list: \"%s\"\n", dumpTicks);
            return( 1);
         }
         p = endptr;

         if( dumpPath)
            snprintf( path, sizeof( path), "%s-%llu.png",
                      dumpPath, (unsigned long long) tick);
         else
            snprintf( path, sizeof( path), "tick-%llu.png",
                      (unsigned long long) tick);

         if( ! [game captureTick:tick
                           toPath:path])
         {
            fprintf( stderr, "Could not capture tick %llu\n",
                     (unsigned long long) tick);
            return( 1);
         }
         didDump = YES;
      }

      return( didDump ? 0 : 1);
   }

   return( [app runApp]);
}
