.class public Lcom/shalahi/prayerscreen/MainActivity;
.super Landroid/app/Activity;


# static fields
.field public static cb:Landroid/webkit/ValueCallback;
.field public static fg:Z


# instance fields
.field private web:Landroid/webkit/WebView;


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    return-void
.end method

.method private askNotifPerm()V
    .locals 4

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x21

    if-lt v0, v1, :cond_0

    const-string v2, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {p0, v2}, Lcom/shalahi/prayerscreen/MainActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    if-eqz v0, :cond_0

    const/4 v0, 0x1

    new-array v1, v0, [Ljava/lang/String;

    const/4 v0, 0x0

    aput-object v2, v1, v0

    const/4 v0, 0x7

    invoke-virtual {p0, v1, v0}, Lcom/shalahi/prayerscreen/MainActivity;->requestPermissions([Ljava/lang/String;I)V

    :cond_0
    return-void
.end method

.method private askOverlayOnce()V
    .locals 5

    const-string v0, "p"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Lcom/shalahi/prayerscreen/MainActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "asked"

    invoke-interface {v0, v2, v1}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v3

    if-nez v3, :cond_0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v3

    const/4 v4, 0x1

    invoke-interface {v3, v2, v4}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v3

    invoke-interface {v3}, Landroid/content/SharedPreferences$Editor;->apply()V

    :try_start_0
    invoke-static {p0}, Landroid/provider/Settings;->canDrawOverlays(Landroid/content/Context;)Z

    move-result v3

    if-nez v3, :cond_0

    invoke-virtual {p0}, Lcom/shalahi/prayerscreen/MainActivity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    const-string v2, "package"

    const/4 v0, 0x0

    invoke-static {v2, v1, v0}, Landroid/net/Uri;->fromParts(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v1

    new-instance v3, Landroid/content/Intent;

    const-string v4, "android.settings.action.MANAGE_OVERLAY_PERMISSION"

    invoke-direct {v3, v4, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    const-wide/32 v0, 0x2bf20
    invoke-static {p0, v0, v1}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V

    invoke-virtual {p0, v3}, Lcom/shalahi/prayerscreen/MainActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_0
    return-void
.end method

.method private hideUi()V
    .locals 2

    invoke-virtual {p0}, Lcom/shalahi/prayerscreen/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    invoke-virtual {v0}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v0

    const/16 v1, 0x1706

    invoke-virtual {v0, v1}, Landroid/view/View;->setSystemUiVisibility(I)V

    return-void
.end method

.method private initAdhan(Landroid/webkit/WebView;)V
    .locals 3

    :try_start_0
    new-instance v0, Lcom/shalahi/prayerscreen/Bridge;

    invoke-direct {v0, p0}, Lcom/shalahi/prayerscreen/Bridge;-><init>(Landroid/content/Context;)V

    const-string v1, "AndroidBridge"

    invoke-virtual {p1, v0, v1}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    invoke-static {p0}, Lcom/shalahi/prayerscreen/Scheduler;->ensureChannels(Landroid/content/Context;)V

    invoke-static {p0}, Lcom/shalahi/prayerscreen/Scheduler;->apply(Landroid/content/Context;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method


# virtual methods
.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 3

    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    const/16 v0, 0x4d

    if-ne p1, v0, :cond_0

    sget-object v1, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    if-eqz v1, :cond_0

    :try_start_0
    invoke-static {p2, p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->parseResult(ILandroid/content/Intent;)[Landroid/net/Uri;

    move-result-object v2

    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    const/4 v2, 0x0

    sput-object v2, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    :cond_0
    return-void
.end method

.method protected onPause()V
    .registers 2
    invoke-super {p0}, Landroid/app/Activity;->onPause()V
    const/4 v0, 0x0
    sput-boolean v0, Lcom/shalahi/prayerscreen/MainActivity;->fg:Z
    :try_g
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Guard;->paused(Landroid/content/Context;)V
    :try_g_end
    .catch Ljava/lang/Throwable; {:try_g .. :try_g_end} :c
    :c
    return-void
.end method

.method public onBackPressed()V
    .locals 3

    iget-object v0, p0, Lcom/shalahi/prayerscreen/MainActivity;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_0

    const-string v1, "closeSet()"

    const/4 v2, 0x0

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    :cond_0
    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 6

    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    invoke-virtual {p0}, Lcom/shalahi/prayerscreen/MainActivity;->getWindow()Landroid/view/Window;

    move-result-object v0

    const v1, 0x280480

    invoke-virtual {v0, v1}, Landroid/view/Window;->addFlags(I)V

    new-instance v0, Landroid/webkit/WebView;

    invoke-direct {v0, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v0, p0, Lcom/shalahi/prayerscreen/MainActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v1

    const/4 v2, 0x1

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    invoke-virtual {v1, v2}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V

    const/4 v3, 0x0

    invoke-virtual {v1, v3}, Landroid/webkit/WebSettings;->setMediaPlaybackRequiresUserGesture(Z)V

    new-instance v3, Landroid/webkit/WebViewClient;

    invoke-direct {v3}, Landroid/webkit/WebViewClient;-><init>()V

    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    new-instance v3, Lcom/shalahi/prayerscreen/Chrome;

    invoke-direct {v3, p0}, Lcom/shalahi/prayerscreen/Chrome;-><init>(Lcom/shalahi/prayerscreen/MainActivity;)V

    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    const/high16 v3, -0x1000000

    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    invoke-virtual {p0, v0}, Lcom/shalahi/prayerscreen/MainActivity;->setContentView(Landroid/view/View;)V

    invoke-direct {p0, v0}, Lcom/shalahi/prayerscreen/MainActivity;->initAdhan(Landroid/webkit/WebView;)V

    const-string v3, "file:///android_asset/index.html"

    :try_u
    invoke-static {p0}, Lcom/shalahi/prayerscreen/Upd;->startUrl(Landroid/content/Context;)Ljava/lang/String;
    move-result-object v4
    if-eqz v4, :try_u_end
    move-object v3, v4
    :try_u_end
    .catch Ljava/lang/Throwable; {:try_u .. :try_u_end} :u_err
    :u_err
    invoke-virtual {v0, v3}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    invoke-virtual {v0}, Landroid/webkit/WebView;->requestFocus()Z

    invoke-direct {p0}, Lcom/shalahi/prayerscreen/MainActivity;->hideUi()V

    invoke-direct {p0}, Lcom/shalahi/prayerscreen/MainActivity;->askOverlayOnce()V

    :try_start_0
    invoke-direct {p0}, Lcom/shalahi/prayerscreen/MainActivity;->askNotifPerm()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method protected onResume()V
    .locals 1

    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    const/4 v0, 0x1
    sput-boolean v0, Lcom/shalahi/prayerscreen/MainActivity;->fg:Z

    invoke-direct {p0}, Lcom/shalahi/prayerscreen/MainActivity;->hideUi()V

    iget-object v0, p0, Lcom/shalahi/prayerscreen/MainActivity;->web:Landroid/webkit/WebView;

    if-eqz v0, :cond_0

    invoke-virtual {v0}, Landroid/webkit/WebView;->onResume()V

    :cond_0
    return-void
.end method
