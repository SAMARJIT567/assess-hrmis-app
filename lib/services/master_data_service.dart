import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:gmda_hr/models/models.dart';
import 'package:gmda_hr/services/services.dart';

class MasterDataService {
  static Future<MasterDataModel> fetchMasterData() async {
    try {
      final response = await ApiBaseHelper.get(
        '${dotenv.env['AUTH_APP']}${dotenv.env['FETCH_MASTER_DATA']}',
      );

      if (response.statusCode == 200) {
        return MasterDataModel.fromJson(response.data);
      } else {
        throw Exception('Failed to fetch master data');
      }
    } catch (e) {
      throw Exception('Error fetching master data: $e');
    }
  }
}
