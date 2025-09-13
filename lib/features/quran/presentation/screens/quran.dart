import 'package:egtanem_application/features/quran/data/models/qra2at_model.dart';
import 'package:egtanem_application/features/quran/presentation/widgets/surah_container.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../data/repositories/quran_repo.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../widgets/reciter_audio.dart';

class QuranSubCat extends StatelessWidget {
  final String title;final String? sura;
  final int? page;
  const QuranSubCat({super.key, required this.title,  this.sura,  this.page});


  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: AppColors.primary1,
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          toolbarHeight: 55.h,
          centerTitle: true,
          backgroundColor: AppColors.primary1,
          shadowColor: AppColors.primary1,
          foregroundColor: AppColors.primary1,
          title: Text(title, style: AppTextStyles.headingsH1),
          leading: const SizedBox(width: 0.0),
          actions: [
            Row(
              children: [BackButton()],
            ),
          ],
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorColor: AppColors.primary0,
            labelColor: Color(0xFFFAFAFA),
            unselectedLabelColor: Color(0xFF888888),
            splashFactory: NoSplash.splashFactory,
            labelStyle: AppTextStyles.headingsH4,
            tabs: [
              Tab(text: 'القراءة'),
              Tab(text: 'الاستماع'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SurahContainer(sura: sura, page: page,),
            buildListeningTab(),
          ],
        ),
      ),
    );
  }

  
  }

  Widget buildListeningTab() {
    return FutureBuilder<List<Reciter>>(
      future: fetchReciters(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildShimmerLoadingListening();
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          List<Reciter> reciters = snapshot.data ?? [];
          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 130.h),
            children: [
              SizedBox(height: 0.02.sh),
              buildQuranCardList(reciters),
            ],
          );
        }
      },
    );
  }

  Widget _buildShimmerLoadingListening() {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 150.h),
      itemCount: 15,
      itemBuilder: (_, index) => Shimmer.fromColors(
          baseColor: Colors.grey[800]!,
          highlightColor: Colors.grey[700]!,
          child: Card(
            color: AppColors.primary2,
            margin: EdgeInsets.symmetric(vertical: 8.h),
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 25.w, vertical: 0.005.sh),
            ),
          )),
    );
  }

  Widget buildQuranCardList(List<Reciter> reciters) {
    return Column(
      children: List.generate(
        reciters.length,
        (index) => Padding(
          padding: EdgeInsets.symmetric(vertical: 0.01.sh),
          child: ReciterSurahs(
            title: reciters[index].name,
            reciterId: reciters[index].id,
            serverUrl: reciters[index]
                .moshaf[0]
                .server, // Use the server from the desired moshaf
          ),
        ),
      ),
    );
  }
