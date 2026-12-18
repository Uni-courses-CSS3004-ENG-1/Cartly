import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/account_provider.dart';
import '../providers/reviews_provider.dart';
import '../theme/app_theme.dart';

/// "Reviews" on the product page: the average rating, a "Write a review"
/// button, then the user's own reviews followed by the API reviews.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    // watch: a new review shows up here right after it is posted.
    final mine = context.watch<ReviewsProvider>().forProduct(product.id);
    final reviews = [...mine, ...product.reviews];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Reviews', style: textTheme.titleLarge)),
            TextButton.icon(
              key: const Key('writeReview'),
              onPressed: () => showReviewSheet(context, product),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Write a review'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          Text(
            'No reviews yet. Be the first!',
            style: TextStyle(color: palette.muted),
          )
        else ...[
          Row(
            children: [
              Text(product.rating.toStringAsFixed(1), style: display(40)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stars(rating: product.rating.round()),
                  Text(
                    '${reviews.length} reviews',
                    style: TextStyle(color: palette.muted, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final review in reviews)
            _ReviewCard(review: review, isMine: mine.contains(review)),
        ],
      ],
    );
  }
}

/// Five stars, filled up to [rating].
class Stars extends StatelessWidget {
  const Stars({super.key, required this.rating, this.size = 16});

  final int rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            Icons.star_rounded,
            size: size,
            color: i <= rating ? AppColors.star : context.palette.line,
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.isMine});

  final Review review;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final name = review.reviewerName.isEmpty ? 'Shopper' : review.reviewerName;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(Radii.tile),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isMine ? AppColors.peach : palette.plinth,
            child: Text(
              name[0].toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isMine ? AppColors.onPeach : palette.title,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMine ? '$name · You' : name,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Stars(rating: review.rating, size: 14),
                const SizedBox(height: 6),
                Text(review.comment, style: TextStyle(color: palette.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet: tap 1–5 stars, write a comment, post.
void showReviewSheet(BuildContext context, Product product) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet move up with the keyboard
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ReviewSheet(product: product),
  );
}

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet({required this.product});

  final Product product;

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  final _comment = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  bool get _canPost => _rating > 0 && _comment.text.trim().isNotEmpty;

  void _post() {
    final account = context.read<AccountProvider>();
    context.read<ReviewsProvider>().add(
      Review(
        productId: widget.product.id,
        rating: _rating,
        comment: _comment.text.trim(),
        reviewerName: account.isSignedIn ? account.name : 'Guest',
      ),
    );
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thanks! Your review is posted.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Keeps the field and button above the keyboard.
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Rate ${widget.product.title}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  key: Key('star_$i'),
                  tooltip: '$i stars',
                  iconSize: 40,
                  onPressed: () => setState(() => _rating = i),
                  icon: Icon(
                    Icons.star_rounded,
                    color: i <= _rating ? AppColors.star : context.palette.line,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('reviewField'),
            controller: _comment,
            autofocus: true,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}), // re-checks the Post button
            decoration: const InputDecoration(
              hintText: 'What did you like or dislike?',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('postReview'),
            onPressed: _canPost ? _post : null,
            child: const Text('Post review'),
          ),
        ],
      ),
    );
  }
}
