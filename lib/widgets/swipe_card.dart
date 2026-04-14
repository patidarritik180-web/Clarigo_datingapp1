import 'package:flutter/material.dart';
import '../models/user_model.dart';

class SwipeCard extends StatefulWidget {
  final UserModel user;
  final VoidCallback onLike;
  final VoidCallback onDislike;

  const SwipeCard({
    super.key,
    required this.user,
    required this.onLike,
    required this.onDislike,
  });

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> {
  Offset _dragOffset = Offset.zero;
  double _rotationAngle = 0;
  bool _isDragging = false;
  static const double _swipeThreshold = 100.0;

  void _onPanStart(DragStartDetails d) =>
      setState(() => _isDragging = true);

  void _onPanUpdate(DragUpdateDetails d) {
    setState(() {
      _dragOffset += d.delta;
      _rotationAngle = _dragOffset.dx / 300;
    });
  }

  void _onPanEnd(DragEndDetails d) {
    if (_dragOffset.dx > _swipeThreshold) {
      _animateOut(goRight: true);
    } else if (_dragOffset.dx < -_swipeThreshold) {
      _animateOut(goRight: false);
    } else {
      _resetCard();
    }
  }

  void _animateOut({required bool goRight}) {
    setState(() {
      _dragOffset = Offset(goRight ? 600 : -600, _dragOffset.dy);
      _rotationAngle = goRight ? 0.4 : -0.4;
      _isDragging = false;
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) goRight ? widget.onLike() : widget.onDislike();
    });
  }

  void _resetCard() => setState(() {
    _dragOffset = Offset.zero;
    _rotationAngle = 0;
    _isDragging = false;
  });

  double get _likeOpacity =>
      (_dragOffset.dx / _swipeThreshold).clamp(0, 1);
  double get _nopeOpacity =>
      (-_dragOffset.dx / _swipeThreshold).clamp(0, 1);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: AnimatedContainer(
        duration: _isDragging
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..translate(_dragOffset.dx, _dragOffset.dy)
          ..rotateZ(_rotationAngle),
        child: SizedBox(
          width: size.width * 0.9,
          height: size.height * 0.65,
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  widget.user.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      color: Colors.grey[200],
                      child: const Center(
                          child: CircularProgressIndicator()),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.person,
                        size: 80, color: Colors.grey),
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.transparent,
                        Colors.black.withOpacity(0.85),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                left: 20,
                child: Opacity(
                  opacity: _likeOpacity,
                  child: Transform.rotate(
                    angle: -0.3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.green, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('LIKE',
                          style: TextStyle(
                              color: Colors.green,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2)),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 40,
                right: 20,
                child: Opacity(
                  opacity: _nopeOpacity,
                  child: Transform.rotate(
                    angle: 0.3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: Colors.red, width: 3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('NOPE',
                          style: TextStyle(
                              color: Colors.red,
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2)),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${widget.user.fullName}, ${widget.user.age}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.location_on,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text(widget.user.city,
                          style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13)),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      const Icon(Icons.email_outlined,
                          color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(widget.user.email,
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}