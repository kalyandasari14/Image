//
//  ContentView.swift
//  Image
//
//  Created by kalyan on 2/24/26.
//
import PhotosUI
import SwiftUI
import CoreImage
import StoreKit
import CoreImage.CIFilterBuiltins


struct ContentView: View {
    
    @AppStorage("filter count") var filterCount = 0
    @Environment(\.requestReview) var requestReview
    @State private var showingFilters = false
    @State private var processedImage: Image?
    @State private var filterIntensity = 0.5
    @State private var selectedItems: PhotosPickerItem?
    @State private var radius = 0.2
    
    
    @State private var currentFilter: CIFilter = CIFilter.sepiaTone()
    let context = CIContext()
    
    
    var body: some View{
        NavigationStack{
            VStack{
                Spacer()
                
                PhotosPicker(selection: $selectedItems){
                    if let processedImage{
                        processedImage
                            .resizable()
                            .scaledToFit()
                    }else{
                        ContentUnavailableView("No Picture", systemImage:  "photo.badge.plus",description: Text("Tap to add pictures"))
                    }
                }.onChange(of: selectedItems,loadImage)
                
                Spacer()
                
                HStack{
                    Text("Intensity")
                    Slider(value: $filterIntensity)
                }.onChange(of: filterIntensity, applyProcessing)
                    .disabled( processedImage == nil)
                
                HStack{
                    Text("Radius")
                    
                    Slider(value: $radius)
                }.disabled(processedImage == nil)
                    .onChange(of: radius, applyProcessing)
                
                HStack{
                    
                    Button("Change Filter" , action : changeFilter)
                    Spacer()
                    
                    if let processedImage{
                        ShareLink(item: processedImage,preview: SharePreview("InstaFilter Image", image: processedImage))
                    }
                }.disabled(processedImage == nil)
                
                
                
            }.navigationTitle("InstaFilter")
                .padding([.horizontal,.bottom])
                .confirmationDialog("select a filter", isPresented: $showingFilters){
                    Button("Crystallize") { setFilter(CIFilter.crystallize()) }
                    Button("Edges") { setFilter(CIFilter.edges()) }
                    Button("Gaussian Blur") { setFilter(CIFilter.gaussianBlur()) }
                    Button("Pixellate") { setFilter(CIFilter.pixellate()) }
                    Button("Sepia Tone") { setFilter(CIFilter.sepiaTone()) }
                    Button("Unsharp Mask") { setFilter(CIFilter.unsharpMask()) }
                    Button("Vignette") { setFilter(CIFilter.vignette()) }
                    Button("Cancel", role: .cancel) { }
                }
            
        }
    }
    
    func  changeFilter(){
        showingFilters = true
    }
    
    func loadImage(){
        Task{
            guard let imageData = try await selectedItems?.loadTransferable(type: Data.self) else{return}
            
            guard let inputImage = UIImage(data: imageData) else {return}
            
            let beginImage = CIImage(image: inputImage)
            
            currentFilter.setValue(beginImage, forKey: kCIInputImageKey)
            applyProcessing()
        }
    }
    
    
    func applyProcessing() {
        let inputKeys = currentFilter.inputKeys

        // 1. SAFE SETTING: Only set what the filter actually supports
        if inputKeys.contains(kCIInputIntensityKey) {
            currentFilter.setValue(filterIntensity, forKey: kCIInputIntensityKey)
        }
        
        if inputKeys.contains(kCIInputRadiusKey) {
            currentFilter.setValue(radius * 200, forKey: kCIInputRadiusKey)
        }
        
        if inputKeys.contains(kCIInputScaleKey) {
            currentFilter.setValue(filterIntensity * 10, forKey: kCIInputScaleKey)
        }

        // 2. THE RENDER: This must be outside all the 'if' checks!
        guard let outputImage = currentFilter.outputImage else { return }
        
        // Feb 4th Rule: context.createCGImage(...) uses parentheses!
        guard let cgImage = context.createCGImage(outputImage, from: outputImage.extent) else { return }

        let uiImage = UIImage(cgImage: cgImage)
        processedImage = Image(uiImage: uiImage)
    }
   @MainActor func setFilter(_ filter: CIFilter){
        currentFilter = filter
        loadImage()
       
       filterCount += 1
        
        if filterCount >= 2{
            requestReview()
        }
    }
}





#Preview {
    ContentView()
}
