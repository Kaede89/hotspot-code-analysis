# Code Hotsposts Visualizer

This project provides a dockerized workflow to analyze and visualize code hostposts in a git repository,
using the techniques from "Your Code as a Crime Scene".

## Features
- Analzes code hotspots using code-maat and maat-scripts
- Generate an enclosure diagram, visualizing the hostposts of the repo
- Simple Python HTTP server for local visualization

## Quick Start

1. **Clone this repository**

2. **Build the docker image**

```bash
docker build -t code-hotspots.
```

3. **Run code analysis**

```bash
docker run --rm -it -p 8000:8000 
    -v /path/to/your/repo:/repo 
    -v ${pwd}/output:/output 
    code-hotsposts /repo
```

4. **View the visualization**

You can open the following link to visualize the enclosure diagram:
http://localhost:8000/crime-scene-hotspots.html