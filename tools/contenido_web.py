#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Starship Simulator'
EDITOR = 'ASCII'
ANIO = 1984
REPOSITORIO = 'https://github.com/antxiko/StarshipSimulator-disassembly'
SHA1 = '0e5062bb18b4a6fb93a89318772928874dd4d6ea'
TAM = 16384
CODIGO = 11622
DATOS = 4762
RUTINAS = 599
INSTRUCCIONES = 5936
COMENTARIOS = 2393


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Starship Simulator</em> es un juego de ASCII de 1984 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>Starship Simulator</em> is a 1984 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Starship Simulator - desensamblado comentado',
        'claim': 'Una nave, una cabina llena de mandos y batallas en tres dimensiones de verdad. Aqu&iacute; est&aacute;n '
                 '<b>todos los mandos</b>, <b>c&oacute;mo se gana y c&oacute;mo se punt&uacute;a</b>, y c&oacute;mo un '
                 'procesador que no sabe multiplicar <b>calcula &aacute;ngulos, distancias y ra&iacute;ces</b> en cada vuelta.',
        'ficha': ['<b>ASCII, 1984</b>',
                  '<b>De Gilman G. Louie, NEXA</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>0e5062bb...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Starship Simulator - commented disassembly',
        'claim': 'A starship, a cockpit full of controls and battles in real three dimensions. Here are <b>all the controls</b>, '
                 '<b>how to win and how it is scored</b>, and how a processor that cannot multiply <b>works out angles, '
                 'distances and square roots</b> on every turn.',
        'ficha': ['<b>ASCII, 1984</b>',
                  '<b>By Gilman G. Louie, NEXA</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>0e5062bb...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'the cockpit and every control', 'la cabina y todos los mandos'),
  ('THE-BATTLE.html',
   'LA-BATALLA.html',
   'The battle',
   'La batalla',
   'beam, torpedoes, bombs and the jump',
   'rayo, torpedos, bombas y el salto'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'eleven, in MP3', 'once, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', '22 doors that lead nowhere', '22 puertas que no llevan a nada')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'three dimensions without multiplying',
   'tres dimensiones sin multiplicar')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'
