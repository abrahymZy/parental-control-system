import 'package:final_project/Login.dart';
import 'package:final_project/Models/degrees.dart';
import 'package:final_project/Models/student.dart';
import 'package:final_project/attendance/precent_stus_1.dart';
import 'package:final_project/attendance/precent_stus_2.dart';
import 'package:final_project/degrees/add_dgree.dart';
import 'package:final_project/degrees/edit_dgree.dart';
import 'package:final_project/degrees/show_dgree.dart';
import 'package:final_project/degrees/show_dgree_mngr.dart';
import 'package:final_project/degrees/show_stu_dgree.dart';
import 'package:final_project/display/show_classes.dart';
import 'package:final_project/display/show_saff.dart';
import 'package:final_project/display/show_stu.dart';
import 'package:final_project/home/Home.dart';
import 'package:final_project/home/Home_stu.dart';
import 'package:final_project/home/Home_teach.dart';
import 'package:final_project/home/change_password.dart';
import 'package:final_project/homework/send_homework.dart';
import 'package:final_project/homework/show_homework.dart';
import 'package:final_project/lesson/send_lessons.dart';
import 'package:final_project/lesson/show_lesson.dart';
import 'package:final_project/notification/send_sng_1.dart';
import 'package:final_project/notification/show_sng.dart';
import 'package:final_project/home/chat_list_page.dart';
import 'package:final_project/home/chat_page.dart';
import 'package:flutter/material.dart';

import '../Models/user.dart';

class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case '/':
        return _buildRoute(const LoginPage());
      case 'Home':
        return _buildRoute(const Home());
      case 'Home_teach':
        return _buildRoute(const Home_teach());
      case 'Home_stu':
        return _buildRoute(const Home_stu());
      case 'ShowStu':
        return _buildRoute(const ShowStu());
      case 'ShowStaff':
        return _buildRoute(const ShowStaff());
      case 'ShowClasses':
        return _buildRoute(const ShowClasses());
      case 'precent_stus_2':
        return _buildRoute(const PrecentStus2());
      case 'send_sng_1':
        return _buildRoute(SendSng1());
      case 'Send_lesson':
        if (args is Map<String, dynamic>) {
          return _buildRoute(SendLesson(
            classId: args['classId'],
            className: args['className'],
            groupName: args['groupName'],
          ));
        }
        return _buildRoute(const SendLesson());
      case 'Send_homework':
        if (args is Map<String, dynamic>) {
          return _buildRoute(SendHomeWork1(
            classId: args['classId'],
            className: args['className'],
            groupName: args['groupName'],
          ));
        }
        return _buildRoute(const SendHomeWork1());
      case 'show_stu_dgree':
        if (args is int) {
          return _buildRoute(ShowStuDgree(classId: args));
        }
        return _buildRoute(const ShowStuDgree());
      case 'Add_dgree':
        if (args is Student) {
          return _buildRoute(AddDgree(stu: args));
        }
        return _buildRoute(const LoginPage());
      case 'Show_dgree':
        if (args is int) {
          return _buildRoute(ShowDgree(studentId: args));
        }
        return _buildRoute(const ShowDgree());
      case 'show_dgree_mngr':
        if (args is Degrees) {
          return _buildRoute(ShowDgreeMngr(degreesData: args));
        }
        return _buildRoute(const LoginPage());
      case 'edit_dgree':
        if (args is Degrees) {
          return _buildRoute(EditDegree(degree: args));
        }
        return _buildRoute(const LoginPage());
      case 'precent_stus_1':
        if (args is int) {
          return _buildRoute(precent_stus_1(studentId: args));
        }
        return _buildRoute(const LoginPage());
      case 'Show_lesson':
        return _buildRoute(const ShowLesson());
      case 'Show_homework':
        return _buildRoute(const Show_homework());
      case 'show_sng':
        return _buildRoute(const ShowSng());
      case 'change_password':
        return _buildRoute(const ChangePasswordPage());
      case 'ChatListPage':
        return _buildRoute(const ChatListPage());
      case 'ChatPage':
        if (args is User) {
          return _buildRoute(ChatPage(receiver: args));
        }
        return _buildRoute(const LoginPage());
      default:
        return _buildRoute(const LoginPage());
    }
  }

  static PageRouteBuilder _buildRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: FadeTransition(
            opacity: animation,
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 500),
    );
  }
}
