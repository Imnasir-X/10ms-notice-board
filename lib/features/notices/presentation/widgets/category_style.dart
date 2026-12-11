import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/notice_category.dart';

extension NoticeCategoryStyle on NoticeCategory {
  IconData get icon => switch (this) {
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };

  String get label => 'category.$name'.tr();
}
