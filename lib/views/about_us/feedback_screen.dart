import 'package:cws_app/util/app_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_emoji_feedback/flutter_emoji_feedback.dart';
import '../../network/api_client.dart';
import '../../util/app_storage.dart';
import '../../widgets/constant.dart';

class FeedBackScreen extends StatefulWidget {
  const FeedBackScreen({super.key});

  @override
  State<FeedBackScreen> createState() => _FeedBackScreenState();
}

class _FeedBackScreenState extends State<FeedBackScreen> {
  int rating = 4; // Default rating matches EmojiFeedback's range
  TextEditingController feedbackController = TextEditingController();

  Future<void> submitFeedback() async {
    if (rating == 0) {
      Get.snackbar("Error", "Please provide a rating",
          backgroundColor: Colors.red);
      return;
    }
    if (feedbackController.text.trim().isEmpty) {
      Get.snackbar("Error", "Please provide feedback",
          backgroundColor: Colors.red);
      return;
    }

    var userId = AppStorage.getUserId();
    var body = {
      "emp_id": userId,
      "rating": rating.toString(),
      "feedback": feedbackController.text.trim(),
    };

    var response = await ApiClient.post('Common/feedback_save', body);

    if (response.statusCode == 200) {
      Get.snackbar("Success", "Feedback submitted successfully",
          backgroundColor: Colors.green);
      feedbackController.clear();
      rating = 4;
      Get.back();
    } else {
      Get.snackbar("Error", "Failed to submit feedback",
          backgroundColor: Colors.red);
    }
  }

  // Future<void> fetchFeedback() async {
  //   var userId = AppStorage.getUserId();
  //   var body = {"emp_id": userId};

  //   var response = await ApiClient.post('Common/feedback_fetch', body);

  //   if (response.statusCode == 200) {
  //     feedbackController.text = '';
  //     var data = jsonDecode(response.body);
  //     var fetched = data["feedback_fetch"];
  //     setState(() {
  //       rating = int.tryParse(fetched?['rating'] ?? '4')?.clamp(1, 4) ?? 4;
  //       feedbackController.text = fetched?['feedback'] ?? "";
  //     });
  //   } else {
  //     print("Failed to fetch feedback");
  //   }
  // }

  @override
  void initState() {
    super.initState();
    //   fetchFeedback();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
          elevation: 0,
          centerTitle: true,
          backgroundColor: appthemColor,
          title: const Text("Feedback", style: TextStyle(color: Colors.white)),
          leading: AppUtils.backButton()),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "We value your opinion",
              style: TextStyle(
                color: appthemColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your feedback helps us improve our services and experience.",
              style: TextStyle(color: Colors.grey.shade800, fontSize: 16),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Text(
                      "How was your experience?",
                      style: TextStyle(
                          fontSize: 16,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    EmojiFeedback(
                      initialRating: rating.clamp(1, 4),
                      emojiPreset: flatEmojiPreset,
                      labelTextStyle: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontWeight: FontWeight.w400),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            rating = value.toInt();
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Write your feedback",
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Material(
              elevation: 2,
              borderRadius: BorderRadius.circular(12),
              child: TextFormField(
                maxLines: 5,
                controller: feedbackController,
                decoration: InputDecoration(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  hintText: 'Tell us what you think...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => submitFeedback(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: appthemColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'Submit Feedback',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
