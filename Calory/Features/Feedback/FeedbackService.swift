import SwiftUI
import UIKit

final class FeedbackService {
    
    let feedbackEmail = "sikv.dev@gmail.com"
    
    func sendGmailFeedbacklWithFallback() async -> Bool {
        let subject = String(localized: .feedbackSubject)
        let body = getFeedbackBody()
        
        let allowed = CharacterSet.urlQueryAllowed.subtracting(CharacterSet(charactersIn: "&=?+"))
        
        let s = subject.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        let b = body.addingPercentEncoding(withAllowedCharacters: allowed) ?? ""
        
        let urlString = "googlegmail:///co?to=\(feedbackEmail)&subject=\(s)&body=\(b)"
        
        if let gmail = URL(string: urlString), await UIApplication.shared.open(gmail) {
            return true
        }
        
        guard let mailto = getFeedbackURL(), await UIApplication.shared.open(mailto) else {
            return false
        }
        
        return true
    }
    
    func copyFeedbackEmail() {
        UIPasteboard.general.string = feedbackEmail
    }
    
    private func getFeedbackURL() -> URL? {
        var components = URLComponents()
        
        components.scheme = "mailto"
        components.path = feedbackEmail
        
        components.queryItems = [
            URLQueryItem(name: "subject", value: String(localized: .feedbackSubject)),
            URLQueryItem(name: "body", value: getFeedbackBody())
        ]
        
        return components.url
    }
    
    private func getFeedbackBody() -> String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "?"
        let build = info?["CFBundleVersion"] as? String ?? "?"
        
        return [
            "", "",
            "---",
            "Calory \(version) (\(build))",
            "iOS \(UIDevice.current.systemVersion)"
        ].joined(separator: "\n")
    }
}
