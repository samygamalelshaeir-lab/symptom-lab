// Treatment guidance shown per pattern on the results screen.
//
// Every line was written from an NHS page that was read for this release, and
// each block cites the pages it came from. Nothing is added from memory: where a
// page gives no home care for a pattern, the block says so; where a page names
// no medicine, no medicine is listed.
//
// Doses are the standard adult doses printed on the NHS medicine pages, quoted
// with their own source, and the block says on screen that a pharmacist or
// doctor adjusts them for pregnancy, other conditions or other medicines.
//
// This is not a prescription and not a diagnosis. The emergency banner above the
// results keeps its own rules; nothing here can suppress it.

import 'catalog.dart';
import 'treatment_data.dart';

class Med {
  const Med(this.name, this.dose, this.source, this.url);
  final Copy name;
  final Copy dose;
  final Copy source;
  final String url;
}

class Treatment {
  const Treatment({
    required this.home,
    required this.avoid,
    required this.meds,
    required this.seeGp,
    required this.urgent,
    required this.sources,
    this.medicineNote,
  });

  final List<Copy> home;
  final List<Copy> avoid;
  final List<Med> meds;
  final List<Copy> seeGp;
  final List<Copy> urgent;
  final List<(Copy, String)> sources;
  final Copy? medicineNote;
}

/// The line under every medicine list. Kept in one place so it cannot drift.
const standardDoseNote = Copy(
  'This is the standard adult dose. A pharmacist or doctor adjusts it for pregnancy, other conditions, or other medicines you take.',
  'دي الجرعة القياسية للكبار. الصيدلي أو الدكتور هو اللي بيعدّلها لو فيه حمل، أو أمراض تانية، أو أدوية بتاخدها.',
);

/// Merged from the data file so an entry can be fixed in one place.
final treatments = <String, Treatment>{
  ...respiratoryTreatments,
  ...otherTreatments,
};

/// The block for a pattern: its own guidance, or the honest "nothing was found
/// for this one" text with the warning signs that hold everywhere.
Treatment treatmentFor(String conditionId) =>
    treatments[conditionId] ?? assessOnly;

bool hasOwnGuidance(String conditionId) => treatments.containsKey(conditionId);
