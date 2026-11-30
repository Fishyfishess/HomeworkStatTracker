//
//  addHomework.swift
//  HomeworkStatTracker
//
//  Created by ALVIN WEI on 10/27/26.
//

import SwiftUI
import SwiftData
struct addHomeworkView: View {
    //@Environment(\.modelContext) var context
    @State var selectedSubject = "--"
    @State var selectedHomeworkType = "--"
    @State var selectedDueDate = Date.now
    @State var homeworkName = ""
    @State var plsFillOutAllFields = false
    var body: some View {
        VStack{
            Text("Add new homework")
                .font(.custom("Georgia", size: 40, relativeTo: .headline))
            Spacer()
            VStack(alignment: .leading){
                HStack{
                    Label("Homework Name:", image: "")
                        .font(.custom("Georgia", size: 20, relativeTo: .headline))
                        .labelStyle(.titleOnly)
                        .padding()
                        .fixedSize(horizontal: true, vertical: false)
                    
                    TextField("Homework", text: $homeworkName)
                        .padding()
                        .background(.regularMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                }
                HStack{
                    Label("Subject:", image: "")
                        .font(.custom("Georgia", size: 20, relativeTo: .headline))
                        .labelStyle(.titleOnly)
                        .padding()
                        .fixedSize(horizontal: true, vertical: false)
                    
                    Menu {
                        Button("English"){
                            selectedSubject = "English"
                        }
                        Button("Math"){
                            selectedSubject = "Math"
                        }
                        Button("Science"){
                            selectedSubject = "Science"
                        }
                        Button("Social sciences"){
                            selectedSubject = "Social science"
                        }
                        Button("Computer science"){
                            selectedSubject = "Computer science"
                        }
                    } label: {
                        Label(selectedSubject, systemImage: "chevron.down")
                            .frame(width: 225)
                            .padding()
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .foregroundStyle(.foreground)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                }
                
                HStack{
                    Label("Homework Type:", image: "")
                        .font(.custom("Georgia", size: 20, relativeTo: .headline))
                        .labelStyle(.titleOnly)
                        .padding()
                        .fixedSize(horizontal: true, vertical: false)
                    
                    Menu {
                        if selectedSubject == "English" {
                            Button("Essay"){
                                selectedHomeworkType = "Essay"
                            }
                        } else if selectedSubject == "Math" {
                            Button("Webassign"){
                                selectedHomeworkType = "Webassign"
                            }
                        } else if selectedSubject == "Science" {
                            Button("Worksheet"){
                                selectedHomeworkType = "Worksheet"
                            }
                        } else if selectedSubject == "Social science" {
                            Button("Reading"){
                                selectedHomeworkType = "Reading"
                            }
                        } else if selectedSubject == "Computer science" {
                            Button("kill the bugs"){
                                selectedHomeworkType = "kill the bugs"
                            }
                        } else {
                            Text("select a subject first")
                        }
                    } label: {
                        Label(selectedHomeworkType, systemImage: "chevron.down")
                            .frame(width: 140)
                            .padding()
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .foregroundStyle(.foreground)
                            .fixedSize(horizontal: true, vertical: false)
                    }
                }
                
                HStack{
                    Label("Due Date: ", image: "")
                        .font(.custom("Georgia", size: 20, relativeTo: .headline))
                        .labelStyle(.titleOnly)
                        .padding()
                        .fixedSize(horizontal: true, vertical: false)
                    
                    ZStack{
                        DatePicker("", selection: $selectedDueDate, displayedComponents: .date)
                            .frame(width: 230, height: 50)
                            .labelsHidden()
                            .blendMode(.destinationOver)
                            .background(.regularMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .overlay {
                                Label(selectedDueDate.formatted(date: .abbreviated, time: .omitted), systemImage: "chevron.down")
                            }
                    }
                }
                
            }
            Spacer()
            Button("Add Homework"){
                if homeworkName != "" && selectedSubject != "--" && selectedHomeworkType != "--"{
                    let temp = Homework(homeworkType: selectedHomeworkType, homeworkName: homeworkName, homeworkRating: -1, homeworkDifficulty: -1, subject: selectedSubject, dueDate: selectedDueDate, timeSpent: 0)
                    appData.shared.toDoList.append(temp)
                    //try? context.save()
                    selectedSubject = "--"
                    selectedHomeworkType = "--"
                    selectedDueDate = Date.now
                    homeworkName = ""
                } else {
                    plsFillOutAllFields.toggle()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .alert("Please fill out every field", isPresented: $plsFillOutAllFields) {
            
        }
    }
}

#Preview {
    addHomeworkView()
}
