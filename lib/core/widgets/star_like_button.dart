import 'package:flutter/material.dart';

class StarLikeButton extends StatefulWidget {
  final bool initialLiked;
  final int initialCount;
  final Function(bool liked) onChanged;

  const StarLikeButton({
    super.key,
    required this.initialLiked,
    required this.initialCount,
    required this.onChanged,
  });

  @override
  State<StarLikeButton> createState() => _StarLikeButtonState();
}

class _StarLikeButtonState extends State<StarLikeButton>
    with SingleTickerProviderStateMixin {
  late bool liked;
  late int count;

  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    liked = widget.initialLiked;
    count = widget.initialCount;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scale = Tween<double>(begin: 1.0, end: 1.4).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        liked = !liked;
        count += liked ? 1 : -1;
        if (count < 0) count = 0;

        _controller.forward().then((_) => _controller.reverse());

        widget.onChanged(liked);

        setState(() {});
      },
      child: ScaleTransition(
        scale: _scale,
        child: Row(
          children: [
            Icon(
              liked ? Icons.star : Icons.star_border,
              color: liked ? Colors.amber : Colors.white,
              size: 28,
            ),
            const SizedBox(width: 4),
            Text(
              "$count",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
