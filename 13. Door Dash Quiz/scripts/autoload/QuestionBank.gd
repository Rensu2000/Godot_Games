extends Node

# Question Bank for Door Dash Quiz
# Each question has: question text, 3 options, and correct answer index (0-2)

var questions = [
	{
		"question": "What is 5 + 7?",
		"options": ["10", "12", "14"],
		"correct": 1
	},
	{
		"question": "What is the capital of France?",
		"options": ["London", "Berlin", "Paris"],
		"correct": 2
	},
	{
		"question": "How many days are in a week?",
		"options": ["5", "7", "10"],
		"correct": 1
	},
	{
		"question": "What planet is known as the Red Planet?",
		"options": ["Venus", "Mars", "Jupiter"],
		"correct": 1
	},
	{
		"question": "What is 15 - 8?",
		"options": ["6", "7", "8"],
		"correct": 1
	},
	{
		"question": "How many legs does a spider have?",
		"options": ["6", "8", "10"],
		"correct": 1
	},
	{
		"question": "What is 9 x 3?",
		"options": ["21", "27", "24"],
		"correct": 1
	},
	{
		"question": "What is the largest ocean?",
		"options": ["Atlantic", "Indian", "Pacific"],
		"correct": 2
	},
	{
		"question": "How many colors are in a rainbow?",
		"options": ["5", "7", "9"],
		"correct": 1
	},
	{
		"question": "What is 100 ÷ 4?",
		"options": ["20", "25", "30"],
		"correct": 1
	},
	{
		"question": "Which animal is the King of the Jungle?",
		"options": ["Tiger", "Lion", "Elephant"],
		"correct": 1
	},
	{
		"question": "What is 8 + 6?",
		"options": ["12", "14", "16"],
		"correct": 1
	},
	{
		"question": "How many months have 31 days?",
		"options": ["5", "7", "12"],
		"correct": 1
	},
	{
		"question": "What is the freezing point of water in Celsius?",
		"options": ["-10°C", "0°C", "10°C"],
		"correct": 1
	},
	{
		"question": "What is 7 x 7?",
		"options": ["42", "49", "56"],
		"correct": 1
	},
	{
		"question": "Which planet is closest to the Sun?",
		"options": ["Venus", "Mercury", "Earth"],
		"correct": 1
	},
	{
		"question": "How many sides does a hexagon have?",
		"options": ["5", "6", "8"],
		"correct": 1
	},
	{
		"question": "What is 20 + 15?",
		"options": ["30", "35", "40"],
		"correct": 1
	},
	{
		"question": "What is the largest mammal?",
		"options": ["Elephant", "Blue Whale", "Giraffe"],
		"correct": 1
	},
	{
		"question": "How many minutes are in an hour?",
		"options": ["30", "60", "90"],
		"correct": 1
	},
	{
		"question": "What is 12 x 5?",
		"options": ["50", "60", "70"],
		"correct": 1
	},
	{
		"question": "What color do you get mixing red and blue?",
		"options": ["Green", "Purple", "Orange"],
		"correct": 1
	},
	{
		"question": "How many continents are there?",
		"options": ["5", "6", "7"],
		"correct": 2
	},
	{
		"question": "What is 45 ÷ 9?",
		"options": ["4", "5", "6"],
		"correct": 1
	},
	{
		"question": "Which gas do plants breathe in?",
		"options": ["Oxygen", "Nitrogen", "Carbon Dioxide"],
		"correct": 2
	}
]

var used_indices = []

func _ready():
	randomize()

# Get a random question that hasn't been used yet
func get_random_question() -> Dictionary:
	# Reset if all questions have been used
	if used_indices.size() >= questions.size():
		used_indices.clear()
	
	var available_indices = []
	for i in range(questions.size()):
		if i not in used_indices:
			available_indices.append(i)
	
	var random_index = available_indices[randi() % available_indices.size()]
	used_indices.append(random_index)
	
	return questions[random_index]

# Reset the question bank (for new game)
func reset():
	used_indices.clear()
