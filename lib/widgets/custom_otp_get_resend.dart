import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

// this custom OTP get resend widget is used in forms with send to phone number
class CustomOtpGetResend extends StatefulWidget {
  const CustomOtpGetResend({
    Key? key,
    required this.getOtpPressed,
    required this.resendOTPPressed,
    required this.otpCode,
    required this.phoneNumber,
    this.timerTime,
    required this.isOtpSent,
    this.isTimerCompleted = false,
    this.startTimer = false,
    required this.otpFieldController,
    this.otpBoxFieldWidth = 40,
    this.otpButtonAlignment,
    this.otpButtonColor, required this.onCompleted,
  }) : super(key: key);
  final VoidCallback getOtpPressed;
  final VoidCallback resendOTPPressed;
  final Function(String) otpCode;
  final String phoneNumber;
  final String? timerTime;
  final bool isOtpSent;
  final bool? isTimerCompleted;
  final bool startTimer;
  final TextEditingController otpFieldController;
  final double? otpBoxFieldWidth;
  final MainAxisAlignment? otpButtonAlignment;
  final Color? otpButtonColor;
  final VoidCallback onCompleted;
  @override
  State<CustomOtpGetResend> createState() => _CustomOtpGetResendState();
}

class _CustomOtpGetResendState extends State<CustomOtpGetResend>
    with SingleTickerProviderStateMixin {
  String? timerTime;
  Timer? timer;
  int remainSeconds = 1;
  bool isTimerCompleted = false;
  bool isOTPSent = false;
  bool runTimer =
      false; // local handling for timer to start when get otp pressed, as on get otp we dont know if form validated or not

  final TextEditingController _controller = TextEditingController();
  String phone = '';

  // AndroidOptions getAndroidOptions() => ;
  final storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(
    encryptedSharedPreferences: true,
  ));

  final time = ''.obs;
  startTimer() {
    setState(() {
      isTimerCompleted = false;
      isOTPSent = true;
    });
    int remainSeconds;
    const duration = Duration(seconds: 1);
    remainSeconds = 90;
    timer = Timer.periodic(duration, (Timer timer) {
      if (remainSeconds == -1) {
        setState(() {
          isTimerCompleted = true;
          timer.cancel();
        });
      } else {
        int minutes = remainSeconds ~/ 60;
        int seconds = remainSeconds % 60;

        setState(() {
          timerTime =
              "${minutes.toString().padLeft(2, "0")}:${seconds.toString().padLeft(2, "0")}";
          remainSeconds--;
        });
      }
    });
  }

  @override
  void initState() {
    // TODO: implement initState'
    setPhoneNumber();

    super.initState();
    if (widget.startTimer) startTimer();
    // TODO: will move timer to timercontroller
    if (widget.otpFieldController.value != null) {
      _controller.text = widget.otpFieldController.text;
    }
    // });
    // isOTPSent = widget.isOtpSent;
  }

  Future setPhoneNumber() async {
    setState(() {
      phone =
          "****** ${widget.phoneNumber.substring(widget.phoneNumber.length - 4)}";
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    timerTime = '';
    // timer.cancel();
  }

  @override
  void setState(VoidCallback fn) {
    if (mounted) {
      super.setState(fn);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isOtpSent && !runTimer) {
      if (kDebugMode) {
        print("has to start timer");
      }
      startTimer();
      runTimer = true;
    }

    return Column(mainAxisSize: MainAxisSize.min, children: [
      const SizedBox(
        height: 24,
      ),
      widget.startTimer
          ? const SizedBox()
          : Row(
              mainAxisSize: widget.otpButtonAlignment != null
                  ? MainAxisSize.max
                  : MainAxisSize.min,
              mainAxisAlignment:
                  widget.otpButtonAlignment ?? MainAxisAlignment.start,
              children: [
                FilledButton(
                  onPressed: () {
                    widget.getOtpPressed();

                    // controller.saveSinglePayout();
                  },
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(36)),
                    padding: const EdgeInsets.all(12),
                    backgroundColor:
                        widget.otpButtonColor ?? Colors.greenAccent,
                  ),
                  child: const Text("Get OTP "),
                ),
              ],
            ),
      const SizedBox(
        height: 20,
      ),
      if (widget.startTimer)
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BoldHeading(
              text: "Enter OTP",
            ),
            const SizedBox(
              height: 16,
            ),

            LightSubText(
              text: "PIN sent on your phone number ending with $phone",
            ),
            const SizedBox(
              height: 10,
            ),
            PinCodeTextField(
              backgroundColor: Colors.white,
              mainAxisAlignment: MainAxisAlignment.center,
              appContext: context,
              length: 6,
              obscureText: true,
              obscuringCharacter: '*',
              obscuringWidget: const Center(child: Text("*")),
              blinkWhenObscuring: true,
              animationType: AnimationType.fade,
              onCompleted: (v) {
                widget.onCompleted();
              },
              pinTheme: PinTheme(
                shape: PinCodeFieldShape.box,
                errorBorderColor: Colors.black,
                inactiveColor: Colors.grey,
                disabledColor: Colors.grey,
                borderRadius: BorderRadius.circular(8),
                fieldHeight: 50,
                fieldWidth: 40,
                fieldOuterPadding: const EdgeInsets.symmetric(horizontal: 4),
                activeFillColor: Colors.grey,
              ),
              cursorColor: Colors.black,
              animationDuration: const Duration(milliseconds: 300),
              enableActiveFill: false,
              controller: _controller,
              keyboardType: TextInputType.number,
              onChanged: widget.otpCode,
            ),
            // OtpFields(
            //   // width: Get.width * 0.3,
            //   otpFieldController: widget.otpFieldController,
            //   bgColor: AppColorUtils.whiteColor,
            //   function: (code) {
            //     widget.otpCode(code);
            //   },
            // ),
            const SizedBox(
              height: 20,
            ),
            if (!isTimerCompleted)
              OverflowBar(
                alignment: MainAxisAlignment.center,
                spacing: 12,
                children: [
                  Text(
                    "Resend OTP in",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    timerTime ?? "",
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge!
                        .copyWith(color: Colors.blueAccent),
                  )
                ],
              ),
            const SizedBox(
              height: 12,
            ),
            if (isTimerCompleted)
              InkWell(
                onTap: () {
                  widget.resendOTPPressed();
                  startTimer();
                },
                child: Text(
                  "RESEND OTP",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(color: Colors.blueAccent),
                ),
              ),
          ],
        ),
    ]);
  }
}

class BoldHeading extends StatelessWidget {
  const BoldHeading({Key? key, required this.text}) : super(key: key);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
          fontSize: 24, fontWeight: FontWeight.w700, color: Color(0xff072654)),
    );
  }
}

class LightSubText extends StatelessWidget {
  const LightSubText({Key? key, required this.text}) : super(key: key);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: const Color(0xff072654).withOpacity(0.38)),
    );
  }
}
