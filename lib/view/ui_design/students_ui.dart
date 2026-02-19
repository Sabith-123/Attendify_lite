import 'dart:convert';
import 'dart:io';

import 'package:attendify_lite/utilities/consents/consents.dart';
import 'package:attendify_lite/utilities/custom_widget/custom_widget.dart';
import 'package:attendify_lite/view/ui_design/add_student_ui.dart';
import 'package:attendify_lite/view_models/attendance_provide.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentsUi extends StatelessWidget {
  const StudentsUi({super.key});

  @override
  Widget build(BuildContext context) {
    // final studentData = Provider.of<AttendanceProvide>(
    //   context,
    // ).studentDetailsData;

    final provider = Provider.of<AttendanceProvide>(context);
    final searchcontroller = provider.searchcontroller;
    TextEditingController fullnamecontroller = TextEditingController();
    TextEditingController phoneNocontroller = TextEditingController();
    TextEditingController placecontroller = TextEditingController();
    final studentData = provider.studentDetailsData
        .where((e) => e.standard == provider.selectedClass)
        .where(
          (e) =>
              e.fullname.toLowerCase().contains(
                searchcontroller.text.toLowerCase(),
              ) ||
              e.idnumber.toLowerCase().contains(
                searchcontroller.text.toLowerCase(),
              ),
        )
        .toList();

    return Scaffold(
      floatingActionButton: InkWell(
        onTap: () {
          Navigator.push(
            context,
            DialogRoute(
              context: context,
              builder: (context) {
                return AddStudentUi();
              },
            ),
          );
        },
        child: Container(
          width: 65,
          height: 65,
          decoration: BoxDecoration(shape: BoxShape.circle, color: blue),
          child: Icon(Icons.add, size: 50, color: white),
        ),
      ),
      backgroundColor: white,
      appBar: AppBar(
        backgroundColor: white,
        elevation: 0,
        title: Center(
          child: Text('Students', style: TextStyle(fontFamily: 'Poppins-Bold')),
        ),
        shape: Border(
          bottom: BorderSide(width: 2, color: bordercolorwhitegray),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        child: Padding(
          padding: const EdgeInsets.only(top: 10, left: 20, right: 20),
          child: Column(
            children: [
              Custom_search_box(
                searchController: searchcontroller,
                onchanged: (value) {
                  provider.searchfun(value);
                },
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: studentData.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                          border: Border.all(
                            width: 2,
                            color: bordercolorwhitegrayforlistview,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flex(
                                direction: Axis.horizontal,
                                children: [
                                  // CircleAvatar(
                                  //   radius: 30,
                                  //   backgroundImage: kIsWeb
                                  //       ? NetworkImage(
                                  //           studentData[index].studentimage,
                                  //         )
                                  //       : FileImage(
                                  //               File(
                                  //                 studentData[index]
                                  //                     .studentimage,
                                  //               ),
                                  //             )
                                  //             as ImageProvider,
                                  // ),
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundImage: MemoryImage(
                                      base64Decode(
                                        studentData[index].studentimage,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 20),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        studentData[index].fullname.toString(),
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Bold',
                                        ),
                                      ),
                                      Text(
                                        'ID: ${studentData[index].idnumber}',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Medium',
                                          color: textformfildtextcolor,
                                        ),
                                      ),
                                      Text(
                                        'Std: ${studentData[index].standard}',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Medium',
                                          color: textformfildtextcolor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Flex(
                                direction: Axis.horizontal,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: Text('Edit Profile'),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Full Name',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'Poppins-Regular',
                                                  ),
                                                ),
                                                custom_textformfield(
                                                  controller:
                                                      fullnamecontroller,
                                                  hinttext: 'Enter full name',
                                                ),
                                                Text(
                                                  'Phone Number',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'Poppins-Regular',
                                                  ),
                                                ),
                                                custom_textformfield(
                                                  controller: phoneNocontroller,
                                                  hinttext:
                                                      'Enter Phone Number',
                                                ),
                                                Text(
                                                  'Place',
                                                  style: TextStyle(
                                                    fontFamily:
                                                        'Poppins-Regular',
                                                  ),
                                                ),
                                                custom_textformfield(
                                                  controller: placecontroller,
                                                  hinttext: 'Enter Place',
                                                ),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.pop(context);
                                                },
                                                child: Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () {},
                                                child: Text('ok'),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    icon: Icon(
                                      Icons.edit,
                                      color: blue,
                                      size: 30,
                                    ),
                                  ),
                                  // SizedBox(width: 10),
                                  IconButton(
                                    onPressed: () {
                                      provider.deleteStudent(
                                        studentData[index].idnumber,
                                      );
                                    },
                                    icon: Icon(
                                      Icons.delete_outline_rounded,
                                      color: red,
                                      size: 30,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
