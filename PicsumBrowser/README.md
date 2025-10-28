*notes: This project was build using Xcode and command line tools 14.2, 
because the author devices is Macbook Air core i5 just supported MacOS Monterey 12 or older. 

Picsum Browser (UIKit + MVVM)

A simple app that fetches photos from the https://picsum.photos/v2/list

Features:
- Two view modes: List view and Grid view, built programmatically (no Storyboard or XIB)
- Infinite scrolling with a bottom loading indicator
- Pull-to-refresh to reload items
- Error handling and retry mechanism (try disconnecting Wi-Fi to test)
- MVVM architecture pattern
- Bookmark items stored temporarily in memory
- Loading spinner shown when the bookmark button is tapped
- Empty state view displayed when there are no bookmarked items

How to Run:
1. Open `PicsumBrowser.xcodeproj`
2. Run the project (Command + R)
3. Target iOS 14+

I forgot how long this mini project was build, 
but maybe it takes more than 5 hours.
