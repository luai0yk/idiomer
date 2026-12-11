import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

class AppIcons {
  AppIcons._();

  // Navigation
  static const content = Iconsax.book_1_copy;
  static const contentFilled = Iconsax.book_1;
  static const flashcards = Iconsax.additem_copy;
  static const flashcardsFilled = Iconsax.additem;
  static const home = Iconsax.home_2_copy;
  static const homeFilled = Iconsax.home_2;
  static const box = Iconsax.box_copy;
  static const category = Iconsax.element_3_copy;

  static IconData arrowBack(BuildContext context) {
    return Directionality.of(context) == TextDirection.rtl
        ? Iconsax.arrow_right_3_copy
        : Iconsax.arrow_left_2_copy;
  }

  static IconData arrowForward(BuildContext context) {
    return Directionality.of(context) == TextDirection.rtl
        ? Iconsax.arrow_left_2_copy
        : Iconsax.arrow_right_3_copy;
  }

  static const arrowDown = Iconsax.arrow_down_1_copy;

  // Actions
  static const add = Iconsax.add_copy;
  static const edit = Iconsax.edit_copy;
  static const delete = Iconsax.trash_copy;
  static const copy = Iconsax.copy_copy;
  static const tryAgain = Iconsax.refresh_copy;
  static const repeat = Iconsax.repeat_copy;
  static const share = Iconsax.share_copy;
  static const more = Iconsax.more_copy;
  static const close = Icons.close_rounded;
  static const clear = Iconsax.broom_copy;
  static const archive = Iconsax.archive_2_copy;

  // Search & Filter
  static const search = Iconsax.search_normal_1_copy;
  static const searchOff = Iconsax.search_status_copy;
  static const filter = Iconsax.filter_copy;
  static const sort = Iconsax.sort_copy;

  // Communication
  static const message = Iconsax.messages_1_copy;
  static const whatsapp = Iconsax.whatsapp_copy;

  // Date & Time
  static const calendar = Iconsax.calendar_copy;
  static const time = Iconsax.clock_copy;
  static const notes = Iconsax.note_2_copy;
  static const text = Iconsax.note_text_copy;

  // Rating & Feedback
  static const favorite = Iconsax.heart_copy;
  static const favoriteFilled = Iconsax.heart;
  static const star = Iconsax.star_copy;

  // Media & Files
  static const gallery = Iconsax.gallery_copy;
  static const imageNotSupported = Iconsax.gallery_slash_copy;
  static const file = Iconsax.document_text_copy;
  static const importBackup = Iconsax.import_copy;

  // Status
  static const check = Icons.check_rounded;
  static const checkSquare = Iconsax.tick_square_copy;
  static const checkCircle = Iconsax.tick_circle_copy;
  static const doneAll = Iconsax.task_copy;
  static const error = Iconsax.danger_copy;
  static const warning = Iconsax.warning_2_copy;
  static const info = Iconsax.info_circle_copy;
  static const help = Iconsax.message_question_copy;

  // Settings
  static const settings = Iconsax.setting_2_copy;
  static const brightness = Icons.brightness_4_outlined;
  static const sun = Iconsax.sun_1_copy;
  static const moon = Iconsax.moon_copy;
  static const translate = Iconsax.translate_copy;
  static const eye = Iconsax.eye_copy;
  static const eyeSlash = Iconsax.eye_slash_copy;
  static const auto = Iconsax.autobrightness_copy;

  // Misc
  static const notifications = Iconsax.notification_copy;
  static const chart = Iconsax.chart_square_copy;
  static const oneTwoThree = Icons.onetwothree_rounded;
  static const globe = Iconsax.global_copy;
  static const receipt = Iconsax.receipt_2_1_copy;
  static const quoteUp = Iconsax.quote_up;
  static const quoteDown = Iconsax.quote_down;
  static const shuffle = Iconsax.shuffle_copy;
  static const volume = Iconsax.volume_high_copy;
  static const voice = Iconsax.microphone_2_copy;
  static const play = Iconsax.play_copy;
  static const stop = Iconsax.stop;
  static const speed = Iconsax.speedometer_copy;
  static const code = Iconsax.code_circle_copy;
}
