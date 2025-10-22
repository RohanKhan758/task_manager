import 'package:flutter/material.dart';
import 'package:task_manager/data/models/task_status_count_model.dart';
import 'package:task_manager/data/services/api_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/screens/add_new_task_screen.dart';
import 'package:task_manager/ui/widgets/centered_progress_indicator.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';

import '../widgets/task_card.dart';
import '../widgets/task_count_by_status_card.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});

  static const String name = '/new-task';

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {

  bool _getAllTaskStatusCountInProgress = false;

  List<TaskStatusCountModel> _taskStatusCountList = [];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _getAllTaskStatusCount();
  }

  Future<void> _getAllTaskStatusCount() async {
    _getAllTaskStatusCountInProgress = true;
    setState(() {

    });

    final ApiResponse response = await ApiCaller.getRequest(url: Urls.listTaskUrl);

    if (response.isSuccess){
      List<TaskStatusCountModel> list = [];
      for (Map <String, dynamic> jsonData in response.responseData['data']){
        list.add(TaskStatusCountModel.fromJson(jsonData));
      }
      _taskStatusCountList = list;
    }else{
      showSnackBarMessage(context, response.errorMessage!);
    }

    _getAllTaskStatusCountInProgress = false;
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 16),
            SizedBox(
              height: 90,
              child: Visibility(
                visible: _getAllTaskStatusCountInProgress == false,
                replacement: CenteredProgressIndicator(),
                child: ListView.separated(
                  itemCount: _taskStatusCountList.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    return TaskCountByStatusCard(title: _taskStatusCountList[index].status, count: _taskStatusCountList[index].count);
                  },
                  separatorBuilder: (_, __) => const SizedBox(width: 4),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                itemCount: 10,
                itemBuilder: (context, index) => const TaskCard(),
                separatorBuilder: (_, __) => const SizedBox(height: 8),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onTapAddNewTaskButton,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _onTapAddNewTaskButton() {
    // use named route for consistency
    Navigator.pushNamed(context, AddNewTaskScreen.name);
  }
}
