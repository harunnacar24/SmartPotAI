import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

class ApiService {
  final String _baseUrl = "http://10.245.4.112:8000/api";
  final String _mediaUrl = "http://10.245.4.112:8000";

  // [DUZELTME] Dio'ya global timeout eklendi — sonsuza asili kalmaz
  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
  ));

  final _storage = const FlutterSecureStorage();

  Future<bool> login(String email, String password) async {
    try {
      Response response = await _dio.post(
        "$_baseUrl/auth/login",
        data: {"email": email, "password": password},
      );
      if (response.statusCode == 200) {
        String? token = response.data['token'] ??
            response.data['access_token'] ??
            response.data['access'];
        if (token != null) {
          await _storage.write(key: 'jwt_token', value: token);
          return true;
        }
      }
    } on DioException catch (_) {}
    return false;
  }

  Future<String?> register(String email, String password, {String? username}) async {
    final sendData = {
      "email": email,
      "password": password,
      "username": username ?? email.split('@')[0],
    };
    try {
      Response response = await _dio.post(
        "$_baseUrl/auth/register",
        data: sendData,
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        String? token = response.data['access_token'];
        if (token != null) {
          await _storage.write(key: 'jwt_token', value: token);
        }
        return null;
      }
    } on DioException catch (e) {
      return e.response?.data.toString();
    }
    return "Hata olustu.";
  }

  Future<List<dynamic>?> getAllPlants() async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/plants",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200) return response.data['data'] ?? response.data;
    } catch (e) {}
    return null;
  }

  Future<bool> deletePot(int potId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.delete(
        "$_baseUrl/pots/$potId",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      return false;
    }
  }

  Future<List<dynamic>?> getMyPots() async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/pots/my",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'];
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> verifyPot(String deviceId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/pots/verify/$deviceId",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'] ?? response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        final data = e.response?.data['data'] ?? {};
        final owner = data['owner'] ?? 'other';
        if (owner == 'other') return {'already_activated': true};
      }
    }
    return null;
  }

  Future<Map<String, dynamic>?> activatePot(String deviceId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.post(
        "$_baseUrl/pots/activate",
        data: {"device_id": deviceId},
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.data['data'] ?? response.data;
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        final data = e.response?.data['data'] ?? {};
        final owner = data['owner'] ?? 'other';
        final hasPlant = data['has_plant'] ?? true;
        if (owner == 'self' && hasPlant == false) {
          return {'owner': 'self', 'has_plant': false, 'pot_id': data['pot_id']};
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>?> getPlantCategories() async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/plants/categories",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'];
    } catch (e) {
      return null;
    }
  }

  Future<List<dynamic>?> searchPlants(String query) async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/plants/search",
        queryParameters: {"q": query},
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'];
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> classifyPlantSpecies(XFile imageFile, {int plantId = 1}) async {
    try {
      String? token = await getToken();
      String? imageUrl = await uploadPlantImage(imageFile, plantId);
      if (imageUrl == null) {
        print("#### classifyPlantSpecies: uploadPlantImage null (plant_id=$plantId)");
        return null;
      }
      Response response = await _dio.post(
        "$_baseUrl/ai/classify-plant-species",
        data: {
          "plant_id": plantId,
          "image_url": "$_mediaUrl$imageUrl",
        },
        options: Options(headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        }),
      );
      return response.data;
    } on DioException catch (e) {
      print("#### classifyPlantSpecies DioException: ${e.response?.statusCode} -- ${e.response?.data}");
      return null;
    } catch (e) {
      print("#### classifyPlantSpecies Hata: $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> guestScan(XFile imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      FormData formData = FormData.fromMap({
        "image": MultipartFile.fromBytes(imageBytes,
            filename: imageFile.name, contentType: MediaType("image", "jpeg"))
      });
      Response response = await _dio.post("$_baseUrl/ai/guest-scan", data: formData);
      return response.data['data'] ?? response.data;
    } on DioException catch (e) {
      print("#### guestScan DioException: ${e.response?.statusCode} -- ${e.response?.data}");
      return null;
    } catch (e) {
      print("#### guestScan Hata: $e");
      return null;
    }
  }

  // [DUZELTME] measure-height-live endpoint kullaniliyor (plant_id gerektirmez)
  Future<Map<String, dynamic>?> measurePlantHeight(XFile imageFile, {int? potId}) async {
    try {
      String? token = await getToken();
      final imageBytes = await imageFile.readAsBytes();
      FormData formData = FormData.fromMap({
        "image": MultipartFile.fromBytes(
          imageBytes,
          filename: imageFile.name,
          contentType: MediaType("image", "jpeg"),
        ),
        "reference_object_cm": 9.0,
        if (potId != null) "pot_id": potId,
      });
      Response response = await _dio.post(
        "$_baseUrl/ai/measure-height-live",
        data: formData,
        options: Options(headers: {
          if (token != null) "Authorization": "Bearer $token"
        }),
      );
      print("#### measurePlantHeight-live basarili: ${response.data}");
      return response.data['data'] ?? response.data;
    } on DioException catch (e) {
      String mesaj;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        mesaj = "Sunucu yanit vermedi (timeout). Ag baglantini kontrol et.";
      } else if (e.type == DioExceptionType.connectionError) {
        mesaj = "Sunucuya ulasilamiyor. Ayni agda misin?";
      } else {
        mesaj = e.response?.data?['message'] ?? e.message ?? 'Bilinmeyen hata';
      }
      print("#### measurePlantHeight DioException [${e.type}]: ${e.response?.statusCode} -- $mesaj");
      return {
        'error': true,
        'status_code': e.response?.statusCode,
        'message': mesaj,
      };
    } catch (e) {
      print("#### measurePlantHeight Genel Hata: $e");
      return {'error': true, 'message': e.toString()};
    }
  }

  // [DUZELTME] Network hata tipi ayirt ediliyor
  Future<String?> uploadPlantImage(XFile imageFile, int plantId) async {
    try {
      String? token = await getToken();
      final imageBytes = await imageFile.readAsBytes();
      FormData formData = FormData.fromMap({
        "image": MultipartFile.fromBytes(imageBytes,
            filename: imageFile.name, contentType: MediaType("image", "jpeg"))
      });
      Response response = await _dio.post(
        "$_baseUrl/plants/$plantId/image",
        data: formData,
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      final imageUrl = response.data['data']['image_url'];
      print("#### uploadPlantImage basarili: $imageUrl");
      return imageUrl;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionError || e.response == null) {
        print("#### uploadPlantImage: Sunucuya ULASILAMIYOR (plant_id=$plantId) — IP: $_baseUrl");
        print("#### Kontrol: 1) Telefon ve sunucu ayni agda mi? 2) Sunucu calisiyor mu? 3) iOS HTTP izni var mi?");
      } else {
        print("#### uploadPlantImage DioException (plant_id=$plantId): ${e.response?.statusCode} -- ${e.response?.data}");
      }
      return null;
    } catch (e) {
      print("#### uploadPlantImage Genel Hata (plant_id=$plantId): $e");
      return null;
    }
  }

  Future<Map<String, dynamic>?> analyzePlant(XFile imageFile, int plantId) async {
    try {
      String? imageUrl = await uploadPlantImage(imageFile, plantId);
      if (imageUrl == null) return null;
      String? token = await getToken();
      Response response = await _dio.post(
        "$_baseUrl/ai/analyze-plant",
        data: {
          "plant_id": plantId,
          "image_url": "$_mediaUrl$imageUrl",
        },
        options: Options(headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        }),
      );
      print("#### ANALYZE: ${response.data}");
      return response.data is Map ? Map<String, dynamic>.from(response.data) : null;
    } on DioException catch (e) {
      print("#### ANALYZE DioException: ${e.response?.statusCode} -- ${e.response?.data}");
      return null;
    } catch (e) {
      print("#### ANALYZE HATA: $e");
      return null;
    }
  }

  Future<String?> memberChat({required int plantId, required String question}) async {
    try {
      String? token = await getToken();
      Response response = await _dio.post(
        "$_baseUrl/ai/member-chat",
        data: {"plant_id": plantId, "question": question},
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data']?['answer'] ?? response.data['answer'];
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getSetupStatus(int potId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/pots/$potId/setup-check",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'] ?? response.data;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPotStatus(int potId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/pots/$potId/status",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      return response.data['data'] ?? response.data;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getPotDetail(int potId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/pots/$potId/plant",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200) return response.data['data'] ?? response.data;
    } catch (e) {
      return null;
    }
    return null;
  }

  Future<bool> assignPlantToPot(int potId, int plantId) async {
    try {
      String? token = await getToken();
      Response response = await _dio.post(
        "$_baseUrl/pots/$potId/plant",
        data: {"plant_id": plantId},
        options: Options(headers: {
          "Content-Type": "application/json",
          if (token != null) "Authorization": "Bearer $token"
        }),
      );
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getProfile() async {
    try {
      String? token = await getToken();
      Response response = await _dio.get(
        "$_baseUrl/auth/me",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200) {
        return response.data['data'] ?? response.data;
      }
    } catch (e) {}
    return null;
  }

  Future<String?> updateProfile({required String username}) async {
    try {
      String? token = await getToken();
      Response response = await _dio.put(
        "$_baseUrl/auth/me",
        data: {"username": username},
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200) return null;
      return response.data.toString();
    } on DioException catch (e) {
      return e.response?.data.toString() ?? "Guncelleme basarisiz";
    }
  }

  Future<String?> changePassword({required String oldPassword, required String newPassword}) async {
    try {
      String? token = await getToken();
      Response response = await _dio.put(
        "$_baseUrl/auth/change-password",
        data: {"old_password": oldPassword, "new_password": newPassword},
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200) return null;
      return response.data.toString();
    } on DioException catch (e) {
      return e.response?.data.toString() ?? "Sifre degistirilemedi";
    }
  }

  Future<String?> deleteAccount() async {
    try {
      String? token = await getToken();
      Response response = await _dio.delete(
        "$_baseUrl/auth/me",
        options: Options(headers: {if (token != null) "Authorization": "Bearer $token"}),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        await _storage.delete(key: 'jwt_token');
        return null;
      }
      return response.data.toString();
    } on DioException catch (e) {
      return e.response?.data.toString() ?? "Hesap silinemedi";
    }
  }

  Future<String?> getToken() async => await _storage.read(key: 'jwt_token');
  Future<void> logout() async => await _storage.delete(key: 'jwt_token');
}