# 09 · Copias de seguridad y restaurar

Parte de `09-despliegue.md`.

## Copias
`deploy/backup.sh`: `pg_dump` cifrado con [age](https://github.com/FiloSottile/age), 14 diarios + 8 semanales (domingo). Cada hora sustituye la copia del día y la sube a Google Drive (`BACKUP_REMOTE`); allí se borra lo de más de 8 semanas.
1. **Clave** (en tu PC, una vez): `winget install FiloSottile.age` y `age-keygen -o brackety-backup.key`.
   - El archivo es la clave **privada**: guárdala en el gestor de contraseñas y en un USB. Nunca en la Pi ni en git.
   - La línea `# public key: age1…` va a `BACKUP_AGE_RECIPIENT` en `.env`.
2. **Carpeta local** en un disco distinto del de la BD: con la BD en el SSD, `BACKUP_DIR=/home/<usuario>/brackety-backups` (la SD). Sin SSD, esa misma: lo que protege entonces es la copia de Drive.
3. **En la Pi**: `sudo apt install -y age rclone` y probar a mano: `~/brackety/deploy/backup.sh`.
4. **Google Drive** (rclone; la Pi no tiene navegador):
   - En tu PC: `winget install Rclone.Rclone`.
   - En la Pi: `rclone config` → `n` → nombre `gdrive` → tipo `drive` → `client_id` y `client_secret` vacíos → scope `drive.file` (solo ve lo que sube rclone) → `Use web browser`: **No**. Copia el comando `rclone authorize "drive" "…"` que enseña, ejecútalo en tu PC, inicia sesión y pega en la Pi lo que devuelve.
   - En `.env`: `BACKUP_REMOTE=gdrive:brackety-backups`. Probar: `./backup.sh` acaba en «Uploaded to…» y `rclone ls gdrive:brackety-backups` lo lista.
   - Drive solo guarda archivos cifrados; quien tenga la Pi puede borrarlos, no leerlos.
5. **Cron** (`crontab -e`): `15 * * * * $HOME/brackety/deploy/backup.sh >> $HOME/brackety-backup.log 2>&1`.
- Antes de desplegar una versión con migraciones: lanzar `backup.sh` a mano.

## Restaurar (probar antes del lanzamiento y cada trimestre)
- Desde Drive (la Pi o la SD perdidas): `rclone copy gdrive:brackety-backups/daily/<archivo>.dump.age /tmp/` y seguir abajo con `/tmp/<archivo>`.
- **Prueba** (no toca producción): `./restore.sh /mnt/backup/brackety/daily/<archivo>.dump.age /media/usb/brackety-backup.key` restaura en la base `restore_check`. Revisar datos y borrarla con el comando que muestra el script.
- **Recuperación real**: añadir `brackety` como tercer argumento. Restaura primero en `brackety_restore`; solo si sale bien pide confirmación, para la api, cambia las bases y arranca la api. La anterior queda como `brackety_old_<fecha>`: borrarla cuando todo funcione.
- Tras usar la clave privada en la Pi, retirar el USB.
