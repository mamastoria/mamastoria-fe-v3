import 'package:flutter_test/flutter_test.dart';
import 'package:mama_story_flutter/models/comic_model.dart';

void main() {
  group('Comic Model', () {
    test('fromJson creates Comic with id', () {
      final json = {
        'id': 1,
        'title': 'Test Comic',
        'summary': 'Test Summary',
        'status': 'PUBLISHED',
      };
      final comic = Comic.fromJson(json);
      expect(comic.id, 1);
      expect(comic.title, 'Test Comic');
      expect(comic.summary, 'Test Summary');
      expect(comic.status, 'PUBLISHED');
    });

    test('fromJson uses comic_id if id is not present', () {
      final json = {'comic_id': 2, 'title': 'Test Comic 2'};
      final comic = Comic.fromJson(json);
      expect(comic.id, 2);
      expect(comic.status, 'IDLE'); // default
    });

    test('fromJson defaults status to IDLE', () {
      final json = {'id': 3};
      final comic = Comic.fromJson(json);
      expect(comic.status, 'IDLE');
    });

    test('toJson returns correct map', () {
      final comic = Comic(id: 1, title: 'Title', summary: 'Summary', status: 'DRAFT');
      final json = comic.toJson();
      expect(json['id'], 1);
      expect(json['title'], 'Title');
      expect(json['summary'], 'Summary');
      expect(json['status'], 'DRAFT');
    });

    test('copyWith returns new Comic with updated fields', () {
      final comic = Comic(id: 1, title: 'Original', status: 'DRAFT');
      final copied = comic.copyWith(title: 'Updated', status: 'PUBLISHED');
      expect(copied.id, 1);
      expect(copied.title, 'Updated');
      expect(copied.status, 'PUBLISHED');
    });
  });
}
