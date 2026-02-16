import 'dart:convert';

OutletData outletDataFromJson(String str) =>
    OutletData.fromJson(json.decode(str));

String outletDataToJson(OutletData data) => json.encode(data.toJson());

class OutletData {
  String message;
  List<Map<String, String?>> outletList;

  OutletData({
    required this.message,
    required this.outletList,
  });

  factory OutletData.fromJson(Map<String, dynamic> json) => OutletData(
        message: json["message"],
        outletList: List<Map<String, String?>>.from(json["outlet_list"].map(
            (x) => Map.from(x).map((k, v) => MapEntry<String, String?>(k, v)))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "outlet_list": List<dynamic>.from(outletList.map(
            (x) => Map.from(x).map((k, v) => MapEntry<String, dynamic>(k, v)))),
      };
}
