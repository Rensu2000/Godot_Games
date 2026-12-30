extends Node
## QuestionData - Autoload containing all quiz questions

# Question structure: { "question": String, "choices": Array[String], "answer_index": int }

var logic_questions: Array = [
	{
		"question": "If all roses are flowers and some flowers fade quickly, can we conclude that some roses fade quickly?",
		"choices": ["Yes", "No", "Maybe", "Cannot be determined"],
		"answer_index": 3
	},
	{
		"question": "What comes next in the sequence: 2, 6, 12, 20, 30, ?",
		"choices": ["40", "42", "44", "48"],
		"answer_index": 1
	},
	{
		"question": "If it takes 5 machines 5 minutes to make 5 widgets, how long would it take 100 machines to make 100 widgets?",
		"choices": ["100 minutes", "5 minutes", "20 minutes", "1 minute"],
		"answer_index": 1
	},
	{
		"question": "A bat and a ball cost $1.10 in total. The bat costs $1.00 more than the ball. How much does the ball cost?",
		"choices": ["$0.10", "$0.05", "$0.15", "$0.01"],
		"answer_index": 1
	},
	{
		"question": "Which word does NOT belong: Apple, Banana, Carrot, Orange?",
		"choices": ["Apple", "Banana", "Carrot", "Orange"],
		"answer_index": 2
	},
	{
		"question": "If you rearrange the letters 'CIFAIPC', you get the name of a:",
		"choices": ["Country", "Ocean", "City", "Animal"],
		"answer_index": 1
	},
	{
		"question": "A farmer has 17 sheep. All but 9 die. How many sheep does the farmer have left?",
		"choices": ["8", "9", "17", "0"],
		"answer_index": 1
	},
	{
		"question": "What is the next letter in the sequence: O, T, T, F, F, S, S, ?",
		"choices": ["E", "N", "T", "O"],
		"answer_index": 0
	},
	{
		"question": "If two's company and three's a crowd, what are four and five?",
		"choices": ["A party", "Nine", "A group", "Too many"],
		"answer_index": 1
	},
	{
		"question": "Complete the analogy: Book is to Reading as Fork is to:",
		"choices": ["Drawing", "Writing", "Eating", "Cooking"],
		"answer_index": 2
	},
	{
		"question": "How many times can you subtract 5 from 25?",
		"choices": ["5 times", "4 times", "1 time", "Infinite times"],
		"answer_index": 2
	},
	{
		"question": "If there are 3 apples and you take away 2, how many do you have?",
		"choices": ["1", "2", "3", "0"],
		"answer_index": 1
	}
]

var math_questions: Array = [
	{
		"question": "What is 15% of 200?",
		"choices": ["15", "20", "30", "35"],
		"answer_index": 2
	},
	{
		"question": "What is the square root of 144?",
		"choices": ["11", "12", "13", "14"],
		"answer_index": 1
	},
	{
		"question": "If x + 7 = 15, what is x?",
		"choices": ["7", "8", "9", "22"],
		"answer_index": 1
	},
	{
		"question": "What is 3/4 expressed as a decimal?",
		"choices": ["0.25", "0.50", "0.75", "0.80"],
		"answer_index": 2
	},
	{
		"question": "What is the area of a rectangle with length 8 and width 5?",
		"choices": ["13", "26", "40", "80"],
		"answer_index": 2
	},
	{
		"question": "What is 7 × 8?",
		"choices": ["54", "56", "58", "64"],
		"answer_index": 1
	},
	{
		"question": "What is 1000 ÷ 8?",
		"choices": ["120", "125", "130", "150"],
		"answer_index": 1
	},
	{
		"question": "What is 2 to the power of 5?",
		"choices": ["10", "16", "32", "64"],
		"answer_index": 2
	},
	{
		"question": "What is the perimeter of a square with side length 9?",
		"choices": ["18", "27", "36", "81"],
		"answer_index": 2
	},
	{
		"question": "What is 45 + 67 + 88?",
		"choices": ["190", "200", "210", "220"],
		"answer_index": 1
	},
	{
		"question": "If a triangle has angles of 60° and 70°, what is the third angle?",
		"choices": ["40°", "50°", "60°", "70°"],
		"answer_index": 1
	},
	{
		"question": "What is the value of π (pi) rounded to 2 decimal places?",
		"choices": ["3.12", "3.14", "3.16", "3.18"],
		"answer_index": 1
	}
]

var general_questions: Array = [
	{
		"question": "What is the capital of France?",
		"choices": ["London", "Berlin", "Paris", "Madrid"],
		"answer_index": 2
	},
	{
		"question": "Which planet is known as the Red Planet?",
		"choices": ["Venus", "Mars", "Jupiter", "Saturn"],
		"answer_index": 1
	},
	{
		"question": "What is the largest ocean on Earth?",
		"choices": ["Atlantic", "Indian", "Arctic", "Pacific"],
		"answer_index": 3
	},
	{
		"question": "Who wrote 'Romeo and Juliet'?",
		"choices": ["Charles Dickens", "William Shakespeare", "Jane Austen", "Mark Twain"],
		"answer_index": 1
	},
	{
		"question": "What is the chemical symbol for gold?",
		"choices": ["Go", "Gd", "Au", "Ag"],
		"answer_index": 2
	},
	{
		"question": "How many continents are there on Earth?",
		"choices": ["5", "6", "7", "8"],
		"answer_index": 2
	},
	{
		"question": "What is the largest mammal in the world?",
		"choices": ["Elephant", "Blue Whale", "Giraffe", "Hippopotamus"],
		"answer_index": 1
	},
	{
		"question": "In which year did World War II end?",
		"choices": ["1943", "1944", "1945", "1946"],
		"answer_index": 2
	},
	{
		"question": "What is the hardest natural substance on Earth?",
		"choices": ["Gold", "Iron", "Diamond", "Platinum"],
		"answer_index": 2
	},
	{
		"question": "Which country is home to the kangaroo?",
		"choices": ["New Zealand", "South Africa", "India", "Australia"],
		"answer_index": 3
	},
	{
		"question": "What is the smallest prime number?",
		"choices": ["0", "1", "2", "3"],
		"answer_index": 2
	},
	{
		"question": "Who painted the Mona Lisa?",
		"choices": ["Michelangelo", "Leonardo da Vinci", "Raphael", "Van Gogh"],
		"answer_index": 1
	}
]

# Get questions for a specific category
func get_questions(category: String) -> Array:
	match category:
		"logic":
			return logic_questions.duplicate(true)
		"math":
			return math_questions.duplicate(true)
		"general":
			return general_questions.duplicate(true)
		_:
			return logic_questions.duplicate(true)

# Get shuffled questions for a category
func get_shuffled_questions(category: String, count: int = 10) -> Array:
	var questions = get_questions(category)
	questions.shuffle()
	return questions.slice(0, mini(count, questions.size()))
