import 'package:ahv_data_center_ui/components/inst_table.dart';
import 'package:ahv_data_center_ui/components/king_table.dart';
import 'package:ahv_data_center_ui/components/members_table.dart';
import 'package:ahv_data_center_ui/models/assessment.dart';
import 'package:ahv_data_center_ui/models/member.dart';
import 'package:ahv_data_center_ui/services/remote_services,.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Member> allMembers = [];
  List<Assessment> allAssessments = [];
  int totalRecords = 0;
  int totalAssessRecords = 0;
  bool isLoaded = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      var response = await RemoteServices().getMembers(page: 1);
      var assessResponse = await RemoteServices().getAssessments(page: 1);

      if (response != null && assessResponse != null) {
        setState(() {
          final List<dynamic> dataList = response['data'];
          totalRecords = response['total'];
          allMembers = dataList.map((json) => Member.fromJson(json)).toList();

          final List<dynamic> dataList2 = assessResponse['data'];
          totalAssessRecords = assessResponse['total'];
          allAssessments = dataList2
              .map((json) => Assessment.fromJson(json))
              .toList();

          isLoaded = true;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load data: $e';
        isLoaded = true;
      });
      _showErrorSnackbar(_errorMessage!);
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.blueAccent,
          leading: IconButton(
            onPressed: () {
              Navigator.popAndPushNamed(context, '/');
            },
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back to Home',
          ),
          title: const Text(
            'Data Management',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Container(
              color: Colors.blueAccent,
              child: TabBar(
                isScrollable: true,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(icon: Icon(Icons.people), text: "Members"),
                  Tab(
                    icon: Icon(Icons.assessment),
                    text: "Institution Assessment",
                  ),
                  Tab(icon: Icon(Icons.star), text: "Kingdom Assessment"),
                ],
              ),
            ),
          ),
        ),
        body: !isLoaded
            ? _buildLoadingState()
            : _errorMessage != null
            ? _buildErrorState()
            : _buildTabContent(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent),
          ),
          const SizedBox(height: 16),
          const Text(
            'Loading data...',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text(
            'Oops! Something went wrong',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red.shade700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Unknown error',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () {
              setState(() {
                isLoaded = false;
                _errorMessage = null;
              });
              _loadInitialData();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return TabBarView(
      children: [
        // Members Tab
        _buildTabWrapper(
          child: MembersTable(
            initialData: allMembers,
            totalRecords: totalRecords,
          ),
        ),

        // Institution Assessment Tab
        _buildTabWrapper(child: InstTable()),

        // Kingdom Assessment Tab
        _buildTabWrapper(
          child: KingTable(
            initialData: allAssessments,
            totalRecords: totalAssessRecords,
          ),
        ),
      ],
    );
  }

  Widget _buildTabWrapper({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue.shade50, Colors.white],
        ),
      ),
      child: child,
    );
  }
}
