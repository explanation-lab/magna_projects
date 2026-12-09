# Rscript analyze.R DIRECTORY_WITH_cases-anonymous.csv [BOOTSTRAP_REPS]
suppressPackageStartupMessages(library(data.table))
args <- commandArgs(trailingOnly=TRUE)
out <- args[1]
B <- if (length(args)>1) as.integer(args[2]) else 10000L
d <- fread(file.path(out, "cases-anonymous.csv"))
liabilities <- c("intentional","negligence","strict","control")
measures <- c("person_contribution","company_contribution","compensatory","punitive")
locations <- c("overall",liabilities)
estimands <- c("a_person","a_company","b_person","b_company","via_person","via_company","joint","direct","total")
d[,careless:=as.integer(care=="careless")]
data_snapshot <- unique(d[,.(person,careless,set,order,attention)])[order(person)]
stopifnot(nrow(d)==4L*nrow(data_snapshot))

# Each participant contributes one row per analysis. Means give the overall between-person estimand.
# Within any one liability type, the 12 case-set fixed effects identify the specific vignettes.
models <- function(dat, reps, seed) {
    pd <- unique(dat[,.(person,careless,set,order)])[order(person)]
    cohort <- pd$person
    Z <- model.matrix(~careless+factor(set)+factor(order), data=pd)
    carecol <- match("careless",colnames(Z))
    leveldata <- c(list(dat[,lapply(.SD,mean),by=person,.SDcols=measures]),
                   lapply(liabilities,function(k) dat[liability==k,c("person",measures),with=FALSE]))
    V <- lapply(leveldata,function(z) as.matrix(z[match(cohort,person),..measures]))
    stopifnot(all(vapply(V,function(x) !anyNA(x),logical(1))))
    # Frisch-Waugh-Lovell fits both mediators together for each of the two outcomes.
    one <- function(w) {
        wz <- w*Z
        qr_cov <- chol(crossprod(Z,wz))
        result <- array(NA_real_,c(length(locations),2L,length(estimands)),
                        dimnames=list(scope=locations,outcome=measures[3:4],term=estimands))
        for (k in seq_along(V)) {
            v <- V[[k]]
            co <- backsolve(qr_cov,forwardsolve(t(qr_cov),crossprod(wz,v)))
            e <- v-Z%*%co
            m <- e[,1:2,drop=FALSE]
            b <- solve(crossprod(m,w*m),crossprod(w*m,e[,3:4,drop=FALSE]))
            a <- co[carecol,1:2]
            for (j in 1:2) {
                ind <- a*b[,j]
                total <- co[carecol,j+2]
                result[k,j,] <- c(a,b[,j],ind,sum(ind),total-sum(ind),total)
            }
        }
        result
    }
    est <- one(rep(1,nrow(pd)))
    set.seed(seed)
    strata <- split(seq_along(cohort),interaction(pd$careless,pd$set,drop=TRUE))
    weights <- matrix(0L,nrow(pd),reps)
    for (s in strata) weights[s,] <- rmultinom(reps,length(s),rep(1,length(s)))
    boot <- array(NA_real_,c(dim(est),reps),dimnames=c(dimnames(est),list(NULL)))
    for (i in seq_len(reps)) boot[,,,i] <- one(weights[,i])
    tab <- as.data.table(as.table(est)); setnames(tab,"N","estimate")
    tab[, low:=as.vector(apply(boot,1:3,quantile,0.025))]
    tab[, high:=as.vector(apply(boot,1:3,quantile,0.975))]
    # Paired resampling across liability types estimates the covariance of the contrasts.
    contrast_matrix <- cbind(diag(3),-rep(1,3))
    wald <- function(v,rr) {
        C <- cov(t(rr)); W <- drop(crossprod(v,solve(C,v)))
        c(statistic=W,df=length(v),p=pchisq(W,length(v),lower.tail=FALSE))
    }
    omnes <- list(); pairwise <- list(); allDiff <- list(); allReps <- list()
    for (y in measures[3:4]) for(path in c("via_person","via_company")) {
        est4 <- est[liabilities,y,path]; samples <- boot[liabilities,y,path,]
        delta <- contrast_matrix %*% est4; repDelta <- contrast_matrix %*% samples
        allDiff[[length(allDiff)+1]] <- delta; allReps[[length(allReps)+1]] <- repDelta
        test <- wald(delta,repDelta)
        omnes[[length(omnes)+1]] <- data.table(outcome=y,path=path,statistic=test[1],df=test[2],p=test[3])
        for (idx in combn(4,2,simplify=FALSE)) {
            v <- est4[idx[1]]-est4[idx[2]]
            rr <- samples[idx[1],]-samples[idx[2],]
            pairwise[[length(pairwise)+1]] <- data.table(outcome=y,path=path,first=names(est4)[idx[1]],second=names(est4)[idx[2]],difference=unname(v),low=quantile(rr,.025),high=quantile(rr,.975),p=2*pnorm(-abs(v)/sd(rr)))
        }
    }
    omnibus <- rbindlist(omnes); omnibus[,p_holm:=p.adjust(p,"holm")]
    pairs <- rbindlist(pairwise); pairs[,p_holm_all24:=p.adjust(p,"holm")]
    global <- as.list(wald(unlist(allDiff),do.call(rbind,allReps)))
    return(list(effects=tab,omnibus=omnibus,pairs=pairs,global=global))
}
main <- models(d,B,20261209)
sensitivity <- models(d[attention==1],min(B,5000L),20261210)
for (name in c("effects","omnibus","pairs")) {
    fwrite(main[[name]],file.path(out,paste0("mediation-",name,".csv")))
    fwrite(sensitivity[[name]],file.path(out,paste0("attention-pass-",name,".csv")))
}
jsonlite::write_json(list(replicates=B,global=main$global,sensitivity_replicates=min(B,5000L),sensitivity_global=sensitivity$global),file.path(out,"moderation-global.json"),auto_unbox=TRUE,pretty=TRUE,digits=14)

# Match the original figure's raw means and pointwise participant-bootstrap intervals.
# Draw participants within care condition, carrying all four cases and both ratings.
set.seed(20261211)
summaries <- list()
for (arm in c("not_careless","careless")) {
    arm_data <- d[care==arm]; people <- sort(unique(arm_data$person))
    w <- rmultinom(B,length(people),rep(1,length(people)))
    for (k in liabilities) for(h in 1:3) {
        cell <- arm_data[liability==k & injury==h]
        ix <- match(cell$person,people)
        stopifnot(!anyDuplicated(ix),length(ix)>0)
        ww <- w[ix,,drop=FALSE]
        for(y in measures[3:4]) {
            rr <- drop(crossprod(cell[[y]],ww))/colSums(ww)
            summaries[[length(summaries)+1]] <- data.table(care=arm,liability=k,injury=h,outcome=y,n=nrow(cell),mean=mean(cell[[y]]),low=quantile(rr,.025,na.rm=TRUE),high=quantile(rr,.975,na.rm=TRUE))
        }
    }
}
figdata <- rbindlist(summaries); fwrite(figdata,file.path(out,"figure-means.csv"))
script_arg <- grep("^--file=", commandArgs(FALSE), value=TRUE)[1]
script_dir <- dirname(normalizePath(sub("^--file=", "", script_arg)))
source(file.path(script_dir,"plot.R"))
draw_damages(file.path(out,"figure-means.csv"),out)
fwrite(d[,lapply(.SD,mean),by=.(care,liability),.SDcols=measures],file.path(out,"case-type-means.csv"))
cat("Completed main and sensitivity analyses.\n")
