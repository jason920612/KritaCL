unverified proc auroraName(id,englishFlag) uses [] {
    [englishFlag] if (englishFlag) {
        [id] return id==0 ? "Dawn Gradient" : id==1 ? "Stars and Moon" : id==2 ? "Northern Lights" :
            id==3 ? "Distant Peaks" : id==4 ? "Alpine Ridge" : id==5 ? "Forest" :
            id==6 ? "Reflections" : id==7 ? "Lakeshore" : id==8 ? "Cabin" : "Snowy Pines";
    }
    [id] return id==0 ? "晨曦漸層" : id==1 ? "星月" : id==2 ? "極光" :
        id==3 ? "遠峰" : id==4 ? "雪山" : id==5 ? "針葉林" :
        id==6 ? "湖面倒影" : id==7 ? "湖畔" : id==8 ? "木屋" : "雪松";
}
