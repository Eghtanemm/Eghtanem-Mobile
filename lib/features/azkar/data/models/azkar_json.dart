import 'dart:convert';
import 'package:flutter/services.dart';

class AzkarModel {
  final int id;
  final String text;
  final int count;

  final String filename;

  AzkarModel({
    required this.id,
    required this.text,
    required this.count,
    required this.filename,
  });

  factory AzkarModel.fromJson(Map<String, dynamic> json) {
    return AzkarModel(
      id: json['id'],
      text: json['text'],
      count: json['count'],
      filename: json['filename'],
    );
  }
}

class Category {
  final int id;
  final String category;

  final String filename;
  final List<AzkarModel> array;

  Category({
    required this.id,
    required this.category,
    required this.filename,
    required this.array,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    var list = json['array'] as List;
    List<AzkarModel> arrayList =
        list.map((i) => AzkarModel.fromJson(i)).toList();

    return Category(
      id: json['id'],
      category: json['category'],
      filename: json['filename'],
      array: arrayList,
    );
  }
}

class AzkarService {
  Future<List<Category>> loadAzkar() async {
    final String response =
        await rootBundle.loadString('assets/quran_metadata/adhkar.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => Category.fromJson(json)).toList();
  }
}
