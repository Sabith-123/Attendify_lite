import 'package:attendify_lite/models/student_model/student_model.dart';
import 'package:attendify_lite/utilities/consents/consents.dart';
import 'package:attendify_lite/utilities/custom_widget/custom_widget.dart';
import 'package:attendify_lite/view_models/attendance_provide.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MonthlyReportUi extends StatelessWidget {
  const MonthlyReportUi({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AttendanceProvide>(context);

    final studentData = provider.studentDetailsData
        .where((e) => e.standard == provider.selectedClass)
        .where(
          (e) =>
              e.fullname.contains(
                provider.searchcontroller.text.toLowerCase(),
              ) ||
              e.idnumber.contains(provider.searchcontroller.text.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: white,
        elevation: 0,
        title: Center(
          child: Text(
            'Monthly Report',
            style: TextStyle(fontFamily: 'Poppins-Bold'),
          ),
        ),
        shape: Border(
          bottom: BorderSide(width: 2, color: bordercolorwhitegray),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: white,
        child: Padding(
          padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
          child: Column(
            children: [
              Custom_search_box(
                searchController: provider.searchcontroller,
                onchanged: (value) {
                  provider.searchfun(value);
                },
              ),
              SizedBox(height: 20),
              Row(
                children: [
                  ///ontap change blue color
                  Expanded(
                    child: custom_container_for_data_controll(
                      text: 'Highest',
                      containercolor: bordercolorwhitegray,
                      textcolor: black,
                      ontap: () {
                        provider.sortByHighestAttendance();
                      },
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: custom_container_for_data_controll(
                      text: 'Lowest',
                      containercolor: bordercolorwhitegray,
                      textcolor: black,
                      ontap: () {
                        provider.sortByLowestAttendance();
                      },
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: custom_container_for_data_controll(
                      text: 'A-Z',
                      containercolor: bordercolorwhitegray,
                      textcolor: black,
                      ontap: () {
                        provider.sortByNameAZ();
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.only(bottom: 50),
                  itemCount: studentData.length,

                  itemBuilder: (context, index) {
                    final student = studentData[index];

                    final presentDays = provider.getPresentDaysForMonth(
                      student,
                      provider.reportMonth,
                    );

                    final absentDays = provider.getAbsentDaysForMonth(
                      student,
                      provider.reportMonth,
                    );

                    final percentage = provider.getAttendancePercentage(
                      student,
                      provider.reportMonth,
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: custom_Whit_Outer_Container(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundImage: AssetImage(
                                      'assets/images/Ellipse 79.png',
                                    ),
                                    radius: 25,
                                  ),
                                  SizedBox(width: 15),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        studentData[index].fullname,
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Bold',
                                          fontSize: 18,
                                        ),
                                      ),
                                      // SizedBox(width: 5,),
                                      Text(
                                        'ID : ${studentData[index].idnumber}',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Regular',
                                          // fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 15),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flex(
                                    direction: Axis.horizontal,
                                    children: [
                                      Text(
                                        'Present',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Regular',
                                          // fontSize: 18,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        'Absent',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Regular',
                                          // fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Flex(
                                    direction: Axis.horizontal,
                                    children: [
                                      Text(
                                        '$presentDays days',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Regular',
                                          // fontSize: 18,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        '$absentDays days',
                                        style: TextStyle(
                                          fontFamily: 'Poppins-Regular',
                                          color: litered,
                                          // fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 15),
                              Row(
                                children: [
                                  Expanded(
                                    child: LinearProgressIndicator(
                                      minHeight: 10,
                                      backgroundColor: red.withOpacity(0.6),
                                      color: blue,
                                      value: percentage,
                                      trackGap: 5,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Container(
                                    height: 25,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: litblue,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${(percentage * 100).toStringAsFixed(0)} %',
                                          style: TextStyle(
                                            fontFamily: 'Poppins-Medium',
                                            color: blue,
                                            // fontSize: 18,
                                          ),
                                        ),
                                      ),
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
