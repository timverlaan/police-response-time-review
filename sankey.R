library(networkD3)
library(data.table)
library(ggsankey)
library(dplyr)
library(ggplot2)
library(tidyr)
library(readxl)

# URL of the Excel file
url <- "https://github.com/timverlaan/prt/raw/main/PRT_coding_v9_10_10_2022.xlsx"

# Download the Excel file
temp_file <- tempfile(fileext = ".xlsx")
download.file(url, temp_file, mode = "wb")

# Read the downloaded Excel file
data <- read_excel(temp_file, sheet = "extractions")  # Replace "SheetName" with the actual sheet name

# Remove the temporary file
unlink(temp_file))

d <- PRT_sankey
setDT(d)

# make links
links <- rbind(d[, .(source = study, target = category) ],
               d[, .(source = category, target = DV_component) ])
links[, rn := .I]

# adjust value, based on "split"
links <- links[, strsplit(source, split = ";", fixed = TRUE), by = .(source, target, rn)
][, .(source = V1, target, rn)
][, strsplit(target, split = ";", fixed = TRUE), by = .(source, target, rn) 
][, .(source, target = V1, rn)
][, .(source, target, value = 1/.N), by = rn]

# make nodes
nodes <- data.frame(name = unique(unlist(links[,.(source, target)])))
nodes$label <- nodes$name

# update link ids
links$source_id <- match(links$source, nodes$name) - 1
links$target_id <- match(links$target, nodes$name) - 1



# plot
sankey <- sankeyNetwork(Links = links, Nodes = nodes, Source = 'source_id',
              Target = 'target_id', Value = 'value', NodeID = 'label',
              fontSize = 12, fontFamily = 'Verdana', LinkGroup = 'target')

# render with js
sankey_rendered <- htmlwidgets::onRender(sankey,
                                         'function(el, x) {
    d3.selectAll(".node text")
        .style("fill", "black");
  }'
)

# show
sankey_rendered
