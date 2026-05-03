// To parse this JSON data, do
//
//     final assessment = assessmentFromJson(jsonString);

import 'dart:convert';

List<Assessment> assessmentFromJson(String str) =>
    List<Assessment>.from(json.decode(str).map((x) => Assessment.fromJson(x)));

String assessmentToJson(List<Assessment> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Assessment {
  String assessmentCode;
  String assessmentDate;
  String assessmentId;
  int assessmentResult;
  String uniqueCode;
  String interviewResult;
  String membershipNumber;
  String name;
  String passFail;
  String servingGroup;
  String surname;

  Assessment({
    required this.assessmentCode,
    required this.assessmentDate,
    required this.assessmentId,
    required this.assessmentResult,
    required this.uniqueCode,
    required this.interviewResult,
    required this.membershipNumber,
    required this.name,
    required this.passFail,
    required this.servingGroup,
    required this.surname,
  });

  factory Assessment.fromJson(Map<String, dynamic> json) => Assessment(
    assessmentCode: json["assessment_code"],
    assessmentDate: json["assessment_date"],
    assessmentId: json["assessment_id"],
    assessmentResult: _parseAssessmentResult(json["assessment_result"]),
    uniqueCode: json["unique_code"],
    interviewResult: json["interview_result"],
    membershipNumber: json["membership_number"],
    name: json["name"],
    passFail: json["pass_fail"],
    servingGroup: json["serving_group"],
    surname: json["surname"],
  );

  static int _parseAssessmentResult(dynamic value) {
    if (value == null || value == "") return 0;
    if (value is int) return value;
    try {
      return int.parse(value.toString());
    } catch (e) {
      return 0; // Default to 0 if parsing fails
    }
  }

  Map<String, dynamic> toJson() => {
    "assessment_code": assessmentCode,
    "assessment_date": assessmentDate,
    "assessment_id": assessmentId,
    "assessment_result": assessmentResult,
    "unique_code": uniqueCode,
    "interview_result": interviewResult,
    "membership_number": membershipNumber,
    "name": name,
    "pass_fail": passFail,
    "serving_group": servingGroup,
    "surname": surname,
  };
}
