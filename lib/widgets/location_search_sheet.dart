import 'dart:async'; // Bắt buộc import thư viện này để dùng Timer
import 'package:flutter/material.dart';
import '../services/location_search_service.dart';

/// Bottom sheet widget để tìm kiếm địa điểm
/// Đã bổ sung Debounce để bảo vệ API Limit
class LocationSearchSheet extends StatefulWidget {
  final LocationSearchService locationSearchService;
  final Function(LocationResult) onLocationSelected;
  final VoidCallback onCurrentLocationSelected;

  const LocationSearchSheet({
    super.key,
    required this.locationSearchService,
    required this.onLocationSelected,
    required this.onCurrentLocationSelected,
  });

  @override
  State<LocationSearchSheet> createState() => _LocationSearchSheetState();
}

class _LocationSearchSheetState extends State<LocationSearchSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<LocationResult> _searchResults = [];
  bool _isSearching = false;
  String? _errorMessage;

  // Biến Timer để quản lý Debounce
  Timer? _debounce;

  @override
  void dispose() {
    // Rất quan trọng: Hủy timer khi widget bị tắt để tránh rò rỉ bộ nhớ
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  /// Hàm xử lý khi người dùng gõ phím
  void _onSearchChanged(String query) {
    // 1. Cập nhật UI nút xóa (X) ngay lập tức
    setState(() {});

    // 2. Nếu có timer cũ đang chạy (người dùng chưa dừng gõ), hủy nó đi
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // 3. Tạo timer mới, chờ 800ms mới thực sự gọi API
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    // Kiểm tra lại lần nữa cho chắc chắn
    if (query.isEmpty || query.length < 2) {
      if (mounted) {
        setState(() {
          _searchResults = [];
          _errorMessage = null;
          _isSearching = false;
        });
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    try {
      final results = await widget.locationSearchService.searchLocation(query);

      if (!mounted) return; // Kiểm tra widget còn tồn tại sau khi await không

      setState(() {
        _searchResults = results;
        _isSearching = false;
        if (results.isEmpty) {
          _errorMessage = "Không tìm thấy địa điểm nào";
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSearching = false;
        _errorMessage = "Lỗi kết nối. Vui lòng kiểm tra mạng.";
        _searchResults = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Thanh kéo
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),

                // Tiêu đề
                Row(
                  children: [
                    Icon(Icons.search, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    const Text(
                      'Tìm kiếm địa điểm',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search bar
                TextField(
                  controller: _searchController,
                  autofocus: true,
                  textInputAction:
                      TextInputAction.search, // Đổi icon bàn phím thành Search
                  decoration: InputDecoration(
                    hintText: 'Nhập tên thành phố, quốc gia...',
                    prefixIcon: const Icon(Icons.location_on),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _debounce?.cancel(); // Hủy search nếu bấm xóa
                              setState(() {
                                _searchResults = [];
                                _errorMessage = null;
                                _isSearching = false;
                              });
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: _onSearchChanged, // GỌI HÀM DEBOUNCE
                  onSubmitted: (value) {
                    // Cho phép người dùng nhấn Enter để tìm ngay
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _performSearch(value);
                  },
                ),
              ],
            ),
          ),

          // Nút "Vị trí hiện tại"
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.my_location, color: Colors.blue.shade700),
            ),
            title: const Text(
              'Vị trí hiện tại',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: const Text('Sử dụng GPS để xác định vị trí'),
            onTap: widget.onCurrentLocationSelected,
          ),

          const Divider(height: 1),

          // Kết quả tìm kiếm
          Expanded(
            child: _isSearching
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Đang tìm kiếm...'),
                      ],
                    ),
                  )
                : _errorMessage != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : _searchResults.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      // Tránh lỗi overflow khi bàn phím hiện
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.travel_explore,
                            size: 64,
                            color: Colors.grey.shade300,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Nhập tên địa điểm để tìm kiếm',
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ví dụ: Hà Nội, Tokyo, New York...',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    // Dùng separated để có đường kẻ giữa các item
                    padding: EdgeInsets.zero,
                    itemCount: _searchResults.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final location = _searchResults[index];
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.location_city,
                            color: Colors.grey,
                          ),
                        ),
                        title: Text(
                          location.shortName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          location.displayName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        onTap: () => widget.onLocationSelected(location),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
