.class public Lcom/shalahi/prayerscreen/Guard;
.super Ljava/lang/Object;

# حارس الشاشة: إذا طلعت الشاشة من الواجهة يرجّعها بعد ثواني (منبّه دقيق يتكرر لين ترجع)
# الإعدادات في SharedPreferences "g": on, sec, boot, until (وقت انتهاء الإيقاف المؤقت)

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    return-void
.end method

.method static prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    .registers 3
    const-string v0, "g"
    const/4 v1, 0x0
    invoke-virtual {p0, v0, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;
    move-result-object v0
    return-object v0
.end method

.method public static on(Landroid/content/Context;)Z
    .registers 4
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "on"
    const/4 v2, 0x0
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v0
    return v0
.end method

.method public static boot(Landroid/content/Context;)Z
    .registers 4
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "boot"
    const/4 v2, 0x1
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z
    move-result v0
    return v0
.end method

.method static secMs(Landroid/content/Context;)J
    .registers 4
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "sec"
    const/16 v2, 0xa
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I
    move-result v0
    const/4 v1, 0x3
    if-ge v0, v1, :ok
    move v0, v1
    :ok
    mul-int/lit16 v0, v0, 0x3e8
    int-to-long v0, v0
    return-wide v0
.end method

# كم باقي على نهاية الإيقاف المؤقت (بالملي ثانية، ممكن يكون سالب)
.method public static left(Landroid/content/Context;)J
    .registers 6
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    const-string v1, "until"
    const-wide/16 v2, 0x0
    invoke-interface {v0, v1, v2, v3}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J
    move-result-wide v0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v2
    sub-long/2addr v0, v2
    return-wide v0
.end method

.method public static arm(Landroid/content/Context;J)V
    .registers 10
    :try_a
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/shalahi/prayerscreen/GuardReceiver;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const v1, 0x6701
    const/high16 v2, 0xc000000
    invoke-static {p0, v1, v0, v2}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;
    move-result-object v0
    const-string v1, "alarm"
    invoke-virtual {p0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v1
    check-cast v1, Landroid/app/AlarmManager;
    :try_a_end
    .catch Ljava/lang/Throwable; {:try_a .. :try_a_end} :e
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v2
    add-long/2addr v2, p1
    const/4 v4, 0x1
    :try_x
    invoke-virtual {v1, v4, v2, v3, v0}, Landroid/app/AlarmManager;->setExact(IJLandroid/app/PendingIntent;)V
    :try_x_end
    .catch Ljava/lang/Throwable; {:try_x .. :try_x_end} :inexact
    return-void
    :inexact
    :try_y
    invoke-virtual {v1, v4, v2, v3, v0}, Landroid/app/AlarmManager;->set(IJLandroid/app/PendingIntent;)V
    :try_y_end
    .catch Ljava/lang/Throwable; {:try_y .. :try_y_end} :e
    :e
    return-void
.end method

# من MainActivity.onPause: الشاشة طلعت من الواجهة
.method public static paused(Landroid/content/Context;)V
    .registers 7
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->on(Landroid/content/Context;)Z
    move-result v0
    if-eqz v0, :r
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->secMs(Landroid/content/Context;)J
    move-result-wide v0
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->left(Landroid/content/Context;)J
    move-result-wide v2
    cmp-long v4, v2, v0
    if-gtz v4, :usel
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->arm(Landroid/content/Context;J)V
    :r
    return-void
    :usel
    const-wide/16 v0, 0x1f4
    add-long/2addr v2, v0
    invoke-static {p0, v2, v3}, Lcom/shalahi/prayerscreen/Guard;->arm(Landroid/content/Context;J)V
    return-void
.end method

# من المنبّه: رجّع الشاشة إذا لازم
.method public static fire(Landroid/content/Context;)V
    .registers 7
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->on(Landroid/content/Context;)Z
    move-result v0
    if-nez v0, :on
    return-void
    :on
    sget-boolean v0, Lcom/shalahi/prayerscreen/MainActivity;->fg:Z
    if-eqz v0, :away
    return-void
    :away
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->left(Landroid/content/Context;)J
    move-result-wide v0
    const-wide/16 v2, 0x0
    cmp-long v4, v0, v2
    if-lez v4, :notpaused
    const-wide/16 v2, 0x1f4
    add-long/2addr v0, v2
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->arm(Landroid/content/Context;J)V
    return-void
    :notpaused
    # الشاشة مطفية (وضع الاستعداد): لا نصحيها، نشيّك بعد دقيقة
    const/4 v4, 0x1
    :try_p
    const-string v0, "power"
    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;
    move-result-object v0
    check-cast v0, Landroid/os/PowerManager;
    invoke-virtual {v0}, Landroid/os/PowerManager;->isInteractive()Z
    move-result v4
    :try_p_end
    .catch Ljava/lang/Throwable; {:try_p .. :try_p_end} :pchk
    :pchk
    if-nez v4, :launch
    const-wide/32 v0, 0xea60
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->arm(Landroid/content/Context;J)V
    return-void
    :launch
    :try_l
    new-instance v0, Landroid/content/Intent;
    const-class v1, Lcom/shalahi/prayerscreen/MainActivity;
    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V
    const/high16 v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_l_end
    .catch Ljava/lang/Throwable; {:try_l .. :try_l_end} :again
    :again
    # نعيد الفحص لين ترجع الشاشة فعلًا (لو منعها النظام)
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->secMs(Landroid/content/Context;)J
    move-result-wide v0
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->arm(Landroid/content/Context;J)V
    return-void
.end method

# إيقاف مؤقت للحارس (ملي ثانية من الحين؛ 0 = يرجع يحرس فورًا)
.method public static hold(Landroid/content/Context;J)V
    .registers 7
    :try_h
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J
    move-result-wide v1
    add-long/2addr v1, p1
    const-string v3, "until"
    invoke-interface {v0, v3, v1, v2}, Landroid/content/SharedPreferences$Editor;->putLong(Ljava/lang/String;J)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    :try_h_end
    .catch Ljava/lang/Throwable; {:try_h .. :try_h_end} :e
    :e
    return-void
.end method

.method public static setCfg(Landroid/content/Context;ZIZ)V
    .registers 7
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->prefs(Landroid/content/Context;)Landroid/content/SharedPreferences;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "on"
    invoke-interface {v0, v1, p1}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "sec"
    invoke-interface {v0, v1, p2}, Landroid/content/SharedPreferences$Editor;->putInt(Ljava/lang/String;I)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    const-string v1, "boot"
    invoke-interface {v0, v1, p3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;
    move-result-object v0
    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->commit()Z
    return-void
.end method

.method public static overlayOk(Landroid/content/Context;)Z
    .registers 2
    :try_o
    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z
    move-result v0
    return v0
    :try_o_end
    .catch Ljava/lang/Throwable; {:try_o .. :try_o_end} :e
    :e
    const/4 v0, 0x1
    return v0
.end method

# يفتح صفحة إذن «الظهور فوق التطبيقات» ويوقف الحارس 3 دقائق عشان ما يقاطعها
.method public static tryStart(Landroid/content/Context;Landroid/content/Intent;)Z
    .registers 4
    :try_a
    const/high16 v0, 0x10000000
    invoke-virtual {p1, v0}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v0
    invoke-virtual {p1, v0}, Landroid/content/Intent;->resolveActivity(Landroid/content/pm/PackageManager;)Landroid/content/ComponentName;
    move-result-object v0
    if-eqz v0, :no
    invoke-virtual {v0}, Landroid/content/ComponentName;->getClassName()Ljava/lang/String;
    move-result-object v0
    const-string v1, "ResolverActivity"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :ok
    const-string v1, "Unsupported"
    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v1
    if-nez v1, :no
    :ok
    invoke-virtual {p0, p1}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    const/4 v0, 0x1
    return v0
    :try_a_end
    .catch Ljava/lang/Throwable; {:try_a .. :try_a_end} :no
    :no
    const/4 v0, 0x0
    return v0
.end method

# يفتح صفحة إذن الظهور فوق التطبيقات، وإذا ما لقاها يجرب صفحة معلومات التطبيق ثم الإعدادات العامة
# يرجع 1 صفحة الإذن، 2 صفحة الإذن العامة، 3 معلومات التطبيق، 4 الإعدادات، 0 ما انفتح شي
.method public static openOverlay(Landroid/content/Context;)I
    .registers 6
    const-wide/32 v0, 0x2bf20
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v0
    const-string v1, "package"
    const/4 v2, 0x0
    invoke-static {v1, v0, v2}, Landroid/net/Uri;->fromParts(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;
    move-result-object v0
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.action.MANAGE_OVERLAY_PERMISSION"
    invoke-direct {v1, v2, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Guard;->tryStart(Landroid/content/Context;Landroid/content/Intent;)Z
    move-result v3
    if-eqz v3, :t2
    const/4 v3, 0x1
    return v3
    :t2
    new-instance v1, Landroid/content/Intent;
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Guard;->tryStart(Landroid/content/Context;Landroid/content/Intent;)Z
    move-result v3
    if-eqz v3, :t3
    const/4 v3, 0x2
    return v3
    :t3
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.APPLICATION_DETAILS_SETTINGS"
    invoke-direct {v1, v2, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Guard;->tryStart(Landroid/content/Context;Landroid/content/Intent;)Z
    move-result v3
    if-eqz v3, :t4
    const/4 v3, 0x3
    return v3
    :t4
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.settings.SETTINGS"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    invoke-static {p0, v1}, Lcom/shalahi/prayerscreen/Guard;->tryStart(Landroid/content/Context;Landroid/content/Intent;)Z
    move-result v3
    if-eqz v3, :t5
    const/4 v3, 0x4
    return v3
    :t5
    const/4 v3, 0x0
    return v3
.end method

# "on|sec|boot|overlay|ثواني الإيقاف الباقية"
.method public static state(Landroid/content/Context;)Ljava/lang/String;
    .registers 7
    new-instance v0, Ljava/lang/StringBuilder;
    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V
    const-string v1, "|"
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->on(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->secMs(Landroid/content/Context;)J
    move-result-wide v2
    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->boot(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->overlayOk(Landroid/content/Context;)Z
    move-result v2
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->left(Landroid/content/Context;)J
    move-result-wide v2
    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;
    move-result-object v0
    return-object v0
.end method

# يطلّع للواجهة الرئيسية حق الرسيفر ويوقف الحارس المدة المعطاة
.method public static home(Landroid/content/Context;J)V
    .registers 12
    invoke-static {p0, p1, p2}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V
    :try_h
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.intent.action.MAIN"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v1, "android.intent.category.HOME"
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    invoke-virtual {p0}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;
    move-result-object v1
    const/4 v2, 0x0
    invoke-virtual {v1, v0, v2}, Landroid/content/pm/PackageManager;->queryIntentActivities(Landroid/content/Intent;I)Ljava/util/List;
    move-result-object v3
    invoke-interface {v3}, Ljava/util/List;->size()I
    move-result v4
    const/4 v5, 0x0
    :loop
    if-ge v5, v4, :go
    invoke-interface {v3, v5}, Ljava/util/List;->get(I)Ljava/lang/Object;
    move-result-object v6
    check-cast v6, Landroid/content/pm/ResolveInfo;
    iget-object v6, v6, Landroid/content/pm/ResolveInfo;->activityInfo:Landroid/content/pm/ActivityInfo;
    iget-object v7, v6, Landroid/content/pm/ActivityInfo;->packageName:Ljava/lang/String;
    const-string v8, "settings"
    invoke-virtual {v7, v8}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z
    move-result v8
    if-nez v8, :next
    invoke-virtual {p0}, Landroid/content/Context;->getPackageName()Ljava/lang/String;
    move-result-object v8
    invoke-virtual {v7, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v8
    if-nez v8, :next
    const-string v8, "android"
    invoke-virtual {v7, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z
    move-result v8
    if-nez v8, :next
    iget-object v8, v6, Landroid/content/pm/ActivityInfo;->name:Ljava/lang/String;
    invoke-virtual {v0, v7, v8}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;
    goto :go
    :next
    add-int/lit8 v5, v5, 0x1
    goto :loop
    :go
    const/high16 v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_h_end
    .catch Ljava/lang/Throwable; {:try_h .. :try_h_end} :e
    :e
    return-void
.end method

# يفتح الإعدادات الرئيسية حق الرسيفر ويوقف الحارس المدة المعطاة
.method public static settings(Landroid/content/Context;J)V
    .registers 6
    invoke-static {p0, p1, p2}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V
    :try_s
    new-instance v0, Landroid/content/Intent;
    const-string v1, "android.settings.SETTINGS"
    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const/high16 v1, 0x10000000
    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;
    invoke-virtual {p0, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_s_end
    .catch Ljava/lang/Throwable; {:try_s .. :try_s_end} :e
    :e
    return-void
.end method
