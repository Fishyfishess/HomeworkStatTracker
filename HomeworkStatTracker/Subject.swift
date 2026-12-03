//
//  Subject.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/27/26.
//

import Foundation
import SwiftData

@Model
class Subject{
    //make multiple subjects, one for each subject
    //stores all of the different homeworks, for this subject
    var homework : [Homework] = []
    var subject : String
    //each row is one type of homework
    //var data : [String : Int] = [:]
    //dictionary that records the homework type and its index
    //var homeworkType: [String:Int] = ["English": 0, "Math": 1, "Science": 2, "Social science": 3, "Computer science": 4]
    init(subject: String) {
        self.subject = subject
    }
    
    private func average(for homeworkType: String, value: (Homework) -> Int) -> Double {
        let matching = homework.filter { $0.homeworkType == homeworkType }
        guard !matching.isEmpty else { return 0 }
        let total = matching.reduce(0.0) { $0 + Double(value($1)) }
        return total / Double(matching.count)
    }

    func completedCount(for homeworkType: String) -> Int {
        homework.filter { $0.homeworkType == homeworkType }.count
    }

    func analyzeRating(homeworkType: String) -> Double {
        average(for: homeworkType) { $0.homeworkRating }
    }

    func analyzeDifficulty(homeworkType: String) -> Double {
        average(for: homeworkType) { $0.homeworkDifficulty }
    }

    func analyzeTimeSpent(homeworkType: String) -> Double {
        average(for: homeworkType) { $0.timeSpent }
    }

    var totalTimeSpent: Int {
        homework.reduce(0) { $0 + $1.timeSpent }
    }

    var overallAverageRating: Double {
        guard !homework.isEmpty else { return 0 }
        return Double(homework.reduce(0) { $0 + $1.homeworkRating }) / Double(homework.count)
    }
}
