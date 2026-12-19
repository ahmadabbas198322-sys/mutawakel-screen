.class public Lcom/shalahi/prayerscreen/BootReceiver;
.super Landroid/content/BroadcastReceiver;


# direct methods
.method public constructor <init>()V
    .locals 0

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 2

    const/4 v0, 0x1

    :try_start_0
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Scheduler;->apply(Landroid/content/Context;)V

    const/4 v0, 0x1
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    const/4 v0, 0x1

    :goto_0
    if-nez v0, :cond_0

    return-void

    :cond_0
    const/4 v0, 0x1
    :try_gb
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Guard;->boot(Landroid/content/Context;)Z
    move-result v0
    :try_gb_end
    .catch Ljava/lang/Throwable; {:try_gb .. :try_gb_end} :gbe
    :gbe
    if-nez v0, :go
    return-void
    :go
    new-instance v0, Landroid/content/Intent;

    const-class v1, Lcom/shalahi/prayerscreen/MainActivity;

    invoke-direct {v0, p1, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/high16 v1, 0x10000000

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    :try_start_1
    invoke-virtual {p1, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    return-void
.end method
