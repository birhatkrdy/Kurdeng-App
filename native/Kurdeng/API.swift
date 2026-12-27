import Foundation

enum APIError: Error { case offline, server }

/// Talks to the Kurdeng translation server.
enum API {
    private static let base = URL(string: "https://birhatkrd-wargeran.hf.space/gradio_api/call/translate")!
    static let maxChars = 500

    private static let session: URLSession = {
        let c = URLSessionConfiguration.default
        c.timeoutIntervalForRequest = 90
        c.timeoutIntervalForResource = 120
        return URLSession(configuration: c)
    }()

    private struct Job: Decodable { let event_id: String }

    static func translate(_ text: String, from: String, to: String) async throws -> String {
        do {
            var req = URLRequest(url: base)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONEncoder().encode(["data": [text, from, to]])
            let (d, r) = try await session.data(for: req)
            guard (r as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server }
            let job = try JSONDecoder().decode(Job.self, from: d)
            let (body, r2) = try await session.data(from: base.appendingPathComponent(job.event_id))
            guard (r2 as? HTTPURLResponse)?.statusCode == 200 else { throw APIError.server }
            return try parse(String(decoding: body, as: UTF8.self))
        } catch let e as URLError where e.code != .cancelled {
            switch e.code {
            case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed: throw APIError.offline
            default: throw APIError.server
            }
        }
    }

    /// The answer is a small event stream: "event: complete" followed by data: ["text"]
    static func parse(_ stream: String) throws -> String {
        var event = ""
        for line in stream.split(whereSeparator: \.isNewline) {
            if line.hasPrefix("event:") {
                event = line.dropFirst(6).trimmingCharacters(in: .whitespaces)
            } else if line.hasPrefix("data:"), event == "complete" {
                let json = Data(line.dropFirst(5).trimmingCharacters(in: .whitespaces).utf8)
                if let t = try JSONDecoder().decode([String].self, from: json).first, !t.isEmpty { return t }
            }
        }
        throw APIError.server
    }

    static func message(_ e: Error) -> String {
        if case APIError.offline = e { return "ئینتەرنێت نینە" }
        return "خەلەتیەک چێبوو، دووبارە تاقی بکە"
    }
}
