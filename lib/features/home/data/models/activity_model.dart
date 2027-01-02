import '../../domain/entities/activity.dart';

class ActivityModel extends Activity {
  ActivityModel.fromJson(Map<String, dynamic> json)
    : super(
        id: json['id'] as String,
        isSeller: json['kind'] == 'seller',
        title: json['title'] as String,
        description: json['description'] as String,
        isDone: json['status'] == 'completed',
        imageUrl: json['image_url'] as String?,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      );
}
