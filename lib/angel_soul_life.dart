import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class AngelSoulLifeScreen extends StatefulWidget {
  const AngelSoulLifeScreen({super.key});

  @override
  State<AngelSoulLifeScreen> createState() => _AngelSoulLifeScreenState();
}

class _AngelSoulLifeScreenState extends State<AngelSoulLifeScreen> {
  double age = 50;
  String? gender;
  String? foodHabit;
  String? badHabit;
  String? sleepHours;
  String? pdfPath;

  final TextEditingController healthIssues = TextEditingController();
  final TextEditingController weight = TextEditingController();
  final TextEditingController height = TextEditingController();

  final List<String> foodOptions = ['Vegetarian', 'Non-Vegetarian', 'Vegan'];
  final List<String> badHabitOptions = ['Smoking', 'Alcohol', 'None'];
  final List<String> sleepOptions = ['<5 hrs', '5–7 hrs', '7–9 hrs', '>9 hrs'];

  // Result variables
  String resultText = "How long will you live";
  String lifespanText = "year | month | day";

  Future<void> pickPDF() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (result != null) {
      setState(() {
        pdfPath = result.files.single.path;
      });
    }
  }

  void calculateLifespan() {
    // Basic validation
    if (gender == null || foodHabit == null || badHabit == null || sleepHours == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill in all required fields.")),
      );
      return;
    }

    double weightVal = double.tryParse(weight.text) ?? 0;
    double heightVal = double.tryParse(height.text) ?? 0;
    if (weightVal <= 0 || heightVal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid weight and height.")),
      );
      return;
    }

    // Simple lifespan calculation (not scientifically accurate, for demo purposes)
    double baseLifespan = gender == 'Male' ? 76 : 81; // Average lifespans
    double remainingYears = baseLifespan - age;

    // Adjustments based on habits
    if (foodHabit == 'Vegetarian' || foodHabit == 'Vegan') remainingYears += 2;
    if (badHabit == 'Smoking') remainingYears -= 5;
    if (badHabit == 'Alcohol') remainingYears -= 3;
    if (sleepHours == '7–9 hrs') remainingYears += 1;
    if (sleepHours == '<5 hrs' || sleepHours == '>9 hrs') remainingYears -= 1;

    // Health issues: simple deduction if any text is entered
    if (healthIssues.text.isNotEmpty) remainingYears -= 2;

    // BMI calculation for adjustment (simple)
    double bmi = weightVal / ((heightVal / 100) * (heightVal / 100));
    if (bmi < 18.5 || bmi > 25) remainingYears -= 1;

    if (remainingYears < 0) remainingYears = 0;

    // Convert to years, months, days
    int years = remainingYears.floor();
    int months = ((remainingYears - years) * 12).floor();
    int days = (((remainingYears - years) * 12 - months) * 30).floor(); // Approximate

    setState(() {
      resultText = "Estimated remaining lifespan";
      lifespanText = "$years years | $months months | $days days";
    });
  }

  void resetForm() {
    setState(() {
      age = 50;
      gender = null;
      foodHabit = null;
      badHabit = null;
      sleepHours = null;
      pdfPath = null;
      healthIssues.clear();
      weight.clear();
      height.clear();
      resultText = "How long will you live";
      lifespanText = "year | month | day";
    });
  }

  @override
  void dispose() {
    healthIssues.dispose();
    weight.dispose();
    height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("AngelSoul Life"),
        centerTitle: true,
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: resetForm,
            tooltip: "Reset",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AGE SLIDER
            const Text("Age", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("0"),
                Expanded(
                  child: Slider(
                    value: age,
                    min: 0,
                    max: 100,
                    divisions: 100,
                    activeColor: Colors.blueAccent,
                    label: age.round().toString(),
                    onChanged: (value) => setState(() => age = value),
                  ),
                ),
                const Text("100"),
              ],
            ),
            Center(child: Text(age.toStringAsFixed(0), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),

            const SizedBox(height: 20),

            // GENDER
            const Text("Gender", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text("Male"),
                  selected: gender == 'Male',
                  onSelected: (_) => setState(() => gender = 'Male'),
                ),
                const SizedBox(width: 10),
                ChoiceChip(
                  label: const Text("Female"),
                  selected: gender == 'Female',
                  onSelected: (_) => setState(() => gender = 'Female'),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // HEALTH REPORTS
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pickPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: Text(pdfPath == null ? "Upload Health Report (Optional)" : "PDF Selected: ${pdfPath!.split('/').last}"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                      foregroundColor: Colors.black,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // FOOD HABITS DROPDOWN
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Food Habits"),
              value: foodHabit,
              items: foodOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => foodHabit = val),
            ),

            const SizedBox(height: 20),

            // BAD HABITS
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Bad Habits"),
              value: badHabit,
              items: badHabitOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => badHabit = val),
            ),

            const SizedBox(height: 20),

            // HEALTH ISSUES
            TextField(
              controller: healthIssues,
              decoration: const InputDecoration(labelText: "Health Issues (optional)"),
              keyboardType: TextInputType.text,
            ),

            const SizedBox(height: 20),

            // SLEEP HOURS
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: "Sleeping Hours"),
              value: sleepHours,
              items: sleepOptions.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (val) => setState(() => sleepHours = val),
            ),

            const SizedBox(height: 20),

            // WEIGHT
            TextField(
              controller: weight,
              decoration: const InputDecoration(labelText: "Weight (kg)"),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),

            const SizedBox(height: 20),

            // HEIGHT
            TextField(
              controller: height,
              decoration: const InputDecoration(labelText: "Height (cm)"),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),

            const SizedBox(height: 30),

            // BUTTON + RESULT
            Center(
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: calculateLifespan,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text("Let's Go", style: TextStyle(fontSize: 18)),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.black54),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text("Result", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 6),
                        Text(resultText),
                        Text(lifespanText, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}