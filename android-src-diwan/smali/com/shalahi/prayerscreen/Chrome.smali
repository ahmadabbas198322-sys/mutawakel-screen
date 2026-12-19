.class public Lcom/shalahi/prayerscreen/Chrome;
.super Landroid/webkit/WebChromeClient;


# instance fields
.field private a:Lcom/shalahi/prayerscreen/MainActivity;


# direct methods
.method public constructor <init>(Lcom/shalahi/prayerscreen/MainActivity;)V
    .locals 0

    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V

    iput-object p1, p0, Lcom/shalahi/prayerscreen/Chrome;->a:Lcom/shalahi/prayerscreen/MainActivity;

    return-void
.end method


# virtual methods
.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .locals 5

    iget-object v0, p0, Lcom/shalahi/prayerscreen/Chrome;->a:Lcom/shalahi/prayerscreen/MainActivity;

    sget-object v1, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    if-eqz v1, :cond_0

    const/4 v2, 0x0

    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    :cond_0
    sput-object p2, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    const/4 v4, 0x1

    const-wide/32 v2, 0x493e0
    invoke-static {v0, v2, v3}, Lcom/shalahi/prayerscreen/Guard;->hold(Landroid/content/Context;J)V

    :try_start_0
    invoke-virtual {p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->createIntent()Landroid/content/Intent;

    move-result-object v1

    const/16 v2, 0x4d

    invoke-virtual {v0, v1, v2}, Lcom/shalahi/prayerscreen/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    return v4

    :catch_0
    move-exception v1

    :try_start_1
    new-instance v1, Landroid/content/Intent;

    const-string v2, "android.intent.action.GET_CONTENT"

    invoke-direct {v1, v2}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v2, "*/*"

    invoke-virtual {v1, v2}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "android.intent.category.OPENABLE"

    invoke-virtual {v1, v2}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    const-string v2, "\u0627\u062e\u062a\u0631 \u0635\u0648\u0631\u0629"

    invoke-static {v1, v2}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object v1

    const/16 v2, 0x4d

    invoke-virtual {v0, v1, v2}, Lcom/shalahi/prayerscreen/MainActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    return v4

    :catch_1
    move-exception v1

    sget-object v1, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    if-eqz v1, :cond_1

    const/4 v2, 0x0

    invoke-interface {v1, v2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    sput-object v2, Lcom/shalahi/prayerscreen/MainActivity;->cb:Landroid/webkit/ValueCallback;

    :cond_1
    const-string v2, "window.toast&&toast(\'\u0627\u0644\u062c\u0647\u0627\u0632 \u0645\u0627 \u0641\u064a\u0647 \u062a\u0637\u0628\u064a\u0642 \u0644\u0627\u062e\u062a\u064a\u0627\u0631 \u0627\u0644\u0645\u0644\u0641\u0627\u062a \u2014 \u062b\u0628\u0651\u062a X-plore\')"

    const/4 v3, 0x0

    :try_start_2
    invoke-virtual {p1, v2, v3}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_2

    :catch_2
    return v4
.end method
