import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article.dart';

class NewsApiService {
  // Đăng ký API key miễn phí tại: https://newsapi.org/
  static const String _apiKey = '302bcf7beeaf4328b056f235557bedd9';
  static const String _baseUrl = 'https://newsapi.org/v2';

  Future<List<Article>> getTopHeadlines({String country = 'us'}) async {
    final url = Uri.parse('$_baseUrl/top-headlines?country=$country&apiKey=$_apiKey');
    
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> articlesJson = data['articles'] ?? [];
      
      return articlesJson
          .map((json) => Article.fromJson(json))
          .where((article) => article.title != '[Removed]')
          .toList();
    } else {
      throw Exception('Không thể tải tin tức: ${response.statusCode}');
    }
  }

  Future<List<Article>> searchNews(String query) async {
    final url = Uri.parse('$_baseUrl/everything?q=$query&apiKey=$_apiKey&sortBy=publishedAt');
    
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> articlesJson = data['articles'] ?? [];
      
      return articlesJson
          .map((json) => Article.fromJson(json))
          .where((article) => article.title != '[Removed]')
          .toList();
    } else {
      throw Exception('Không thể tìm kiếm: ${response.statusCode}');
    }
  }
}