import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/task.dart';

class ApiService {
  static String? token;
  static String userName = '';
  static String get baseUrl => kIsWeb ? 'http://localhost:8081' : 'http://10.0.2.2:8081';
  static Map<String,String> get headers => {'Content-Type':'application/json', if(token!=null)'Authorization':'Bearer $token'};
  static Future<Map<String,dynamic>> auth(String path, Map data) async {
    final r=await http.post(Uri.parse('$baseUrl/auth/$path'),headers:{'Content-Type':'application/json'},body:jsonEncode(data));
    final body=jsonDecode(r.body);
    if(r.statusCode<200||r.statusCode>=300) throw Exception(body['message']??'Erreur de connexion');
    token=body['token']; userName=body['name']??'';
    return body;
  }
  static Future<List<Task>> tasks({String? statut,String? priorite}) async {
    final q=<String,String>{if(statut!=null&&statut.isNotEmpty)'statut':statut,if(priorite!=null&&priorite.isNotEmpty)'priorite':priorite};
    final uri=Uri.parse('$baseUrl/taches').replace(queryParameters:q.isEmpty?null:q);
    final r=await http.get(uri,headers:headers);
    if(r.statusCode!=200) throw Exception('Impossible de charger les tâches (${r.statusCode})');
    return (jsonDecode(r.body) as List).map((e)=>Task.fromJson(e)).toList();
  }
  static Future<void> saveTask(Map<String,dynamic> data,{String? id}) async {
    final r=id==null
      ? await http.post(Uri.parse('$baseUrl/taches'),headers:headers,body:jsonEncode(data))
      : await http.put(Uri.parse('$baseUrl/taches/$id'),headers:headers,body:jsonEncode(data));
    if(r.statusCode<200||r.statusCode>=300) throw Exception(r.body);
  }
  static Future<void> complete(String id) async {
    final r=await http.patch(Uri.parse('$baseUrl/taches/$id'),headers:headers);
    if(r.statusCode<200||r.statusCode>=300) throw Exception('Erreur de mise à jour');
  }
  static Future<void> delete(String id) async {
    final r=await http.delete(Uri.parse('$baseUrl/taches/$id'),headers:headers);
    if(r.statusCode!=204) throw Exception('Erreur de suppression');
  }
}
