.class public Lcom/shalahi/prayerscreen/AlarmReceiver;
.super Landroid/content/BroadcastReceiver;

.method public constructor <init>()V
    .registers 1
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V
    return-void
.end method

.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 6
    const-string v0, "n"
    invoke-virtual {p2, v0}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;
    move-result-object v0
    if-nez v0, :ok
    const-string v0, ""
    :ok
    const-string v1, "s"
    const/4 v2, 0x1
    invoke-virtual {p2, v1, v2}, Landroid/content/Intent;->getBooleanExtra(Ljava/lang/String;Z)Z
    move-result v1
    invoke-static {p1, v0, v1}, Lcom/shalahi/prayerscreen/Scheduler;->notify(Landroid/content/Context;Ljava/lang/String;Z)V
    return-void
.end method
