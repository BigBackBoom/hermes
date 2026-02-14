import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// A generic WebView page with Chrome Custom Tabs-style UI.
///
/// This page displays a web page in a WebView with a custom AppBar
/// that shows the current URL, loading indicator, and navigation controls.
///
/// Supports OAuth callback detection by setting [redirectUri] and [onRedirect].
class WebViewPage extends StatelessWidget {
  /// The URL to load in the WebView
  final String url;

  /// Optional title to show in the AppBar (defaults to URL domain)
  final String? title;

  /// Optional redirect URI to detect (e.g., for OAuth callbacks)
  /// When the WebView navigates to this URI, [onRedirect] will be called
  final String? redirectUri;

  /// Callback when [redirectUri] is detected
  /// Returns the query parameters from the redirect URL
  final void Function(Map<String, String> parameters)? onRedirect;

  const WebViewPage({
    super.key,
    required this.url,
    this.title,
    this.redirectUri,
    this.onRedirect,
  });

  @override
  Widget build(BuildContext context) {
    final controller = _createWebViewController();
    return _WebViewScaffold(
      controller: controller,
      initialTitle: title,
      redirectUri: redirectUri,
      onRedirect: onRedirect,
    );
  }

  WebViewController _createWebViewController() {
    return WebViewController()
      ..loadRequest(Uri.parse(url))
      ..setJavaScriptMode(JavaScriptMode.unrestricted);
  }
}

class _WebViewScaffold extends StatefulWidget {
  final WebViewController controller;
  final String? initialTitle;
  final String? redirectUri;
  final void Function(Map<String, String> parameters)? onRedirect;

  const _WebViewScaffold({
    required this.controller,
    this.initialTitle,
    this.redirectUri,
    this.onRedirect,
  });

  @override
  State<_WebViewScaffold> createState() => _WebViewScaffoldState();
}

class _WebViewScaffoldState extends State<_WebViewScaffold> {
  String _currentUrl = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _setupWebView();
  }

  void _setupWebView() {
    widget.controller.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (url) {
          setState(() {
            _currentUrl = url;
            _isLoading = true;
          });
        },
        onPageFinished: (url) {
          setState(() {
            _currentUrl = url;
            _isLoading = false;
          });
        },
        onNavigationRequest: (request) {
          // Check if this is a redirect URI
          if (widget.redirectUri != null) {
            if (_isRedirectUri(request.url)) {
              // Extract query parameters
              final uri = Uri.parse(request.url);
              final parameters = Map<String, String>.from(uri.queryParameters);

              // Call the callback if provided
              if (widget.onRedirect != null) {
                widget.onRedirect!(parameters);
              }

              // Pop with the parameters as result
              Navigator.of(context).pop(parameters);

              // Prevent navigation to the redirect URI
              return NavigationDecision.prevent;
            }
          }
          return NavigationDecision.navigate;
        },
      ),
    );
  }

  /// Checks if the URL matches the redirect URI
  bool _isRedirectUri(String url) {
    try {
      final uri = Uri.parse(url);
      final redirectUri = Uri.parse(widget.redirectUri!);

      // Compare scheme and host (case-insensitive)
      return uri.scheme.toLowerCase() == redirectUri.scheme.toLowerCase() &&
          uri.host.toLowerCase() == redirectUri.host.toLowerCase() &&
          uri.path == redirectUri.path;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
          tooltip: 'Close',
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        title: Text(
          _getTitle(),
          style: TextStyle(
            fontSize: 14,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_isLoading)
            Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => widget.controller.reload(),
              tooltip: 'Refresh',
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          PopupMenuButton<String>(
            iconColor: Theme.of(context).colorScheme.onPrimary,
            onSelected: (value) {
              // Handle menu actions if needed
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share, size: 20),
                    SizedBox(width: 12),
                    Text('Share'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'browser',
                child: Row(
                  children: [
                    Icon(Icons.open_in_browser, size: 20),
                    SizedBox(width: 12),
                    Text('Open in browser'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(child: WebViewWidget(controller: widget.controller)),
    );
  }

  String _getTitle() {
    if (widget.initialTitle != null && _currentUrl.isEmpty) {
      return widget.initialTitle!;
    }
    if (_currentUrl.isNotEmpty) {
      return _getDomain(_currentUrl);
    }
    return 'Loading...';
  }

  String _getDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }
}
