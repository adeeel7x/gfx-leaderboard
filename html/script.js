let [currentPage, maxPage] = [1, 1]
let currentType = "kills"
window.addEventListener("message", function (event) {
    const data = event.data;
    if (data.type === "display") {
        Display(data);
    }
});

function Display(data) {
    if (data.bool) {
        if (data.page) {
            currentPage = data.page
        }
        if (data.maxPage) {
            maxPage = data.maxPage != 0 ? data.maxPage : 1
        }
        if (data.profile) {
            SetProfileData(data.profile, currentPage, maxPage)
        }
        if (data.leaderboard) {
            ListLeaderboard(data.leaderboard, currentPage, maxPage)
        }
        $("body").show()
    } else {
        $("body").hide()
    }
}

// close with esc

function SetProfileData(data, page, maxPage) {
    $(".player-infos > h1").html(data.name);
    $(".kd-status > .kill > p").html("KILL #"+data.killIndex);
    $(".kd-status > .dead > p").html("DEATH #"+data.deathIndex);
    $("#killscore").html(data.kill);
    $("#deathscore").html(data.death);
    $("#killedw > img").attr("src", `assets/guns/${data.mostKilledWeapon}.webp`)
    $("#killedby > img").attr("src", `assets/guns/${data.mostDeathWeapon}.webp`)
    $("#killedby > div > p").html(data.mostDeathWeaponLabel)
    $("#killedw > div > p").html(data.mostKilledWeaponLabel)
    $(".kd-rates-text > .kill > h1").html("KILL: " + data.kill)
    $(".kd-rates-text > .dead > h1").html("DEATH: " + data.death)
    const kd = data.death != 0 ? data.kill / data.death : data.kill
    const sum = data.kill + data.death
    const killPercent = data.kill / sum * 100
    const deathPercent = data.death / sum * 100
    $(".kd-progress > .kill").css("width", killPercent + "%")
    $(".kd-progress > .dead").css("width", deathPercent + "%")
    $(".page-text > p").html("PAGE " + page + " / " + maxPage)
    $(".player-pp-img").attr("src", data.image)
}

$(document).on("click", ".page-buttons > button", function () {
    const id = $(this).data("id")
    const type = $(this).data("type")
    if(type=="next" && currentPage == maxPage) return
    if (type == "previous" && currentPage == 1) return
    $.post('http://gfx-leaderboard/changePage', JSON.stringify({id, type}));
})

function ListLeaderboard(leaderboard, page, maxPage) {
    console.log(62, JSON.stringify(leaderboard))
    $(".content-lb-box").remove()
    $(".page-text > p").html("PAGE " + page + " / " + maxPage)
    if (leaderboard.length > 0) {
        $(".page-buttons").find(`[data-type="previous"]`).data("id", leaderboard[0].id)
        $(".page-buttons").find(`[data-type="next"]`).data("id", leaderboard[leaderboard.length - 1].id)    
    }
    $.each(leaderboard, function (k, v) { 
        const kd = v.deaths != 0 ? v.kills / v.deaths : v.kills
        const content = `
        <div class="content-lb-box">
            <div class="lb-box-inner" style="height: 100%; width: 15%;">
                <div class="inner-rate-info">
                    <img src="assets/lb-rate-icon.png" alt="">
                    <p>${v.id}</p>
                </div>
            </div>
            <div class="lb-box-inner" style="height: 100%; width: 25%;">
                <div class="inner-player-info">
                    <img src=${v.image} alt="">
                    <p>${v.name}</p>
                </div>
            </div>
            <div class="lb-box-inner" style="height: 100%; width: 25%;">
                <div class="inner-score-infos kill ${currentType == "kills" ? "active" : ""}">
                    <img src="assets/lb-${currentType == "kills" ? "kill" : "dead"}-icon.png" alt="">
                    <p ${currentType == "kills" ? 'style="color: #FFD978;"' : ""}>${v.kills}</p>
                    
                </div>
            </div>
            <div class="lb-box-inner" style="height: 100%; width: 25%;">
                <div class="inner-score-infos dead ${currentType == "deaths" ? "active" : ""}">
                    <img src="assets/lb-${currentType == "kills" ? "dead" : "kill"}-icon.png" alt="">
                    <p ${currentType == "deaths" ? 'style="color: #FFD978;"' : ""}>${v.deaths}</p>
                </div>
            </div>
            <div class="lb-box-inner" style="height: 100%; width: 15%;">
                <div class="inner-score-infos dead">
                    <img src="assets/lb-dead-icon.png" alt="">
                    <p>${isFloat(kd) ? kd.toFixed(2) : kd}</p>
                </div>
            </div>
        </div>
        `
        $(".lb-content-contain").append(content);
    });
}

function isFloat(n){
    return Number(n) === n && n % 1 !== 0;
}

document.addEventListener('keydown', function (event) {
    if (event.key === 'Escape') {
        $.post('http://gfx-leaderboard/close');
    }
});

$(document).on("click", ".header-titles", function () {
    const type = $(this).data("type")
    if (!type) return
    currentType = type
    $(".header-titles > p").removeClass("activeType")
    $(this).find("p").addClass("activeType")
    $.post('http://gfx-leaderboard/changeType', JSON.stringify({type}));
})