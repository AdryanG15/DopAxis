import 'dart:convert';

import 'package:dopaxis_app/helpers/server.dart';
import 'package:dopaxis_app/main.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class AreasConnections {
  String pathAreas = "/api/especialidades";
  String pathAreasVisual = "/api/especialidades-visuales";

  getAreaEspecialidad(pageKey) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreas?pagination[page]=$pageKey"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        debugPrint('Areas loaded successfully');
        return decodeData;
      } else {
        debugPrint('Error loading areas: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading areas: $e');
      return null;
    }
  }
  
  getAreaEspecialidadVisual(pageKey) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreasVisual?pagination[page]=$pageKey"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        debugPrint('Visual areas loaded successfully');
        return decodeData;
      } else {
        debugPrint('Error loading visual areas: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading visual areas: $e');
      return null;
    }
  }

  getAreaEspecialidadSubCategoriasID(id) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreas/${id}?populate=sub_especialidades"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        return decodeData;
      } else {
        debugPrint('Error loading subcategories: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading subcategories: $e');
      return null;
    }
  }
  
  getAreaEspecialidadSubCategoriasNotEqualID(id) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreas?populate=sub_especialidades&filters[id][\$ne]=${id}"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        return decodeData;
      } else {
        debugPrint('Error loading subcategories not equal: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading subcategories not equal: $e');
      return null;
    }
  }

  getAreaVisualSubCategoriasNotEqualID(id) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreasVisual?populate=sub_espe_visuals&filters[id][\$ne]=${id}"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        return decodeData;
      } else {
        debugPrint('Error loading visual subcategories not equal: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading visual subcategories not equal: $e');
      return null;
    }
  }

  getAreaVisualSubCategoriasID(id) async {
    try {
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${localStorage!.getString("jwt")}'
      };

      var response =
          await http.get(Uri.parse("$generalServer$pathAreasVisual/${id}?populate=sub_espe_visuals"), headers: headers);
      
      if (response.statusCode == 200) {
        var decodeData = json.decode(response.body);
        return decodeData;
      } else {
        debugPrint('Error loading visual subcategories: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Exception loading visual subcategories: $e');
      return null;
    }
  }
}
