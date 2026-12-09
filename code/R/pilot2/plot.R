# Rebuild the figure from the 48 published mean ratings and their confidence limits.
# Rscript plot.R figure-means.csv destination_folder
draw_damages <- function(means_file, destination) {
    means <- read.csv(means_file, stringsAsFactors=FALSE)
    liabilities <- c("intentional", "negligence", "strict", "control")
    headings <- c("Intentional harm", "Negligence", "Strict liability", "Control")
    arms <- c(not_careless="Victim not careless", careless="Victim careless")
    outcomes <- c("compensatory", "punitive")
    ink <- c(compensatory="#377EB8", punitive="#E41A1C")
    keys <- expand.grid(care=names(arms), liability=liabilities, injury=1:3, outcome=outcomes)
    stopifnot(nrow(means)==48, nrow(merge(keys, unique(means[names(keys)])))==48,
              all(is.finite(as.matrix(means[c("mean", "low", "high")]))))
    dir.create(destination, recursive=TRUE, showWarnings=FALSE)

    # Layout dimensions are in PostScript points from the Pilot 1 artwork.
    # The extra right margin identifies each row without moving any Pilot 1 labels.
    width <- 1208
    height <- 1008
    x_axis <- 100.56
    row_offsets <- c(0, 468)
    x_positions <- outer(c(142.28,406.50,670.73,934.96), c(0,92.71,185.42), "+")
    injury_labels <- c("Death", "Brain", "Neck/back")
    draw <- function() {
        grid::grid.newpage()
        grid::pushViewport(grid::viewport(xscale=c(0,width), yscale=c(height,0),
                                           default.units="native"))
        on.exit(grid::popViewport())
        style <- function(...) grid::gpar(...)
        segments <- function(x1,y1,x2,y2,col="black",thickness=1) {
            grid::grid.segments(x1,y1,x2,y2,default.units="native",
                gp=style(col=col,lwd=thickness*96/72,lineend="butt"))
        }
        label <- function(x,y,value,size,face="plain",angle=0,align=.5) {
            grid::grid.text(value,x,y,default.units="native",rot=angle,hjust=align,
                gp=style(fontfamily="Helvetica",fontface=face,fontsize=size))
        }
        poly <- function(x,y,fill,border=NA,thickness=1) {
            grid::grid.polygon(x,y,default.units="native",
                gp=style(fill=fill,col=border,lwd=thickness*96/72,linejoin="round"))
        }
        dot <- function(x,y,outcome) {
            if (outcome=="compensatory") {
                grid::grid.circle(x,y,r=grid::unit(4.76,"bigpts"),default.units="native",
                    gp=style(fill=ink[[outcome]],col="black",lwd=.99*96/72))
            } else {
                for (j in seq_along(x))
                    poly(x[j]+c(0,6.42,-6.42), y[j]+c(-7.41,3.71,3.71),
                         ink[[outcome]],"black",.99)
            }
        }
        label(x_positions[,2],30,headings,17.93,"bold")
        for (row in seq_along(arms)) {
            offset <- row_offsets[row]
            y <- function(rating) offset+434.09-(rating-1)*62.834
            segments(x_axis,y(1),x_axis,offset+50,"black",2.77)
            poly(x_axis+c(0,-5,5),offset+c(46.5,55.7,55.7),"black","black",.85)
            segments(x_axis,y(1),1162.10,y(1),thickness=1.39)
            segments(x_axis-4.98,y(1:7),x_axis,y(1:7),thickness=1.39)
            label(x_axis-8.6,y(1:7),as.character(1:7),20,align=1)
            label(29,offset+221,"Increasing desire to",22,angle=90)
            label(53,offset+221,"award damages",22,angle=90)
            label(1185,offset+246,unname(arms[row]),18,"bold",angle=90)
            for (i in seq_along(liabilities)) {
                x <- x_positions[i,]
                cell <- means[means$care==names(arms)[row] & means$liability==liabilities[i],]
                by_outcome <- lapply(outcomes,function(k) {
                    s <- cell[cell$outcome==k,]
                    s[match(1:3,s$injury),]
                })
                names(by_outcome) <- outcomes
                comp <- by_outcome$compensatory$mean
                pun <- by_outcome$punitive$mean
                # Shade the actual space between the curves, also when they cross.
                for (j in 1:2) {
                    ix <- j:(j+1)
                    gap <- comp[ix]-pun[ix]
                    if (prod(gap)<0) {
                        t <- gap[1]/(gap[1]-gap[2])
                        meet_x <- x[j]+t*diff(x[ix])
                        meet_y <- y(comp[j]+t*diff(comp[ix]))
                        for (k in ix) poly(c(x[k],meet_x,x[k]),c(y(comp[k]),meet_y,y(pun[k])),"#ECEEF0")
                    } else {
                        poly(c(x[ix],rev(x[ix])),y(c(comp[ix],rev(pun[ix]))),"#ECEEF0")
                    }
                }
                for (k in outcomes) {
                    s <- by_outcome[[k]]
                    grid::grid.lines(x,y(s$mean),default.units="native",
                        gp=style(col=ink[[k]],lwd=3.09*96/72,lineend="butt",linejoin="round"))
                }
                for (s in by_outcome) {
                    segments(x,y(s$low),x,y(s$high),"#666666",1.05)
                    for (bound in list(s$low,s$high))
                        segments(x-3.24,y(bound),x+3.24,y(bound),"#666666",1.05)
                }
                for (k in outcomes) dot(x,y(by_outcome[[k]]$mean),k)
                segments(x,y(1),x,y(1)+4.98,thickness=1.39)
                label(x,offset+456.5,injury_labels,15)
                label(x[2:3],offset+472.7,rep("injury",2),15)
            }
        }
        legend_y <- tail(row_offsets,1)+522.11
        for (i in seq_along(outcomes)) {
            x <- c(495.83,681.66)[i]
            segments(x-11.34,legend_y,x+11.34,legend_y,ink[[outcomes[i]]],3.09)
            dot(x,legend_y,outcomes[i])
            label(x+24.6,legend_y,c("Compensatory","Punitive")[i],21,align=0)
        }
    }
    render <- function(open_device) {
        open_device()
        on.exit(grDevices::dev.off())
        draw()
    }
    prefix <- file.path(destination,"Magna-Pilot-2-Damages")
    render(function() grDevices::cairo_pdf(paste0(prefix,".pdf"),width=width/72,height=height/72,
                                          family="Helvetica",bg="white"))
    render(function() ragg::agg_png(paste0(prefix,".png"),width=width/72,height=height/72,
                                    units="in",res=240,background="white"))
}
if (sys.nframe()==0L) {
    args <- commandArgs(trailingOnly=TRUE)
    if (length(args)!=2L) stop("Usage: Rscript plot.R figure-means.csv destination_folder")
    draw_damages(args[1],args[2])
}
