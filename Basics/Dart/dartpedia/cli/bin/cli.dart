// ============================================================
// MODULE: CLI ENTRY POINT
// Purpose: Parses command-line arguments and dispatches commands.
// Future additions: Add new commands in `main()` and update
// `printUsage()` so users can discover them.
// ============================================================

import 'dart:convert';
import 'dart:io';

// importing the package for command_runner
import 'package:command_runner/command_runner.dart';

import 'package:http/http.dart' as http;

/// Current version of the Dartpedia CLI.
const String version = '0.0.1';

/// Wikipedia host used for all article-summary requests.
const String wikipediaHost = 'en.wikipedia.org';

/// Entry point for the Dartpedia command-line application.
///
/// Supported commands:
/// - `help`: Displays usage information.
/// - `version`: Displays the application version.
/// - `wikipedia <title>`: Fetches a Wikipedia article summary.
Future<void> main(List<String> arguments) async {
  // create an instance of your new CommandRunner and await its execution
  var runner = CommandRunner();
  await runner.run(arguments);

  // // No command or explicit help request: show usage instructions.
  // if (arguments.isEmpty || arguments.first == 'help') {
  //   printUsage();
  //   return;
  // }

  // // Display the installed CLI version.
  // if (arguments.first == 'version') {
  //   print('Dartpedia CLI version $version');
  //   return;
  // }

  // // Fetch and display a Wikipedia article summary.
  // if (arguments.first == 'dartpedia') {
  //   // Use command-line arguments after `wikipedia`, if provided.
  //   // Example: `dartpedia wikipedia Albert Einstein`
  //   final title = arguments.length > 1
  //       ? arguments.sublist(1).join(' ')
  //       : await readArticleTitle();

  //   // Treat blank input as missing input.
  //   if (title == null || title.trim().isEmpty) {
  //     printError('No article title provided.');
  //     exitCode = 1;
  //     return;
  //   }

  //   final result = await fetchWikipediaSummary(title);

  //   // Print either the article summary or a user-friendly error.
  //   print(result.message);

  //   // 0 = success, 1 = failure; useful for scripts and automation.
  //   exitCode = result.isSuccess ? 0 : 1;
  //   return;
  // }

  // // Any unrecognized command is treated as invalid input.
  // printError('Unknown command: "${arguments.first}"');
  // printUsage();
  // exitCode = 1;

  // final verboseOption = Option(
  //   'verbose',
  //   type: OptionType.flag,
  //   abbr: 'v',
  //   help: 'Display extra logging information.',
  // );

  // print('Defined option: ${verboseOption.name}');
  // print('Usage: ${verboseOption.usage}');

  var commandRunner = CommandRunner(
    onOutput: (String output) async {
      await write(output);
    },
    onError: (Object error) {
      if (error is Error) {
        throw error;
      }
      if (error is Exception) {
        print(error);
        // return;
      }
      // handle any other unexpected error type.
      throw error;
    },
  )..addCommand(HelpCommand());
  commandRunner.run(arguments);
}

// ============================================================
// MODULE: USER INPUT
// Purpose: Collects and validates user-provided article titles.
// Future additions: Add command-line flags, search suggestions,
// or repeated prompts for invalid input.
// ============================================================

/// Prompts the user for an article title when none was supplied
/// through command-line arguments.
///
/// Returns `null` if standard input is unavailable or closed.
Future<String?> readArticleTitle() async {
  stdout.write('Enter an article title: ');

  final input = stdin.readLineSync();

  // Remove surrounding whitespace so `" Dart "` becomes `"Dart"`.
  return input?.trim();
}

// ============================================================
// MODULE: WIKIPEDIA API SERVICE
// Purpose: Builds API requests, handles HTTP responses, and
// converts raw API data into user-facing results.
// Future additions: Add search, full-article retrieval, caching,
// retries, or support for other Wikipedia language editions.
// ============================================================

