import 'package:cli/cli.dart' as cli;

// importing the dart input/output
import 'dart:io';

// adding a version constant
const version = '0.0.1';

void main(List<String> arguments) {
  // print('Hello world: ${cli.calculate()}!');
  // print("Hello, Dart!");
  if (arguments.isEmpty) {
    printUsage();
  } else if (arguments.first == 'version') {
    print("Dartpedia CLI version $version");
  } else if (arguments.first == 'search') {
    // adding the input argument statements
    final inputArgs = arguments.length > 1 ? arguments.sublist(1) : null;
    searchWikipedia(inputArgs);
  } else {
    printUsage();
  }
}

// adding the search wikipedia function
void searchWikipedia(List<String>? arguments) {
  final String articleTitle;

  // if the user didn't pass in arguments, request an article title.
  if (arguments == null || arguments.isEmpty) {
    print("Please provide an article title.");
    // await input and provide a default empty string if the input is null.
    articleTitle = stdin.readLineSync() ?? '';
  } else {
    // otherwise, join the arguments into a single string.
    articleTitle = arguments.join(' ');
  }

  print("Current article title: $articleTitle");
}

// adding the print usage function
void printUsage() {
  print(
    "The following commands are valid: 'help', 'version', 'search <ARTICLE-TITLE>'",
  );
}
