.class public Lcom/shalahi/prayerscreen/Upd;
.super Ljava/lang/Object;

# In-app update of the screen page.
# The page (index.html + images + fonts) can be replaced by a newer copy downloaded from GitHub into
#   <filesDir>/web/        (the copy in use)
#   <filesDir>/web.new/    (being assembled; becomes web/ on commit)
# Prefs "p": web (boolean: use the downloaded copy), tries (starts since the page last reported ok),
#            ls (copy of the page's saved settings, so they survive the switch).
# If the downloaded copy fails to report ok on 3 starts in a row, the app falls back to its built-in copy.

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method public static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .registers 3
    const-string v0, "p"
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    return-object v0
.end method

.method public static dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    .registers 4
    new-instance v0, Ljava/io/File;
    invoke-virtual {p0}, Landroid/content/Context;->getFilesDir()Ljava/io/File;
    move-result-object v1
    invoke-direct {v0, v1, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    return-object v0
.end method

.method public static del(Ljava/io/File;)V
    .registers 5
    invoke-virtual {p0}, Ljava/io/File;->listFiles()[Ljava/io/File;
    move-result-object v0
    if-eqz v0, :rm
    array-length v1, v0
    const/4 v2, 0x0
    :loop
    if-ge v2, v1, :rm
    aget-object v3, v0, v2
    invoke-static {v3}, Lcom/shalahi/prayerscreen/Upd;->del(Ljava/io/File;)V
    add-int/lit8 v2, v2, 0x1
    goto :loop
    :rm
    invoke-virtual {p0}, Ljava/io/File;->delete()Z
    return-void
.end method

.method public static copy(Ljava/io/InputStream;Ljava/io/File;)V
    .registers 7
    invoke-virtual {p1}, Ljava/io/File;->getParentFile()Ljava/io/File;
    move-result-object v0
    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z
    new-instance v0, Ljava/io/FileOutputStream;
    invoke-direct {v0, p1}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;)V
    const/high16 v1, 0x10000
    new-array v1, v1, [B
    :loop
    invoke-virtual {p0, v1}, Ljava/io/InputStream;->read([B)I
    move-result v2
    if-ltz v2, :done
    const/4 v3, 0x0
    invoke-virtual {v0, v1, v3, v2}, Ljava/io/FileOutputStream;->write([BII)V
    goto :loop
    :done
    invoke-virtual {p0}, Ljava/io/InputStream;->close()V
    invoke-virtual {v0}, Ljava/io/FileOutputStream;->close()V
    return-void
.end method

.method public static using(Landroid/content/Context;)Z
    .registers 5
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "web"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v3
    if-eqz v3, :no
    const-string v1, "web"
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v0
    new-instance v1, Ljava/io/File;
    const-string v3, "index.html"
    invoke-direct {v1, v0, v3}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/io/File;->exists()Z
    move-result v3
    return v3
    :no
    return v2
.end method

# URL the app opens at start. Counts starts; falls back after 3 starts without ok().
.method public static startUrl(Landroid/content/Context;)Ljava/lang/String;
    .registers 8
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->using(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :asset
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v1
    const-string v2, "tries"
    const/4 v3, 0x0
    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v4
    const/4 v5, 0x3
    if-ge v4, v5, :fail
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v5
    add-int/lit8 v4, v4, 0x1
    invoke-interface {v5, v2, v4}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v5
    invoke-interface {v5}, Landroid/content/SharedPreferences$Editor;->commit()Z
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->webUrl(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v6
    return-object v6
    :fail
    invoke-interface {v1}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v5
    const-string v6, "web"
    invoke-interface {v5, v6, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v5
    invoke-interface {v5, v2, v3}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v5
    invoke-interface {v5}, Landroid/content/SharedPreferences$Editor;->commit()Z
    :asset
    const-string v6, "file:///android_asset/index.html"
    return-object v6
.end method

.method public static webUrl(Landroid/content/Context;)Ljava/lang/String;
    .registers 5
    const-string v0, "web"
    invoke-static {p0, v0}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v0
    new-instance v1, Ljava/io/File;
    const-string v2, "index.html"
    invoke-direct {v1, v0, v2}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    new-instance v2, Ljava/lang/StringBuilder;
    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    const-string v3, "file://"
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v1}, Ljava/io/File;->getAbsolutePath()Ljava/lang/String;
    move-result-object v3
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v3
    return-object v3
.end method

# the page loaded fine: reset the start counter
.method public static ok(Landroid/content/Context;)V
    .registers 5
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "tries"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    return-void
.end method

# start assembling a new copy
.method public static begin(Landroid/content/Context;)V
    .registers 3
    const-string v0, "web.new"
    invoke-static {p0, v0}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v0
    invoke-static {v0}, Lcom/shalahi/prayerscreen/Upd;->del(Ljava/io/File;)V
    invoke-virtual {v0}, Ljava/io/File;->mkdirs()Z
    return-void
.end method

# save one downloaded file (base64) into the new copy
.method public static save(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;)V
    .registers 6
    const/4 v0, 0x0
    invoke-static {p2, v0}, Landroid/util/Base64;->decode(Ljava/lang/String;I)[B
    move-result-object v0
    new-instance v1, Ljava/io/ByteArrayInputStream;
    invoke-direct {v1, v0}, Ljava/io/ByteArrayInputStream;-><init>([B)V
    new-instance v0, Ljava/io/File;
    const-string v2, "web.new"
    invoke-static {p0, v2}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v2
    invoke-direct {v0, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-static {v1, v0}, Lcom/shalahi/prayerscreen/Upd;->copy(Ljava/io/InputStream;Ljava/io/File;)V
    return-void
.end method

# keep an unchanged file: copy it from the copy now in use (downloaded copy, or the app's built-in assets)
.method public static keep(Landroid/content/Context;Ljava/lang/String;)V
    .registers 6
    const/4 v0, 0x0
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->using(Landroid/content/Context;)Z
    move-result v1
    if-eqz v1, :asset
    new-instance v1, Ljava/io/File;
    const-string v2, "web"
    invoke-static {p0, v2}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v2
    invoke-direct {v1, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v1}, Ljava/io/File;->exists()Z
    move-result v2
    if-eqz v2, :asset
    new-instance v0, Ljava/io/FileInputStream;
    invoke-direct {v0, v1}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V
    goto :go
    :asset
    invoke-virtual {p0}, Landroid/content/Context;->getAssets()Landroid/content/res/AssetManager;
    move-result-object v1
    invoke-virtual {v1, p1}, Landroid/content/res/AssetManager;->open(Ljava/lang/String;)Ljava/io/InputStream;
    move-result-object v0
    :go
    new-instance v1, Ljava/io/File;
    const-string v2, "web.new"
    invoke-static {p0, v2}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v2
    invoke-direct {v1, v2, p1}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-static {v0, v1}, Lcom/shalahi/prayerscreen/Upd;->copy(Ljava/io/InputStream;Ljava/io/File;)V
    return-void
.end method

# switch to the new copy; returns its URL, or "" if the switch failed (old copy kept)
.method public static commit(Landroid/content/Context;)Ljava/lang/String;
    .registers 7
    const-string v0, "web"
    invoke-static {p0, v0}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v0
    const-string v1, "web.new"
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v1
    const-string v2, "web.old"
    invoke-static {p0, v2}, Lcom/shalahi/prayerscreen/Upd;->dir(Landroid/content/Context;Ljava/lang/String;)Ljava/io/File;
    move-result-object v2
    new-instance v3, Ljava/io/File;
    const-string v4, "index.html"
    invoke-direct {v3, v1, v4}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V
    invoke-virtual {v3}, Ljava/io/File;->exists()Z
    move-result v3
    if-eqz v3, :bad
    invoke-static {v2}, Lcom/shalahi/prayerscreen/Upd;->del(Ljava/io/File;)V
    invoke-virtual {v0}, Ljava/io/File;->exists()Z
    move-result v3
    if-eqz v3, :swap
    invoke-virtual {v0, v2}, Ljava/io/File;->renameTo(Ljava/io/File;)Z
    move-result v3
    if-eqz v3, :bad
    :swap
    invoke-virtual {v1, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z
    move-result v3
    if-nez v3, :done
    invoke-virtual {v2, v0}, Ljava/io/File;->renameTo(Ljava/io/File;)Z
    goto :bad
    :done
    invoke-static {v2}, Lcom/shalahi/prayerscreen/Upd;->del(Ljava/io/File;)V
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v3
    invoke-interface {v3}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v3
    const-string v4, "web"
    const/4 v5, 0x1
    invoke-interface {v3, v4, v5}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v3
    const-string v4, "tries"
    const/4 v5, 0x0
    invoke-interface {v3, v4, v5}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v3
    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->commit()Z
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->webUrl(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v4
    return-object v4
    :bad
    const-string v4, ""
    return-object v4
.end method

# go back to the built-in copy (downloaded files are kept until the next update)
.method public static reset(Landroid/content/Context;)Ljava/lang/String;
    .registers 5
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "web"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    const-string v3, "file:///android_asset/index.html"
    return-object v3
.end method

.method public static stSave(Landroid/content/Context;Ljava/lang/String;)V
    .registers 4
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "ls"
    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    return-void
.end method

.method public static stLoad(Landroid/content/Context;)Ljava/lang/String;
    .registers 4
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "ls"
    const-string v2, ""
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method
