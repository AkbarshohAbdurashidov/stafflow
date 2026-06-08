import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final ShapeBorder shapeBorder;

  const ShimmerLoading.rectangular({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.shapeBorder = const RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  });

  const ShimmerLoading.circular({
    super.key,
    required this.width,
    required this.height,
    this.shapeBorder = const CircleBorder(),
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          color: Colors.grey[400]!,
          shape: shapeBorder,
        ),
      ),
    );
  }
}

class FinanceCardShimmer extends StatelessWidget {
  const FinanceCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          ShimmerLoading.rectangular(height: 12, width: 100),
          SizedBox(height: 12),
          ShimmerLoading.rectangular(height: 32, width: 200),
          SizedBox(height: 8),
          ShimmerLoading.rectangular(height: 14, width: 150),
          SizedBox(height: 20),
          ShimmerLoading.rectangular(height: 60),
        ],
      ),
    );
  }
}

class TransactionItemShimmer extends StatelessWidget {
  const TransactionItemShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const ShimmerLoading.circular(width: 44, height: 44),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerLoading.rectangular(height: 10, width: 60),
                SizedBox(height: 6),
                ShimmerLoading.rectangular(height: 16),
              ],
            ),
          ),
          const SizedBox(width: 15),
          const ShimmerLoading.rectangular(height: 16, width: 80),
        ],
      ),
    );
  }
}

class TransactionListShimmer extends StatelessWidget {
  const TransactionListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(5, (index) => const TransactionItemShimmer()),
    );
  }
}

class ProfileShimmer extends StatelessWidget {
  const ProfileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const ShimmerLoading.circular(width: 90, height: 90),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerLoading.rectangular(height: 24, width: 150),
              SizedBox(height: 8),
              ShimmerLoading.rectangular(height: 16, width: 100),
            ],
          ),
        ),
      ],
    );
  }
}

class ShiftCardShimmer extends StatelessWidget {
  const ShiftCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      margin: const EdgeInsets.only(right: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShimmerLoading.rectangular(height: 16, width: 40),
              ShimmerLoading.rectangular(height: 12, width: 40),
            ],
          ),
          SizedBox(height: 15),
          ShimmerLoading.rectangular(height: 14, width: 80),
          SizedBox(height: 8),
          ShimmerLoading.rectangular(height: 22, width: 120),
          SizedBox(height: 15),
          ShimmerLoading.rectangular(height: 14, width: 60),
        ],
      ),
    );
  }
}
