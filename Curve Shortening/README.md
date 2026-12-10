https://github.com/user-attachments/assets/02e3e8d0-6a8a-4919-9286-d5c683902fce

I made the first version of this back in 2022, after hearing about Grigori Perelman's famous solution to the Poincare Conjecture. His proof used something called Ricci Flow. This project provides a simple illustration in 2D, in which this could simply be referred to as [curve-shortening flow](https://en.wikipedia.org/wiki/Curve-shortening_flow#).
The algorithm essentially "smooths" out a closed curve by moving it in the direction of its curvature, shrinking it down into a circle and then a point. For the sake of this demonstration, curves here are discrete curves, and during the flow, each point moves towards the average of its two neighbors. 

Instructions: Draw and close curves to begin the flow. You can pause the flow by pressing space. 

2026 update: The 2022 version of this was a very rudimentary prototype I did for learning purposes back in undergrad. I did not handle parameterization very well so points would often "bunch up" along the curve as the flow progressed, which progressively slowed the flow. Moreover, different parts of a curve would sometimes flow at different rates and this would mess with the the general smoothing effect seen in CSF. You can see what this looked like in the video for the old version. I rewrote it in 2026 to deal with these parameterization issues. 

I also made [a version of this in Desmos](https://www.desmos.com/calculator/6hd7y6eb4y), but it only supports one curve at a time. 
