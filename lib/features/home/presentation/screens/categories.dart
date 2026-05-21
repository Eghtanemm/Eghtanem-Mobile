import 'package:egtanem_application/core/constants/constant.dart';
import 'package:egtanem_application/core/theme/app_images.dart';
import 'package:egtanem_application/core/theme/app_text_styles.dart';
import 'package:egtanem_application/core/utilities/shred_pref.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/categories_card.dart';
import '../../../azkar/presentation/screens/azkar_page.dart';
import '../../../categories/prophets_stories.dart';
import '../../../tafseer/data/tafseer.dart';
import '../../../hadith/presentation/screens/hadith_page.dart';
import '../../../categories/prophetic_biography.dart';
import '../../../quran/presentation/screens/quran.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary1,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.primary1,
            expandedHeight: 180.h,
            pinned: true,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'اغتنم وقتك',
                style: AppTextStyles.white22sbold.copyWith(
                  color: Colors.white,
                  shadows: [
                    const Shadow(
                      color: Colors.black87,
                      blurRadius: 10,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
              centerTitle: true,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    AppImages.islamicBg,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.4, 1.0],
                        colors: [
                          Colors.transparent,
                          AppColors.primary1,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  SizedBox(
                    height: 180.h,
                    child: CustomCard(
                      imagePath: AppImages.quranImage,
                      cardName: 'قرآن كريم',
                      onTap: () async {
                        var sura = await SharedPrefHelper.getString(Constants.sura);
                        var page = await SharedPrefHelper.getInt(Constants.page);

                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => QuranSubCat(
                                title: 'قرآن كريم',
                                sura: sura,
                                page: page,
                              ),
                            ),
                          );
                        });
                      },
                    ),
                  ),
                  SizedBox(height: 16.h),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16.w,
                    mainAxisSpacing: 16.h,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.85,
                    children: [
                      CustomCard(
                        imagePath: AppImages.hadithImage,
                        cardName: 'أحاديث',
                        pageBuilder: () => const HadithPage(),
                      ),
                      CustomCard(
                        imagePath: AppImages.azkarImage,
                        cardName: 'الأدعية والأذكار',
                        pageBuilder: () => const AzkarPage(),
                      ),
                      CustomCard(
                        imagePath: AppImages.tafseerImage,
                        cardName: 'التفسير',
                        pageBuilder: () => const Tafseer(),
                      ),
                      CustomCard(
                        imagePath: AppImages.propheticBiographyImage,
                        cardName: 'السيرة النبوية',
                        pageBuilder: () => const PropheticBiography(),
                      ),
                      CustomCard(
                        imagePath: AppImages.prophetStoriesImage,
                        cardName: 'قصص الانبياء',
                        pageBuilder: () => const ProphetsStories(),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
