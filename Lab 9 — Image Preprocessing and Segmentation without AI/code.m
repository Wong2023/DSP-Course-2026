clear; clc; close all;

imageFiles = {'studded_tire.jpeg', 'summer_tire.jpg'};

for i = 1:numel(imageFiles)
    % ---------- 1) Read & resize ----------
    I = imread(imageFiles{i});
    I = imresize(I, 0.5);  

    % ---------- 2) Convert to grayscale ----------
    if size(I, 3) == 3
        Igray = rgb2gray(I);
    else
        Igray = I;
    end

    % ---------- 3) Create tire mask ----------
  
    tireMask = Igray < 110;

    tireMask = imfill(tireMask, 'holes');
    tireMask = bwareaopen(tireMask, 500);

    tireMask = imerode(tireMask, strel('disk', 5));

    % ---------- 4) Candidate studs ----------
    cand = (Igray > 160) & tireMask;

    cand = bwareaopen(cand, 3);
    cand = imfill(cand, 'holes');

    % ---------- 5) Connected components ----------
    CC = bwconncomp(cand);
    stats = regionprops(CC, 'Area', 'Perimeter', 'Eccentricity');

    % ---------- 6) Filter candidates ----------
    studMask = false(size(cand));
    studCount = 0;

    minA = 4;      
    maxA = 120;    
    minCirc = 0.6;  
    maxEcc = 0.85; 

    for k = 1:numel(stats)
        area = stats(k).Area;
        perim = stats(k).Perimeter;
        ecc = stats(k).Eccentricity;

        if perim == 0
            continue;
        end

        circularity = (4 * pi * area) / (perim^2);

        if area >= minA && area <= maxA && circularity >= minCirc && ecc <= maxEcc
            studCount = studCount + 1;
            studMask(CC.PixelIdxList{k}) = true;
        end
    end

    % ---------- 7) Decision rule ----------
    isStudded = (studCount > 10);

    % ---------- 8) Visualization ----------
    figure;
    subplot(1,3,1);
    imshow(I); 
    title(sprintf('Input: %s', imageFiles{i}), 'Interpreter', 'none');

    subplot(1,3,2);
    imshow(cand); 
    title('Candidate studs (binary)');

    subplot(1,3,3);
    imshow(I); hold on;
    visboundaries(studMask, 'LineWidth', 0.7);
    if isStudded
        title(sprintf('STUDDED TIRE (studs: %d)', studCount));
    else
        title(sprintf('NON-STUDDED TIRE (studs: %d)', studCount));
    end
end
