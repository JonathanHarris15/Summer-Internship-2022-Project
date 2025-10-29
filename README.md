# iPAR-iOS
iOS App for iPAR Status Checker


# Flow
The general flow of the app is organized by view controller, each screen that is displayed on the app has diffirent unique view controller called something diffirent.

## On App Open
I am defining app open as anytime the app is brought to the foreground of the phone. If the app is pushed to the background but still running, when you swipe up and re-tap on the app, this counts as App Open just the same as when the app is opened after termination. If the application was opened normally (not by notification) nothing special happens. If it was after termination then the login view controller is presented and if it is just being brought from the background, it resumes from where it left off. 
#### If the app was opened from a notification
The program uses the scene delegate to determine whether the app was opening from terminated or just the background. If it was opening from terminated, the login screen is shown before they can look at the detailed information that they tapped on the notification to see. If the app is opening from the background, the app then checks to make sure they actually went past the login screen and if they did, it shows them the detailed information screen without having to login.

## Login Screen (LoginViewController)
this scene is pretty simple and just makes sure that the user actually has values set for their ID and server token. If the login screen was not there then they would be roaming the app without an ID number or a server token and when the app pushed information to the server bad things would happen. The login screen either segues to the dashboard or the detailed screen view depending on if the app was opened from notificaiton or not.

## Dashboard (DashboardViewController)
This is the preverbial center of the project that the other view controllers branch out from. There are three buttons here but the **all machines** and **watchlist** button go to the same controller (ViewController). When either button is pressed, the app segues to the machines page and sets a value to either "watch" or "all" so the machines page will use to know what is to be displayed. The **User Info** button just takes the user to the settings page, nothing special there. A quick view of all notifying machines is shown here at the bottom.

## User Settings (UserViewController)
This controls the machines that user wants to recieve notifications from and what errors the machine has to throw in order to send a notificaiton to the user.

## Machine Table (ViewController)
This table is used for the **all machines** and the **watchlist** buttons and just checks the segue information to know what set of data to display. When this scene first appears it will request the data for all of the machines and put it in one big table, that table is then used to make another table of all the machines that the user wants to see. The machines shown table uses whether the user hit the watchlist or all machines button, what is in the search bar, and what filters are selected to decide what goes in the table.

## Filter Tab (AMFilterViewController)
This view displays a table that dynamicly expands to fit however many types of each disginguisher there are. The distinguishers are hard set and this controller will need to be expanded or reduced depending on direction of the app and if people need more or less ways to identify machines.





