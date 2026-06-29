import 'package:circular_countdown_timer/circular_countdown_timer.dart';
import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../notifications/automated_notification.dart';
import '../garden/garden.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.streak,
    required this.onStreakChanged,
  });

  final int streak; // keep track of streak
  final ValueChanged<int> onStreakChanged;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  final AutomatedNotification _notificationService = AutomatedNotification();
  final FlowersAndTrees _gardenService = FlowersAndTrees();

  int count = 0; // for start button to change to upload vice versa
  bool _isStart = true; // for button
  bool _isUploading = false; // to prevent double clicking
  File? _image; // for image upload
  bool _isManualReset = false; // to protect streak from onComplete
  bool _missedButton = false; // to reset streak if any of the buttons missed
  final int _uploadDuration = 21600; // for timer (upload)
  final int _startDuration = 7200; // for timer (start)
  int _duration = 7200; // for timer (current time)
  final CountDownController _controller = CountDownController();

  //function that switches the button and upload image
  Future<void> _buttonIsStart() async {
    if (_isUploading) {
      return; // if it is still uploading, dont allow user to carry on
    }

    print("🔵 1. BUTTON TAPPED! count is starting at: $count");

    if (count == 0) {
      setState(() {
        _isStart =
            false; // count at 0 means it is at start, so change isStart to false so that the next round it will be at upload
        count++;
        _image = null; // clear _image
        _isManualReset = true;
        _duration = _startDuration;
      });
      _controller.restart(
        duration: _startDuration,
      ); // 2hrs between start button and upload button

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          setState(() {
            _isManualReset = false;
          });
          _saveTimerState(); // save timer immediately
        }
      });

      //Notification: breakfast reminder
      await _notificationService.scheduleMealReminder(
        0,
        "Breakfast time!",
        "Rise and shine, your garden is waiting! Upload your breakfast now to help your garden grow.",
        const Duration(hours: 1),
      );
    } else {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      ); // pick image first

      // check if valid image has been chosen, if not, dont carry on with image processing
      if (image == null) {
        print("User cancelled image picking.");
        return;
      }

      // lock button when image accepted
      setState(() {
        _image = File(image.path);
        _isUploading = true;
      });

      try {
        // read bytes and convert into raw text string signature
        final bytes = await _image!.readAsBytes();
        String base64Image = base64Encode(bytes);

        // save in firestore
        await FirebaseFirestore.instance.collection("Image Details").add({
          'url': "data:image/jpeg;base64,$base64Image",
          'uploadedAt': DateTime.now(),
        });

        if (count == 1) {
          //breakfast uploaded
          _notificationService.cancelReminder(
            0,
          ); //cancel notification since breakfast already uploaded

          //notifications for lunch
          _notificationService.scheduleMealReminder(
            1,
            "Lunch time!",
            "Your garden is waiting for you, log your lunch to get get closer to your next flower!",
            const Duration(hours: 4),
          );
          _notificationService.scheduleMealReminder(
            11,
            "Lunch time!",
            "Don't lose your progress, log your lunch now before the clock runs out!",
            const Duration(hours: 5),
          );

          setState(() {
            _isManualReset = true;
            count++;
            _duration = _uploadDuration;
          });

          _controller.restart(
            duration: _uploadDuration,
          ); // next button is upload

          // delay abit to give time to complete initialisation before setting back to false
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _isManualReset = false;
              });
              _saveTimerState();
            }
          });
        } else if (count == 2) {
          //lunch uploaded
          _notificationService.cancelReminder(1);
          _notificationService.cancelReminder(11);

          //notifications for dinner
          _notificationService.scheduleMealReminder(
            2,
            "Dinner time!",
            "Final meal of the day! Upload your dinner to earn your next flower!",
            const Duration(hours: 4),
          );
          _notificationService.scheduleMealReminder(
            22,
            "Dinner time!",
            "Don't let today's flower slip away, upload your dinner now!",
            const Duration(hours: 5),
          );

          setState(() {
            _isManualReset = true;
            count++;
            _duration = _uploadDuration;
          });

          _controller.restart(
            duration: _uploadDuration,
          ); // next button is upload

          // same as above
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _isManualReset = false;
              });
              _saveTimerState();
            }
          });
          // updating current number of times button pressed in this cycle and update streak if end of cycle
        } else if (count >= 3) {
          _notificationService.cancelReminder(2);
          _notificationService.cancelReminder(22);

          try {
            final user = FirebaseAuth.instance.currentUser;
            if (user != null) {
              await _gardenService.logMealAndCheckGrowth(user.uid);
            }
          } catch (e) {
            print("Garden update error: $e");
          }

          // streak + 1, new round
          if (!_missedButton) {
            widget.onStreakChanged(
              widget.streak + 1,
            ); // tell parent file to increase streak by 1
          }

          setState(() {
            _isStart = true;
            count = 0;

            _isManualReset = true;
            _duration = _startDuration;

            _missedButton = false;
          });

          _controller.restart(duration: _startDuration);
          _controller.pause();

          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted) {
              setState(() {
                _isManualReset = false;
              });
              _saveTimerState();
            }
          });
        }

        print("Succesful upload.\n");
        print("Count: $count");
      } catch (e) {
        print("Error uploading file: $e");
      } finally {
        setState(() {
          _isUploading =
              false; // unlock button after image processing completed and successfully uploaded into firestore
        });
      }
    }
  }

  // saving timer
  Future<void> _saveTimerState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('count', count);
    await prefs.setBool('isStart', _isStart);

    // ensure that if we are on start your day button, timer isnt running
    if (_isStart = true) {
      await prefs.remove('targetEndTime');
      return;
    }

    // Grab the actual remaining seconds straight from the ticking widget
    int remainingSeconds = 0;
    String timeString = _controller.getTime() ?? '';

    // properly parse timeString
    if (timeString.contains(':')) {
      List<String> parts = timeString.split(':');
      if (parts.length == 3) {
        remainingSeconds =
            (int.parse(parts[0]) * 3600) +
            (int.parse(parts[1]) * 60) +
            int.parse(parts[2]);
      }
    } else {
      remainingSeconds = int.tryParse(timeString) ?? 0;
    }

    // save future deadline
    if (remainingSeconds > 0) {
      DateTime targetEnd = DateTime.now().add(
        Duration(seconds: remainingSeconds),
      );
      await prefs.setString('targetEndTime', targetEnd.toIso8601String());
    } else {
      await prefs.remove('targetEndTime');
    }
  }

  // loading timer
  Future<void> _loadTimerState() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      count = prefs.getInt('count') ?? 0;
      _isStart = (count == 0); // only trust count
    });

    //await prefs.remove('targetEndTime');

    String? targetStr = prefs.getString('targetEndTime');

    if (targetStr != null) {
      DateTime targetEnd = DateTime.parse(targetStr);
      Duration difference = targetEnd.difference(DateTime.now());

      if (difference.isNegative) {
        // Time completely ran out while they were away! Clear streak
        widget.onStreakChanged(0);
        _missedButton = true;
        setState(() {
          _isStart = true;
          count = 0;
          _duration = _startDuration;
        });
        _controller.reset();
      } else {
        // Timer is still valid! Resume countdown from the recalculated spot
        setState(() {
          _duration = difference.inSeconds;
          _isManualReset = true;
        });
        _controller.restart(duration: _duration);

        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            setState(() {
              _isManualReset = false;
            });
          }
        });
      }
    } else {
      setState(() {
        _duration = (count == 0) ? _startDuration : _uploadDuration;
        _isManualReset = false;
      });

      // if no timer is running, force everything back to default
      // setState(() {
      //   count = 0;
      //   _isStart = true;
      //   _duration = _startDuration; // set duration back to 2hrs
      //   _isManualReset = true;
      // });
      // _controller.reset(); // stop the clock

      // Future.delayed(const Duration(milliseconds: 300), () {
      //   if (mounted) {
      //     setState(() {
      //       _isManualReset = false;
      //     });
      //   }
      // });
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(
      this,
    ); // Start listening to app state changes
    _loadTimerState(); // Load progress automatically when tab mounts
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this); // Clean up listener
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      print("🟡 2. CAMERA OPENED. Saving count to memory: $count");
      _saveTimerState(); // Save exact deadline when app goes to background
    } else if (state == AppLifecycleState.resumed) {
      print("🟢 3. CAMERA CLOSED. Loading memory...");
      _loadTimerState().then((_) {
        print("🟢 4. MEMORY LOADED. count is now: $count");
      }); // Recalculate remaining time when app wakes up
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            // Timer
            CircularCountDownTimer(
              // Countdown duration in Seconds.
              duration: _duration,

              // Countdown initial elapsed Duration in Seconds.
              initialDuration: 0,

              // Controls (i.e Start, Pause, Resume, Restart) the Countdown Timer.
              controller: _controller,

              // Width of the Countdown Widget.
              width: 250,

              // Height of the Countdown Widget.
              height: 250,

              // Ring Color for Countdown Widget.
              ringColor: const Color.fromARGB(255, 133, 165, 134),

              // Ring Gradient for Countdown Widget.
              ringGradient: null,

              // Filling Color for Countdown Widget.
              fillColor: Color.fromARGB(226, 158, 191, 159),

              // Filling Gradient for Countdown Widget.
              fillGradient: null,

              // Background Color for Countdown Widget.
              backgroundColor: Color.fromARGB(226, 158, 191, 159),

              // Background Gradient for Countdown Widget.
              backgroundGradient: null,

              // Border Thickness of the Countdown Ring.
              strokeWidth: 20.0,

              // Begin and end contours with a flat edge and no extension.
              strokeCap: StrokeCap.round,

              // Text Style for Countdown Text.
              textStyle: const TextStyle(
                fontSize: 33.0,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),

              // Format for the Countdown Text.
              textFormat: CountdownTextFormat.HH_MM_SS,

              // Handles Countdown Timer (true for Reverse Countdown (max to 0), false for Forward Countdown (0 to max)).
              isReverse: true,

              // Handles Animation Direction (true for Reverse Animation, false for Forward Animation).
              isReverseAnimation: true,

              // Handles visibility of the Countdown Text.
              isTimerTextShown: true,

              // Handles the timer start.
              autoStart: false,

              // This Callback will execute when the Countdown Starts.
              onStart: () {
                // Here, do whatever you want
                debugPrint('Countdown Started');
              },

              // This Callback will execute when the Countdown Ends.
              onComplete: () {
                if (count == 0 && _isStart == true) return; // if alr on start button, timer should not be running out
                if (_isManualReset) return;

                // Here, do whatever you want
                debugPrint('Countdown Ended');

                widget.onStreakChanged(0); // if time ran out, restart streak
                _missedButton = true;

                // skip the current button
                setState(() {
                  if (count >= 3) {
                    _isStart = true;
                    count = 0;
                    _duration = _startDuration;
                    _controller.reset(); // next button is start
                  } else {
                    _isStart = false;
                    count++;
                    _controller.restart(
                      duration: _uploadDuration,
                    ); // next button is upload
                    _duration = _uploadDuration;
                  }
                });
              },

              // timeFormatterFunction: (defaultFormatterFunction, duration) {
              //   if (duration.inSeconds == 0) {
              //     //only format for '0'
              //     return "Start";
              //   } else {
              //     //others durations by it's default format
              //     return Function.apply(defaultFormatterFunction, [duration]);
              //   }
              // },

              // This Callback will execute when the Countdown Changes.
              onChange: (String timeStamp) {
                // Here, do whatever you want
                debugPrint('Countdown Changed $timeStamp');
              },
            ),

            //space
            SizedBox(height: 65),

            // if uploading, put the loading sign else put the button (so that cannot click button when loading)
            _isUploading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(226, 158, 191, 159),
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.symmetric(
                        horizontal: 45,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),

                    onPressed: _buttonIsStart,
                    child: _isStart
                        ? Text(
                            "START YOUR DAY",
                            style: TextStyle(
                              fontWeight: FontWeight(900),
                              fontSize: 30,
                            ),
                          )
                        : Text(
                            "UPLOAD",
                            style: TextStyle(
                              fontWeight: FontWeight(900),
                              fontSize: 30,
                            ),
                          ),
                  ),

            // spacer
            SizedBox(height: 15),

            // if button is start your day, dont show the image part, else show
            _isStart
                ? SizedBox.shrink()
                : SizedBox(
                    height: 150,
                    child: Center(
                      child: _image == null
                          ? Text("No image selected.")
                          : Image.file(
                              _image!,
                              fit: BoxFit.contain,
                            ), // display image, adjust image to fit into dimensions
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
