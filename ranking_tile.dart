import 'package:flutter/material.dart';

class RankingTile extends StatelessWidget {
  final int rank;
  final String name;
  final String country;
  final int rating;
  final int wins;

  const RankingTile({
    super.key,
    required this.rank,
    required this.name,
    required this.country,
    required this.rating,
    required this.wins,
  });

  Color get medalColor {
    switch (rank) {
      case 1:
        return Colors.amber;
      case 2:
        return Colors.grey;
      case 3:
        return Colors.brown;
      default:
        return Colors.blue;
    }
  }

  IconData get medalIcon {
    switch (rank) {
      case 1:
        return Icons.looks_one;
      case 2:
        return Icons.looks_two;
      case 3:
        return Icons.looks_3;
      default:
        return Icons.person;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      elevation: rank <= 3 ? 6 : 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: medalColor,
          child: Icon(
            medalIcon,
            color: Colors.white,
          ),
        ),
        title: Text(
          name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          "$country\nRating : $rating",
        ),
        isThreeLine: true,
        trailing: Chip(
          label: Text(
            "$wins Wins",
          ),
        ),
      ),
    );
  }
}