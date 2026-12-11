# Fastfetch Desktop Widget

Un widget de escritorio para Omarchy/Hyprland que muestra la salida de Fastfetch como una tarjeta translúcida sobre el fondo de pantalla. Se mantiene detrás de las ventanas, no toma el foco y refresca la información cada cinco segundos.

El widget usa Quickshell y la configuración personal de Fastfetch de cada usuario. No incluye ni modifica una configuración `config.jsonc`.

## Requisitos

- Omarchy con Hyprland
- `quickshell`
- `fastfetch`
- Una configuración de Fastfetch en `~/.config/fastfetch/config.jsonc`

## Instalación

Clona el repositorio en una ubicación estable dentro de tu usuario:

```bash
git clone https://github.com/<tu-usuario>/fastfetch-desktop-widget.git ~/.local/share/fastfetch-desktop-widget
chmod +x ~/.local/share/fastfetch-desktop-widget/fastfetch-widget
```

Abre `~/.config/hypr/autostart.lua` y añade esta línea para que el widget se inicie con tu sesión:

```lua
o.launch_on_start(os.getenv("HOME") .. "/.local/share/fastfetch-desktop-widget/fastfetch-widget")
```

Si el archivo ya contiene llamadas a `o.launch_on_start`, añade la nueva línea junto a ellas. Inicia una nueva sesión de Hyprland o ejecuta el archivo del widget manualmente para probarlo:

```bash
~/.local/share/fastfetch-desktop-widget/fastfetch-widget
```

## Personalización

El widget ejecuta Fastfetch usando `~/.config/fastfetch/config.jsonc` y desactiva el logo en la tarjeta para que solo aparezcan los datos. Puedes personalizar los módulos y colores editando tu configuración habitual de Fastfetch; esos cambios también se reflejarán en el widget.

La posición, tamaño, transparencia y frecuencia de actualización se pueden ajustar en `shell.qml`.

## Desinstalación

Elimina la llamada `o.launch_on_start(...)` que añadiste a `~/.config/hypr/autostart.lua` y borra el directorio instalado:

```bash
rm -rf ~/.local/share/fastfetch-desktop-widget
```

## Licencia

El repositorio no especifica todavía una licencia. Añade una antes de redistribuirlo públicamente si quieres conceder permisos explícitos de uso, modificación y redistribución.

