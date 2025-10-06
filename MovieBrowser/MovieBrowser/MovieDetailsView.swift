//
//  MovieDetailsView.swift
//  MovieBrowser
//
//  Created by Peng Wu on 2025-10-06.
//

import SwiftUI

struct MovieDetailsView: View {
    @EnvironmentObject var viewModel: ViewModel
    @State private var details: MovieDetails
    @State private var title: String
    
    init(details: MovieDetails, title: String) {
        self._details = State(wrappedValue: details)
        self._title = State(wrappedValue: title)
    }
    
    var body: some View {
        VStack {
            ZStack {
                ScrollView {
                    VStack {
                        if let url = URL(string: details.picture) {
                            AsyncImage(url: url) { image in
                                image.resizable()
                                    .aspectRatio(contentMode: .fit)
                            } placeholder: {
                                ProgressView()
                            }
                        }
                    }.frame(width: 300)
                        .frame(maxHeight: 400)
                    
                    Divider()
                    
                    Text("Description:")
                        .bold()
                        .font(.title)
                    
                    Text(details.descripts)
                        .multilineTextAlignment(.leading)
                    
                    Divider()
                    
                    Text("Notes:")
                        .bold()
                        .font(.title)
                    
                    Text(details.notes)
                        .multilineTextAlignment(.leading)
                    
                    if let recommends = viewModel.recommends, !recommends.isEmpty {
                        Divider()
                        Text("Recommendations")
                            .bold()
                            .font(.title)
                        
                        HStack(spacing: 5) {
                            ScrollView{
                                ForEach(recommends) { recommend in
                                    if let url = URL(string: recommend.thumbnail) {
                                        Button(action: {
                                            viewModel.recommends = []
                                            viewModel.getDetail(by: recommend.id, isRecommended: true)
                                        }, label: {
                                            AsyncImage(url: url) { image in
                                                image.resizable()
                                                    .aspectRatio(contentMode: .fit)
                                                    .frame(width: 100)
                                            } placeholder: {
                                                EmptyView()
                                                    .frame(width: 100, height: 100)
                                            }
                                        })
                                    }
                                }
                            }
                        }.frame(height: 100)
                            .frame(maxWidth: .infinity)
                    }
                }.frame(maxHeight: .infinity)
            }
        }.padding(20)
            .onAppear(perform: {
                viewModel.getRecommadations(by: details.id)
            })
            .navigationTitle(title)
            .navigationDestination(isPresented: Binding(get: {
                viewModel.recommendDetails != nil
            }, set: { value in
                if !value {
                    viewModel.recommendDetails = nil
                }
            }), destination: {
                if var details = viewModel.recommendDetails {
                    MovieDetailsView(details: details, title: details.title)
                        .environmentObject(viewModel)
                }
            })
            .toolbar{
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        if let likes = details.likes {
                            details.likes = !likes
                        } else {
                            details.likes = true
                        }
                        viewModel.updateLikes(details)
                    }) {
                        if let likes = details.likes {
                            Text(likes ? "👍" : "👎").opacity(1.0)
                        } else {
                            Text("👍/👎").opacity(0.2)
                        }
                    }
                }
            }
    }
    
}

struct MovieDetailsView_Previews: PreviewProvider {
    static var viewModel = ViewModel(persistentController: PersistenceController(inMemory: true))
    static var details = MovieDetails(id: 1,
                                      name: "Preview",
                                      descripts: "Some descriptions",
                                      notes: "notes for movie",
                                      rating: 5.0,
                                      picture: "https://raw.githubusercontent.com/TradeRev/tr-ios-challenge/master/1.jpg",
                                      releaseDate: nil,
                                      likes: nil)
    static var previews: some View {
        MovieDetailsView(details: details, title: details.title)
            .environmentObject(viewModel)
    }
}
