import 'dart:async';
import 'dart:developer';

import 'package:egtanem_application/core/constants/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';

class Telawah extends StatefulWidget {
  final String title;
  final List<String> surahs;
  final String serverUrl;

  const Telawah({
    super.key,
    required this.title,
    required this.surahs,
    required this.serverUrl,
  });

  @override
  TelawahState createState() => TelawahState();
}

class TelawahState extends State<Telawah> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentSurah;
  bool _isPlaying = false;

  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _requestNotificationPermission();

    _audioPlayer.durationStream.listen((d) {
      if (d != null && mounted) setState(() => _duration = d);
    });

    _audioPlayer.positionStream.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _audioPlayer.playerStateStream.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state.playing;
        });
        if (state.processingState == ProcessingState.completed) {
          _playNextSurah();
        }
      }
    });
  }

  Future<void> _requestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      await Permission.notification.request();
    }
    log('Notification permission: $status');
  }

  Future<void> _playPauseSurah(String surahNumber) async {
    log("Request to play/pause Surah: $surahNumber - Current Surah: $_currentSurah - Is Playing: $_isPlaying - Is Loading: $_isLoading");
    if (_isLoading) return;

    try {
      final url = '${widget.serverUrl}${surahNumber.padLeft(3, '0')}.mp3';
      
      // If same surah, just pause/resume
      if (_currentSurah == surahNumber) {
        if (_isPlaying) {
          await _audioPlayer.pause();
          setState(() {
            _isPlaying = false;
          });
        } else {
          await _audioPlayer.play();
          setState(() {
            _isPlaying = true;
          });
        }
        return; // Exit early for same surah
      }

      // Different surah - need to load new audio
      setState(() => _isLoading = true);
      log("Playing Surah $surahNumber from URL: $url");
      
      try {
        // CRITICAL FIX 1: Stop current audio before loading new one
        if (_audioPlayer.playing) {
          await _audioPlayer.stop();
          log("Stopped previous audio");
        }

        // CRITICAL FIX 2: Use unique ID for each MediaItem
        final mediaItem = MediaItem(
          id: 'surah_$surahNumber',
          album: widget.title,
          title: "سورة ${suraNames[int.parse(surahNumber) - 1]}",
          artist: widget.title,
          duration: Duration(minutes: 10), // Add estimated duration
          artUri: Uri.parse(
              "https://res.cloudinary.com/dzdzz2trg/image/upload/v1755727264/logo_f5kznh.png"),
          displayTitle: "سورة ${suraNames[int.parse(surahNumber) - 1]}",
          displaySubtitle: widget.title,
        );
        
        log('Creating MediaItem: ${mediaItem.title}');
        
        await _audioPlayer.setAudioSource(
          AudioSource.uri(
            Uri.parse(url),
            tag: mediaItem,
          ),
        );
        
        log('✓ Audio source set successfully');
        
        // Update state after successful load
        setState(() {
          _currentSurah = surahNumber;
          _isLoading = false;
        });
        
        // Start playing
        await _audioPlayer.load(); 
        await _audioPlayer.play();
        
        setState(() {
          _isPlaying = true;
        });
        
        // Debug: Check if MediaItem is set
        final currentItem = _audioPlayer.sequenceState.currentSource?.tag as MediaItem?;
        log('MediaItem set: ${currentItem?.title}');
        log('MediaItem ID: ${currentItem?.id}');
        
        log('✓ Audio started playing');
        log('Current position: ${_audioPlayer.position}');
        log('Duration: ${_audioPlayer.duration}');
        
      } catch (e) {
        log('✗ Audio error: $e');
        setState(() {
          _isLoading = false;
        });
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("فشل تشغيل السورة $surahNumber: $e")),
          );
        }
      }
      
    } catch (e) {
      log('✗ General error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("فشل تشغيل السورة $surahNumber")),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _playNextSurah() {
    if (_currentSurah == null) return;
    final idx = widget.surahs.indexOf("Surah $_currentSurah");
    if (idx >= 0 && idx < widget.surahs.length - 1) {
      final nextSurah = widget.surahs[idx + 1].split(" ")[1];
      _playPauseSurah(nextSurah);
    }
  }

  void _playPreviousSurah() {
    if (_currentSurah == null) return;
    final idx = widget.surahs.indexOf("Surah $_currentSurah");
    if (idx > 0) {
      final prevSurah = widget.surahs[idx - 1].split(" ")[1];
      _playPauseSurah(prevSurah);
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  static const List<String> suraNames = [
    "الفاتحة",
    "البقرة",
    "آل عمران",
    "النساء",
    "المائدة",
    "الأنعام",
    "الأعراف",
    "الأنفال",
    "التوبة",
    "يونس",
    "هود",
    "يوسف",
    "الرعد",
    "إبراهيم",
    "الحجر",
    "النحل",
    "الإسراء",
    "الكهف",
    "مريم",
    "طه",
    "الأنبياء",
    "الحج",
    "المؤمنون",
    "النور",
    "الفرقان",
    "الشعراء",
    "النمل",
    "القصص",
    "العنكبوت",
    "الروم",
    "لقمان",
    "السجدة",
    "الأحزاب",
    "سبأ",
    "فاطر",
    "يس",
    "الصافات",
    "ص",
    "الزمر",
    "غافر",
    "فصلت",
    "الشورى",
    "الزخرف",
    "الدخان",
    "الجاثية",
    "الأحقاف",
    "محمد",
    "الفتح",
    "الحجرات",
    "ق",
    "الذاريات",
    "الطور",
    "النجم",
    "القمر",
    "الرحمن",
    "الواقعة",
    "الحديد",
    "المجادلة",
    "الحشر",
    "الممتحنة",
    "الصف",
    "الجمعة",
    "المنافقون",
    "التغابن",
    "الطلاق",
    "التحريم",
    "الملك",
    "القلم",
    "الحاقة",
    "المعارج",
    "نوح",
    "الجن",
    "المزمل",
    "المدثر",
    "القيامة",
    "الإنسان",
    "المرسلات",
    "النبأ",
    "النازعات",
    "عبس",
    "التكوير",
    "الإنفطار",
    "المطففين",
    "الإنشقاق",
    "البروج",
    "الطارق",
    "الأعلى",
    "الغاشية",
    "الفجر",
    "البلد",
    "الشمس",
    "الليل",
    "الضحى",
    "الشرح",
    "التين",
    "العلق",
    "القدر",
    "البينة",
    "الزلزلة",
    "العاديات",
    "القارعة",
    "التكاثر",
    "العصر",
    "الهمزة",
    "الفيل",
    "قريش",
    "الماعون",
    "الكوثر",
    "الكافرون",
    "النصر",
    "المسد",
    "الإخلاص",
    "الفلق",
    "الناس"
  ];

  // Build the media control bar
  Widget buildMediaControlBar() {
    // CRITICAL FIX 3: Only show media control bar when actually playing
    if (!_isPlaying && _currentSurah == null) {
      return const SizedBox.shrink();
    }

    final surahIndex = int.tryParse(_currentSurah ?? '') ?? 1;
    final surahName = surahIndex > 0 && surahIndex <= suraNames.length
        ? suraNames[surahIndex - 1]
        : "Surah $_currentSurah";

    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(surahName, style: AppTextStyles.headingsH1),
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.skip_previous,
                  color: Colors.white,
                ),
                onPressed: _playPreviousSurah,
              ),
              IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white,
                ),
                onPressed: () {
                  if (_currentSurah != null) {
                    _playPauseSurah(_currentSurah!);
                  } else {
                    _playPauseSurah('1'); // Default to first Surah if none is playing
                  }
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.skip_next,
                  color: Colors.white,
                ),
                onPressed: _playNextSurah,
              ),
              Expanded(
                child: Slider(
                  activeColor: AppColors.primary0,
                  inactiveColor: Colors.grey,
                  min: 0.0,
                  max: _duration.inSeconds.toDouble(),
                  value: _position.inSeconds
                      .toDouble()
                      .clamp(0.0, _duration.inSeconds.toDouble()),
                  onChanged: (double value) async {
                    final position = Duration(seconds: value.toInt());
                    await _audioPlayer.seek(position);
                    if (!_isPlaying) {
                      await _audioPlayer.play();
                    }
                  },
                ),
              ),
              Text(
                '${formatDuration(_position)} / ${formatDuration(_duration)}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Widget _buildTrailingIcon(String surahNumber) {
    if (_isLoading && _currentSurah == surahNumber) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary0),
        ),
      );
    }

    if (_currentSurah == surahNumber && _isPlaying) {
      return const Icon(Icons.pause, color: AppColors.primary0);
    }

    return const Icon(Icons.play_arrow, color: AppColors.primary0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      backgroundColor: AppColors.primary1,
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
        toolbarHeight: 100.h,
        centerTitle: true,
        backgroundColor: AppColors.primary1,
        shadowColor: AppColors.primary1,
        foregroundColor: AppColors.primary1,
        title: Text(widget.title, style: AppTextStyles.headingsH4),
        leading: const SizedBox(width: 0.0),
        actions: [
          Row(
            children: [Constants.backButton(context)],
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main content (ListView)
            Directionality(
              textDirection: TextDirection.rtl,
              child: ListView.builder(
                itemCount: widget.surahs.length,
                padding: EdgeInsets.only(
                  bottom: (_isPlaying || _currentSurah != null)
                      ? 80.0
                      : 0.0, // Add padding if media control bar is visible
                ),
                itemBuilder: (context, index) {
                  final surahNumber = widget.surahs[index].split(' ')[1];
                  final surahIndex = int.tryParse(surahNumber) ?? 1;

                  // Ensure the surahIndex is within bounds
                  final surahName =
                      surahIndex > 0 && surahIndex <= suraNames.length
                          ? suraNames[surahIndex - 1]
                          : "Surah $surahNumber";

                  return Padding(
                    padding: EdgeInsets.only(
                        left: 0.03.sw,
                        right: 0.03.sw,
                        top: 0.01.sh,
                        bottom: 0.028.sh),
                    child: ListTile(
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(8)),
                      ),
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 0.055.sw),
                      tileColor: const Color(0XFF171715),
                      title: Text(surahName, style: AppTextStyles.headingsH4),
                      trailing: _buildTrailingIcon(surahNumber),
                      onTap: () {
                        _playPauseSurah(surahNumber);
                      },
                    ),
                  );
                },
              ),
            ),
            // Media control bar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: buildMediaControlBar(),
            ),
          ],
        ),
      ),
    );
  }
}