# Summary
- The project is build under Xcode14.2 in MacOS12.7.6, supporting iOS16.2, tested with iPhone14Pro(iOS16.2)
- Core data is applied partially for data persistence. To avoid thread safe issue, related operations are excuted on main thread.
- MVVM pattern is applied
- MockURLProtocol is applied in unit testing on API responses
- Networking and other errors will trigger a popup(Detailed error meesages not implemented)


## Check List
- **Movie List:** fetch and display the list.  ✅
- **Details Screen:** show details for a movie and its recommendations. ✅
- **Navigation:** tapping a recommended movie opens its details. ✅
- **Likes:** allow marking a movie as liked/favorited and reflect this state across list and details (persist locally; your choice of method). ✅

## Notes and to-do list
- The images could be saved in data type in core data, didn't implement that here as I was applying AsycImage with url
- I applied core data here as I haven't been working on it for a while and want to check on its latest developments. There were still some thread safety/concurrency issues related to it, so by the end I only implemented it with the MovieObject.
- In memory saving methods were applied in data persistence on MovieDetails but not suitable with offline mode 
- Only some basic UIs were applied to meet the requirements
- Didn't try works on other features such as dark mode
- A mock url protocol is applied in unit tests
