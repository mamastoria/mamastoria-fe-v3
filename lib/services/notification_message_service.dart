import 'dart:convert';

/// Service untuk menghasilkan pesan notifikasi yang terlokalisasi
/// Karena notifikasi dibuat di provider/backend tanpa BuildContext,
/// kita perlu cara untuk mengakses localization
class NotificationMessageService {
  /// Generate localized comment notification title
  static String getCommentTitle({
    required String userName,
    required String comicTitle,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return '$userName commented on comic $comicTitle';
    }
    return '$userName mengomentari comic $comicTitle';
  }

  /// Generate localized first like notification
  static Map<String, String> getFirstLikeNotification({
    required String comicTitle,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'First like! Someone liked your comic',
        'message': 'Great, $comicTitle is liked by 1 person',
      };
    }
    return {
      'title': 'Pecah telor, ada yang menyukai comic mu',
      'message': 'Hebat, $comicTitle disukai 1 orang',
    };
  }

  /// Generate localized milestone like notification
  static Map<String, String> getLikeMilestoneNotification({
    required String comicTitle,
    required int count,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'Awesome, comic $comicTitle has many fans',
        'message': 'Great, $comicTitle is liked by $count people',
      };
    }
    return {
      'title': 'Keren, comic $comicTitle banyak penggemarnya',
      'message': 'Hebat, $comicTitle di sukai $count orang',
    };
  }

  /// Generate localized share notification
  static Map<String, String> getShareNotification({
    required String userName,
    required String comicTitle,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'Cool, someone shared your comic',
        'message': '$userName shared comic $comicTitle',
      };
    }
    return {
      'title': 'Keren, ada yang membagikan comic mu',
      'message': '$userName membagikan comic $comicTitle',
    };
  }

  /// Generate localized commission notification
  static Map<String, String> getCommissionNotification({
    required String type,
    String locale = 'id',
  }) {
    final title = locale == 'en' ? 'Commission Received' : 'Komisi Masuk';
    
    String message;
    switch (type) {
      case 'download':
        message = locale == 'en'
            ? 'Someone downloaded your comic video. Yay you got commission!'
            : 'Seseorang mendownload video komikmu. Yeay dapat komisi!';
        break;
      case 'cetak':
        message = locale == 'en'
            ? 'Someone printed HD comic from your work. Congratulations!'
            : 'Seseorang mencetak komik HD dari karyamu. Selamat!';
        break;
      case 'read':
        message = locale == 'en'
            ? 'Someone read/played your comic (via Service). Yay!'
            : 'Seseorang membaca/memutar komikmu (via Layanan). Yeay!';
        break;
      default:
        message = locale == 'en'
            ? 'Someone downloaded your comic PDF. Hooray!'
            : 'Seseorang mendownload PDF komikmu. Hore!';
    }

    return {
      'title': title,
      'message': message,
    };
  }

  /// Generate localized success/draft notification (e.g. comic processing done)
  static Map<String, String> getSuccessNotification({
    required String comicTitle,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'Comic Ready!',
        'message': 'Your comic "$comicTitle" has finished processing.',
      };
    }
    return {
      'title': 'Komik Selesai!',
      'message': 'Komikmu "$comicTitle" telah selesai diproses.',
    };
  }

  /// Generate localized follow notification
  static Map<String, String> getFollowNotification({
    required String followerName,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'New Follower',
        'message': '$followerName started following you.',
      };
    }
    return {
      'title': 'Pengikut Baru',
      'message': '$followerName mulai mengikuti Anda.',
    };
  }

  /// Generate localized first read notification
  static Map<String, String> getFirstReadNotification({
    required String comicTitle,
    required String readerName,
    String locale = 'id',
  }) {
    if (locale == 'en') {
      return {
        'title': 'First Milestone! Your comic has a reader',
        'message': '$readerName is the first reader of your comic "$comicTitle"',
      };
    }
    return {
      'title': 'Pecah telur, komik mu ada yang membaca',
      'message': '$readerName adalah pembaca komik "$comicTitle" pertama',
    };
  }

  /// Centralized mapping of notification status to localized content
  static Map<String, String>? getLocalizedContent(
    String? type,
    dynamic data, // This will be the NotificationData object or its JSON
    String locale, {
    String? rawTitle,
    String? rawBody,
  }) {
    // Normalize locale to 2-letter code for easier matching
    final String langCode = locale.toLowerCase().split('_').first.split('-').first;
    final bool isEn = langCode == 'en';

    // Attempt to extract common fields
    String? comicTitle;
    String? userName;
    int? count;
    String? subType;

    Map? dataMap;
    if (data is Map) {
      dataMap = data;
    } else if (data is String && data.isNotEmpty) {
      try {
        dataMap = Map<String, dynamic>.from(jsonDecode(data));
      } catch (_) {}
    }

    if (dataMap != null) {
      comicTitle = dataMap['comic_title'] ?? dataMap['title'] ?? dataMap['komik_title'];
      userName = dataMap['user_name'] ?? dataMap['name'] ?? dataMap['reader_name'] ?? dataMap['follower_name'];
      count = dataMap['count'];
      subType = dataMap['type'] ?? dataMap['status'] ?? dataMap['sub_type'];
    }

    // Normalize type and subType for easier matching
    final normalizedType = (type ?? dataMap?['type'] ?? dataMap?['status'] ?? '').toString().toLowerCase();
    final normalizedSubType = (subType ?? '').toString().toLowerCase();

    // Mapping logic
    switch (normalizedType) {
      case 'comment':
      case 'new_comment':
      case 'newcomment':
        return {
          'title': getCommentTitle(
            userName: userName ?? (isEn ? 'Someone' : 'Seseorang'),
            comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
            locale: langCode,
          ),
          'message': isEn ? 'Check it out now!' : 'Lihat sekarang!',
        };

      case 'like':
      case 'engagement':
      case 'engagement_read':
      case 'read':
        // Distinguish between read and like if subType is available
        if (normalizedSubType.contains('read') || 
            normalizedSubType.contains('baca') || 
            normalizedType.contains('read') ||
            (dataMap != null && dataMap.toString().toLowerCase().contains('baca'))) {
          return getFirstReadNotification(
            comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
            readerName: userName ?? (isEn ? 'Someone' : 'Mama'),
            locale: langCode,
          );
        }
        
        if (count != null && count > 1) {
          return getLikeMilestoneNotification(
            comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
            count: count,
            locale: langCode,
          );
        }
        return getFirstLikeNotification(
          comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
          locale: langCode,
        );

      case 'milestonelikes':
        return getLikeMilestoneNotification(
          comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
          count: count ?? 10,
          locale: langCode,
        );

      case 'share':
        return getShareNotification(
          userName: userName ?? (isEn ? 'Someone' : 'Seseorang'),
          comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
          locale: langCode,
        );

      case 'commission':
      case 'earning':
        return getCommissionNotification(
          type: subType ?? 'download',
          locale: langCode,
        );

      case 'success':
      case 'recommendation':
        return getSuccessNotification(
          comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
          locale: langCode,
        );

      case 'follow':
        return getFollowNotification(
          followerName: userName ?? (isEn ? 'Someone' : 'Seseorang'),
          locale: langCode,
        );
      
      case 'download':
        return {
          'title': isEn ? 'Download Complete' : 'Unduhan Selesai',
          'message': isEn ? 'Your file is ready' : 'File Anda sudah siap',
        };

      default:
        // Final attempt: check if data or title/body contains keywords
        final rawDataStr = dataMap?.toString().toLowerCase() ?? '';
        final rawType = (type ?? '').toLowerCase();
        final searchSource = '$rawDataStr ${rawTitle ?? ''} ${rawBody ?? ''}'.toLowerCase();
        
        if (searchSource.contains('baca') || 
            searchSource.contains('read') || 
            searchSource.contains('telur') || 
            rawType.contains('read')) {
           return getFirstReadNotification(
            comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
            readerName: userName ?? (isEn ? 'Someone' : 'Mama'),
            locale: langCode,
          );
        }

        if (searchSource.contains('like') || searchSource.contains('suka') || rawType.contains('like')) {
          return getFirstLikeNotification(
            comicTitle: comicTitle ?? (isEn ? 'Comic' : 'Komik'),
            locale: langCode,
          );
        }
        
        return null; // Fallback to server text
    }
  }

  /// Get user's preferred locale from profile or system
  /// This should be called from a provider that has access to user profile
  static String getUserLocale(String? userLanguage) {
    if (userLanguage == null) return 'id';
    return userLanguage.toLowerCase().startsWith('en') ? 'en' : 'id';
  }
}
