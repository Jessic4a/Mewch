import 'dart:convert';
import 'package:http/http.dart' as http;

String rupiah(int v) {
  final s = v.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.');
  return 'Rp $s';
}

class ApiService {
  // Emulator Android: 10.0.2.2 | HP asli: IP laptop (mis. 192.168.1.5)
  static const _host = 'http://10.0.2.2/mewch';
  static const baseUrl = '$_host/api';
  static const imageUrl = '$_host/images'; // folder gambar di htdocs

  static Future<Map<String, dynamic>> _post(String file, Map body) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/$file'),
              headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server'};
    }
  }

  static Future<dynamic> _get(String file, [Map<String, String>? params]) async {
    final uri = Uri.parse('$baseUrl/$file').replace(queryParameters: params);
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    final json = jsonDecode(res.body);
    if (json['success'] != true) throw Exception(json['message']);
    return json['data'];
  }

  static Future<Map<String, dynamic>> login(String email, String password) =>
      _post('login.php', {'email': email, 'password': password});

  static Future<Map<String, dynamic>> register(String nama, String email, String password) =>
      _post('register.php', {'nama': nama, 'email': email, 'password': password});

  /// favorit: Menu Favorit beranda | q: pencarian | kategori: 1 Makanan, 2 Minuman
  static Future<List<MenuItem>> getMenu({bool favorit = false, String q = '', int? kategori}) async {
    final data = await _get('menu.php', {
      if (favorit) 'favorit': '1',
      if (q.isNotEmpty) 'q': q,
      if (kategori != null) 'kategori': '$kategori',
    });
    return (data as List).map((e) => MenuItem.fromJson(e)).toList();
  }

  static Future<BermainData> getBermain() async {
    final data = await _get('bermain.php');
    return BermainData(
      (data['paket'] as List).map((e) => PaketBermain.fromJson(e)).toList(),
      (data['kucing'] as List).map((e) => Kucing.fromJson(e)).toList(),
    );
  }

  static Future<Map<String, dynamic>> checkout({
    required int? userId,
    required String nama,
    required String meja,
    required String metode,
    required List<Map<String, dynamic>> items,
  }) =>
      _post('checkout.php', {
        'user_id': userId,
        'nama_pemesan': nama,
        'nomor_meja': meja,
        'metode_pembayaran': metode,
        'items': items,
      });
}

class MenuItem {
  final int id;
  final String subKategori;
  final String nama;
  final String deskripsi;
  final int harga;
  final String? gambar;

  MenuItem({
    required this.id,
    required this.subKategori,
    required this.nama,
    required this.deskripsi,
    required this.harga,
    this.gambar,
  });

  factory MenuItem.fromJson(Map<String, dynamic> j) => MenuItem(
        id: int.parse(j['id'].toString()),
        subKategori: j['sub_kategori'] ?? '',
        nama: j['nama'],
        deskripsi: j['deskripsi'] ?? '',
        harga: int.parse(j['harga'].toString()),
        gambar: j['gambar'],
      );

  String get hargaRupiah => rupiah(harga);
}

class PaketBermain {
  final int id;
  final String nama;
  final String deskripsi;
  final int harga;
  PaketBermain({required this.id, required this.nama, required this.deskripsi, required this.harga});

  factory PaketBermain.fromJson(Map<String, dynamic> j) => PaketBermain(
        id: int.parse(j['id'].toString()),
        nama: j['nama'],
        deskripsi: j['deskripsi'] ?? '',
        harga: int.parse(j['harga'].toString()),
      );
}

class Kucing {
  final int id;
  final String nama;
  final String? gambar;
  Kucing({required this.id, required this.nama, this.gambar});

  factory Kucing.fromJson(Map<String, dynamic> j) =>
      Kucing(id: int.parse(j['id'].toString()), nama: j['nama'], gambar: j['gambar']);
}

class BermainData {
  final List<PaketBermain> paket;
  final List<Kucing> kucing;
  BermainData(this.paket, this.kucing);
}