.class public Lcom/shalahi/prayerscreen/GuardReceiver;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 3
    :try_f
    invoke-static {p1}, Lcom/shalahi/prayerscreen/Guard;->fire(Landroid/content/Context;)V
    :try_f_end
    .catch Ljava/lang/Throwable; {:try_f .. :try_f_end} :e
    :e
    return-void
.end method
