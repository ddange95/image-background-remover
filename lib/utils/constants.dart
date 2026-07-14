import 'package:flutter/material.dart';

const Gradient kPrimaryGradient = LinearGradient(
  colors: [Color(0xFFE35336), Color(0xFFFF7052)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const Gradient kBackgroundGradient = LinearGradient(
  colors: [Color(0xFFFFFFFF), Color(0xFFF8F9FA)],
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
);

final BorderRadius kDefaultBorderRadius = BorderRadius.circular(24.0);
final BorderRadius kButtonBorderRadius = BorderRadius.circular(30.0);

final List<BoxShadow> kCardShadow = [
  BoxShadow(
    color: const Color(0xFFE35336).withValues(alpha: 0.1),
    blurRadius: 15,
    spreadRadius: 2,
    offset: const Offset(0, 5),
  )
];

const Color kCardColor = Colors.white;
