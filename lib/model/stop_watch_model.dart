class StopWatchModel {
  bool? success;
  String? message;
  Data? data;

  StopWatchModel({this.success, this.message, this.data});

  factory StopWatchModel.fromJson(Map<String, dynamic> json) {
    return StopWatchModel(
      success: json['success'],
      message: json['message'],
      data: json['data'] != null ? Data.fromJson(json['data']) : null,
    );
  }
}

class Data {
  String? id;
  String? createdAt;
  String? updatedAt;
  String? url;
  bool? isRender;

  Data({this.id, this.createdAt, this.updatedAt, this.url, this.isRender});

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json['id']?.toString(),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      url: json['url'],
      isRender: json['is_render'],
    );
  }
}