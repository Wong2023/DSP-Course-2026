# Lab 10 - Low-Light Image Enhancement with Pretrained SID Model

## Changes Made
1. Adjusted `darkFactor` from `0.03` to `0.25` because the input image (`Example_03.png`) was already captured in low-light conditions.
2. Added post-processing (`imadjust` and `imsharpen`) after network inference to enhance dynamic range, contrast, and edge sharpness.
