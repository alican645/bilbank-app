import 'package:flutter/material.dart';

class AnimatedTicketWidget extends StatefulWidget {
  final String text;
  final int multiplier;
  
  const AnimatedTicketWidget({
    super.key,
    required this.text,
    required this.multiplier,
  });

  @override
  State<AnimatedTicketWidget> createState() => _AnimatedTicketWidgetState();
}

class _AnimatedTicketWidgetState extends State<AnimatedTicketWidget>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late AnimationController _scaleController;
  late AnimationController _rotationController;
  late AnimationController _bounceController;
  
  late Animation<double> _shakeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    
    // Titreşim animasyonu
    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: -2.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shakeController,
      curve: Curves.elasticIn,
    ));

    // Büyüme-küçülme animasyonu
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));

    // Döndürme animasyonu
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _rotationAnimation = Tween<double>(
      begin: -0.1,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    // Bounce animasyonu
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: -10.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.bounceOut,
    ));

    // Animasyonları başlat
    _startAnimations();
  }

  void _startAnimations() {
    // Titreşim - sürekli tekrar
    _shakeController.repeat(reverse: true);
    
    // Scale - sürekli tekrar
    _scaleController.repeat(reverse: true);
    
    // Rotation - sürekli tekrar
    _rotationController.repeat(reverse: true);
    
    // Bounce - aralıklı
    _bounceController.forward().then((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          _bounceController.reset();
          _bounceController.forward();
        }
      });
    });
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _scaleController.dispose();
    _rotationController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _shakeController,
        _scaleController,
        _rotationController,
        _bounceController,
      ]),
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(
            _shakeAnimation.value, 
            _bounceAnimation.value,
          ),
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: ClipPath(
                clipper: ZigZagTicketClipper(),
                child: Container(
                  width: 120,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.amber.shade700,
                        Colors.amber.shade500,
                        Colors.amber.shade700,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade800,
                      shadows: [
                        Shadow(
                          color: Colors.white.withOpacity(0.8),
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class ZigZagTicketClipper extends CustomClipper<Path> {

  final double zigzagSize;

  ZigZagTicketClipper({this.zigzagSize = 8.0});

  @override
  Path getClip(Size size) {
    final path = Path();

    // Üst kenar
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);

    // Sağ kenar zigzag
    for (double y = 0; y < size.height; y += zigzagSize * 2) {
      path.lineTo(size.width, y + zigzagSize);
      path.lineTo(size.width - zigzagSize, y + zigzagSize * 2);
    }

    // Alt kenar
    path.lineTo(0, size.height);

    // Sol kenar zigzag (yukarı doğru)
    for (double y = size.height; y > 0; y -= zigzagSize * 2) {
      path.lineTo(0, y - zigzagSize);
      path.lineTo(zigzagSize, y - zigzagSize * 2);
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
