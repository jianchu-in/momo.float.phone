import SwiftUI
import UIKit
import WebKit

@main
struct FloatShellApp: App {
    var body: some Scene {
        WindowGroup {
            FloatScreen()
        }
    }
}

private struct FloatScreen: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> FloatController { FloatController() }
    func updateUIViewController(_ controller: FloatController, context: Context) {}
}

@MainActor
private final class FloatController: UIViewController, WKNavigationDelegate, WKUIDelegate {
    private let site = URL(string: "https://momofloat-phone.netlify.app/")!
    private let browser: WKWebView = {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.websiteDataStore = .default()
        config.applicationNameForUserAgent = "FloatShell/1.0"
        return WKWebView(frame: .zero, configuration: config)
    }()
    private let spinner = UIActivityIndicatorView(style: .large)
    private let message = UILabel()
    private let retry = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        browser.navigationDelegate = self
        browser.uiDelegate = self
        browser.scrollView.bounces = false
        browser.scrollView.contentInsetAdjustmentBehavior = .never
        browser.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(browser)

        message.numberOfLines = 0
        message.textAlignment = .center
        message.font = .preferredFont(forTextStyle: .body)
        retry.setTitle("重新连接 Float", for: .normal)
        retry.addTarget(self, action: #selector(connect), for: .touchUpInside)
        let status = UIStackView(arrangedSubviews: [spinner, message, retry])
        status.axis = .vertical
        status.spacing = 16
        status.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(status)
        NSLayoutConstraint.activate([
            browser.topAnchor.constraint(equalTo: view.topAnchor),
            browser.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            browser.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            browser.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            status.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            status.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            status.widthAnchor.constraint(equalTo: view.widthAnchor, multiplier: 0.82)
        ])
        connect()
    }

    @objc private func connect() {
        retry.isHidden = true
        message.isHidden = true
        browser.isHidden = false
        spinner.startAnimating()
        browser.load(URLRequest(url: site, timeoutInterval: 45))
    }

    private func failed(_ reason: String) {
        spinner.stopAnimating()
        browser.isHidden = true
        message.text = reason
        message.isHidden = false
        retry.isHidden = false
    }

    private func trusted(_ url: URL) -> Bool {
        url.scheme == "https" && url.host == site.host && (url.port ?? 443) == 443
            && url.user == nil && url.password == nil
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.targetFrame?.isMainFrame == false {
            decisionHandler(.allow)
            return
        }
        guard let url = action.request.url else { decisionHandler(.cancel); return }
        if trusted(url) {
            if action.targetFrame == nil {
                decisionHandler(.cancel)
                if action.navigationType == .linkActivated { webView.load(action.request) }
            } else {
                decisionHandler(.allow)
            }
            return
        }
        decisionHandler(.cancel)
        if action.navigationType == .linkActivated, action.sourceFrame.isMainFrame,
           url.scheme == "https", let host = url.host, presentedViewController == nil {
            let alert = UIAlertController(title: "在浏览器中打开外部链接？", message: host, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            alert.addAction(UIAlertAction(title: "打开", style: .default) { _ in
                UIApplication.shared.open(url)
            })
            present(alert, animated: true)
        } else if spinner.isAnimating && action.targetFrame?.isMainFrame == true {
            failed("网页跳转到了其他站点，已停止加载。")
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        spinner.stopAnimating()
    }

    private func handleError(_ error: Error) {
        let issue = error as NSError
        if issue.domain == NSURLErrorDomain && issue.code == NSURLErrorCancelled { return }
        failed("暂时无法打开 Float，请检查网络后重试。")
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleError(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleError(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        failed("系统停止了网页进程。重新连接后，请检查未保存的草稿。")
    }

    func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin,
                 initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType,
                 decisionHandler: @escaping (WKPermissionDecision) -> Void) {
        let allowed = frame.isMainFrame && origin.host == site.host && origin.protocol == "https"
            && (origin.port == 0 || origin.port == 443)
        decisionHandler(allowed ? .prompt : .deny)
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage text: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        guard frame.isMainFrame, presentedViewController == nil else { completionHandler(false); return }
        let alert = UIAlertController(title: "Float", message: text, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage text: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        guard frame.isMainFrame, presentedViewController == nil else { completionHandler(); return }
        let alert = UIAlertController(title: "Float", message: text, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "知道了", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String,
                 defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        guard frame.isMainFrame, presentedViewController == nil else { completionHandler(nil); return }
        let alert = UIAlertController(title: "Float", message: prompt, preferredStyle: .alert)
        alert.addTextField { $0.text = defaultText }
        alert.addAction(UIAlertAction(title: "取消", style: .cancel) { _ in completionHandler(nil) })
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak alert] _ in
            completionHandler(alert?.textFields?.first?.text)
        })
        present(alert, animated: true)
    }
}
