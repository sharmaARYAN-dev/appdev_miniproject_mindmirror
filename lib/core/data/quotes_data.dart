class QuotesData {
  static const List<Map<String, String>> quotes = [
    {
      'quote': 'The first principle is that you must not fool yourself — and you are the easiest person to fool.',
      'author': 'Richard Feynman',
    },
    {
      'quote': 'It is the mark of an educated mind to be able to entertain a thought without accepting it.',
      'author': 'Aristotle',
    },
    {
      'quote': 'Doubt is not a pleasant condition, but certainty is absurd.',
      'author': 'Voltaire',
    },
    {
      'quote': 'The greatest enemy of knowledge is not ignorance, it is the illusion of knowledge.',
      'author': 'Stephen Hawking',
    },
    {
      'quote': 'We don\'t see things as they are, we see them as we are.',
      'author': 'Anaïs Nin',
    },
    {
      'quote': 'The eye sees only what the mind is prepared to comprehend.',
      'author': 'Robertson Davies',
    },
    {
      'quote': 'Thinking is difficult, that\'s why most people judge.',
      'author': 'Carl Jung',
    },
    {
      'quote': 'The measure of intelligence is the ability to change.',
      'author': 'Albert Einstein',
    },
    {
      'quote': 'It ain\'t what you don\'t know that gets you into trouble. It\'s what you know for sure that just ain\'t so.',
      'author': 'Mark Twain',
    },
    {
      'quote': 'The mind is everything. What you think you become.',
      'author': 'Buddha',
    },
    {
      'quote': 'Question everything. Learn something. Answer nothing.',
      'author': 'Euripides',
    },
    {
      'quote': 'The unexamined life is not worth living.',
      'author': 'Socrates',
    },
    {
      'quote': 'Prejudices are what fools use for reason.',
      'author': 'Voltaire',
    },
    {
      'quote': 'We are what we repeatedly do. Excellence, then, is not an act, but a habit.',
      'author': 'Aristotle',
    },
    {
      'quote': 'The only true wisdom is in knowing you know nothing.',
      'author': 'Socrates',
    },
    {
      'quote': 'To find yourself, think for yourself.',
      'author': 'Socrates',
    },
    {
      'quote': 'Knowing yourself is the beginning of all wisdom.',
      'author': 'Aristotle',
    },
    {
      'quote': 'The mind is not a vessel to be filled, but a fire to be kindled.',
      'author': 'Plutarch',
    },
    {
      'quote': 'In the beginner\'s mind there are many possibilities, but in the expert\'s there are few.',
      'author': 'Shunryu Suzuki',
    },
    {
      'quote': 'The wise man knows he knows nothing, the fool thinks he knows all.',
      'author': 'Lao Tzu',
    },
  ];

  static const Map<String, List<String>> biasTips = {
    'confirmation_bias': [
      'Actively seek out information that contradicts your beliefs',
      'Ask yourself: "What would change my mind about this?"',
      'Consider the opposite perspective before making a decision',
      'Consult diverse sources, not just those that agree with you',
    ],
    'anchoring_bias': [
      'Research independently before accepting any initial number or value',
      'Consider multiple reference points, not just the first one',
      'Ask: "Is this anchor relevant to my decision?"',
      'Take time to gather more data before committing',
    ],
    'availability_heuristic': [
      'Look at statistical data, not just memorable examples',
      'Ask: "Is this recent event truly representative?"',
      'Consider base rates and long-term trends',
      'Don\'t let vivid stories override objective analysis',
    ],
    'sunk_cost_fallacy': [
      'Focus on future costs and benefits, not past investments',
      'Ask: "Would I make this choice if I were starting fresh?"',
      'Past costs are gone - they shouldn\'t influence future decisions',
      'Be willing to cut losses and change direction',
    ],
    'bandwagon_effect': [
      'Evaluate decisions based on your own analysis, not popularity',
      'Ask: "Would I do this if no one else was?"',
      'Remember: The crowd can be wrong',
      'Make independent judgments before considering others\' opinions',
    ],
  };

  static String getRandomQuote() {
    final random = DateTime.now().millisecondsSinceEpoch % quotes.length;
    return '${quotes[random]['quote']}\n— ${quotes[random]['author']}';
  }

  static Map<String, String> getQuoteData() {
    final random = DateTime.now().millisecondsSinceEpoch % quotes.length;
    return quotes[random];
  }

  static List<String> getTipsForBias(String biasId) {
    return biasTips[biasId] ?? [];
  }

  static String getInsightForBias(String biasId) {
    final insights = {
      'confirmation_bias': 'You tend to favor information that confirms your existing beliefs. This is one of the most common cognitive biases.',
      'anchoring_bias': 'You\'re influenced by the first piece of information you encounter. This can lead to poor decisions in negotiations and purchases.',
      'availability_heuristic': 'You rely too heavily on immediate examples that come to mind. Recent or vivid events can distort your perception of reality.',
      'sunk_cost_fallacy': 'You\'re letting past investments influence future decisions. This prevents you from making optimal choices.',
      'bandwagon_effect': 'You\'re influenced by what others are doing. Independent thinking is crucial for good decision-making.',
    };
    return insights[biasId] ?? 'Understanding this bias will help you make better decisions.';
  }
}
