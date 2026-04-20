import 'dart:io';

void main() async {
  print('==================================================');
  print('      Agente para enviar repositorio a GitHub     ');
  print('==================================================\n');

  // 1. Preguntar por el link del nuevo repositorio como entrada de dato
  stdout.write('1. Introduce el link del repositorio de GitHub (.git): ');
  String? repoLink = stdin.readLineSync();
  
  if (repoLink == null || repoLink.trim().isEmpty) {
    print('\n[Error]: El link del repositorio es obligatorio. Saliendo...');
    return;
  }
  repoLink = repoLink.trim();

  // 2. Preguntar por el commit como entrada de dato
  stdout.write('2. Introduce el mensaje del commit (Enter para "Primer commit"): ');
  String? commitMessage = stdin.readLineSync();
  
  if (commitMessage == null || commitMessage.trim().isEmpty) {
    commitMessage = 'Primer commit';
  }

  // 3. Establecer la rama main por default o pedir nombre de la rama
  stdout.write('3. Introduce el nombre de la rama (Enter para "main" por default): ');
  String? branchName = stdin.readLineSync();
  
  if (branchName == null || branchName.trim().isEmpty) {
    branchName = 'main';
  }
  branchName = branchName.trim();

  print('\n==================================================');
  print('Iniciando proceso de subida a la rama "$branchName"...');
  print('==================================================\n');

  try {
    // Comprobar si git ya está inicializado
    var gitStatus = await Process.run('git', ['status'], runInShell: true);
    if (gitStatus.exitCode != 0) {
      print('=> Inicializando repositorio git...');
      await ejecutarComando('git', ['init']);
    } else {
      print('=> El repositorio git ya está inicializado.');
    }

    print('=> Añadiendo archivos al commit...');
    await ejecutarComando('git', ['add', '.']);

    print('=> Creando commit con el mensaje: "$commitMessage"...');
    await ejecutarComando('git', ['commit', '-m', commitMessage]);

    print('=> Renombrando rama a "$branchName"...');
    await ejecutarComando('git', ['branch', '-M', branchName]);

    // Verificar si ya existe remote origin
    var gitRemote = await Process.run('git', ['remote'], runInShell: true);
    if (gitRemote.stdout.toString().contains('origin')) {
      print('=> Actualizando remote "origin"...');
      await ejecutarComando('git', ['remote', 'set-url', 'origin', repoLink]);
    } else {
      print('=> Añadiendo remote "origin"...');
      await ejecutarComando('git', ['remote', 'add', 'origin', repoLink]);
    }

    print('=> Enviando repositorio a GitHub...');
    int pushExitCode = await ejecutarComando('git', ['push', '-u', 'origin', branchName]);
    
    if (pushExitCode == 0) {
      print('\n==================================================');
      print(' ¡Repositorio subido exitosamente a GitHub!');
      print('==================================================');
    } else {
      print('\n==================================================');
      print(' [Error]: Hubo un problema al subir el repositorio.');
      print(' Revisa los mensajes de error arriba.');
      print('==================================================');
    }

  } catch (e) {
    print('\n[Error fatal] durante la ejecución: $e');
  }
}

// Función auxiliar para imprimir la salida real de la terminal mientras ejecuta
Future<int> ejecutarComando(String ejecutable, List<String> argumentos) async {
  var process = await Process.start(ejecutable, argumentos, runInShell: true);
  
  stdout.addStream(process.stdout);
  stderr.addStream(process.stderr);
  
  return await process.exitCode;
}
