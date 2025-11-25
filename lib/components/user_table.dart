import 'dart:io';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'app_theme.dart'; 

class UserTable extends StatelessWidget {
  final List<UserModel> users;

  const UserTable({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 12.0, left: 8),
            child: Text(
              "User List",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textBlack,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Divider(color: Colors.grey[300], thickness: 1),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 48,
              dataRowMinHeight: 60, // Tăng khoảng cách dòng tối thiểu
              dataRowMaxHeight: 72, // Tăng khoảng cách dòng tối đa
              headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
              columnSpacing: 32,
              columns: const [
                DataColumn(
                  label: Text('Photo', style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text('Email', style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text('Username', style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.bold)),
                ),
                DataColumn(
                  label: Text('Role', style: TextStyle(color: AppColors.textBlack, fontWeight: FontWeight.bold)),
                ),
              ],
              rows: users.map((user) {
                return DataRow(
                  cells: [
                    DataCell(
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppColors.backgroundGradient,
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white,
                          backgroundImage: (user.imageStr != null && user.imageStr!.isNotEmpty)
                              ? (user.imageStr!.startsWith('http')
                                  ? NetworkImage(user.imageStr!)
                                  : FileImage(File(user.imageStr!)) as ImageProvider)
                              : null,
                          child: (user.imageStr == null || user.imageStr!.isEmpty)
                              ? const Icon(Icons.person, color: Colors.blue, size: 24)
                              : null,
                        ),
                      ),
                    ),
                    DataCell(Text(
                      user.email,
                      style: const TextStyle(color: AppColors.textBlack, fontSize: 15),
                    )),
                    DataCell(Text(
                      user.username,
                      style: const TextStyle(color: AppColors.textBlack, fontSize: 15),
                    )),
                    DataCell(Text(
                      user.role,
                      style: const TextStyle(color: AppColors.textBlack, fontSize: 15),
                    )),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}