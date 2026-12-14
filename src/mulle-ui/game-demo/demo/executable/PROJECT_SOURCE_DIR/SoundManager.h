#import "import.h"

#define BASE_FREQ       441
#define SAMPLE_RATE     44100
#define BASE_SAMPLES    (44100 / (NSInteger) BASE_FREQ)  // 100 samples, one clean cycle


@interface SoundManager : MulleObject
{
   MulleAudio             *_audio;
   MulleAudioVoiceHandle   _ballHitVoice;
   MulleAudioVoiceHandle   _playerHitVoice;
   MulleAudioVoiceHandle   _wallHitVoice;
   MulleAudioVoiceHandle   _keyPressVoice;
}

- (void) playBallHit;
- (void) playPlayerHit;
- (void) playWallHit;
- (void) playKeyPress;

@end
