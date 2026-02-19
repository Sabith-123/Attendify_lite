import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:attendify_lite/models/student_model/student_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AttendanceProvide extends ChangeNotifier {
  List<StudentModel> studentDetailsData = [];

  DateTime selectedDate = DateTime.now();

  String get selectedDateKey =>
      "${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}";
  DateTime reportMonth = DateTime.now(); // monthly report

  XFile? imagess;
  Uint8List? imageBytes;
  String? base64Image;
  String? selectedClass;

  TextEditingController searchcontroller = TextEditingController();

  String? dropdownmenuselectvalue;
  String? dobdate = 'Pick a date';
  Future<void> getData() async {
    final sharedpref = await SharedPreferences.getInstance();
    final data = sharedpref.getString('studentdetails');
    if (data != null) {
      final List decodedata = jsonDecode(data);
      studentDetailsData = decodedata
          .map((e) => StudentModel.fromjson(e))
          .toList();
    }
    notifyListeners();
  }

  String get selectedDateLabel {
    return DateFormat('EEE, MMM-dd-yyyy').format(selectedDate);
  }

  Future<void> putData() async {
    final sharedperf = await SharedPreferences.getInstance();
    final dataofstudentlist = studentDetailsData
        .map((e) => e.tojson())
        .toList();
    await sharedperf.setString('studentdetails', jsonEncode(dataofstudentlist));
  }

  void addStudent({
    String? fname,
    String? idnumber,
    String? phnumber,
    String? place,
    String? dob,
    String? standard,
  }) async {
    try {
      if (fname != null &&
          fname.isNotEmpty &&
          idnumber != null &&
          idnumber.isNotEmpty &&
          place != null &&
          place.isNotEmpty &&
          phnumber != null &&
          phnumber.isNotEmpty &&
          base64Image != null &&
          dob != null &&
          dob.isNotEmpty &&
          dob != 'Pick a date' &&
          standard != null &&
          standard.isNotEmpty) {
        studentDetailsData.add(
          StudentModel(
            attend: false,
            studentimage: base64Image!,
            fullname: fname.trim(),
            idnumber: idnumber.trim(),
            phnumber: phnumber.trim(),
            place: place.trim(),
            dob: dob,
            standard: standard,
          ),
        );

        await putData();
        base64Image = null;
        imageBytes = null;
        imagess = null;
        notifyListeners();
      } else {
        throw "Validation failed: some fields are empty or image missing";
      }
    } catch (e) {
      print("Add student error: $e");
    }
  }

  void pickImagefun(ImageSource source, BuildContext context) async {
    try {
      final picker = await ImagePicker().pickImage(source: source);

      if (picker != null) {
        imagess = picker;
        imageBytes = await picker.readAsBytes();
        base64Image = base64Encode(imageBytes!);

        notifyListeners();
        putData();
      }
      imagess == null;
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('error: $e')));
    }
  }

  // void datepickerfun(DateTime pkdate) {
  //   if (pkdate != null) {
  //     datedata = DateFormat('EEE,MMM dd,yyyy').format(pkdate);
  //   }

  //   notifyListeners();
  //   putData();
  // }

  void datepickerfun(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void markAttendance(StudentModel student, String dateKey, bool value) {
    student.attendanceByDate[dateKey] = value;
    notifyListeners();
  }

  void dropdownmenufun(String valuedata) {
    if (valuedata != null) {
      dropdownmenuselectvalue = valuedata;
    }
    notifyListeners();
    putData();
  }

  void dobfun(DateTime dobdatepicked) {
    if (dobdatepicked != null) {
      dobdate =
          '${dobdatepicked.day}-${dobdatepicked.month}-${dobdatepicked.year}';
    }
    notifyListeners();
    putData();
  }

  // report

  bool _isSameMonth(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month;
  }

  void changeReportMonth(DateTime month) {
    reportMonth = month;
    notifyListeners();
  }

  int getPresentDaysForMonth(StudentModel student, DateTime month) {
    int present = 0;

    student.attendanceByDate.forEach((key, value) {
      final date = DateTime.parse(key);
      if (_isSameMonth(date, month) && value) {
        present++;
      }
    });

    return present;
  }

  int getAbsentDaysForMonth(StudentModel student, DateTime month) {
    int absent = 0;

    student.attendanceByDate.forEach((key, value) {
      final date = DateTime.parse(key);
      if (_isSameMonth(date, month) && !value) {
        absent++;
      }
    });

    return absent;
  }

  int getTotalMarkedDaysForMonth(StudentModel student, DateTime month) {
    int total = 0;

    student.attendanceByDate.forEach((key, _) {
      final date = DateTime.parse(key);
      if (_isSameMonth(date, month)) {
        total++;
      }
    });

    return total;
  }

  double getAttendancePercentage(StudentModel student, DateTime month) {
    final present = getPresentDaysForMonth(student, month);
    final total = getTotalMarkedDaysForMonth(student, month);

    if (total == 0) return 0.0;
    return present / total;
  }

  void sortByHighestAttendance() {
    studentDetailsData.sort((a, b) {
      final aPct = getAttendancePercentage(a, reportMonth);
      final bPct = getAttendancePercentage(b, reportMonth);
      return bPct.compareTo(aPct);
    });
    notifyListeners();
  }

  void sortByLowestAttendance() {
    studentDetailsData.sort((a, b) {
      final aPct = getAttendancePercentage(a, reportMonth);
      final bPct = getAttendancePercentage(b, reportMonth);
      return aPct.compareTo(bPct);
    });
    notifyListeners();
  }

  void sortByNameAZ() {
    studentDetailsData.sort(
      (a, b) => a.fullname.toLowerCase().compareTo(b.fullname.toLowerCase()),
    );
    notifyListeners();
  }

  //=========selected class=======

  void setSelectedClass(String std) {
    selectedClass = std;
    notifyListeners();
  }

  void attendancemarkfun(bool value, StudentModel student) {
    student.attend = value;

    notifyListeners();
    putData();
  }

  //============ search ========

  void searchfun(String value) {
    notifyListeners();
  }

  //======= delect student ======

  void deleteStudent(String id) {
    studentDetailsData.removeWhere((e) => e.idnumber == id);
    notifyListeners();
  }

  //========= update student details =====
}
