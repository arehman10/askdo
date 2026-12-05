# Two maps you can open offline

Download just the HTML file for the map you want and open it in your browser. Each file contains its geographic background, point data, legend and controls. The screenshots below show the downloaded maps. The interactive controls work over the area covered by each image.

## Fieldwork visits in Washington, DC

The 12 locations are invented. Click a point to see its visit label, or use the group controls to show only one of the three teams. The geographic background is real. [Download the fieldwork HTML](https://raw.githubusercontent.com/arehman10/askdo/main/examples/maps/fieldwork-locations.html) · [Stata do-file](../../askdo_gps_example.do) · [Regional image](../../askdo_dc_basemap.jpg)

![Twelve fieldwork visits on the embedded geographic background of Washington, DC.](fieldwork-locations.png)

To recreate this map, install askdo 0.7.2 or later. In Stata, open `help askdo##gpsmap` and click the fieldwork example. The installed package includes the DC image. To save a copy in your own directory, start a fresh Stata session, change to that directory, then run the installed example.

```stata
findfile askdo_gps_example.do
do "`r(fn)'"
```

## Ridgecrest earthquakes, July 4–10, 2019

This interactive map shows 30 earthquakes that the USGS catalog records near Ridgecrest, California. The largest two had magnitudes 6.4 and 7.1. Click a point for its magnitude, UTC time and catalog ID. Use the legend to filter by magnitude. Open the **Layers** control to change the background.

[Download the Ridgecrest HTML](https://raw.githubusercontent.com/arehman10/askdo/main/examples/maps/ridgecrest.html) · [Stata do-file](ridgecrest.do) · [USGS catalog CSV](ridgecrest-usgs.csv) · [Regional image](ridgecrest-basemap.jpg) · [Explore the points in GitHub’s GeoJSON viewer](ridgecrest.geojson)

The sample contains earthquakes of magnitude 4.5 or above between 35.5° and 36.0° north and 117.85° and 117.30° west, from July 4 at 00:00 UTC through July 11 at 00:00 UTC. Twenty-five events had magnitude below 5, three were between 5 and 6, and two were at least 6. The included CSV preserves the catalog used to build this example. [USGS catalog query](https://earthquake.usgs.gov/fdsnws/event/1/query?format=csv&eventtype=earthquake&starttime=2019-07-04T00%3A00%3A00&endtime=2019-07-11T00%3A00%3A00&minlatitude=35.5&maxlatitude=36.0&minlongitude=-117.85&maxlongitude=-117.30&minmagnitude=4.5&orderby=time-asc)

To reproduce the map, install askdo 0.7.2 or later. Download `ridgecrest-usgs.csv`, `ridgecrest-basemap.jpg` and `ridgecrest.do` to the same directory. Start a fresh Stata session, change to that directory, then run `do ridgecrest.do`. If you downloaded the whole repository, the directory is `examples/maps`. Stata writes `ridgecrest.html` there. The command needs no AI key.

![The first view after opening the downloaded Ridgecrest map, with earthquakes over the embedded regional background.](ridgecrest.png)

## Map credits

The two backgrounds combine USDA aerial imagery with roads and place names from the U.S. Geological Survey’s National Map. The imagery, roads and labels are already in each HTML file. Their geographic coverage is limited to the region around the visits or earthquakes. For another region, supply its own image and bounds or choose a supported online layer. Map services and data are available from the U.S. Geological Survey, National Geospatial Program. [National Map imagery](https://basemap.nationalmap.gov/arcgis/rest/services/USGSImageryOnly/MapServer) · [Transportation](https://carto.nationalmap.gov/arcgis/rest/services/transportation/MapServer) · [USGS terms and attribution](https://www.usgs.gov/faqs/what-are-terms-uselicensing-map-services-and-data-national-map)
