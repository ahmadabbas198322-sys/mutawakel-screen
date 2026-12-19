.class public Lcom/shalahi/prayerscreen/BootReceiver;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 5
    const/4 v0, 0x1
    :try_b
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Scheduler;->apply(Landroid/content/Context;)V
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Scheduler;->isTv(Landroid/content/Context;)Z
    move-result v0
    :try_b_end
    .catch Ljava/lang/Throwable; {:try_b .. :try_b_end} :b_err
    goto :b_chk
    :b_err
    const/4 v0, 0x1
    :b_chk
    if-nez v0, :tv
    return-void
    :tv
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
    :try_start
    invoke-virtual {p1, v0}, Landroid/content/Context;->startActivity(Landroid/content/Intent;)V
    :try_end
    .catch Ljava/lang/Exception; {:try_start .. :try_end} :c
    :c
    return-void
.end method
