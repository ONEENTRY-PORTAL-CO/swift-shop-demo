//
//  ReCAPTCHAViewController.swift
//  OneEntry iOS Sdk Sample
//
//  Created by Archibbald on 11/1/24.
//

import UIKit
import WebKit

final class ReCAPTCHAViewController: UIViewController {
    var webView: WKWebView!
    let viewModel: ReCAPTCHAViewModel

    init(siteKey: String, url: URL) {
        self.viewModel = .init(siteKey: siteKey, url: url)

        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func loadView() {
        let webConfiguration = WKWebViewConfiguration()
        let contentController = WKUserContentController()

        contentController.add(viewModel, name: "recaptcha")
        webConfiguration.userContentController = contentController

        webView = WKWebView(frame: .zero, configuration: webConfiguration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        webView.loadHTMLString(viewModel.html, baseURL: viewModel.url)
    }
}
