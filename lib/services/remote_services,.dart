// ignore_for_file: file_names
import 'dart:convert';

import 'package:ahv_data_center_ui/models/assessment.dart';
import 'package:ahv_data_center_ui/models/member.dart';
import 'package:http/http.dart' as http;

class RemoteServices {
  var client = http.Client();
  String baseUrl = "http://127.0.0.1:8000";

  Future<List<Assessment>?> getAllAssessemnt() async {
    try {
      var uri = Uri.parse("$baseUrl/assessments");
      var respones = await client.get(uri);
      if (respones.statusCode == 200) {
        var data = respones.body;
        // return Assessment.fromJson(Map.from(json.decode(data)));
        return assessmentFromJson(data);
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<List<Assessment>?> getAssessemnt(String number) async {
    try {
      var uri = Uri.parse("$baseUrl/assessments/number?number=$number");
      var respones = await client.get(uri);
      if (respones.statusCode == 200) {
        var data = respones.body;
        // return Assessment.fromJson(Map.from(json.decode(data)));
        return assessmentFromJson(data);
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<Map<String, dynamic>?> updateResults(
    String membershipNumber,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/assessments/$membershipNumber'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> addMember(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/members/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error adding member: $e');
      return null;
    }
  }

  Future<List<Member>?> getMemeber() async {
    try {
      var uri = Uri.parse("$baseUrl/members/");
      var response = await client.get(uri);
      if (response.statusCode == 200) {
        var json = response.body;
        return memberFromJson(json);
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<Map<String, dynamic>?> getMembers({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      // We pass the page and limit to the API
      var response = await client.get(
        Uri.parse("$baseUrl/members/pagmembers?page=$page&limit=$limit"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> getAssessments({
    int page = 1,
    int limit = 50,
  }) async {
    try {
      var response = await client.get(
        Uri.parse(
          "$baseUrl/assessments/pagassessments?page=$page&limit=$limit",
        ),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
