## what we need
- model/: Contains the classes representing the business domain.
- service/: Contains the business operations and rules.
- test/: Contains tests for the service operations.

**Model layer**: The Model layer represents the objects and concepts of your business domain. Design your classes using
appropriate Object-Oriented Programming (OOP) principles.

***Requirenment*** for model layer: Mandatory Requirements
- At least 3 classes or entities.
- At least 2 composition or aggregation relationship.
- Appropriate constructors, attributes, and methods.

**Service Layer**: The Service layer implements the business operations performed using your model objects.
The model represents the things in the system; the service defines what the system can do with them.

***Requirenment*** for service layer: Mandatory Requirements
- At least 3 meaningful business operations.
- Operations that use your model objects.
- At least 1 operation involving multiple entities.
- At least 1 business rule or validation.

**Test Layer**: The Test layer verifies that your service operations behave correctly under different conditions.
***Mandatory Requirements***
- Verify the correctness of your business operations.
- Cover different business scenarios.
- Include at least 5 test cases in total.
Your test cases must cover:
- Normal cases: Valid inputs and expected successful operations.
- Invalid cases: Invalid inputs or operations that violate business rules.
- Boundary or special cases: Edge conditions that may affect the result.

![Note] this is just the requirenments that we need to meet the standard, therefore you don't have to follow this.

## what we have

### Model (`lib/model/`)

12 classes using OOP inheritance (abstract base + Sign/Law subclasses, no enum).

Composition relationships:
- `Topic` → `List<Lesson>` (`SignTopic` → `List<SignLesson>`, `LawTopic` → `List<LawLesson>`)
- `Quiz` → `List<Question>` (`SignQuiz` → `List<SignQuestion>`, `LawQuiz` → `List<LawQuestion>`)
- `Quiz` → `List<QuizResult>`

| Base (abstract) | Sign | Law |
|---|---|---|
| `Topic` | `SignTopic` (lessons) | `LawTopic` (lessons) |
| `Lesson` | `SignLesson` (imgPath, content) | `LawLesson` (question, answer) |
| `Question` | `SignQuestion` (imgPath) | `LawQuestion` |
| `Quiz` | `SignQuiz` | `LawQuiz` |

Extra: `PdfTopic` (pdfPath, no quiz) and `QuizResult` (score, totalQuestions, date). All fields are `final`, constructors are `const`.

### Service (`lib/service/quiz_service.dart`)

8 business operations on the model objects:

| # | Operation | Does | Requirement |
|---|---|---|---|
| 1 | `isCorrect(Question, int)` → `bool` | checks if the selected option is correct | business rule |
| 2 | `gradeQuiz(...)` → `QuizResult` | counts correct answers, validates every question is answered with a valid index | multi-entity + validation |
| 3 | `recordResult(Quiz, QuizResult)` → `Quiz` | immutable rebuild to add a result to the history | multi-entity |
| 4 | `combineQuestions(List<Quiz>)` → `List<Question>` | merges sign + law questions for "All quiz" | multi-entity |
| 5 | `isWeak(QuizResult)` → `bool` | score under 70% → weak topic | business rule |
| 6 | `latestResult(Quiz)` → `QuizResult?` | most recent attempt (dashboard) | – |
| 7 | `topicScorePercent(Quiz)` → `int` | latest score as whole-number percent | – |
| 8 | `shuffleQuestions(List<Question>)` → `List<Question>` | new list in random order | – |

**Operation preconditions:**

| Operation | Precondition |
|---|---|
| `gradeQuiz` | every question id must have an answer; the index must be in range — else `ArgumentError` |
| `recordResult` | `quiz` must be `SignQuiz` or `LawQuiz` — else `ArgumentError` |
| others | none — they handle empty / edge inputs gracefully (return `null` or `0`) |


### Test (`test/quiz_service_test.dart`)

17 test cases, all passing.

| Category | Cases |
|---|---|
| Normal | `isCorrect`; `gradeQuiz` all correct; `gradeQuiz` all wrong; `recordResult` adds + keeps original; `recordResult` appends; `combineQuestions`; `latestResult`; `topicScorePercent` rounding; `shuffleQuestions` |
| Invalid | `gradeQuiz` missing answer → throws; `gradeQuiz` out-of-range index → throws |
| Boundary | `gradeQuiz` empty list; `isWeak` at 0 total; `isWeak` at exactly 70%; `latestResult` no history → null; `topicScorePercent` no history → 0 |

## 
