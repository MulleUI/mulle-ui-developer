//
// App template — see: mulle-sde howto cat MulleUIApplication/coder/mulle-ui-app-construction
//
#import "import.h"


int   main( int argc, char *argv[])
{
   UIApplication   *app;
   UIWindow        *window;

   app    = [UIApplication sharedInstance];
   window = [UIWindow windowWithFrame:CGRectMake( 0.0, 0.0, 800.0, 600.0)];

   // add your widgets to [window contentPlane] here

   [app addWindow:window];

   // UIWindowFrameRateAsync: wait for events, no busy loop
   [window setFrameRate:UIWindowFrameRateAsync];

   return( [app runApp]);
}
