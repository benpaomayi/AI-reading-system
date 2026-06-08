import 'dart:io';
import 'dart:ui' as ui;

void main() async {
  // 创建 1024x1024 的图标
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final size = 1024.0;

  // 背景渐变
  final paint = Paint()
    ..shader = ui.Gradient.linear(
      Offset(0, 0),
      Offset(size, size),
      [
        const Color(0xFF667eea),
        const Color(0xFF764ba2),
      ],
    );

  // 绘制圆角矩形背景
  final bgRect = RRect.fromRectAndRadius(
    Rect.fromLTWH(0, 0, size, size),
    const Radius.circular(220),
  );
  canvas.drawRRect(bgRect, paint);

  // 绘制书本图标
  final bookPaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  // 书本主体
  final bookPath = Path();
  final bookLeft = size * 0.25;
  final bookTop = size * 0.28;
  final bookWidth = size * 0.5;
  final bookHeight = size * 0.44;

  // 左页
  bookPath.moveTo(bookLeft, bookTop);
  bookPath.lineTo(bookLeft + bookWidth * 0.48, bookTop);
  bookPath.lineTo(bookLeft + bookWidth * 0.48, bookTop + bookHeight);
  bookPath.lineTo(bookLeft, bookTop + bookHeight * 0.95);
  bookPath.close();

  // 右页
  bookPath.moveTo(bookLeft + bookWidth * 0.52, bookTop);
  bookPath.lineTo(bookLeft + bookWidth, bookTop);
  bookPath.lineTo(bookLeft + bookWidth, bookTop + bookHeight * 0.95);
  bookPath.lineTo(bookLeft + bookWidth * 0.52, bookTop + bookHeight);
  bookPath.close();

  canvas.drawPath(bookPath, bookPaint);

  // 绘制声波图标（表示朗读功能）
  final wavePaint = Paint()
    ..color = Colors.white.withOpacity(0.9)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 8
    ..strokeCap = StrokeCap.round;

  final waveCenterX = bookLeft + bookWidth / 2;
  final waveCenterY = bookTop + bookHeight / 2;

  // 声波弧线
  for (var i = 0; i < 3; i++) {
    final radius = 35.0 + i * 18.0;
    final startAngle = -0.3;
    final sweepAngle = 0.6;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(waveCenterX, waveCenterY), radius: radius),
      startAngle,
      sweepAngle,
      wavePaint,
    );
  }

  // 转换为图片
  final picture = recorder.endRecording();
  final image = await picture.toImage(1024, 1024);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  final pngBytes = byteData!.buffer.asUint8List();

  // 保存文件
  File('assets/icons/app_icon.png').writeAsBytesSync(pngBytes);
  print('图标已生成：assets/icons/app_icon.png');
}
