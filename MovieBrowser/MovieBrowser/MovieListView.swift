//
//  MovieListView.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import SwiftUI
import CoreData

struct MovieListView: View {
    @StateObject private var viewModel: ViewModel
    @State private var firstAppear = true
    
    init(persistence: PersistenceController = PersistenceController.shared) {
        self._viewModel = StateObject(wrappedValue: ViewModel(persistentController: persistence))
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    ForEach(viewModel.list) { movie in
                        HStack{
                            Button(action: {
                                viewModel.getDetail(by: movie.id)
                            }, label: {
                                VStack(alignment: .center){
                                    AsyncImage(url: URL(string: movie.thumbnail))
                                        .frame(width:50)
                                        .scaledToFit()
                                    Text(movie.name)
                                    Text(String(movie.year))
                                    if let likes = movie.likes {
                                        Text(likes ? "Like: 👍" : "Dislike 👎")
                                    }
                                }
                            })
                        }
                        Divider()
                    }
                }
                // reset all data when pull to refresh
                .refreshable {
                    viewModel.resetData()
                }
            }
            .navigationTitle("Movie List")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(
                isPresented: Binding(get: { viewModel.presentDetails != nil},
                                     set: { value in
                                         if !value {
                                             viewModel.presentDetails = nil }
                                     }),
                destination: {
                    if var details = viewModel.presentDetails {
                        MovieDetailsView(details: details,
                                         title: details.title)
                        .environmentObject(viewModel)
                    }
                })
            .onAppear(perform: {
                if firstAppear {
                    viewModel.getMovieList()
                }
                firstAppear = false
            })
            .alert(isPresented: $viewModel.shouldShowAlert) {
                Alert(title: Text("Show Error Alert Here..."))
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var viewModel = ViewModel(persistentController: PersistenceController(inMemory: true))
    static var previews: some View {
        MovieListView().environmentObject(viewModel)
    }
}
