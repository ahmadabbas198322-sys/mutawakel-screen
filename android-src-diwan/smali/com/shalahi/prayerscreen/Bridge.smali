.class public Lcom/shalahi/prayerscreen/Bridge;
.super Ljava/lang/Object;


# instance fields
.field private ctx:Landroid/content/Context;


# direct methods
.method public constructor <init>(Landroid/content/Context;)V
    .locals 0

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    return-void
.end method

.method private static getBytes(Ljava/lang/String;)[B
    .locals 7

    new-instance v0, Ljava/net/URL;

    invoke-direct {v0, p0}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    check-cast v0, Ljava/net/HttpURLConnection;

    const/16 v1, 0x3a98

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setInstanceFollowRedirects(Z)V

    const-string v1, "User-Agent"

    const-string v2, "Mozilla/5.0 (Linux; Android 11) AppleWebKit/537.36 Chrome/120 Safari/537.36"

    invoke-virtual {v0, v1, v2}, Ljava/net/HttpURLConnection;->setRequestProperty(Ljava/lang/String;Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    new-instance v2, Ljava/io/ByteArrayOutputStream;

    invoke-direct {v2}, Ljava/io/ByteArrayOutputStream;-><init>()V

    const/16 v3, 0x2000

    new-array v3, v3, [B

    :goto_0
    invoke-virtual {v1, v3}, Ljava/io/InputStream;->read([B)I

    move-result v4

    if-ltz v4, :cond_0

    const/4 v5, 0x0

    invoke-virtual {v2, v3, v5, v4}, Ljava/io/ByteArrayOutputStream;->write([BII)V

    goto :goto_0

    :cond_0
    invoke-virtual {v1}, Ljava/io/InputStream;->close()V

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    invoke-virtual {v2}, Ljava/io/ByteArrayOutputStream;->toByteArray()[B

    move-result-object v6

    return-object v6
.end method


# virtual methods
.method public download(Ljava/lang/String;Ljava/lang/String;)V
    .locals 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0, p2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, ".part"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    new-instance v3, Ljava/io/File;

    invoke-direct {v3, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    new-instance v4, Lcom/shalahi/prayerscreen/Dl;

    invoke-direct {v4, p1, v3, v1}, Lcom/shalahi/prayerscreen/Dl;-><init>(Ljava/lang/String;Ljava/io/File;Ljava/io/File;)V

    new-instance v5, Ljava/lang/Thread;

    invoke-direct {v5, v4}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;)V

    invoke-virtual {v5}, Ljava/lang/Thread;->start()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method public fetchData(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Bridge;->getBytes(Ljava/lang/String;)[B

    move-result-object v0

    const/4 v1, 0x2

    invoke-static {v0, v1}, Landroid/util/Base64;->encodeToString([BI)Ljava/lang/String;

    move-result-object v2

    return-object v2
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    const-string v0, ""

    return-object v0
.end method

.method public fetchText(Ljava/lang/String;)Ljava/lang/String;
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Bridge;->getBytes(Ljava/lang/String;)[B

    move-result-object v0

    new-instance v1, Ljava/lang/String;

    const-string v2, "UTF-8"

    invoke-direct {v1, v0, v2}, Ljava/lang/String;-><init>([BLjava/lang/String;)V

    return-object v1
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    const-string v0, ""

    return-object v0
.end method

.method public fileSize(Ljava/lang/String;)Ljava/lang/String;
    .locals 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v2

    invoke-static {v2, v3}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v4

    return-object v4
.end method

.method public freeSpace()Ljava/lang/String;
    .locals 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/File;->getUsableSpace()J

    move-result-wide v1

    invoke-static {v1, v2}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v3

    return-object v3
.end method

.method public isTv()Z
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-static {v0}, Lcom/shalahi/prayerscreen/Scheduler;->isTv(Landroid/content/Context;)Z

    move-result v0

    return v0
.end method

.method public localPath(Ljava/lang/String;)Ljava/lang/String;
    .locals 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->exists()Z

    move-result v2

    if-eqz v2, :cond_0

    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;

    move-result-object v3

    return-object v3

    :cond_0
    const-string v3, ""

    return-object v3
.end method

.method public netTime()Ljava/lang/String;
    .locals 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    :try_start_0
    new-instance v0, Ljava/net/URL;

    const-string v1, "https://time.akamai.com/?ms"

    invoke-direct {v0, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    check-cast v0, Ljava/net/HttpURLConnection;

    const/16 v1, 0xfa0

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    new-instance v2, Ljava/io/BufferedReader;

    new-instance v3, Ljava/io/InputStreamReader;

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getInputStream()Ljava/io/InputStream;

    move-result-object v4

    invoke-direct {v3, v4}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;)V

    invoke-direct {v2, v3}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V

    invoke-virtual {v2}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    if-eqz v5, :cond_0

    return-object v5
    :try_end_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    :catchall_0
    :cond_0
    :try_start_1
    new-instance v0, Ljava/net/URL;

    const-string v1, "https://www.google.com/generate_204"

    invoke-direct {v0, v1}, Ljava/net/URL;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/net/URL;->openConnection()Ljava/net/URLConnection;

    move-result-object v0

    check-cast v0, Ljava/net/HttpURLConnection;

    const/16 v1, 0xfa0

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setConnectTimeout(I)V

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setReadTimeout(I)V

    const/4 v1, 0x0

    invoke-virtual {v0, v1}, Ljava/net/HttpURLConnection;->setUseCaches(Z)V

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getResponseCode()I

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->getDate()J

    move-result-wide v1

    invoke-virtual {v0}, Ljava/net/HttpURLConnection;->disconnect()V

    invoke-static {v1, v2}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    const-string v5, "D"

    invoke-direct {v4, v5}, Ljava/lang/StringBuilder;-><init>(Ljava/lang/String;)V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    return-object v4
    :try_end_1
    .catchall {:try_start_1 .. :try_end_1} :catchall_1

    :catchall_1
    const-string v0, ""

    return-object v0
.end method

.method public partSize(Ljava/lang/String;)Ljava/lang/String;
    .locals 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v3, ".part"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->length()J

    move-result-wide v2

    invoke-static {v2, v3}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v4

    return-object v4
.end method

.method public remove(Ljava/lang/String;)Z
    .locals 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-virtual {v0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;

    move-result-object v0

    new-instance v1, Ljava/io/File;

    invoke-direct {v1, v0, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v1}, Ljava/io/File;->delete()Z

    move-result v2

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, ".part"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/io/File;

    invoke-direct {v4, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    invoke-virtual {v4}, Ljava/io/File;->delete()Z

    return v2
.end method

.method public schedule(Ljava/lang/String;)V
    .locals 3
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    const-string v1, "p"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    const-string v2, "sched"

    invoke-interface {v1, v2, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v1

    invoke-interface {v1}, Landroid/content/SharedPreferences$Editor;->commit()Z

    invoke-static {v0}, Lcom/shalahi/prayerscreen/Scheduler;->apply(Landroid/content/Context;)V

    return-void
.end method

.method public test(Ljava/lang/String;Z)V
    .locals 1
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;

    invoke-static {v0, p1, p2}, Lcom/shalahi/prayerscreen/Scheduler;->notify(Landroid/content/Context;Ljava/lang/String;Z)V

    return-void
.end method

.method public updBegin()Z
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->begin(Landroid/content/Context;)V
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    const/4 v0, 0x1
    return v0
    :c
    const/4 v0, 0x0
    return v0
.end method

.method public updSave(Ljava/lang/String;Ljava/lang/String;)Z
    .registers 6
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0, p1, p2}, Lcom/shalahi/prayerscreen/Upd;->save(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    const/4 v0, 0x1
    return v0
    :c
    const/4 v0, 0x0
    return v0
.end method

.method public updKeep(Ljava/lang/String;)Z
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0, p1}, Lcom/shalahi/prayerscreen/Upd;->keep(Landroid/content/Context;Ljava/lang/String;)V
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    const/4 v0, 0x1
    return v0
    :c
    const/4 v0, 0x0
    return v0
.end method

.method public updCommit()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->commit(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v1
    return-object v1
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    :c
    const-string v1, ""
    return-object v1
.end method

.method public updReset()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->reset(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v1
    return-object v1
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    :c
    const-string v1, ""
    return-object v1
.end method

.method public updOk()Z
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->ok(Landroid/content/Context;)V
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    const/4 v0, 0x1
    return v0
    :c
    const/4 v0, 0x0
    return v0
.end method

.method public stSave(Ljava/lang/String;)Z
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0, p1}, Lcom/shalahi/prayerscreen/Upd;->stSave(Landroid/content/Context;Ljava/lang/String;)V
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    const/4 v0, 0x1
    return v0
    :c
    const/4 v0, 0x0
    return v0
.end method

.method public stLoad()Ljava/lang/String;
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->stLoad(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v1
    return-object v1
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    :c
    const-string v1, ""
    return-object v1
.end method

.method public updUsing()Z
    .registers 4
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    :try_s
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->using(Landroid/content/Context;)Z
    move-result v1
    return v1
    :try_e
    .catch Ljava/lang/Throwable; {:try_s .. :try_e} :c
    :c
    const/4 v1, 0x0
    return v1
.end method

.method public guardSet(ZIZ)V
    .registers 5
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0, p1, p2, p3}, Lcom/shalahi/prayerscreen/Guard;->setCfg(Landroid/content/Context;ZIZ)V
    return-void
.end method

.method public guardPause(I)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    int-to-long v1, p1
    const-wide/32 v3, 0xea60
    mul-long/2addr v1, v3
    invoke-static {v0, v1, v2}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V
    return-void
.end method

.method public guardState()Ljava/lang/String;
    .registers 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Guard;->state(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

.method public overlayOpen()I
    .registers 2
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Guard;->openOverlay(Landroid/content/Context;)I
    move-result v0
    return v0
.end method

.method public goHome(I)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    int-to-long v1, p1
    const-wide/32 v3, 0xea60
    mul-long/2addr v1, v3
    invoke-static {v0, v1, v2}, Lcom/shalahi/prayerscreen/Guard;->home(Landroid/content/Context;J)V
    return-void
.end method

.method public openSettings(I)V
    .registers 7
    .annotation runtime Landroid/webkit/JavascriptInterface;
    .end annotation
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Bridge;->ctx:Landroid/content/Context;
    int-to-long v1, p1
    const-wide/32 v3, 0xea60
    mul-long/2addr v1, v3
    invoke-static {v0, v1, v2}, Lcom/shalahi/prayerscreen/Guard;->settings(Landroid/content/Context;J)V
    return-void
.end method