/// Fetches the readable introduction/summary for a Wikipedia article.
///
/// The [articleTitle] is URL-encoded before being added to the API path,
/// allowing titles with spaces and special characters.
///
/// Returns an [ApiResult] containing either a readable summary or a
/// user-friendly error message. This function does not throw for
/// expected network, HTTP, or parsing failures.
Future<ApiResult> fetchWikipediaSummary(String articleTitle) async {
  // Encode the title for safe use in a URL.
  // Example: "Albert Einstein" -> "Albert%20Einstein"
  // final encodedTitle = Uri.encodeComponent(articleTitle);
  // changed to
  final normalizedTitle = articleTitle.trim().replaceAll(RegExp(r'\s+'), '_');

  final encodedTitle = Uri.encodeComponent(normalizedTitle);

  // Build the Wikipedia REST API endpoint.
  final url = Uri.https(
    wikipediaHost,
    '/api/rest_v1/page/summary/$encodedTitle',
  );

  try {
    final response = await http.get(url);

    // Successful response: extract the human-readable summary.
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final extract = data['extract'] as String?;

      if (extract == null || extract.isEmpty) {
        return ApiResult.failure(
          'Wikipedia did not return a summary for "$articleTitle".',
        );
      }

      return ApiResult.success(extract);
    }

    // The requested article does not exist.
    if (response.statusCode == 404) {
      return ApiResult.failure(
        'No Wikipedia article was found for "$articleTitle".',
      );
    }

    // Wikipedia or an intermary server is having a temporary issue.
    if (response.statusCode >= 500) {
      return ApiResult.failure(
        'Wikipedia is temporarily unavailable. Please try again later.',
      );
    }

    // Handle other HTTP failures without exposing technical details.
    return ApiResult.failure(
      'Could not fetch "$articleTitle" from Wikipedia '
      '(status code: ${response.statusCode}).',
    );
  } on SocketException {
    // Common causes: no internet connection, DNS failure, or blocked network.
    return ApiResult.failure(
      'Network error: Please check your internet connection and try again.',
    );
  } on FormatException {
    // The response was received, but its JSON could not be parsed.
    return ApiResult.failure(
      'Wikipedia returned data in an unexpected format.',
    );
  } catch (_) {
    // Final safety net for unexpected runtime failures.
    return ApiResult.failure(
      'An unexpected error occurred while fetching "$articleTitle".',
    );
  }
}

// ============================================================
// MODULE: USER INTERFACE / OUTPUT
// Purpose: Centralizes terminal output so messages remain consistent.
// Future additions: Add colors, verbose/debug mode, or localized text.
// ============================================================

/// Prints the CLI usage instructions and examples.
void printUsage() {
  stdout.writeln('Dartpedia CLI version $version');
  stdout.writeln();
  stdout.writeln('Usage:');
  stdout.writeln('  dartpedia help');
  stdout.writeln('  dartpedia version');
  stdout.writeln('  dartpedia wikipedia <ARTICLE TITLE>');
  stdout.writeln();
  stdout.writeln('Examples:');
  stdout.writeln('  dartpedia wikipedia Albert Einstein');
  stdout.writeln('  dartpedia wikipedia Dart (programming language)');
}

/// Prints an error message to standard error.
///
/// Using `stderr` keeps normal output separate from diagnostics.
void printError(String message) {
  stderr.writeln('Error: $message');
}

// ============================================================
// MODULE: RESULT MODEL
// Purpose: Represents the outcome of an API operation without
// requiring exceptions for normal control flow.
// Future additions: Add typed data fields, error codes, or
// additional metadata such as article URL and title.
// ============================================================

/// Represents the result of a Wikipedia API request.
class ApiResult {
  /// Creates a successful result containing a readable message.
  const ApiResult.success(this.message) : isSuccess = true;

  /// Creates a failed result containing a user-friendly error message.
  const ApiResult.failure(this.message) : isSuccess = false;

  /// The article summary on success, or an error message on failure.
  final String message;

  /// Whether the API request and response processing succeeded.
  final bool isSuccess;
}
