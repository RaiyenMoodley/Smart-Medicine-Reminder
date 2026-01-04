import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/schedule_provider.dart';

class ScheduleListScreen extends StatelessWidget {
  const ScheduleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ScheduleProvider>(
      builder: (context, scheduleProvider, _) {
        if (scheduleProvider.isLoading && scheduleProvider.schedules.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (scheduleProvider.schedules.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 64,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'No schedules created yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => scheduleProvider.loadSchedules(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: scheduleProvider.schedules.length,
            itemBuilder: (context, index) {
              final schedule = scheduleProvider.schedules[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: schedule.isActive
                        ? Colors.green
                        : Colors.grey,
                    child: Icon(
                      schedule.isActive ? Icons.check : Icons.pause,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    schedule.medicine.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${schedule.dosage} - ${schedule.frequencyPerDay}x/day'),
                      Text(
                        'Times: ${schedule.reminderTimes.join(", ")}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: Switch(
                    value: schedule.isActive,
                    onChanged: (value) async {
                      await scheduleProvider.updateSchedule(schedule.id, {
                        'is_active': value,
                      });
                    },
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

