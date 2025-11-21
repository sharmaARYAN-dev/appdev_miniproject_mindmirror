import 'package:share_plus/share_plus.dart';

class ShareService {
  Future<void> shareResult({
    required String scenarioTitle,
    required bool wasCorrect,
    required int xpEarned,
  }) async {
    final resultText = wasCorrect ? 'I solved it! 🎉' : 'I learned something new! 🧠';
    final message = '$resultText\n\n'
        'I just played the "$scenarioTitle" scenario in MindMirror and earned $xpEarned XP!\n\n'
        'Can you spot the cognitive bias? Download MindMirror and challenge your thinking!';
    
    await Share.share(message);
  }

  Future<void> challengeFriend({
    required String scenarioTitle,
    required String scenarioId,
  }) async {
    final message = 'Hey! I challenge you to solve this scenario in MindMirror:\n\n'
        '"$scenarioTitle"\n\n'
        'Think you can spot the bias?';
    
    await Share.share(message);
  }
}
