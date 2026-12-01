import 'package:church_app/core/constants/app_constants.dart';
import 'package:church_app/core/utils/api_image_url.dart';
import 'package:church_app/features/optional_module/models/optional_module_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = AppConstants.baseUrl.replaceAll(RegExp(r'/+$'), '');

  test('rebases stored absolute stock URLs onto the API host', () {
    expect(
      resolveApiImageUrl('http://127.0.0.1:5000/uploads/stock/a.jpg'),
      '$base/uploads/stock/a.jpg',
    );
  });

  test('maps a stock storage key to /uploads instead of /images', () {
    expect(resolveApiImageUrl('stock/a.jpg'), '$base/uploads/stock/a.jpg');
    expect(resolveApiImageUrl('/uploads/stock/a.jpg'), '$base/uploads/stock/a.jpg');
  });

  test('empty and missing stock images resolve to null', () {
    expect(resolveApiImageUrl(null), isNull);
    expect(resolveApiImageUrl('  '), isNull);
  });

  test('stock dto without an image does not invent a url', () {
    const item = StockItemDto(id: 1, name: 'Chairs', amount: 0);
    expect(item.displayImageUrl, isNull);
  });

  test('stock dto falls back to the storage key', () {
    const item = StockItemDto(
      id: 2,
      name: 'Bibles',
      amount: 3,
      imageFileName: 'stock/bible.jpg',
    );
    expect(item.displayImageUrl, 'stock/bible.jpg');
    expect(resolveApiImageUrl(item.displayImageUrl), '$base/uploads/stock/bible.jpg');
  });
}
