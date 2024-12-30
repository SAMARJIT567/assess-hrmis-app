import 'package:gmda_hr/models/master_data_model.dart';
import 'package:gmda_hr/services/base_api_client.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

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
