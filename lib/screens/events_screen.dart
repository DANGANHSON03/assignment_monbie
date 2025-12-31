import 'package:assgnment_mobie/models/category.dart';
import 'package:flutter/material.dart';
import 'package:assgnment_mobie/models/event.dart';
import 'package:assgnment_mobie/services/api_service.dart';

class EventsScreen extends StatefulWidget {
  @override
  _EventsScreenState createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final List<Event> _events = [];
  List<Category> _categories = [];
  int? _selectedCategoryId;
  int _page = 1;
  final int _pageSize = 10;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchCategories();
    _fetchEvents();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !_isLoading) {
        _fetchEvents();
      }
    });
  }

  Future<void> _fetchCategories() async {
    try {
      final categories = await ApiService.getCategories();
      setState(() {
        _categories = categories;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _fetchEvents({bool refresh = false}) async {
    if (_isLoading || (!_hasMore && !refresh)) return;
    setState(() {
      _isLoading = true;
      if (refresh) {
        _page = 1;
        _events.clear();
        _hasMore = true;
      }
    });

    try {
      final newEvents = await ApiService.getEvents(_page, _pageSize, categoryId: _selectedCategoryId);
      setState(() {
        if (newEvents.length < _pageSize) {
          _hasMore = false;
        }
        _events.addAll(newEvents);
        _page++;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle error
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Events'),
      ),
      body: Column(
        children: [
          _buildCategoryFilter(),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _events.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _events.length) {
                  return Center(child: CircularProgressIndicator());
                }
                final event = _events[index];
                return ListTile(
                  title: Text(event.name),
                  subtitle: Text(event.description),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      padding: EdgeInsets.all(8.0),
      child: DropdownButton<int>(
        hint: Text('Filter by category'),
        value: _selectedCategoryId,
        onChanged: (int? newValue) {
          setState(() {
            _selectedCategoryId = newValue;
            _fetchEvents(refresh: true);
          });
        },
        items: _categories.map((Category category) {
          return DropdownMenuItem<int>(
            value: category.id,
            child: Text(category.name),
          );
        }).toList(),
      ),
    );
  }
}
