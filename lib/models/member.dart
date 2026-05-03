// To parse this JSON data, do
//
//     final member = memberFromJson(jsonString);

import 'dart:convert';

List<Member> memberFromJson(String str) =>
    List<Member>.from(json.decode(str).map((x) => Member.fromJson(x)));

String memberToJson(List<Member> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Member {
  String assessmentCode;
  String assessmentDate;
  String birthOfDate;
  String branch;
  String cellNumber;
  String countryOfAttendance;
  String gender;
  int id;
  String name;
  String province;
  String servingGroup;
  String surname;
  String trshMembershipNumber;
  String yearOfArrival;

  Member({
    required this.assessmentCode,
    required this.assessmentDate,
    required this.birthOfDate,
    required this.branch,
    required this.cellNumber,
    required this.countryOfAttendance,
    required this.gender,
    required this.id,
    required this.name,
    required this.province,
    required this.servingGroup,
    required this.surname,
    required this.trshMembershipNumber,
    required this.yearOfArrival,
  });

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    assessmentCode: json["assessment_code"],
    assessmentDate: json["assessment_date"],
    birthOfDate: json["birth_of_date"],
    branch: json["branch"],
    cellNumber: json["cell_number"],
    countryOfAttendance: json["country_of_attendance"],
    gender: json["gender"],
    id: json["id"],
    name: json["name"],
    province: json["province"],
    servingGroup: json["serving_group"],
    surname: json["surname"],
    trshMembershipNumber: json["trsh_membership_number"],
    yearOfArrival: json["year_of_arrival"],
  );

  Map<String, dynamic> toJson() => {
    "assessment_code": assessmentCode,
    "assessment_date":assessmentDate,
    "birth_of_date": birthOfDate,
    "branch": branch,
    "cell_number": cellNumber,
    "country_of_attendance": countryOfAttendance,
    "gender": gender,
    "id": id,
    "name": name,
    "province": province,
    "serving_group": servingGroup,
    "surname": surname,
    "trsh_membership_number": trshMembershipNumber,
    "year_of_arrival": yearOfArrival,
  };
}
