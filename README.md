# ThymeToEat (by Food NG-neers) 

Cultivating Healthy Habits in a Hurried World.

# About

In Singapore’s fast-paced society, students and working adults often lead hectic lifestyles where health is usually sacrificed. The “hustle culture” often results in one neglecting their meals, where meals may be skipped entirely or eaten at irregular intervals. In the long term, this could lead to dire health consequences. Hence, we want to implement a mobile app that can help monitor whether users consume 3 meals a day.   

## Features 
1. User account authentication 
2. Timed meal tracking 
3. Streak maintenance 
4. Virtual garden growth + animations
5. Time-of-day synchronisation 
6. Milestone rewards
7. Meal History Calender

## Tech Stack 
1. Flutter + Dart
2. Firebase
3. Flame Engine 

## Examples and Evidence of Software Engineering
1. Handling crashes -- For the login feature, we implemented try-catch blocks to handle runtime exceptions like invalid credentials. A pop-up notification informing users of the possible issues pops up instead of crashing the application.
2. To ensure the app remains maintainable as more features are implemented, we isolated each feature in its own folder for better organisation and readability. When a bug occurs or we need to make adjustments to our features, we know exactly which folder to look into, making coding much more efficient. 
3. Instead of writing all the code on the main branch, we will use a Feature Branch workflow where we create a new branch for every new feature or bug fix. This ensures that code is reviewed via pull requests before integration with the main branch and keeps the main branch stable. As we work on the code, we will regularly push our progress to the remote repository as backup. After completing the code for the feature we are working on, we will open a pull request for our partner to review, leave comments and request fixes. We will then test the code on flutter and ensure the code works. When we are both satisfied with the code, we will then merge it with the main branch. In addition, this allows us to work on different features of the app simultaneously while ensuring that the main branch remains a deployable version of the app at all times.   

## What we have completed in milestone 1 
1. Secure User Identification: Integrated Firebase Authentication to allow users to create account and log in. The account is accessible across different devices.
2. Image Uploads: Developed a pipeline to Firebase Storage that utilizes server-side timestamps
3. "Start Your Day"/"Upload Image" button: Sends the timestamp to Firestore to initialize the daily tracking cycle and write data from the frontend to the backend.
4. Streak Counter: Build a Minimum Viable Product(MVP) streak counter stored in Firestore that updates based on the 3-meals requirement 

## What we will do in milestone 2
1. Automated Notification System: Integrate scheduled notifications using Fluter based on the timestamps stored in the database. These reminders will ensure timely meal tracking based on individual user activity
2. Garden Growth: the 3 meals upload requirements is tracked which updates the status of completion. The streak counter as well as the flower and tree counter which is stored in Firestore is automatically updated.
3. Cross-Layer Validation & Security: Implement validation in the frontend and backend, disabling the "Upload Image" button if the 4 hour interval is not met and writing a security rule in Firestore that rejects any update if the 4 hour time interval is not met.
4. Game Rendering: Integrate Flame GameWidget to read the flower and tree count from Firestore and render the correct number of garden sprites on the screen. 

## Challenges faced
1. Github merging issues -> as we worked on separate features simultaneously, we encountered merge conflicts when we modified the same shared files like main.dart 
2. Installation issues -> there was issues with the installation of firebase cli
3. Upload image input issues -> Initially, following some guides, both firestore and firebase storage were used to store the images uploaded. However, I did not realise that firebase storage is not free and hence I do not have access to it, leading to storage exception errors. In the end, to avoid usage of firebase storage, I had to convert the image into a base64 string instead.


