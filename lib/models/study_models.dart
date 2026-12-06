// Model pendukung: rumus, satuan SI, prompt Feynman, soal hitungan bertahap.

/// Satu rumus pada lembar rumus. [latex] memakai subset LaTeX (lihat MathTex).
class Formula {
  final String id;
  final String subjectId;
  final String name;
  final String latex;
  final String description;
  final String units; // satuan hasil

  const Formula({
    required this.id,
    required this.subjectId,
    required this.name,
    required this.latex,
    this.description = '',
    this.units = '',
  });

  factory Formula.fromJson(Map<String, dynamic> j, String subjectId) => Formula(
        id: j['id'] as String,
        subjectId: subjectId,
        name: j['name'] as String,
        latex: j['latex'] as String,
        description: (j['description'] ?? '') as String,
        units: (j['units'] ?? '') as String,
      );
}

/// Baris tabel satuan SI pada sebuah mata kuliah.
class UnitRef {
  final String quantity; // besaran
  final String symbol; // simbol
  final String unit; // satuan SI
  final String note; // catatan (mis. satuan turunan / konversi)

  const UnitRef({
    required this.quantity,
    required this.symbol,
    required this.unit,
    this.note = '',
  });

  factory UnitRef.fromJson(Map<String, dynamic> j) => UnitRef(
        quantity: j['quantity'] as String,
        symbol: (j['symbol'] ?? '') as String,
        unit: (j['unit'] ?? '') as String,
        note: (j['note'] ?? '') as String,
      );
}

/// Prompt mode Feynman: pengguna menjelaskan konsep dengan kata sendiri.
class FeynmanPrompt {
  final String id;
  final String subjectId;
  final String concept;
  final String reference; // penjelasan acuan untuk pembanding

  const FeynmanPrompt({
    required this.id,
    required this.subjectId,
    required this.concept,
    required this.reference,
  });

  factory FeynmanPrompt.fromJson(Map<String, dynamic> j, String subjectId) =>
      FeynmanPrompt(
        id: j['id'] as String,
        subjectId: subjectId,
        concept: j['concept'] as String,
        reference: j['reference'] as String,
      );
}

/// Satu langkah penyelesaian (Diketahui / Ditanya / Rumus / Substitusi / Jawaban).
class WorkedStep {
  final String label;
  final String text;

  const WorkedStep({required this.label, required this.text});

  factory WorkedStep.fromJson(Map<String, dynamic> j) => WorkedStep(
        label: j['label'] as String,
        text: j['text'] as String,
      );
}

/// Soal hitungan bertahap; langkah dibuka satu per satu oleh pengguna.
class WorkedProblem {
  final String id;
  final String subjectId;
  final String title;
  final String problem;
  final List<WorkedStep> steps;
  final String note;

  const WorkedProblem({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.problem,
    required this.steps,
    this.note = '',
  });

  factory WorkedProblem.fromJson(Map<String, dynamic> j, String subjectId) =>
      WorkedProblem(
        id: j['id'] as String,
        subjectId: subjectId,
        title: j['title'] as String,
        problem: j['problem'] as String,
        steps: ((j['steps'] as List?) ?? const [])
            .map((e) => WorkedStep.fromJson(e as Map<String, dynamic>))
            .toList(),
        note: (j['note'] ?? '') as String,
      );
}
