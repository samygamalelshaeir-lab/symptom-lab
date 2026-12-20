# Scripted ranking checks

These are 12 authored fictional cases, not patients or a blind test. Condition targets are fixture labels, not diagnoses. All ranking cases simulate “no” to every emergency question and mild/stable examples unless noted; dedicated emergency behavior is tested separately. A rank measures agreement with this fixture only. Unspecified answers were “not sure,” not silently “no.” Context fields are not part of the score.

## 1. URTI

- Input: Runny nose, cough and sore throat
- Recognized keyword suggestions: Runny or blocked nose, Cough, Sore throat
- User confirmed on the checklist: Runny or blocked nose, Cough, Sore throat
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Do the aches affect muscles across your body? → no / Is the cough bringing up unusually colored or extra phlegm? → no / Are one or both eyes very itchy? → no / Are you sweating much more than usual? → unsure
- Top three: Bronchitis / Influenza / URTI. Target rank: 3.

## 2. Influenza

- Input: عندي سخونية وجسمي مكسر وكحة ورعشة
- Recognized keyword suggestions: Cough, Fever, Chills, Widespread muscle aches
- User confirmed on the checklist: Fever, Widespread muscle aches, Cough, Chills
- Follow-ups in order: Is your appetite reduced, or do you feel full sooner? → unsure / Is the cough bringing up unusually colored or extra phlegm? → no / Have you felt confused or disorientated lately? → unsure / Have you noticed any unusual bleeding or bruising related to your consultation today? → unsure / Are you sweating much more than usual? → unsure
- Top three: Influenza / Pneumonia / Ebola. Target rank: 1.

## 3. Allergic sinusitis

- Input: عندي رشح وعينيا بتحكني ومناخيري بتحكني
- Recognized keyword suggestions: Runny or blocked nose, Very itchy eyes, Itchy nose or back of throat
- User confirmed on the checklist: Runny or blocked nose, Very itchy eyes, Itchy nose or back of throat
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Do you feel that your eyes produce excessive tears? → unsure / Is the discharge from your nose yellow or green? → no / Did you previously, or do you currently, have any weakness/paralysis in one or more of your limbs or in your face? → unsure / Is there a cough? → no
- Top three: Allergic sinusitis. Target rank: 1.

## 4. Acute rhinosinusitis

- Input: Green nasal discharge, blocked nose, loss of smell
- Recognized keyword suggestions: Yellow or green nasal discharge, Runny or blocked nose, Loss of smell
- User confirmed on the checklist: Yellow or green nasal discharge, Runny or blocked nose, Loss of smell
- Follow-ups in order: Did you feel feverish or measure a fever? → yes / Are you more irritable or has your mood been very unstable recently? → unsure / Have you been coughing up blood? → unsure / Is there a cough? → no / Does the person have a whooping cough? → unsure
- Top three: Acute rhinosinusitis / Chronic rhinosinusitis / Croup. Target rank: 1.

## 5. Acute laryngitis

- Input: صوتي مبحوح وعندي كحة وحرارة
- Recognized keyword suggestions: Cough, Fever, Hoarse or changed voice
- User confirmed on the checklist: Hoarse or changed voice, Cough, Fever
- Follow-ups in order: Do you have pain that improves when you lean forward? → unsure / Do you have difficulty swallowing, or have a feeling of discomfort/blockage when swallowing? → unsure / Are you more irritable or has your mood been very unstable recently? → unsure / Have you noticed that you produce more saliva than usual? → unsure / Have you had an involuntary weight loss over the last 3 months? → unsure
- Top three: Acute laryngitis / Epiglottitis / Acute otitis media. Target rank: 1.

## 6. Bronchitis

- Input: Cough with yellow phlegm, worse at night
- Recognized keyword suggestions: Cough, Unusual or discolored phlegm, Symptoms stronger at night
- User confirmed on the checklist: Cough, Unusual or discolored phlegm, Symptoms stronger at night
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Do you hear a whistling sound breathing out? → yes / Did you have chills or shivering? → no / Is your throat sore? → unsure / Have you been coughing up blood? → unsure
- Top three: Bronchitis / Acute COPD exacerbation / infection / Bronchospasm / acute asthma exacerbation. Target rank: 1.

