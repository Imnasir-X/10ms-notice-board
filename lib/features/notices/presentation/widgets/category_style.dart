import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../domain/notice_category.dart';

/// Each category has its own icon and its own tone of the brief's palette,
/// so it can be told apart at a glance without a new colour.
extension NoticeCategoryStyle on NoticeCategory {
  IconData get icon => switch (this) {
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.exams => Icons.quiz_outlined,
    NoticeCategory.general => Icons.campaign_outlined,
  };

  CategoryTone toneIn(NoticeColors colors) => switch (this) {
    NoticeCategory.classes => colors.classesTone,
    NoticeCategory.exams => colors.examsTone,
    NoticeCategory.general => colors.generalTone,
  };

  String get label => 'category.$name'.tr();
}
