// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:nazar_e_alam/controller/bookmark_controller.dart';
import 'package:nazar_e_alam/controller/localization_controller.dart';
import 'package:nazar_e_alam/controller/offline_quran_controller.dart';
import 'package:nazar_e_alam/data/model/response/bookmark_model.dart';
import 'package:nazar_e_alam/util/images.dart';
import 'package:nazar_e_alam/view/base/custom_snackbar.dart';
import 'package:nazar_e_alam/view/base/modern/modern_components.dart';
import 'package:nazar_e_alam/view/base/modern/modern_quran.dart';

class OfflineArabicQuranAutoDetectScreen extends StatelessWidget {
  final int? pageNumber;
  final bool flash;
  final double align;
  final String? highlightedWord;
  const OfflineArabicQuranAutoDetectScreen({
    super.key,
    this.pageNumber,
    this.flash = false,
    this.align = 0,
    this.highlightedWord,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OfflineQuranController>(
      builder: (controller) {
        final data = controller.suraDetailsApiData?.data;
        final pages = data?.chapterInfo;
        if (controller.isSurahDetailsLoading.value ||
            pages == null ||
            pages.isEmpty) {
          return const ModernLoader();
        }

        final chapter = data!.chapter!;
        return QuranPageList(
          surahId: chapter.id ?? 0,
          surahName: chapter.translatedName.toString(),
          pageCount: pages.length,
          pages: pages,
          initialPage: pageNumber ?? 0,
          flash: flash,
          initialAlign: align,
          online: false,
          pageBuilder: (context, index) => QuranPaperPage(
            text: pages[index].pageArabicAyah ?? '',
            pageNumber: pages[index].pageNumber.toString(),
                highlight: highlightedWord ?? '',
            action: _bookmarkButton(context, controller, index),
          ),
        );
      },
    );
  }

  Widget _bookmarkButton(
    BuildContext context,
    OfflineQuranController controller,
    int index,
  ) {
    return GetBuilder<BookMarkController>(
      builder: (bookmarks) {
        final data = controller.suraDetailsApiData!.data!;
        final page = data.chapterInfo![index];
        final id = int.parse('${data.chapter!.id}00000${page.pageKey ?? "0"}');
        final saved = bookmarks.bookMarks.any((bookmark) => bookmark.id == id);
        final primary = Theme.of(context).primaryColor;

        if (saved) {
          return IconButton(
            onPressed: () => showCustomSnackBar(
              'already_added_in_your_bookmark'.tr,
              isError: true,
            ),
            icon: Icon(Icons.check_circle_outline, color: primary),
          );
        }

        return IconButton(
          onPressed: () {
            final arabicLocale =
                Get.find<LocalizationController>().locale.languageCode == 'ar';
            bookmarks.insertBookMark(
              BookMark(
                id: id,
                suraName: arabicLocale
                    ? data.chapter!.arabicName.toString()
                    : data.chapter!.translatedName.toString(),
                serialNumber: data.chapter!.id.toString(),
                versesNumber: '',
                arabicName: page.pageArabicAyah.toString(),
                translatedName: '',
                pageKey: page.pageKey.toString(),
                pageNumber: page.pageNumber.toString(),
              ),
            );
          },
          icon: SvgPicture.asset(
            Images.Icon_Bookmark,
            height: 28,
            color: primary,
          ),
        );
      },
    );
  }
}
