I made the first version of this back in 2022, after hearing about Grigori Perelman's famous solution to the Poincare Conjecture. His proof used something called Ricci Flow. The 2D version of this [curve-shortening flow](https://en.wikipedia.org/wiki/Curve-shortening_flow#), which this project illustrates. 
The algorithm essentially "smooths" out a closed curve by moving it in the direction of its curvature, shrinking it down into a circle and then a point. For the sake of this demonstration, curves here are discrete curves, and during the flow, each point moves towards the average of its two neighbors. 

Instructions: Draw and close curves to begin the flow. You can pause the flow by pressing space. 

https://github.com/user-attachments/assets/02e3e8d0-6a8a-4919-9286-d5c683902fce

2026 update: The 2022 version of this was a very rudimentary prototype I did for learning purposes back in undergrad. I did not handle parameterization very well so the flow behaved quite differently from CSF, but at the time I just wanted to see the general smoothing effect. You can see what this looked like in the video for the old version. I rewrote it in 2026 to deal with these parameterization issues. 

I also made [a version of this in Desmos](https://www.desmos.com/calculator/6hd7y6eb4y), but it only supports one curve at a time. 
https://user-images.githubusercontent.com/30028111/218723139-79e34ab8-acc6-4b28-abf6-20e03544f8b6.mov 
