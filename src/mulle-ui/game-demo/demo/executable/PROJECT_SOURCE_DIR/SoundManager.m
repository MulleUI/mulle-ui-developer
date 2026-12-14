#import "SoundManager.h"

#import <MulleUIApplication/MulleUIApplication.h>

#include <math.h>


//
// While the application clock is simulated (fast-forward), nothing is played.
// A 360-frame skip would otherwise fire every hit sound at machine speed.
//
static BOOL   SoundManagerIsSilenced( void)
{
   UIApplication   *app;

   app = [UIApplication existingInstance];
   return( app ? [app isTimeSimulated] : NO);
}


static int16_t   s_cycleBuf[ BASE_SAMPLES];


@implementation SoundManager

+ (void) initialize
{
   NSInteger   i;

   MulleObjCClassInitializeOnceDo( self)
   {
      for( i = 0; i < BASE_SAMPLES; i++)
         s_cycleBuf[ i] = (int16_t) (sinf( 2.0f * M_PI_f * (float) i / BASE_SAMPLES) * (rand() % 32768));
   }
}


- (instancetype) init
{
   self = [super init];
   if( ! self)
      return( nil);

   _audio = [MulleAudio instance];
   if( ! _audio)
   {
      [self release];
      return( nil);
   }
   [_audio setNumberOfForegroundVoices:4];

   _ballHitVoice = [_audio audioVoiceWithBytes:s_cycleBuf
                                        length:sizeof( s_cycleBuf)
                                sampleEncoding:MulleAudioSampleEncodingSigned16Bit
                              numberOfChannels:1
                                  sampleRateHz:SAMPLE_RATE
                                       options:MulleAudioVoiceOptionVoice0];

   _playerHitVoice = [_audio audioVoiceWithBytes:s_cycleBuf
                                          length:sizeof( s_cycleBuf)
                                  sampleEncoding:MulleAudioSampleEncodingSigned16Bit
                                numberOfChannels:1
                                    sampleRateHz:SAMPLE_RATE
                                         options:MulleAudioVoiceOptionVoice1];

   _wallHitVoice = [_audio audioVoiceWithBytes:s_cycleBuf
                                        length:sizeof( s_cycleBuf)
                                sampleEncoding:MulleAudioSampleEncodingSigned16Bit
                              numberOfChannels:1
                                  sampleRateHz:SAMPLE_RATE
                                       options:MulleAudioVoiceOptionVoice2];

   _keyPressVoice = [_audio audioVoiceWithBytes:s_cycleBuf
                                         length:sizeof( s_cycleBuf)
                                 sampleEncoding:MulleAudioSampleEncodingSigned16Bit
                               numberOfChannels:1
                                   sampleRateHz:SAMPLE_RATE
                                        options:MulleAudioVoiceOptionVoice3];

   [_audio setVolume:0.3
             ofVoice:_ballHitVoice];
   [_audio setVolume:0.4
             ofVoice:_playerHitVoice];
   [_audio setVolume:0.2
             ofVoice:_wallHitVoice];
   [_audio setVolume:0.25
             ofVoice:_keyPressVoice];
   [_audio setLoop:YES
             ofVoice:_ballHitVoice];
   [_audio setLoop:YES
             ofVoice:_playerHitVoice];
   [_audio setLoop:YES
             ofVoice:_wallHitVoice];
   [_audio setLoop:NO
             ofVoice:_keyPressVoice];

   return( self);
}


- (void) playBallHit
{
   if( SoundManagerIsSilenced())
      return;

   [_audio pitchToFrequency:240.0f
              fromFrequency:BASE_FREQ
                    ofVoice:_ballHitVoice];
   [_audio playVoice:_ballHitVoice
            duration:0.05];
}


- (void) playPlayerHit
{
   if( SoundManagerIsSilenced())
      return;

   [_audio pitchToFrequency:480.0f
              fromFrequency:BASE_FREQ
                    ofVoice:_playerHitVoice];
   [_audio playVoice:_playerHitVoice
            duration:0.10];
}


- (void) playWallHit
{
   if( SoundManagerIsSilenced())
      return;

   [_audio pitchToFrequency:180.0f
              fromFrequency:BASE_FREQ
                    ofVoice:_wallHitVoice];
   [_audio playVoice:_wallHitVoice
            duration:0.025];
}


- (void) playKeyPress
{
   if( SoundManagerIsSilenced())
      return;

   [_audio pitchToFrequency:880.0f
              fromFrequency:BASE_FREQ
                    ofVoice:_keyPressVoice];
   [_audio playVoice:_keyPressVoice
            duration:0.05];
}

@end