## 7. GERD

- Input: عندي حموضة وبتزيد بعد الاكل وبتزيد لما اتمدد
- Recognized keyword suggestions: Burning rising from stomach to throat, Worse after eating
- User confirmed on the checklist: Burning rising from stomach to throat, Worse after eating, Worse lying down, better sitting up
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Do you have bouts of choking or shortness of breath that wake you up at night? → unsure / Have you gained weight recently? → unsure / Have you recently had stools that were black (like coal)? → unsure / Have you recently thrown up blood or something resembling coffee beans? → unsure
- Top three: GERD. Target rank: 1.

## 8. Pneumonia

- Input: Cough, fever, chills, green phlegm and generally unwell
- Recognized keyword suggestions: Cough, Fever, Chills, Unusual or discolored phlegm, New tiredness or feeling generally unwell
- User confirmed on the checklist: Cough, Fever, Chills, Unusual or discolored phlegm, New tiredness or feeling generally unwell
- Follow-ups in order: Do symptoms get stronger at night? → unsure / Is your appetite reduced, or do you feel full sooner? → yes / Are you sweating much more than usual? → unsure / Do you have any lesions, redness or problems on your skin that you believe are related to the condition you are consulting for? → unsure / Is your throat sore? → no
- Top three: Pneumonia / Influenza / URTI. Target rank: 1.

## 9. Influenza

- Input: Hairline example: fever and a cough with no other details
- Recognized keyword suggestions: Cough, Fever
- User confirmed on the checklist: Fever, Cough
- Follow-ups in order: Have you been coughing up blood? → unsure / Has your voice become hoarse, deeper, or softer? → unsure / Are you more irritable or has your mood been very unstable recently? → unsure / Have you had an involuntary weight loss over the last 3 months? → unsure / Is your nose running or blocked? → unsure
- Top three: Acute laryngitis / Acute otitis media / Tuberculosis. Target rank: 10.

## 10. Allergic sinusitis

- Input: Runny nose and cough; cannot say what else
- Recognized keyword suggestions: Cough, Runny or blocked nose
- User confirmed on the checklist: Runny or blocked nose, Cough
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Are one or both eyes very itchy? → unsure / Is the nose or back of the throat itchy? → unsure / Is the discharge from your nose yellow or green? → unsure / Have you lost your sense of smell? → unsure
- Top three: Allergic sinusitis / Chronic rhinosinusitis / Acute otitis media. Target rank: 1.

## 11. URTI

- Input: I have only a runny nose
- Recognized keyword suggestions: Runny or blocked nose
- User confirmed on the checklist: Runny or blocked nose
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Are one or both eyes very itchy? → no / Do you feel that your eyes produce excessive tears? → unsure / Is the discharge from your nose yellow or green? → no / Do you ever temporarily stop breathing while you’re asleep? → unsure
- Top three: No match shown. Target rank: not shown.

## 12. Chronic rhinosinusitis

- Input: الإفرازات من الأنف خضرا والشم راح؛ مثال مدته شهرين
- Recognized keyword suggestions: None
- User confirmed on the checklist: Yellow or green nasal discharge, Loss of smell
- Follow-ups in order: Did you feel feverish or measure a fever? → no / Is your nose running or blocked? → unsure / Is there a cough? → no / Do you have pain somewhere, related to your reason for consulting? → unsure
- Top three: Chronic rhinosinusitis / Acute rhinosinusitis. Target rank: 1.

**Top 1: 9/12. Top 3: 10/12. Shown at any rank: 11/12.** These numbers must not be used as accuracy for real diagnosis.

Source limits: broad links overlap and are not probabilities. The engine uses only binary question maps, so it cannot reliably separate acute and chronic profiles by duration. Sparse inputs can be misordered or withheld. Conditions outside DDXPlus, including COVID-19, cannot appear.
