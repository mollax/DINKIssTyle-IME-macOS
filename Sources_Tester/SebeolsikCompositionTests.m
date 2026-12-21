#import "../Sources/DKSTHangul.h"
#import "../Sources/DKSTKeyMap.h"

static void Check(BOOL condition, NSString *message) {
  if (!condition) { NSLog(@"FAIL: %@", message); exit(1); }
}

static void Type(DKSTHangul *engine, NSString *keys) {
  for (NSUInteger i = 0; i < keys.length; i++) {
    unichar c = [keys characterAtIndex:i];
    unsigned short code;
    Check(DKSTKeyCodeForTypingCharacter(c, &code), @"unknown key");
    BOOL shift = (c >= 'A' && c <= 'Z') ||
        (c < 128 && c && strchr("!@#$%^&*()_+{}|:\"<>?~", c));
    Check([engine processCode:code modifiers:shift ? NSEventModifierFlagShift : 0], keys);
  }
}

static void Expect(DKSTHangul *engine, NSString *keys, NSString *expected) {
  [engine reset];
  Type(engine, keys);
  NSString *actual = [engine.commitString stringByAppendingString:engine.composedString];
  Check([actual isEqualToString:expected],
        [NSString stringWithFormat:@"%@ expected %@ got %@", keys, expected, actual]);
}

int main(void) {
  @autoreleasepool {
    for (NSInteger layout = DKSTHangulKeyboardLayoutSebeolsikFinal;
         layout <= DKSTHangulKeyboardLayoutSebeolsik390; layout++) {
      DKSTHangul *engine = [[[DKSTHangul alloc] init] autorelease];
      engine.keyboardLayout = layout;
      Expect(engine, @"kfxhf", @"각나");
      Expect(engine, @"kfhf", @"가나");
      Expect(engine, @"kkf", @"까");
      Expect(engine, @"k/f", @"과");
      Expect(engine, @"0f;f", @"카바");
      Expect(engine, @"kfS", @"갆");
      Expect(engine, @"kfwx", @"갉");
      Expect(engine, @"S", @"ㄶ");
      Expect(engine, @"xkf", @"ㄱ가");
      Expect(engine, @"kfxf", @"각ㅏ");
      Expect(engine, @"kfK", layout == DKSTHangulKeyboardLayoutSebeolsikFinal ? @"가2" : @"가5");
      Expect(engine, @"@", layout == DKSTHangulKeyboardLayoutSebeolsikFinal ? @"ㄺ" : @"@");
      Expect(engine, @"W", @"ㅌ");
      Expect(engine, @"NMJKLUIO", layout == DKSTHangulKeyboardLayoutSebeolsikFinal ? @"-\"123678" : @"01456789");
      Expect(engine, @"<>", layout == DKSTHangulKeyboardLayoutSebeolsikFinal ? @",." : @"23");
      Expect(engine, @"kf,.", @"가,.");
      if (layout == DKSTHangulKeyboardLayoutSebeolsikFinal) {
        Expect(engine, @"`~", @"*※");
        Expect(engine, @"$%", @"ㄿㄾ");
      }
      engine.moaJjikiEnabled = YES;
      Expect(engine, @"fk", @"가");
      engine.moaJjikiEnabled = NO;
      Expect(engine, @"fk", @"ㅏㄱ");
      [engine reset];
      Type(engine, @"kfS");
      Check([engine backspace] && [engine.composedString isEqualToString:@"간"], @"compound final deletion");
      Check([engine backspace] && [engine.composedString isEqualToString:@"가"], @"final deletion");
      [engine reset];
      Type(engine, @"kkf");
      Check([engine backspace] && [engine.composedString isEqualToString:@"ㄲ"], @"vowel deletion");
      Check([engine backspace] && [engine.composedString isEqualToString:@"ㄱ"], @"double initial deletion");
      [engine reset];
      Type(engine, @"kf");
      for (NSNumber *key in @[@65,@67,@69,@71,@75,@76,@78,@81,@82,@83,@84,@85,@86,@87,@88,@89,@91,@92]) {
        Check(![engine processCode:key.integerValue modifiers:0], @"keypad consumed");
        Check([engine.composedString isEqualToString:@"가"], @"keypad mutated composition");
      }
      engine.fullCharacterDelete = YES;
      Check([engine backspace] && !engine.composedString.length, @"whole syllable deletion");
    }
  }
  return 0;
}
