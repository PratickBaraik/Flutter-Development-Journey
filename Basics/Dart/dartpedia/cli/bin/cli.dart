// import 'package:cli/cli.dart' as cli;
import 'dart:io'; // for dart input/output

// setting the version of the file
const version = '0.0.1';

void main(List<String> arguments) {
  if (arguments.isEmpty || arguments.first == 'help') {
    printUsage();
  } else if (arguments.first == 'version') {
    print('Dartpedia CLI version $version');
  } else if (arguments.first == 'search') {
    // Add this new block:
    final inputArgs = arguments.length > 1 ? arguments.sublist(1) : null;
    searchWikipedia(inputArgs);
  } else {
    printUsage();
  }
}

// search function
void searchWikipedia(List<String>? arguments) {
  // print('searchWikipedia received arguments: $arguments');
  final String articleTitle;

  // if no arguments passed, requests an article title
  if (arguments == null || arguments.isEmpty) {
    print('Please provide an article title.');
    // await input and provide a default empty string if the input is null.
    articleTitle = stdin.readLineSync() ?? '';
  } else {
    // otherwise, join the arguments into a single string
    articleTitle = arguments.join(' ');
  }

  // print('Current article title: $articleTitle');
  print('Searching for $articleTitle, please wait!');
  print('Found it!');
  print('The article is here.');
}

// print usage function
void printUsage() {
  print(
    "The following commands are valid: 'help', 'version', 'search <ARTICLE-TITLE>'",
  );
}
