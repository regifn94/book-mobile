import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class BookService {
  static final BookService _instance = BookService._internal();
  factory BookService() => _instance;
  BookService._internal();

  final _auth = AuthService();

  Future<Map<String, String>> _headers() async {
    final token = await _auth.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  Future<List<Book>> getAllBooks() async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.booksEndpoint}'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Book.fromJson(e)).toList();
    }
    throw Exception('Gagal memuat buku');
  }

  Future<Book> getBookDetail(int id) async {
    final res = await http.get(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.booksEndpoint}/$id'),
      headers: await _headers(),
    );
    if (res.statusCode == 200) return Book.fromJson(jsonDecode(res.body));
    throw Exception('Buku tidak ditemukan');
  }

  Future<Book> createBook(Book book) async {
    final res = await http.post(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.booksEndpoint}'),
      headers: await _headers(),
      body: jsonEncode(book.toJson()),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Book.fromJson(jsonDecode(res.body));
    }
    throw Exception('Gagal menambah buku');
  }

  Future<Book> updateBook(int id, Book book) async {
    final res = await http.put(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.booksEndpoint}/$id'),
      headers: await _headers(),
      body: jsonEncode(book.toJson()),
    );
    if (res.statusCode == 200) return Book.fromJson(jsonDecode(res.body));
    throw Exception('Gagal mengupdate buku');
  }

  Future<void> deleteBook(int id) async {
    final res = await http.delete(
      Uri.parse('${AppConstants.baseUrl}${AppConstants.booksEndpoint}/$id'),
      headers: await _headers(),
    );
    if (res.statusCode != 200 && res.statusCode != 204) {
      throw Exception('Gagal menghapus buku');
    }
  }
}
