import 'package:flutter/material.dart';

import 'models.dart';

const List<Book> sampleBooks = [
  Book(
    id: 'b1',
    title: 'The Salt Road',
    author: 'Lena Marsh',
    category: 'Fiction',
    description:
        'A cartographer follows a forgotten trade route across the desert, and the map she draws begins to change what she remembers.',
    color: Color(0xFF0F5C5A),
    prices: {
      BookFormat.paperback: 14.99,
      BookFormat.ebook: 9.99,
      BookFormat.audio: 18.00,
    },
  ),
  Book(
    id: 'b2',
    title: 'Quiet Orbit',
    author: 'Omar Haddad',
    category: 'Fiction',
    description:
        'Two engineers on a silent research station discover that the signal they are tracking is answering them.',
    color: Color(0xFF6B2D5C),
    prices: {
      BookFormat.paperback: 14.99,
      BookFormat.ebook: 8.99,
      BookFormat.audio: 17.00,
    },
  ),
  Book(
    id: 'b3',
    title: 'Paper Gardens',
    author: 'Iris Cole',
    category: 'Fiction',
    description:
        'A retired florist folds a paper garden every night, and each morning one of the flowers has bloomed.',
    color: Color(0xFFE0A33A),
    textColor: Color(0xFF1B1B1F),
    prices: {
      BookFormat.paperback: 12.50,
      BookFormat.ebook: 7.50,
      BookFormat.audio: 15.00,
    },
  ),
  Book(
    id: 'b4',
    title: 'Low Tide',
    author: 'Lena Marsh',
    category: 'Fiction',
    description:
        'A fishing village wakes to find the sea has pulled back a mile overnight, leaving something behind.',
    color: Color(0xFF2D3E6B),
    prices: {
      BookFormat.paperback: 16.00,
      BookFormat.ebook: 10.00,
      BookFormat.audio: 19.00,
    },
  ),
  Book(
    id: 'b5',
    title: 'Small Hours of Learning',
    author: 'Sara Nabil',
    category: 'Non-fiction',
    description:
        'A practical guide to building a study habit in short, repeatable sessions, with exercises for each chapter.',
    color: Color(0xFF8A3B12),
    prices: {
      BookFormat.paperback: 18.50,
      BookFormat.ebook: 11.00,
      BookFormat.audio: 20.00,
    },
  ),
  Book(
    id: 'b6',
    title: 'The Little Lantern',
    author: 'Noor Adel',
    category: 'Kids',
    description:
        'A small lantern is afraid of the dark until it learns that the dark is where it shines the most.',
    color: Color(0xFF2F7D4F),
    prices: {
      BookFormat.paperback: 9.99,
      BookFormat.ebook: 5.99,
      BookFormat.audio: 8.00,
    },
  ),
];
