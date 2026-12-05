import 'package:material_ui/material_ui.dart';
import 'package:medicare_app/core/utils/formats.dart';
import 'package:medicare_app/features/doctors/models/doctor.dart';

class StarRating extends StatelessWidget {
  const StarRating(this.rating, {super.key, this.size = 16});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating ? Icons.star : Icons.star_border,
            size: size,
            color: Colors.amber.shade700,
          ),
      ],
    );
  }
}

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(review.patientName, style: text.titleSmall)),
              Text(fullDate(review.createdAt), style: text.bodySmall),
            ],
          ),
          const SizedBox(height: 4),
          StarRating(review.rating),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(review.comment),
          ],
        ],
      ),
    );
  }
}
