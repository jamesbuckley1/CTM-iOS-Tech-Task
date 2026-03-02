Hello and thank you for giving me this take-home challenge. This app uses MVVM and CoreData for it's caching solution. The core idea is the app monitors the network connectivity status and makes use of the book list view state to run tasks. 

In order to make the app usable offline I have used a network check at app start and book list refresh, if the network is available it will fetch books from OpenLibrary. If not then it will attempt to show cached results from CoreData.

Usage:

The project can be run as is, there are no dependencies. I recommend running the app with a real device I have implemented NWPathMonitor which was causing issues on iOS simulator.

There are two toolbar buttons - the delete button clears the CoreData cache and resets the state to empty and the refresh button attempts to fetch data using the network.


Thank you for taking a look at my work and I hope to hear from you soon.

Best regards,

James Buckley
