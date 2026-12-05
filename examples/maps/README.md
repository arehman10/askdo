# Ridgecrest earthquakes, July 4–10, 2019

This interactive map shows 30 earthquakes that the USGS catalog records near Ridgecrest, California. The largest two had magnitudes 6.4 and 7.1. Click a point for its magnitude, UTC time and catalog ID. Use the legend to filter by magnitude. Open the **Layers** control to change the background.

[Download the interactive HTML](ridgecrest.html) · [Stata do-file](ridgecrest.do) · [Source CSV](ridgecrest-usgs.csv)

The sample contains earthquakes of magnitude 4.5 or above between 35.5° and 36.0° north and 117.85° and 117.30° west, from July 4 at 00:00 UTC through July 11 at 00:00 UTC. Twenty-five events had magnitude below 5, three were between 5 and 6, and two were at least 6. The included CSV preserves the catalog used to build this example. [USGS catalog query](https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&eventtype=earthquake&starttime=2019-07-04T00%3A00%3A00&endtime=2019-07-11T00%3A00%3A00&minlatitude=35.5&maxlatitude=36.0&minlongitude=-117.85&maxlongitude=-117.30&minmagnitude=4.5&orderby=time-asc)

To reproduce the map, install askdo 0.7.1 or later, download the CSV and do-file to the same directory, change to that directory in Stata and run `do ridgecrest.do`. The command needs no AI key. Opening the downloaded HTML works offline with embedded points. Viewing street tiles in this example requires serving the HTML over HTTP or HTTPS. Google Hybrid additionally requires a Google Maps browser key with the Map Tiles API enabled.

![The Ridgecrest earthquake sequence with the magnitude 7.1 event selected.](ridgecrest.png)

The screenshot uses street tiles from [© OpenStreetMap contributors](https://www.openstreetmap.org/copyright).

[Interactive point data in GitHub’s GeoJSON viewer](ridgecrest.geojson) · [Download the askdo HTML](https://raw.githubusercontent.com/arehman10/askdo/main/examples/maps/ridgecrest.html).
