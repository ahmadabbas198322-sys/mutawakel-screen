.class public Lcom/shalahi/prayerscreen/Chrome;
.super Landroid/webkit/WebChromeClient;

.field private a:Lcom/shalahi/prayerscreen/MainActivity;

.method public constructor <init>(Lcom/shalahi/prayerscreen/MainActivity;)V
    .registers 2
    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V
    iput-object p1, p0, Lcom/shalahi/prayerscreen/Chrome;->a:Lcom/shalahi/prayerscreen/MainActivity;
    return-void
.end method

.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .registers 9
    iget-object v0, p0, Lcom/shalahi/prayerscreen/Chrome;->a:Lcom/shalahi/prayerscreen/MainActivity;
    sget-object v1, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;
    if-eqz v1, :nocb
    const/4 v2, 0x0
    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    :nocb
    sput-object p2, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;
    const/4 v4, 0x1
    const-wide/32 v2, 0x493e0
    invoke-static {v0, v2, v3}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V
    :try1
    invoke-virtual {p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->createIntent()Landroid/content/Intent;
    move-result-object v1
    const/16 v2, 0x4d
    invoke-virtual {v0, v1, v2}, Lcom/shalahi/prayerscreen/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try1_end
    .catch Ljava/lang/Throwable; {:try1 .. :try1_end} :err1
    return v4
    :err1
    move-exception v1
    :try2
    new-instance v1, Landroid/content/Intent;
    const-string v2, "android.intent.action.GET_CONTENT"
    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V
    const-string v2, "*/*"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "android.intent.category.OPENABLE"
    invoke-virtual {v1, v2}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;
    const-string v2, "اختر صورة"
    invoke-static {v1, v2}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;
    move-result-object v1
    const/16 v2, 0x4d
    invoke-virtual {v0, v1, v2}, Lcom/shalahi/prayerscreen/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try2_end
    .catch Ljava/lang/Throwable; {:try2 .. :try2_end} :err2
    return v4
    :err2
    move-exception v1
    sget-object v1, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;
    if-eqz v1, :r
    const/4 v2, 0x0
    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    sput-object v2, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;
    :r
    const-string v2, "window.toast&&toast('الجهاز ما فيه تطبيق لاختيار الملفات — ثبّت X-plore')"
    const/4 v3, 0x0
    :try3
    invoke-virtual {p1, v2, v3}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try3_end
    .catch Ljava/lang/Throwable; {:try3 .. :try3_end} :err3
    :err3
    return v4
.end method
