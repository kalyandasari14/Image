//
//  ContentView.swift
//  Image
//
//  Created by kalyan on 2/24/26.
//
import PhotosUI
import SwiftUI

struct ContentView: View {
    @State private var pickerItem = [PhotosPickerItem]()
    @State var selectedImage = [Image]()
    
    var body: some View{
        VStack{
         PhotosPicker("select a image",selection: $pickerItem,matching: .images)
            
            ScrollView{
                ForEach(0..<selectedImage.count, id: \.self){i in
                    
                    selectedImage[i]
                        .resizable()
                        .scaledToFit()
                }
            }
        }.onChange(of: pickerItem){
            Task{
                selectedImage.removeAll()
                
                for item in pickerItem{
                    if let loadedImage = try await item.loadTransferable(type: Image.self){
                        selectedImage.append(loadedImage)
                    }
                }
                
                
            }
        }
    }
    
}

#Preview {
    ContentView()
}
