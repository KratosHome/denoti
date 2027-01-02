// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'strings.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class StringsPt extends Strings {
  StringsPt([String locale = 'pt']) : super(locale);

  @override
  String get welcomeTitle => 'O que melhora\nseu dia?';

  @override
  String get welcomeJournal => 'Humor e notas';

  @override
  String get welcomeJournalDetail => 'Avalie trabalho, treino e relações.';

  @override
  String get welcomePlans => 'Planos recorrentes';

  @override
  String get welcomePlansDetail => 'Tarefas, lembretes e alarmes.';

  @override
  String get welcomeStats => 'Estatísticas e calendário';

  @override
  String get welcomeStatsDetail => 'Veja em que dias você se sentiu melhor.';

  @override
  String get localPhone => 'Seus registros ficam no celular';

  @override
  String get localMac => 'Seus registros ficam no Mac';

  @override
  String get localDetail => 'Grátis, sem cadastro.';

  @override
  String get sync => 'Sincronização entre dispositivos';

  @override
  String get syncDetail => 'Em breve · US\$ 5 por mês';

  @override
  String get syncPrivacy =>
      'O servidor guarda as alterações criptografadas até a entrega, por até 30 dias.';

  @override
  String get syncOnlineOnly =>
      'Os dois dispositivos precisam estar online ao mesmo tempo. As alterações ficam no dispositivo em que foram feitas até o outro confirmar o recebimento.';

  @override
  String get syncConsentRequired =>
      'É preciso dar seu consentimento novamente para a entrega posterior.';

  @override
  String get syncQueueConsent => 'Ativar entrega posterior';

  @override
  String get syncQueueTerms =>
      'Ao abrir o Denoti, você recebe as alterações automaticamente, mesmo se o outro dispositivo estiver offline. A sincronização usa criptografia de ponta a ponta. Se você a desativar, as transferências serão interrompidas. O servidor exclui as alterações já recebidas assim que o dispositivo de destino confirma que as salvou ou, no máximo, após 30 dias.';

  @override
  String get authTitle => 'Conta';

  @override
  String get authLocal => 'Modo local';

  @override
  String get authLocalInfo =>
      'Ao entrar, o Denoti sincroniza automaticamente o histórico, as alterações e as exclusões entre dispositivos da mesma conta nas categorias selecionadas em ambos. Se você ativar as categorias correspondentes, isso inclui os valores diários do contador e os vínculos de tarefas com “Relacionamentos”.';

  @override
  String get authUnavailable =>
      'O login ainda não foi configurado nesta versão.';

  @override
  String get authSignIn => 'Entrar sem senha do Denoti';

  @override
  String get authEnter => 'Entrar no Denoti';

  @override
  String authContinueWith(String provider) {
    return 'Entrar com $provider';
  }

  @override
  String get authConnected => 'Login realizado';

  @override
  String get authMethods => 'Métodos de login';

  @override
  String get authCode => 'Código de uso único';

  @override
  String get authCodeHint =>
      'Copie o código de 12 caracteres da página do Denoti no navegador e cole aqui em até 2 minutos.';

  @override
  String get authCodeInvalid =>
      'O código é inválido ou expirou. Faça login novamente.';

  @override
  String get authLink => 'Adicionar método de login';

  @override
  String get authConfirmLink =>
      'Adicionar este método de login ao perfil atual? Use apenas sua própria conta.';

  @override
  String get authConflict =>
      'Este método de login já está vinculado a outro perfil ou já foi adicionado.';

  @override
  String get authError => 'Não foi possível entrar. Tente de novo.';

  @override
  String get authSignOut => 'Sair da conta';

  @override
  String get authSessionEnded => 'A sessão terminou. Entre novamente.';

  @override
  String get authSignOutError =>
      'Não foi possível encerrar a sessão no servidor. Verifique sua conexão e tente de novo.';

  @override
  String get trustTitle => 'Dispositivos confiáveis';

  @override
  String get trustStart => 'Tentar conectar novamente';

  @override
  String get trustHere => 'Este dispositivo';

  @override
  String get trustReady => 'Confiável';

  @override
  String get trustRefresh => 'Atualizar lista';

  @override
  String get trustRevoke => 'Revogar acesso';

  @override
  String get trustRevokeHint =>
      'A sessão será encerrada nesse dispositivo. As entradas locais serão mantidas. Para reconectar, entre novamente na conta nesse dispositivo.';

  @override
  String get trustReset => 'Alterar chave do dispositivo';

  @override
  String get trustResetHint =>
      'A chave atual será excluída e a sessão será encerrada. Entre novamente para criar uma nova chave.';

  @override
  String get trustDelete => 'Excluir perfil';

  @override
  String get trustDeleteHint =>
      'Seu perfil, seus métodos de login e suas sessões em todos os dispositivos serão excluídos permanentemente. As entradas locais serão mantidas.';

  @override
  String get trustError =>
      'Não foi possível confirmar o acesso. Atualize a lista e tente novamente.';

  @override
  String get trustUnlock => 'Permitir acesso às Chaves';

  @override
  String get trustUnlockHint =>
      'Para restaurar o login, permita que o Denoti leia a sessão salva nas Chaves do macOS. Digite sua senha apenas na janela do sistema.';

  @override
  String get syncAwaitingPair =>
      'Entre na mesma conta em outro dispositivo. A sincronização começará automaticamente.';

  @override
  String get syncUpdateDevice =>
      'Atualize e abra o Denoti no outro dispositivo.';

  @override
  String get trustVaultError =>
      'O armazenamento seguro não está disponível. Desbloqueie o dispositivo e tente novamente.';

  @override
  String get trustSignOutHint =>
      'Ao sair, a chave deste dispositivo será excluída. As entradas locais serão mantidas.';

  @override
  String get syncConflicts => 'Alterações em conflito';

  @override
  String get syncConflictHint =>
      'Escolha a versão que deseja manter. Os outros campos não serão alterados.';

  @override
  String get syncNoConflicts => 'Todos os conflitos foram resolvidos.';

  @override
  String get syncQueue => 'Aguardando entrega';

  @override
  String get syncToSend => 'Aguardando envio';

  @override
  String get syncOnServer => 'No servidor';

  @override
  String get syncNeedsChoice => 'Exigem uma escolha';

  @override
  String get syncCompare => 'Comparar versões';

  @override
  String get syncDecideLater => 'Decidir depois';

  @override
  String get syncOtherDevice => 'Outro dispositivo';

  @override
  String get syncMergeManually => 'Mesclar manualmente';

  @override
  String get syncKeepBoth => 'Manter as duas';

  @override
  String get syncPreview => 'Prévia';

  @override
  String get syncOriginal => 'Original';

  @override
  String get syncCopy => 'Cópia';

  @override
  String get syncLinks => 'Vínculos';

  @override
  String get syncNoLinks => 'Sem vínculos';

  @override
  String get syncChoose => 'Manter esta versão';

  @override
  String get syncRemoved => 'Excluir entrada';

  @override
  String get syncKeep => 'Manter entrada';

  @override
  String get syncCleared => 'Limpar campo';

  @override
  String get syncLocalVersion => 'Neste dispositivo';

  @override
  String get syncStale => 'A entrada mudou. Confira as versões novamente.';

  @override
  String get syncAreaName => 'Nome da área';

  @override
  String get syncAreaIcon => 'Ícone da área';

  @override
  String get syncAreaQuestion => 'Pergunta da área';

  @override
  String get syncCounterValue => 'Valor diário do contador';

  @override
  String get syncRelationshipLink => 'Vínculo da tarefa com “Relacionamentos”';

  @override
  String get syncEntry => 'Entrada';

  @override
  String get syncQueueHint =>
      'As alterações ficam na fila deste dispositivo até que cada destinatário confirme que as salvou. Com a entrega posterior ativada, o servidor guarda as alterações criptografadas por até 30 dias.';

  @override
  String get syncStart => 'Ativar sincronização';

  @override
  String get syncScope =>
      'Os dispositivos verificados sincronizarão o histórico salvo, as novas entradas, as alterações e as exclusões apenas nas categorias ativadas em ambos. Isso pode incluir as configurações e os valores diários do contador e os vínculos de tarefas com “Relacionamentos”.';

  @override
  String get syncCategories => 'Categorias de sincronização';

  @override
  String get syncCategoriesHint =>
      'Sua escolha vale para este dispositivo. O histórico salvo, as novas entradas, as alterações e as exclusões só são sincronizados nas categorias ativadas nos dois dispositivos. Desativar uma categoria também desativa as que dependem dela. Os dados locais são mantidos. Ative os anexos separadamente.';

  @override
  String syncRequires(String categories) {
    return 'Ative primeiro $categories';
  }

  @override
  String get syncCatDay => 'Humor e texto do dia';

  @override
  String get syncCatAreas => 'Áreas, campos e ordem';

  @override
  String get syncCatEntries => 'Entradas e avaliações das áreas';

  @override
  String get syncCatPlans => 'Tarefas, repetições e subtarefas';

  @override
  String get syncCatNotes => 'Notas e vínculos';

  @override
  String get syncCatTimers => 'Temporizadores';

  @override
  String get syncCatGoals => 'Metas e recompensas';

  @override
  String get syncCatReminders => 'Lembretes e alertas';

  @override
  String get syncCatAlarms => 'Alarmes';

  @override
  String get syncCatCounter => 'Contador e valores diários';

  @override
  String get syncCatRelationships =>
      'Vínculos de tarefas com “Relacionamentos”';

  @override
  String get syncCatRules => 'Regras de limites de tempo dos apps';

  @override
  String get syncCatPreferences => 'Idioma, tema e cartões de estatísticas';

  @override
  String get syncAttachments => 'Notas de voz e desenhos';

  @override
  String get syncAttachmentsHint =>
      'Ative separadamente nos dois dispositivos compatíveis.';

  @override
  String get syncAttachmentsConsent =>
      'Os dispositivos verificados vão sincronizar notas de voz e desenhos de todos os dias salvos, inclusive os anteriores, com alterações e exclusões. Rascunhos e arquivos acima de 5 MiB ficam aqui. Desativar esta opção mantém as cópias salvas.';

  @override
  String get syncAttachmentsLarge => 'Arquivos locais acima de 5 MiB';

  @override
  String get syncAttachmentKeep => 'Manter anexo';

  @override
  String get syncExcluded =>
      'As notas e os demais registros de “Relacionamentos”, os dados do ciclo, os rascunhos, os dados de saúde e as configurações de segurança ficam neste dispositivo. Notas de voz e desenhos precisam de autorização separada.';

  @override
  String get syncWaiting => 'Aguardando sincronização';

  @override
  String get syncSending => 'Enviando alterações…';

  @override
  String get syncOnline => 'Conectado';

  @override
  String get syncRetrying => 'Nova tentativa automática';

  @override
  String get syncLastExchange => 'Última sincronização bem-sucedida';

  @override
  String get syncNever => 'Nenhuma sincronização até agora';

  @override
  String get syncQueued => 'Dessas, no servidor';

  @override
  String get syncExpires => 'Próximo vencimento';

  @override
  String get syncNoPackets => 'Fila vazia';

  @override
  String get syncRecovering => 'Nova verificação';

  @override
  String get syncFailed => 'Falha na sincronização';

  @override
  String get syncConnectionError =>
      'Verifique sua conexão com a internet e se o servidor está disponível.';

  @override
  String get syncLocalError =>
      'Não foi possível preparar as alterações neste dispositivo.';

  @override
  String get syncNow => 'Sincronizar agora';

  @override
  String get syncServerMissing =>
      'Não há servidor de sincronização configurado nesta versão.';

  @override
  String get syncNeedsPeer => 'Aguardando outro dispositivo';

  @override
  String get syncWaitingDelivery => 'Aguardando confirmação de entrega';

  @override
  String get syncReconcileHint =>
      'O prazo de retenção expirou. O Denoti enviará novamente as alterações mais recentes.';

  @override
  String get supportTitle => 'Suporte';

  @override
  String get supportWrite => 'Fale conosco';

  @override
  String get supportIntro =>
      'A equipe do Denoti vai receber sua mensagem em uma conversa privada no Telegram.';

  @override
  String get supportTopic => 'Assunto';

  @override
  String get supportBug => 'Erro';

  @override
  String get supportIdea => 'Ideia';

  @override
  String get supportQuestion => 'Dúvida';

  @override
  String get supportMessage => 'Mensagem';

  @override
  String get supportHint => 'O que aconteceu ou o que podemos melhorar?';

  @override
  String get supportContact => 'Contato para resposta';

  @override
  String get supportContactHint => 'E-mail ou @username';

  @override
  String get supportNoContact => 'Sem um contato, não poderemos responder.';

  @override
  String get supportInvalidContact =>
      'Informe um e-mail válido ou um usuário do Telegram no formato @username.';

  @override
  String get supportDevice => 'Incluir plataforma e versão do app';

  @override
  String get supportPrivacyTitle => 'O que enviamos';

  @override
  String get supportScreenshotAdd => 'Adicionar captura de tela';

  @override
  String get supportScreenshot => 'Captura de tela';

  @override
  String get supportScreenshotPreview => 'Ver captura de tela';

  @override
  String get supportScreenshotRemove => 'Remover captura de tela';

  @override
  String get supportScreenshotError =>
      'Não foi possível abrir esta imagem. Escolha outra.';

  @override
  String supportScreenshotLimit(int limit) {
    return 'Com uma captura de tela, você pode enviar até $limit caracteres. Encurte o texto ou remova a captura.';
  }

  @override
  String get supportPrivacy =>
      'Apenas a captura de tela que você escolher será anexada. Oculte senhas e códigos de acesso. As entradas do diário e os registros de erros não são adicionados automaticamente.';

  @override
  String get supportSend => 'Enviar';

  @override
  String get supportSending => 'Enviando…';

  @override
  String get supportSent => 'Mensagem entregue';

  @override
  String get supportThanks => 'Agradecemos sua ajuda para melhorar o Denoti!';

  @override
  String get supportNew => 'Nova mensagem';

  @override
  String get supportOffline => 'Sem conexão';

  @override
  String get supportDraftSaved => 'Rascunho salvo neste dispositivo.';

  @override
  String get supportDraftError =>
      'Não foi possível salvar o rascunho neste dispositivo.';

  @override
  String get supportUnknown => 'Aguardando confirmação';

  @override
  String get supportUnknownDetail =>
      'Ainda não sabemos se a mensagem foi entregue. Verifique o status para evitar o envio em duplicidade.';

  @override
  String get supportCheck => 'Verificar status';

  @override
  String get supportLimited =>
      'Muitas solicitações. Tente de novo em um minuto.';

  @override
  String get supportDailyLimit =>
      'Você pode enviar até 5 solicitações desta rede em 24 horas. Tente novamente mais tarde.';

  @override
  String get supportUnavailable => 'Falha no envio. Tente mais tarde.';

  @override
  String get supportInvalid => 'Confira a mensagem e os dados de contato.';

  @override
  String get supportRetry => 'Reenviar';

  @override
  String get supportNumber => 'Número da solicitação';

  @override
  String get supportReply => 'Responderemos pelo contato informado.';

  @override
  String get supportTeam => 'Equipe do Denoti';

  @override
  String get supportExplain =>
      'Descreva o problema ou compartilhe uma ideia. Não é preciso ter uma assinatura.';

  @override
  String get supportRequired => 'Obrigatório';

  @override
  String get supportSyncTitle => 'Se as alterações não aparecerem';

  @override
  String get supportSyncOnline =>
      'Conecte os dois dispositivos à internet e abra o Denoti em ambos.';

  @override
  String get supportSyncAccount =>
      'Confira se o mesmo perfil do Denoti está selecionado nos dois.';

  @override
  String get supportSyncTrust =>
      'Verifique se os dois dispositivos são confiáveis e se a sincronização dos dados desejados está ativa.';

  @override
  String get supportMine => 'Minha solicitação';

  @override
  String get supportNotProvided => 'Não informado';

  @override
  String get supportCheckInfo =>
      'Verificar o status não cria uma nova solicitação.';

  @override
  String get supportChecking => 'Verificando…';

  @override
  String get analyticsTitle => 'Análise técnica';

  @override
  String get analyticsLocal =>
      'O Denoti calcula as estatísticas do diário neste dispositivo.';

  @override
  String get analyticsReport =>
      'Com sua permissão, o servidor de sincronização do Denoti recebe apenas a versão do app, a plataforma e a categoria do resultado da sincronização. Os relatórios não incluem registros do diário nem identificadores.';

  @override
  String get analyticsRetention =>
      'O servidor mantém apenas contagens agregadas na memória e as zera todos os dias às 00:00 UTC.';

  @override
  String get analyticsToggle => 'Enviar relatórios técnicos';

  @override
  String get analyticsChoice =>
      'Você pode desativar os relatórios aqui a qualquer momento. A sincronização continuará funcionando.';

  @override
  String get analyticsUnavailable =>
      'Não há servidor de sincronização configurado nesta versão. Nenhum relatório é enviado.';

  @override
  String get planColor => 'Cor da tarefa';

  @override
  String get colorAuto => 'Automática';

  @override
  String get colorAccent => 'Cor de destaque';

  @override
  String get colorLavender => 'Lavanda';

  @override
  String get colorBlue => 'Azul';

  @override
  String get colorMint => 'Menta';

  @override
  String get colorGold => 'Dourado';

  @override
  String get colorPink => 'Rosa';

  @override
  String get backupTitle => 'Backup criptografado';

  @override
  String get backupAutomatic => 'Backups automáticos';

  @override
  String get backupAutomaticHint =>
      'O Denoti salva um backup separado neste dispositivo 5 minutos após a última alteração.';

  @override
  String get backupAutomaticUnlock =>
      'Crie ou verifique um backup manual para que o Denoti salve a chave nas Chaves deste dispositivo.';

  @override
  String get backupAutomaticActive =>
      'Os backups são retomados automaticamente ao desbloquear ou reiniciar o app.';

  @override
  String get backupAutomaticKeyError =>
      'Não foi possível acessar a chave do backup nas Chaves. Verifique o backup manual novamente.';

  @override
  String get backupAutomaticKeyRemovalError =>
      'Os backups automáticos estão desativados. Desbloqueie as Chaves para remover a chave salva.';

  @override
  String get backupAutomaticKeyPending => 'Verificando as Chaves…';

  @override
  String get backupAutomaticFailed =>
      'Não foi possível atualizar o backup automático.';

  @override
  String get backupAutomaticExport => 'Salvar backup automático…';

  @override
  String get backupAutomaticLatest => 'Último backup neste dispositivo';

  @override
  String get backupFolderLatest => 'Último salvamento na pasta';

  @override
  String get backupTimeUnknown => 'Ainda não há dados';

  @override
  String get backupFolder => 'Pasta de backup adicional';

  @override
  String get backupFolderHint =>
      'O Denoti mantém os 7 backups criptografados mais recentes deste dispositivo na pasta que você escolher no aparelho ou no iCloud Drive.';

  @override
  String get backupFolderChoose => 'Escolher pasta…';

  @override
  String get backupFolderChange => 'Alterar pasta…';

  @override
  String get backupFolderRemove => 'Parar de usar esta pasta';

  @override
  String get backupFolderError =>
      'Não foi possível usar esta pasta. Verifique as permissões ou escolha outra.';

  @override
  String get backupFolderWriteError =>
      'A cópia local está segura. Não foi possível salvar a cópia adicional.';

  @override
  String get backupFolderLocal => 'Apenas neste dispositivo';

  @override
  String get backupAutomaticReadError =>
      'Não foi possível carregar essa preferência.';

  @override
  String get backupAutomaticError =>
      'Não foi possível salvar sua preferência. Tente de novo.';

  @override
  String get backupIntro =>
      'O backup inclui as entradas do diário, as notas de voz e os desenhos. Você pode criar e verificar o backup sem entrar na conta.';

  @override
  String get backupPasswordHint =>
      'Use uma senha diferente com pelo menos 12 caracteres. Guarde-a em um lugar seguro. O Denoti não poderá recuperá-la.';

  @override
  String get backupCreate => 'Criar e verificar';

  @override
  String get backupReplace => 'Substituir backup';

  @override
  String get backupReplacePrompt =>
      'Substituir o backup anterior assim que o novo for verificado com sucesso?';

  @override
  String get backupVerify => 'Testar restauração';

  @override
  String get backupSuccess =>
      'Restauração verificada. As entradas do diário permanecem intactas.';

  @override
  String get backupCreateError =>
      'Não foi possível criar e verificar o backup. Confira o espaço disponível e tente de novo.';

  @override
  String get backupVerifyError =>
      'Confira a senha. O backup pode estar danificado ou indisponível.';

  @override
  String get backupReadError =>
      'Não foi possível verificar se existe um backup.';

  @override
  String get backupTooLarge =>
      'Seu diário é grande demais para fazer backup neste dispositivo.';

  @override
  String get backupExport => 'Salvar arquivo…';

  @override
  String get backupExportHint =>
      'O arquivo conterá seus dados como estavam no momento da criação do backup. Para abri-lo, você precisará da senha desse backup.';

  @override
  String get backupExportSuccess => 'Arquivo criptografado salvo.';

  @override
  String get backupExportError =>
      'Não foi possível salvar o arquivo. Verifique o espaço disponível ou escolha outra pasta.';

  @override
  String get backupExportStale =>
      'O backup local mudou ou não está disponível. Atualize os dados e tente de novo.';

  @override
  String get backupImport => 'Restaurar de um arquivo…';

  @override
  String get backupImportHint =>
      'Digite a senha do backup selecionado para verificá-lo sem alterar seu diário.';

  @override
  String get backupImportCheck => 'Verificar arquivo';

  @override
  String get backupImportPreview => 'Prévia';

  @override
  String get backupImportDate => 'Data de modificação do arquivo';

  @override
  String get backupImportAttachments => 'Anexos';

  @override
  String get backupImportWarning =>
      'A restauração substituirá seu diário atual pelos dados do backup. Todas as alterações que não estiverem no backup serão perdidas.';

  @override
  String get backupImportReadError =>
      'Não foi possível abrir o arquivo. Escolha um backup no formato .denoti ao qual você tenha acesso.';

  @override
  String get backupImportIncompatible =>
      'Esta versão do Denoti não é compatível com o formato ou a estrutura de dados deste backup.';

  @override
  String get backupImportTooLarge =>
      'O arquivo excede o tamanho máximo permitido para um backup.';

  @override
  String get backupRestore => 'Restaurar diário…';

  @override
  String get backupRestoreConfirm => 'Substituir diário';

  @override
  String get backupRestoreHint =>
      'Digite a senha deste backup novamente para confirmar a substituição. A sincronização será desativada neste dispositivo. Se houver um erro, seus dados atuais serão mantidos.';

  @override
  String get backupRestoreProgress => 'Restaurando o diário…';

  @override
  String get backupRestoreSuccess =>
      'Diário restaurado. A sincronização está desativada neste dispositivo.';

  @override
  String get backupRestoreError =>
      'Não foi possível restaurar o diário. Seus dados atuais foram mantidos.';

  @override
  String get backupRestorePasswordError =>
      'Senha do backup incorreta. Tente novamente.';

  @override
  String get backupRestoreWarning =>
      'As alterações não enviadas serão removidas da fila. Os registros restaurados ficarão neste dispositivo até você reativar a sincronização.';

  @override
  String get backupRestoreAlarms => 'Os alarmes restaurados serão pausados.';

  @override
  String get start => 'Começar';

  @override
  String get storage => 'Armazenamento de dados';

  @override
  String get close => 'Fechar';

  @override
  String get macFree => 'No Mac · Grátis';

  @override
  String get phoneFree => 'No celular · Grátis';

  @override
  String get offline =>
      'Escreva mesmo sem internet. Seus registros ficam salvos neste dispositivo.';

  @override
  String get comingPrice => 'Em breve · US\$ 5 por mês';

  @override
  String get planDetails =>
      'Você só vai precisar de uma assinatura para sincronizar seu diário entre dispositivos.';

  @override
  String get goJournal => 'Abrir diário';

  @override
  String get day => 'Dia';

  @override
  String get calendar => 'Calendário';

  @override
  String get plans => 'Planos';

  @override
  String get tasks => 'Tarefas';

  @override
  String get reminders => 'Lembretes';

  @override
  String get alarms => 'Alarmes';

  @override
  String get alarm => 'Alarme';

  @override
  String get alarmAdd => 'Adicionar alarme';

  @override
  String get alarmNew => 'Novo alarme';

  @override
  String get alarmEdit => 'Editar alarme';

  @override
  String get alarmDelete => 'Apagar alarme';

  @override
  String get alarmRemoveHint =>
      'Este alarme e qualquer aviso adiado serão apagados.';

  @override
  String get alarmName => 'Nome do alarme';

  @override
  String get alarmWake => 'Acordar';

  @override
  String get alarmNext => 'Próximo alarme';

  @override
  String get alarmEmpty => 'Nenhum alarme ainda';

  @override
  String get alarmNoNext => 'Nenhum alarme agendado';

  @override
  String get alarmSnooze => 'Adiar por 10 min';

  @override
  String get alarmStop => 'Parar';

  @override
  String get alarmSnoozed => 'Adiado';

  @override
  String get alarmRinging => 'Está na hora';

  @override
  String get alarmTest => 'Testar som';

  @override
  String get alarmPermission => 'Permitir alarmes';

  @override
  String get alarmDenied =>
      'Os alarmes estão desativados nos ajustes do sistema. A programação foi salva.';

  @override
  String get alarmFallback =>
      'Este dispositivo só permite lembretes comuns. O som depende dos ajustes de notificações e do modo Foco.';

  @override
  String get alarmLimit =>
      'Não foi possível agendar alguns alarmes. Desative os que não usa ou reduza o período de repetição.';

  @override
  String get alarmPast => 'Escolha um horário futuro ou altere a repetição.';

  @override
  String get alarmDevice => 'Dispositivo do alarme';

  @override
  String get alarmDeviceHint =>
      'Abra o Denoti no dispositivo escolhido para receber a programação e permitir alarmes.';

  @override
  String get alarmSignal => 'Horário do alarme';

  @override
  String get alarmEnabled => 'Ativado';

  @override
  String get alarmDisabled => 'Desativado';

  @override
  String get alarmUnavailable =>
      'Não foi possível agendar o alarme. Verifique as permissões e tente de novo.';

  @override
  String get alarmHorizon =>
      'Para horários complexos, o Denoti agenda os próximos alarmes com antecedência. Abra o app regularmente para agendar os seguintes.';

  @override
  String get alarmUsage =>
      'O Denoti usa alarmes para avisar você no horário escolhido, mesmo com a tela bloqueada.';

  @override
  String get alarmPreview => 'Prévia';

  @override
  String get alarmCancelSnooze => 'Cancelar adiamento';

  @override
  String get alarmCheck => 'Prévia do alarme';

  @override
  String get alarmMacNotice =>
      'O Mac usa notificações. O som depende dos ajustes de notificações e do modo Foco. O alerta pode não tocar se o Mac estiver em repouso.';

  @override
  String get alarmHaptics => 'Vibração';

  @override
  String get alarmHapticsSystem => 'Controlada pelo iOS';

  @override
  String get alarmTrial => 'Alerta de teste';

  @override
  String get alarmTrialAction => 'Agendar alerta de teste';

  @override
  String get alarmTrialHint =>
      'Salve para agendar um único alerta real. Ele pode tocar mesmo no modo silencioso.';

  @override
  String get alarmTrialFallback =>
      'Salve para agendar uma única notificação de teste.';

  @override
  String get alarmSoundFallback =>
      'Som indisponível. O som do sistema será usado no lugar dele.';

  @override
  String get newReminder => 'Novo lembrete';

  @override
  String get editReminder => 'Editar lembrete';

  @override
  String get addReminder => 'Adicionar lembrete';

  @override
  String get createReminder => 'Criar lembrete';

  @override
  String get deleteReminder => 'Excluir lembrete';

  @override
  String get deleteReminderHint =>
      'Este lembrete e todas as suas notificações futuras serão excluídos.';

  @override
  String get reminderText => 'Texto do lembrete';

  @override
  String get reminderPlaceholder => 'Por exemplo, regar as plantas';

  @override
  String get reminderTimes => 'Horários das notificações';

  @override
  String get reminderTimeHint =>
      'Até três vezes por dia. Cada notificação conta separadamente.';

  @override
  String get addTime => 'Adicionar horário';

  @override
  String get removeTime => 'Remover horário';

  @override
  String get duplicateTime => 'Este horário já foi selecionado';

  @override
  String get noReminderTimes =>
      'Todos os horários já passaram. Altere a hora ou a data.';

  @override
  String get activeReminders => 'Ativos';

  @override
  String get taskReminders => 'Lembretes de tarefas';

  @override
  String get noReminders => 'Ainda não há lembretes';

  @override
  String get noRemindersHint =>
      'Escolha os dias e horários em que deseja receber notificações.';

  @override
  String get pauseReminder => 'Pausar';

  @override
  String get resumeReminder => 'Retomar';

  @override
  String get paused => 'Em pausa';

  @override
  String get active => 'Ativo';

  @override
  String get ended => 'Encerrado';

  @override
  String get nextAlert => 'Próxima notificação';

  @override
  String get alertSound => 'Som';

  @override
  String get alertSounds => 'Sons de notificação';

  @override
  String get alerts => 'Notificações';

  @override
  String get alertOff => 'Sem notificação';

  @override
  String get alertAtStart => 'No início';

  @override
  String get alertBefore => 'Antes do início';

  @override
  String get alertDenied =>
      'As notificações estão desativadas. Permita o envio nas configurações do sistema.';

  @override
  String get alertFailed =>
      'Não foi possível atualizar as notificações. Tente de novo.';

  @override
  String get enableAlerts => 'Ativar notificações';

  @override
  String get alertEnabled => 'Notificações permitidas';

  @override
  String get alertHorizon =>
      'O Denoti agenda até 60 notificações futuras. Abra o app para atualizar a programação.';

  @override
  String get soundSystem => 'Som do sistema';

  @override
  String get soundSilent => 'Sem som';

  @override
  String get soundInherit => 'Padrão';

  @override
  String get soundDew => 'Gota';

  @override
  String get soundOrbit => 'Notas suaves';

  @override
  String get soundChime => 'Sino';

  @override
  String get soundTide => 'Maré';

  @override
  String get soundAdd => 'Importar som';

  @override
  String get soundBuiltIn => 'Sons integrados';

  @override
  String get soundCustom => 'Meus sons';

  @override
  String get soundPreview => 'Ouvir';

  @override
  String get soundRemove => 'Excluir som';

  @override
  String get soundRemoveHint => 'O som padrão será usado no lugar deste som.';

  @override
  String get soundInvalid =>
      'Não foi possível abrir o som. Escolha outro arquivo de áudio.';

  @override
  String get soundLimit => 'Escolha um áudio com menos de 30 segundos.';

  @override
  String get soundGroups => 'Tipos de notificação';

  @override
  String get soundAreaHint =>
      'O som da área tem prioridade sobre o do grupo. Você também pode escolher um som para um lembrete específico.';

  @override
  String get soundImportHint =>
      'O áudio deve ter menos de 30 segundos. O arquivo fica salvo neste dispositivo.';

  @override
  String get reminderLabel => 'Lembrete';

  @override
  String get planAdd => 'Adicionar tarefa';

  @override
  String get planNew => 'Nova tarefa';

  @override
  String get planCreate => 'Criar tarefa';

  @override
  String get planNameHint => 'Por exemplo, caminhar à beira do rio';

  @override
  String get planEdit => 'Editar tarefa';

  @override
  String get planRemove => 'Excluir tarefa';

  @override
  String get planRemoveConfirm => 'Excluir tarefa?';

  @override
  String get planOnlyThis => 'Só esta tarefa';

  @override
  String get planFollowing => 'Esta e as próximas';

  @override
  String get planOnce => 'Uma vez';

  @override
  String get planDaily => 'Todo dia';

  @override
  String get planWeekly => 'Escolher dias';

  @override
  String get planWeekdays => 'Dias úteis';

  @override
  String get planRepeat => 'Repetição';

  @override
  String get planChooseDays => 'Escolha pelo menos um dia da semana';

  @override
  String get planNoArea => 'Sem área';

  @override
  String get planDate => 'Data';

  @override
  String get planTime => 'Hora';

  @override
  String get planPending => 'Planejadas';

  @override
  String get planCompleted => 'Concluídas';

  @override
  String get planEmpty => 'Não há tarefas para este dia';

  @override
  String get planNext => 'Próxima repetição';

  @override
  String get planPrevWeek => 'Semana anterior';

  @override
  String get planNextWeek => 'Próxima semana';

  @override
  String get planError =>
      'Não foi possível salvar as alterações. Tente de novo.';

  @override
  String get planUndo => 'Marcar como pendente';

  @override
  String get planCheck => 'Marcar como concluída';

  @override
  String get planAllDone => 'Todas as tarefas concluídas';

  @override
  String get planOnceHint => 'Esta tarefa não se repetirá depois de concluída.';

  @override
  String get planDailyHint => 'Esta tarefa aparecerá todos os dias.';

  @override
  String get planScope => 'O que você quer alterar?';

  @override
  String get planSeriesHint => 'Os dias anteriores ficarão como estão.';

  @override
  String get repeatNone => 'Não repetir';

  @override
  String get repeatWeekends => 'Nos fins de semana';

  @override
  String get repeatWeekly => 'Toda semana';

  @override
  String get repeatMonthly => 'Todo mês';

  @override
  String get repeatYearly => 'Todo ano';

  @override
  String get repeatCustom => 'Programação personalizada';

  @override
  String get repeatCustomHint => 'Intervalo, dias da semana ou do mês';

  @override
  String get repeatApply => 'Aplicar';

  @override
  String get repeatEnd => 'Término';

  @override
  String get repeatNever => 'Nunca';

  @override
  String get repeatUnlimited => 'Sem data de término';

  @override
  String get repeatUntil => 'Em uma data';

  @override
  String get repeatCount => 'Por número de repetições';

  @override
  String get repeatCountHint => 'Cada repetição conta separadamente.';

  @override
  String get repeatInclusive => 'Incluindo esta data';

  @override
  String get repeatEndTitle => 'Quando encerrar as repetições?';

  @override
  String get repeatDays => 'Dias';

  @override
  String get repeatWeeks => 'Semanas';

  @override
  String get repeatMonths => 'Meses';

  @override
  String get repeatYears => 'Anos';

  @override
  String get repeatDayUnit => 'd';

  @override
  String get repeatWeekUnit => 'sem.';

  @override
  String get repeatMonthUnit => 'm.';

  @override
  String get repeatYearUnit => 'a';

  @override
  String get repeatEvery => 'Repetir a cada';

  @override
  String get repeatOnDays => 'Dias da semana';

  @override
  String get repeatByDate => 'Por data';

  @override
  String get repeatByWeekday => 'Por dia da semana';

  @override
  String get repeatOrdinal => 'Semana do mês';

  @override
  String get repeatFirst => 'Primeiro';

  @override
  String get repeatSecond => 'Segundo';

  @override
  String get repeatThird => 'Terceiro';

  @override
  String get repeatFourth => 'Quarto';

  @override
  String get repeatLast => 'Último';

  @override
  String get repeatDayOfMonth => 'Dia do mês';

  @override
  String get repeatSchedule => 'Programação';

  @override
  String get repeatNoDates =>
      'Nenhuma data corresponde à programação. Mude a repetição ou a data de término.';

  @override
  String get repeatMonday => 'A semana começa na segunda-feira.';

  @override
  String get repeatUpcoming => 'Próximas datas';

  @override
  String get repeatShortMonth =>
      'Se o dia escolhido não existir em um mês, a tarefa fica para o último dia desse mês. As próximas repetições mantêm o dia original.';

  @override
  String repeatEveryDays(String value) {
    return 'A cada $value dias';
  }

  @override
  String repeatEveryWeeks(String value) {
    return 'A cada $value semanas';
  }

  @override
  String repeatEveryMonths(String value) {
    return 'A cada $value meses';
  }

  @override
  String repeatEveryYears(String value) {
    return 'A cada $value anos';
  }

  @override
  String repeatOnDate(String value) {
    return 'Dia $value';
  }

  @override
  String repeatUpTo(String value) {
    return 'Até $value, inclusive';
  }

  @override
  String repeatAfter(String value) {
    return 'Após $value rep.';
  }

  @override
  String get stats => 'Estatísticas';

  @override
  String get apps => 'Apps';

  @override
  String get usageDevices => 'Por dispositivo';

  @override
  String get usagePhone => 'Celular';

  @override
  String get usageComputer => 'Computador';

  @override
  String get usageSum => 'Tempo total nos dispositivos';

  @override
  String get usageSumHint =>
      'Se você usar vários dispositivos ao mesmo tempo, o tempo será contado separadamente. Os limites são independentes em cada dispositivo.';

  @override
  String get usageShare => 'Compartilhar totais diários';

  @override
  String get usageShareHint =>
      'Apenas o tempo diário e o tipo de dispositivo são compartilhados, sem os nomes dos apps. Ao desativar o compartilhamento, os totais serão removidos na próxima sincronização.';

  @override
  String get usageManual => 'Inserir o total do dia';

  @override
  String get usageManualSource => 'Inserido manualmente';

  @override
  String get usageAppleHint =>
      'A Apple mostra o Tempo de Uso apenas no relatório do sistema. Para ver o tempo do iPhone no computador, insira o total do dia manualmente.';

  @override
  String get usageWaiting =>
      'Ative o compartilhamento de totais nos dois dispositivos.';

  @override
  String get usageNoSource => 'O dispositivo não enviou dados desse período.';

  @override
  String get usageUpdated => 'Atualizado';

  @override
  String get usageInvalid => 'Informe uma duração de 0 a 24 horas.';

  @override
  String get usageNotConnected =>
      'Para compartilhar totais, ative a sincronização do Denoti nos dois dispositivos.';

  @override
  String get usageUpgrade =>
      'O servidor e os dois dispositivos precisam ser compatíveis com o compartilhamento de totais.';

  @override
  String get usagePartial => 'Somente os dias com dados foram incluídos.';

  @override
  String get usageClear => 'Remover o total do dia';

  @override
  String get usageDeviceLocal => 'Este dispositivo';

  @override
  String get usageAutomatic => 'Automático';

  @override
  String get usageOff => 'O monitoramento de tempo está desativado';

  @override
  String get appTimeTitle => 'Tempo nos apps';

  @override
  String get appTimeEmpty => 'Ainda não há dados para este período';

  @override
  String get appTimeUnavailable =>
      'O registro automático não está disponível nesta versão.';

  @override
  String get appTimePermission => 'Permitir o registro de tempo?';

  @override
  String get appTimeConsent =>
      'Permita que o Denoti acesse o Tempo de Uso. Você pode revogar a permissão nos ajustes do sistema.';

  @override
  String get appTimeAndroidConsent =>
      'Nas configurações do Android, permita que o Denoti acesse as estatísticas de uso. Os dados de cada app ficam neste dispositivo. O total diário só é compartilhado com sua permissão.';

  @override
  String get appTimeAndroidSettings => 'Abrir configurações';

  @override
  String get appTimeAndroidAlerts =>
      'O app continuará disponível. O Android pode entregar as notificações com atraso.';

  @override
  String get appTimeAndroidTask =>
      'O relatório inclui todo o tempo que você passa no app. O temporizador da tarefa funciona separadamente.';

  @override
  String get appTimeAllow => 'Permitir acesso';

  @override
  String get appTimeDenied =>
      'O acesso ao Tempo de Uso está desativado. Verifique os ajustes do sistema.';

  @override
  String get appTimeCheck => 'Verificar acesso';

  @override
  String get appTimeAppleGuide =>
      'Em Ajustes, abra Tempo de Uso e ative Atividade em Apps e Sites. O sistema registra o tempo mesmo com o Denoti fechado.';

  @override
  String get appTimePrivacy => 'O Denoti não lê o conteúdo da tela.';

  @override
  String get appTimeTracking => 'Registro de tempo';

  @override
  String get appTimeTrackingHint =>
      'Ao ativar esta opção, o Denoti registra o tempo de uso do app ativo enquanto o Denoti estiver em execução. Os dados de cada app ficam neste dispositivo. O total diário só é compartilhado com sua permissão.';

  @override
  String get appTimeDesktopHint =>
      'Enquanto está em execução, o Denoti registra o tempo de uso do app ativo. Os dados de cada app ficam neste dispositivo. O total diário só é compartilhado com sua permissão.';

  @override
  String get appTimeWayland =>
      'O Denoti não consegue identificar o app ativo nesta sessão do Wayland. Você pode usar o temporizador de uma tarefa ou mudar para uma sessão do X11.';

  @override
  String get appTimeIdle =>
      'O registro de tempo é pausado após 5 minutos de inatividade.';

  @override
  String get appTimeWaiting =>
      'Use outro app por alguns segundos e volte aqui.';

  @override
  String get appTimeError =>
      'Não foi possível atualizar o registro de tempo. Tente novamente.';

  @override
  String get appTimeManual =>
      'Para registrar o tempo manualmente, inicie o temporizador de uma tarefa.';

  @override
  String get appTimeTasks => 'Ir para as tarefas';

  @override
  String get appTimeLink => 'Vincular ao diário';

  @override
  String get appTimeByArea => 'Por área';

  @override
  String get appTimeUnlinked => 'Sem vínculo';

  @override
  String get appTimeAutomatic =>
      'Todo o tempo de uso do app é atribuído à área escolhida.';

  @override
  String get appTimeDuringTask =>
      'Só conta o tempo de uso do app enquanto o temporizador da tarefa escolhida ou de uma das subtarefas estiver em execução. O temporizador permanece inalterado.';

  @override
  String get appTimeSelectApps => 'Escolher apps';

  @override
  String get appTimeFilterHint =>
      'Escolha apps individuais, sem incluir categorias ou sites. O relatório mostra o tempo total de uso dos apps separadamente do tempo medido pelo temporizador.';

  @override
  String get appTimeNoTask => 'Sem tarefa';

  @override
  String get appTimeLinkError =>
      'Não foi possível alterar o vínculo. Tente novamente.';

  @override
  String get appTimeAllApps => 'Todos os apps';

  @override
  String get appRules => 'Regras compartilhadas';

  @override
  String get appRuleName => 'Nome da regra';

  @override
  String get appRuleCreate => 'Criar regra compartilhada';

  @override
  String get appRuleUse => 'Aplicar regra';

  @override
  String get appRulesHint =>
      'O nome da regra, o limite de tempo, os lembretes e o vínculo com o diário são sincronizados entre dispositivos verificados. Escolha o app em cada dispositivo separadamente. O tempo de uso e as configurações de bloqueio ficam em cada dispositivo.';

  @override
  String get appRuleStop => 'Desvincular app';

  @override
  String get appRuleStopHint =>
      'As configurações atuais serão mantidas neste dispositivo.';

  @override
  String get appRuleDelete => 'Excluir a regra de todos os dispositivos?';

  @override
  String get appRulePending => 'Revisar alterações';

  @override
  String get appRulesUpdate =>
      'Para compartilhar regras, atualize o Denoti nos dois dispositivos e no servidor.';

  @override
  String get appRulesOffline =>
      'Ative a sincronização do diário para compartilhar regras.';

  @override
  String get appRulePrivate =>
      'Não é possível compartilhar este vínculo com outros dispositivos.';

  @override
  String get appLimits => 'Limites de tempo';

  @override
  String get appLimit => 'Limite de tempo';

  @override
  String get appLimitAdd => 'Adicionar limite';

  @override
  String get appLimitRemove => 'Remover limite';

  @override
  String get appLimitDaily => 'Por dia';

  @override
  String get appLimitWeekly => 'Por semana';

  @override
  String get appLimitMonthly => 'Por mês';

  @override
  String get appLimitCustom => 'Período personalizado';

  @override
  String get appLimitGoal => 'Meta do período';

  @override
  String get appLimitLeft => 'Tempo restante';

  @override
  String get appLimitReached => 'Limite atingido';

  @override
  String get appLimitOver => 'Tempo excedente';

  @override
  String get appLimitUpcoming => 'Ainda não começou';

  @override
  String get appLimitEnded => 'Período encerrado';

  @override
  String get appLimitUsed => 'Tempo usado';

  @override
  String get appLimitHint =>
      'O limite mostra por quanto tempo você usou o app no período escolhido. O app continuará disponível.';

  @override
  String get appLimitSelect =>
      'Escolha um único app sem incluir categorias ou sites.';

  @override
  String get appLimitError =>
      'Não foi possível atualizar os limites. Tente novamente.';

  @override
  String get appLimitMax => 'Máximo';

  @override
  String get appLimitAtEnd => 'Ao atingir o limite';

  @override
  String get appLimitNotifyHint =>
      'Você receberá uma notificação quando o tempo acabar. Também pode receber um aviso antecipado.';

  @override
  String appLimitWarning(int minutes) {
    return 'Faltam $minutes min para atingir o limite.';
  }

  @override
  String get appLimitRestrict => 'Restringir acesso';

  @override
  String get appLimitRestricted => 'Acesso restrito';

  @override
  String appLimitRestore(String date) {
    return 'Você poderá voltar a usar o app em $date à 0h.';
  }

  @override
  String get appLimitRestrictHint =>
      'Quando o tempo acabar, o Tempo de Uso bloqueará o acesso ao app.';

  @override
  String get appLimitAlertsOnly => 'Somente notificações';

  @override
  String get appLimitRestrictError =>
      'Não foi possível configurar a restrição. Verifique o acesso ao Tempo de Uso e tente novamente.';

  @override
  String get appLimitGoalHint =>
      'Para períodos de mais de 7 dias, este dispositivo só mostra o tempo de uso. Não envia notificações nem bloqueia o app.';

  @override
  String get appLimitMonitorError =>
      'Não foi possível ativar as notificações para este limite. Tente desativar outro limite ou alterar o período.';

  @override
  String get settings => 'Ajustes';

  @override
  String get settingsJournal => 'Meu diário';

  @override
  String get settingsData => 'Meus dados';

  @override
  String get settingsOffline => 'Funciona offline';

  @override
  String get settingsOn => 'Ativado';

  @override
  String get settingsOff => 'Desativado';

  @override
  String get settingsVisibleAreas => 'No diário';

  @override
  String get settingsCustomSounds => 'Sons alterados';

  @override
  String get settingsSystemSounds => 'Sons do sistema';

  @override
  String get settingsSync => 'Sincronização';

  @override
  String get settingsSoon => 'Em breve';

  @override
  String get settingsFree => 'Grátis';

  @override
  String get settingsNow => 'Agora';

  @override
  String get settingsPrice => 'US\$ 5 por mês';

  @override
  String get settingsPhone => 'No celular';

  @override
  String get settingsMac => 'No Mac';

  @override
  String get settingsSyncInfo =>
      'Ao abrir o Denoti, você recebe as alterações automaticamente, mesmo se o outro dispositivo estiver offline.';

  @override
  String get protectTitle => 'Proteção do app';

  @override
  String get protectEnabled => 'Diário protegido';

  @override
  String get protectDisabled => 'Acesso sem senha';

  @override
  String get protectIntro =>
      'Crie uma senha para que só você possa abrir o diário neste dispositivo.';

  @override
  String get protectLocal => 'A senha vale para este dispositivo.';

  @override
  String get protectUnlocking => 'Desbloqueio';

  @override
  String get protectAppPassword => 'Senha do app';

  @override
  String get protectPassword => 'Senha';

  @override
  String get protectCreate => 'Criar senha';

  @override
  String get protectChange => 'Alterar senha';

  @override
  String get protectDisable => 'Desativar proteção';

  @override
  String get protectDisableHint =>
      'Se você desativar a proteção, o diário abrirá sem pedir senha.';

  @override
  String get protectBioHint => 'Em vez de digitar a senha';

  @override
  String get protectBioUnavailable => 'Biometria indisponível. Use sua senha.';

  @override
  String get protectBioReason => 'Confirme o acesso ao seu diário do Denoti.';

  @override
  String get protectConfirm => 'Confirme o acesso';

  @override
  String get protectAuto => 'Bloqueio automático';

  @override
  String get protectWhen => 'Quando bloquear o diário após sair do app?';

  @override
  String get protectNow => 'Imediatamente';

  @override
  String get protectOne => 'Após 1 minuto';

  @override
  String get protectFive => 'Após 5 minutos';

  @override
  String get protectLock => 'Bloquear agora';

  @override
  String get protectNew => 'Nova senha';

  @override
  String get protectHeading => 'Senha do diário';

  @override
  String get protectCurrent => 'Senha atual';

  @override
  String get protectRepeat => 'Repita a senha';

  @override
  String get protectMinimum => 'Pelo menos 8 caracteres';

  @override
  String get protectMatches => 'As senhas coincidem';

  @override
  String get protectMismatch => 'As senhas não coincidem';

  @override
  String get protectSave => 'Salvar senha';

  @override
  String get protectSaved => 'Senha salva';

  @override
  String get protectChanged => 'Senha alterada';

  @override
  String get protectNext => 'No próximo acesso, digite a nova senha.';

  @override
  String get protectCheck => 'Testar o bloqueio';

  @override
  String get protectCheckHint =>
      'Bloqueie o diário agora para ver a tela de acesso.';

  @override
  String get protectLocked => 'Diário bloqueado';

  @override
  String get protectEnter => 'Digite a senha do app.';

  @override
  String get protectOpen => 'Abrir diário';

  @override
  String get protectInvalid => 'Senha incorreta. Tente novamente.';

  @override
  String get protectWait =>
      'Muitas tentativas. Aguarde alguns minutos ou recupere o acesso.';

  @override
  String get protectForgot => 'Esqueceu a senha?';

  @override
  String get protectRecover => 'Recuperar acesso';

  @override
  String get protectRecoveryHint =>
      'Você pode redefinir a senha confirmando sua identidade neste dispositivo. Qualquer pessoa que saiba o código ou a senha do dispositivo também pode fazer isso.';

  @override
  String get protectRecoveryReason =>
      'Confirme sua identidade para redefinir a senha do Denoti.';

  @override
  String get protectRecoveryFailed =>
      'Não foi possível confirmar sua identidade. Verifique os ajustes de segurança do dispositivo.';

  @override
  String get protectError =>
      'Não foi possível verificar os ajustes de proteção. Tente novamente.';

  @override
  String get protectShow => 'Mostrar senha';

  @override
  String get protectHide => 'Ocultar senha';

  @override
  String get protectBiometrics => 'Biometria';

  @override
  String protectBiometricLogin(String method) {
    return 'Desbloquear com $method';
  }

  @override
  String protectEnterBio(String method) {
    return 'Digite a senha do app ou use $method.';
  }

  @override
  String protectNextBio(String method) {
    return 'No próximo acesso, digite a nova senha ou use $method.';
  }

  @override
  String get myDay => 'Meu dia';

  @override
  String get today => 'Hoje';

  @override
  String get yesterday => 'Ontem';

  @override
  String get moodTitle => 'Como foi seu dia?';

  @override
  String get mood1 => 'Péssimo';

  @override
  String get mood2 => 'Ruim';

  @override
  String get mood3 => 'Razoável';

  @override
  String get mood4 => 'Bom';

  @override
  String get mood5 => 'Ótimo';

  @override
  String get note => 'Minha nota';

  @override
  String get noteHint => 'O que marcou seu dia?';

  @override
  String get save => 'Salvar';

  @override
  String get saveError => 'Não foi possível salvar. Tente de novo.';

  @override
  String get readError =>
      'Não foi possível ler seus registros. Eles continuam neste dispositivo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeLocalOnly => 'Tema só neste dispositivo';

  @override
  String get themeLocalHint =>
      'Desative para restaurar o tema mais recente da conta.';

  @override
  String get themeSharedHint =>
      'O tema é compartilhado. Ative para manter o tema atual aqui.';

  @override
  String get themeOrbit => 'Órbita';

  @override
  String get themePorcelain => 'Porcelana';

  @override
  String get themeShchedryk => 'Shchedryk';

  @override
  String get themeAfterglow => 'Luz do entardecer';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeStandard => 'Padrão';

  @override
  String get themeHoliday => 'Feriados';

  @override
  String themeBase(String name) {
    return 'Tema base · $name';
  }

  @override
  String themeActive(String name) {
    return 'Agora · $name';
  }

  @override
  String themeReturn(String date, String name) {
    return 'O tema “$name” volta em $date';
  }

  @override
  String themeUntil(String date) {
    return 'Até o fim de $date';
  }

  @override
  String get holidayEnabled => 'Mudar o tema nos feriados';

  @override
  String get holidayHint => 'De 7 dias antes a 7 dias depois do feriado';

  @override
  String get holidayCalendar => 'Calendário de feriados';

  @override
  String get holidayAutomatic => 'Automático';

  @override
  String get holidayInternational => 'Feriados internacionais';

  @override
  String holidayDeviceRegion(String name) {
    return 'Região do dispositivo · $name';
  }

  @override
  String get holidayLanguageHint => 'O idioma do app não mudará';

  @override
  String get holidayRegionSearch => 'País ou região';

  @override
  String get holidayRegions => 'Países e regiões';

  @override
  String get holidayNow => 'Agora';

  @override
  String get holidayUpNext => 'Próximo tema';

  @override
  String holidayFrom(String date, String name) {
    return 'A partir de $date — $name';
  }

  @override
  String get holidayPreview => 'Prévia';

  @override
  String get holidayPreviewAction => 'Ver prévia do tema';

  @override
  String get holidayPreviewTitle => 'Prévia dos temas';

  @override
  String get holidayBrowse => 'Todos os feriados';

  @override
  String get holidayCatalog => 'Temas festivos';

  @override
  String get holidayPreviewHint => 'A prévia não altera o tema base';

  @override
  String get holidaySearch => 'Nome do feriado';

  @override
  String get holidayEndPreview => 'Fechar prévia';

  @override
  String get holidayDisable => 'Desativar temas festivos';

  @override
  String get holidayEmpty => 'Ainda não há temas festivos';

  @override
  String get holidayEmptyHint =>
      'Quando os primeiros temas estiverem disponíveis, você poderá ativar a troca automática aqui.';

  @override
  String get holidayBackToStandard => 'Voltar aos temas padrão';

  @override
  String get holidayNoResults => 'Nenhum resultado';

  @override
  String get holidayNoUpcoming => 'Nenhuma mudança prevista';

  @override
  String get holidayLocalHint => 'Temas e calendário salvos aqui';

  @override
  String get holidaySharedHint =>
      'Os temas e o calendário de feriados são sincronizados entre dispositivos compatíveis';

  @override
  String get holidayNewYear => 'Ano Novo';

  @override
  String get holidayChristmas => 'Natal';

  @override
  String get holidayEaster => 'Páscoa';

  @override
  String get holidayValentinesDay => 'Dia de São Valentim';

  @override
  String get holidayHalloween => 'Halloween';

  @override
  String get holidayLabourDay => 'Dia do Trabalho';

  @override
  String get holidayPolandConstitution => 'Dia da Constituição da Polônia';

  @override
  String get holidayVyshyvanka => 'Dia da vyshyvanka';

  @override
  String get holidayUkraineConstitution => 'Dia da Constituição da Ucrânia';

  @override
  String get holidayUkraineIndependence => 'Dia da Independência da Ucrânia';

  @override
  String get holidaySaintNicholas => 'Dia de São Nicolau';

  @override
  String get holidaySpringFestival => 'Festival da Primavera';

  @override
  String get holidaySeollal => 'Seollal';

  @override
  String get holidayTet => 'Tết';

  @override
  String get holidaySongkran => 'Songkran';

  @override
  String get holidayEidAlFitr => 'Eid al-Fitr';

  @override
  String get holidayEidAlAdha => 'Eid al-Adha';

  @override
  String get holidayDiwali => 'Diwali';

  @override
  String get holidayHoli => 'Holi';

  @override
  String get holidayThanksgiving => 'Dia de Ação de Graças';

  @override
  String get holidayCanadaDay => 'Dia do Canadá';

  @override
  String get holidayUsIndependence => 'Dia da Independência dos EUA';

  @override
  String get holidayQuebecNationalDay => 'Festa Nacional do Quebec';

  @override
  String get holidayBastilleDay => 'Dia Nacional da França';

  @override
  String get holidayKingsDay => 'Dia do Rei';

  @override
  String get holidayBelgiumNationalDay => 'Dia Nacional da Bélgica';

  @override
  String get holidayGermanUnity => 'Dia da Unidade Alemã';

  @override
  String get holidayPolandIndependence => 'Dia da Independência da Polônia';

  @override
  String get holidayItalyRepublic => 'Dia da República Italiana';

  @override
  String get holidayFerragosto => 'Ferragosto';

  @override
  String get holidayThreeKings => 'Dia de Reis';

  @override
  String get holidaySpainNationalDay => 'Festa Nacional da Espanha';

  @override
  String get holidayPortugalFreedom => 'Dia da Liberdade';

  @override
  String get holidayPortugalDay => 'Dia de Portugal';

  @override
  String get holidayBrazilCarnival => 'Carnaval do Brasil';

  @override
  String get holidayBrazilIndependence => 'Dia da Independência do Brasil';

  @override
  String get holidayMexicoIndependence => 'Dia da Independência do México';

  @override
  String get holidayDayOfTheDead => 'Dia dos Mortos';

  @override
  String get holidayLanternFestival => 'Festival das Lanternas';

  @override
  String get holidayDragonBoat => 'Festival dos Barcos-Dragão';

  @override
  String get holidayMidAutumn => 'Festival do Meio do Outono';

  @override
  String get holidayChuseok => 'Chuseok';

  @override
  String get holidayGreeneryDay => 'Dia do Verde';

  @override
  String get holidayChildrensDay => 'Dia das Crianças';

  @override
  String get holidayMarineDay => 'Dia do Mar';

  @override
  String get holidayMountainDay => 'Dia da Montanha';

  @override
  String get holidayHangulDay => 'Dia do Hangul';

  @override
  String get holidayTetTrungThu => 'Tết Trung Thu';

  @override
  String get holidayVietnamIndependence => 'Dia da Independência do Vietnã';

  @override
  String get holidayLoyKrathong => 'Loy Krathong';

  @override
  String get holidayIndiaRepublic => 'Dia da República da Índia';

  @override
  String get holidayIndiaIndependence => 'Dia da Independência da Índia';

  @override
  String get holidayDurgaPuja => 'Durga Puja';

  @override
  String get holidayBengaliNewYear => 'Ano Novo bengali';

  @override
  String get holidayNyepi => 'Nyepi';

  @override
  String get holidayWaisak => 'Vesak';

  @override
  String get holidayIndonesiaIndependence =>
      'Dia da Independência da Indonésia';

  @override
  String get holidayBangladeshIndependence =>
      'Dia da Independência de Bangladesh';

  @override
  String get holidayUaeUnion => 'Dia da União dos Emirados Árabes Unidos';

  @override
  String get holidayShamElNessim => 'Sham el-Nessim';

  @override
  String get holidayTurkeyChildren =>
      'Dia da Soberania Nacional e das Crianças';

  @override
  String get holidayTurkeyRepublic => 'Dia da República da Turquia';

  @override
  String get holidaySaintDavid => 'Dia de São David';

  @override
  String get holidaySaintGeorge => 'Dia de São Jorge';

  @override
  String get holidayWomensDay => 'Dia Internacional da Mulher';

  @override
  String get holidaySaintPatrick => 'Dia de São Patrício';

  @override
  String get holidayAprilFools => 'Dia da Mentira';

  @override
  String get holidayInternationalCatDay => 'Dia Internacional do Gato';

  @override
  String get holidayInternationalDogDay => 'Dia Internacional do Cão';

  @override
  String get holidayWorldTourismDay => 'Dia Mundial do Turismo';

  @override
  String get holidayInternationalCoffeeDay => 'Dia Internacional do Café';

  @override
  String get holidayInternationalMusicDay => 'Dia Internacional da Música';

  @override
  String get holidayWorldSmileDay => 'Dia Mundial do Sorriso';

  @override
  String get holidayWorldAnimalDay => 'Dia Mundial dos Animais';

  @override
  String get holidayWorldKindnessDay => 'Dia Mundial da Gentileza';

  @override
  String get holidayInternationalMensDay => 'Dia Internacional do Homem';

  @override
  String get holidayInternationalHappinessDay =>
      'Dia Internacional da Felicidade';

  @override
  String get holidayWorldHealthDay => 'Dia Mundial da Saúde';

  @override
  String get holidayEarthDay => 'Dia da Terra';

  @override
  String get holidayWorldBookDay => 'Dia Mundial do Livro';

  @override
  String get holidayMothersDay => 'Dia das Mães';

  @override
  String get holidayInternationalFamilyDay => 'Dia Internacional da Família';

  @override
  String get holidayWorldOceansDay => 'Dia Mundial dos Oceanos';

  @override
  String get holidayFathersDay => 'Dia dos Pais';

  @override
  String get holidayInternationalYogaDay => 'Dia Internacional do Yoga';

  @override
  String get holidayInternationalFriendshipDay =>
      'Dia Internacional da Amizade';

  @override
  String get holidayInternationalPeaceDay => 'Dia Internacional da Paz';

  @override
  String get holidayWorldMentalHealthDay => 'Dia Mundial da Saúde Mental';

  @override
  String get holidayWorldChildrensDay => 'Dia Mundial da Criança';

  @override
  String get holidayWorldMeditationDay => 'Dia Mundial da Meditação';

  @override
  String get holidayUkraineUnity => 'Dia da Unidade da Ucrânia';

  @override
  String get holidayUkraineTrinity => 'Pentecostes';

  @override
  String get holidayIvanKupala => 'Ivan Kupala';

  @override
  String get holidayUkraineStatehood => 'Dia do Estado Ucraniano';

  @override
  String get holidayUkraineFlag => 'Dia da Bandeira Nacional da Ucrânia';

  @override
  String get holidayUkraineDefenders =>
      'Dia dos Defensores e das Defensoras da Ucrânia';

  @override
  String get holidayUkraineArmedForces => 'Dia das Forças Armadas da Ucrânia';

  @override
  String get holidayBirthday => 'Aniversário';

  @override
  String get holidayBirthdaySet => 'Definir data';

  @override
  String get holidayBirthdayHint =>
      'Só o dia e o mês ficam guardados. O tema aparece neste dispositivo apenas no dia do seu aniversário.';

  @override
  String get holidayBirthdayRemove => 'Remover data';

  @override
  String get language => 'Idioma';

  @override
  String get systemLanguage => 'Idioma do sistema';

  @override
  String get languageSyncHint =>
      'O idioma é sincronizado pela sua conta. Com “Idioma do sistema”, cada dispositivo usa o próprio idioma.';

  @override
  String get searchLanguage => 'Buscar idioma';

  @override
  String get noResults => 'Nenhum idioma encontrado';

  @override
  String get preferences => 'Preferências';

  @override
  String get localOnly => 'Só neste dispositivo';

  @override
  String get monthEmpty => 'Nenhum registro neste mês';

  @override
  String get weekEmpty =>
      'Adicione seu primeiro registro para ver suas estatísticas.';

  @override
  String get entries => 'Registros';

  @override
  String get lastWeek => 'Últimos 7 dias';

  @override
  String get averageMood => 'Humor médio';

  @override
  String get mood => 'Humor';

  @override
  String get notes => 'Notas';

  @override
  String get noEntry => 'Nenhum registro neste dia';

  @override
  String get editDay => 'Abrir em “Dia”';

  @override
  String get statsAllTime => 'Todo o período';

  @override
  String get statsCustomDates => 'Datas próprias';

  @override
  String get statsEmptyRange => 'Sem dados para estas datas';

  @override
  String get statsCompare => 'Comparar com o período anterior';

  @override
  String get statsReset => 'Redefinir';

  @override
  String get statsAreas => 'Áreas';

  @override
  String get statsMyAi => 'Minha IA';

  @override
  String get statsCards => 'Personalizar métricas';

  @override
  String get statsByArea => 'Métricas por área';

  @override
  String get statsCompletedDaily => 'Concluídas por dia';

  @override
  String get statsRemaining => 'Restantes';

  @override
  String get statsMultiHint => 'Toque no nome para uma área ou marque várias.';

  @override
  String get statsSeparate =>
      'O tempo de foco e o do temporizador são contados separadamente.';

  @override
  String get statsLow => 'Mínimo';

  @override
  String get statsHigh => 'Máximo';

  @override
  String get statsDaily => 'Por dia';

  @override
  String get statsSavedTimers => 'Tempo dos temporizadores salvos';

  @override
  String get statsTimerHint =>
      'Ao concluir uma tarefa, os temporizadores são pausados e o tempo registrado é mantido.';

  @override
  String get statsShortGoals => 'Metas';

  @override
  String get statsShortFocus => 'Foco';

  @override
  String get statsShortMeetings => 'Reuniões';

  @override
  String get statsAiIntro =>
      'Escolha o período, as áreas e os indicadores. Confira a prévia, copie o relatório com as instruções e cole no chat da sua IA.';

  @override
  String get statsAiPrompt =>
      'Este é um relatório do meu diário no Denoti. Responda em português e use apenas os dados apresentados. Se eu tiver incluído uma pergunta, responda a ela primeiro. Destaque padrões, compare os períodos quando possível e sugira dois próximos passos práticos. Aponte as lacunas e não trate valores ausentes como zero.';

  @override
  String get statsAiNoteCount => 'Número de notas';

  @override
  String get statsAiDaysWithData => 'Apenas dias com dados';

  @override
  String get statsAiWeeklyGoals => 'Metas semanais';

  @override
  String get statsAiSummary => 'Resumo';

  @override
  String get statsAiMetrics => 'Incluir no relatório';

  @override
  String get statsAiQuestion => 'Pergunta para a IA';

  @override
  String get statsAiTemplates => 'Modelos de perguntas';

  @override
  String get statsAiPatterns => 'Identifique padrões';

  @override
  String get statsAiCompare => 'Compare os períodos';

  @override
  String get statsAiPlan => 'Sugira um plano';

  @override
  String get statsAiNoQuestion => 'Sem pergunta';

  @override
  String get statsAiExcluded => 'Ficam fora do relatório';

  @override
  String get statsAiPrivate =>
      'Textos dos registros e das notas, anexos, nomes de tarefas e áreas personalizadas, registros privados, dados do Apple Health, tempo de tela e eventos do calendário. De “Relacionamentos”, só entram as avaliações com corações.';

  @override
  String get statsAiOpen => 'Visualizar relatório';

  @override
  String get statsAiPreview => 'Prévia';

  @override
  String get statsAiMissing => '—  Sem valor para este dia';

  @override
  String get statsAiSelect => 'Escolha pelo menos um indicador';

  @override
  String get statsAiNoData => 'Não há dados para o relatório';

  @override
  String get statsAiCopied => 'Relatório copiado';

  @override
  String get statsAiFailed =>
      'Não foi possível compartilhar o relatório. Tente de outra forma.';

  @override
  String get statsOverview => 'Resumo';

  @override
  String get calendarAll => 'Todas as áreas';

  @override
  String get calendarDots => 'Pontos';

  @override
  String get calendarScores => 'Notas';

  @override
  String get calendarFaces => 'Carinhas';

  @override
  String get calendarFilter => 'Área';

  @override
  String get calendarFilterHint => 'O que mostrar abaixo de cada data?';

  @override
  String get calendarMood => 'Humor do dia';

  @override
  String get calendarUnrated => 'Sem nota';

  @override
  String get calendarAreaEmpty => 'Nenhum registro nesta área nesse dia';

  @override
  String get calendarDotsHint => 'Um ponto indica um dia com registro.';

  @override
  String get calendarHeartHint => 'O coração mostra a nota do dia.';

  @override
  String get calendarAreaScore => 'Nota da área';

  @override
  String get calendarDayDetails => 'Registro do dia';

  @override
  String get previousMonth => 'Mês anterior';

  @override
  String get nextMonth => 'Próximo mês';

  @override
  String get dataInfo => 'Seu diário';

  @override
  String get recentEntries => 'Registros recentes';

  @override
  String get back => 'Voltar';

  @override
  String get noMood => 'Humor não informado';

  @override
  String get editLanguage => 'Alterar idioma';

  @override
  String get migrationWarning =>
      'Alguns registros antigos não puderam ser importados. Os originais continuam neste dispositivo.';

  @override
  String get done => 'Concluído';

  @override
  String get areas => 'Áreas da minha vida';

  @override
  String get manageAreas => 'Gerenciar áreas';

  @override
  String get manage => 'Gerenciar';

  @override
  String get addArea => 'Adicionar área';

  @override
  String get editArea => 'Editar área';

  @override
  String get areaName => 'Nome';

  @override
  String get areaExample => 'Por exemplo, leitura';

  @override
  String get areaScale => 'Escala de avaliação';

  @override
  String get faces => 'Carinhas';

  @override
  String get points => 'De 1 a 5 pontos';

  @override
  String get hearts => 'Corações';

  @override
  String get heartLow => 'Difícil';

  @override
  String get heartHigh => 'Juntos';

  @override
  String get scaleHint =>
      'As novas avaliações usarão esta escala. As anteriores manterão a escala original.';

  @override
  String get metricName => 'Campo numérico extra';

  @override
  String get metricExample => 'Por exemplo, páginas';

  @override
  String get unit => 'Unidade';

  @override
  String get showInJournal => 'Mostrar no diário';

  @override
  String get saveArea => 'Salvar área';

  @override
  String get emptyName => 'Digite um nome';

  @override
  String get duplicateName => 'Já existe uma área com esse nome';

  @override
  String get hidden => 'Oculta';

  @override
  String get moveUp => 'Mover para cima';

  @override
  String get moveDown => 'Mover para baixo';

  @override
  String get work => 'Trabalho';

  @override
  String get sport => 'Exercício';

  @override
  String get love => 'Relacionamentos';

  @override
  String get sleep => 'Sono';

  @override
  String get duration => 'Duração';

  @override
  String get minutes => 'min';

  @override
  String get hours => 'h';

  @override
  String get walk => 'Caminhada';

  @override
  String get draft => 'Rascunho';

  @override
  String get savedState => 'Salvo';

  @override
  String get dayEdit => 'Editar';

  @override
  String get dayDiscard => 'Descartar alterações';

  @override
  String get dayDiscardTitle => 'Descartar o rascunho?';

  @override
  String get dayDiscardHint =>
      'As alterações não salvas deste dia serão perdidas. O registro salvo será mantido.';

  @override
  String get dayDelete => 'Excluir registro';

  @override
  String dayDeleteTitle(String date) {
    return 'Excluir o registro de $date?';
  }

  @override
  String get dayDeleteHint =>
      'O humor, o texto da entrada, as avaliações e os comentários das áreas e o rascunho deste dia serão excluídos. As notas vinculadas e o histórico de acompanhamento serão mantidos. Esta ação não pode ser desfeita.';

  @override
  String get dayDeleted => 'Registro excluído';

  @override
  String get dayDraftError =>
      'Não foi possível salvar o rascunho no dispositivo.';

  @override
  String get dayInvalidFields => 'Confira os valores nos campos das áreas';

  @override
  String get dayDeleteError =>
      'Não foi possível excluir o registro. Tente de novo.';

  @override
  String get dayActions => 'Ações do registro';

  @override
  String get dayReadOnly => 'Somente leitura';

  @override
  String get dayOlderDrafts => 'Rascunhos anteriores';

  @override
  String get dayReadOnlyHint =>
      'Você só pode editar os registros de hoje e dos cinco dias anteriores.';

  @override
  String get dayGoalAdd => 'Adicionar meta';

  @override
  String get dayGoalHint => 'Por exemplo, caminhar três vezes por semana.';

  @override
  String get dayGoalWalk => 'Caminhar mais';

  @override
  String get dayGoalWork => 'Nota sobre o trabalho';

  @override
  String get dayGoalFrequency => 'Dias por semana';

  @override
  String get dayGoalMinutes => 'Duração mínima por caminhada';

  @override
  String get dayGoalSave => 'Salvar meta';

  @override
  String get dayGoalEdit => 'Editar meta';

  @override
  String get dayGoalRemove => 'Excluir meta';

  @override
  String get dayGoalRule => 'Só contam os registros salvos desta semana.';

  @override
  String get dayGoalError =>
      'Não foi possível atualizar a meta. Tente de novo.';

  @override
  String dayGoalProgress(String count, String target) {
    return '$count de $target';
  }

  @override
  String get dayGoalWeek => 'Meta da semana';

  @override
  String get areaNote => 'Nota';

  @override
  String get invalidNumber => 'Digite um número inteiro';

  @override
  String get manageHint =>
      'Toque em uma área para editá-la. Arraste a alça para mudar a ordem.';

  @override
  String get removeArea => 'Remover área';

  @override
  String get removeAreaHint =>
      'Os registros anteriores serão mantidos. Você pode restaurar esta área em “Adicionar área”.';

  @override
  String get removeCycleHint =>
      'Os lembretes do ciclo também serão desativados.';

  @override
  String get removeLoveHint => 'O contador com emoji será desativado.';

  @override
  String get dragArea => 'Arraste para reordenar';

  @override
  String get areaTemplates => 'Áreas predefinidas';

  @override
  String get restoreArea => 'Restaurar área';

  @override
  String get customArea => 'Área personalizada';

  @override
  String get removedAreas => 'Áreas removidas';

  @override
  String get activeArea => 'Já adicionada';

  @override
  String get enableArea => 'Adicionar ao diário';

  @override
  String get privateTrackers => 'Rastreadores';

  @override
  String get privacyHint =>
      'Com a sincronização ativada, os dispositivos verificados compartilham as configurações e os valores diários do contador. Os dados do ciclo ficam neste dispositivo.';

  @override
  String get emojiCounter => 'Contador';

  @override
  String get counterHint =>
      'Aparece em “Relacionamentos”. Escolha um símbolo que só você entenda.';

  @override
  String get counterStats => 'Histórico do contador';

  @override
  String get counterUp => 'Somar um';

  @override
  String get counterDown => 'Subtrair um';

  @override
  String get activeDays => 'Dias ativos';

  @override
  String get totalCount => 'Total';

  @override
  String get week => 'Semana';

  @override
  String get month => 'Mês';

  @override
  String get year => 'Ano';

  @override
  String get withEvents => 'Dias com eventos';

  @override
  String get withoutEvents => 'Outros dias com registros';

  @override
  String get noEvents => 'Nenhum evento salvo nesse período';

  @override
  String get cycle => 'Ciclo';

  @override
  String get cycleDay => 'Dia do ciclo';

  @override
  String get periodDay => 'Dia da menstruação';

  @override
  String get estimatedStart => 'Próximo início previsto';

  @override
  String get estimateHint =>
      'As datas são aproximadas. Não as use como método contraceptivo.';

  @override
  String get periodStart => 'A menstruação começou';

  @override
  String get periodEnd => 'A menstruação terminou';

  @override
  String get periodHistory => 'Calendário menstrual';

  @override
  String get periodOverlap =>
      'Confira as datas. As menstruações não podem se sobrepor nem começar em uma data futura.';

  @override
  String get flow => 'Fluxo';

  @override
  String get lightFlow => 'Leve';

  @override
  String get mediumFlow => 'Moderado';

  @override
  String get heavyFlow => 'Intenso';

  @override
  String get feeling => 'Como você se sente?';

  @override
  String get symptoms => 'Sintomas';

  @override
  String get pain => 'Dor';

  @override
  String get tired => 'Cansaço';

  @override
  String get bloating => 'Inchaço';

  @override
  String get confirm => 'Confirmar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get cycleDayHint =>
      'Os detalhes são salvos automaticamente com o registro do dia.';

  @override
  String get addPeriod => 'Adicionar menstruação';

  @override
  String get editPeriod => 'Editar datas';

  @override
  String get startDate => 'Data de início';

  @override
  String get endDate => 'Último dia';

  @override
  String get ongoing => 'Em andamento';

  @override
  String get removePeriod => 'Excluir datas';

  @override
  String get removePeriodHint =>
      'Apenas as datas serão excluídas. Seus registros diários serão mantidos.';

  @override
  String get noPeriods =>
      'Adicione as datas da sua última menstruação para começar o acompanhamento.';

  @override
  String get cycleLength => 'Duração do ciclo';

  @override
  String get periodLength => 'Duração da menstruação';

  @override
  String get daysUnit => 'dias';

  @override
  String get optional => 'Opcional';

  @override
  String get cycleHint =>
      'Se souber as durações habituais, informe os valores em dias. Após três ciclos completos, as estimativas usarão seus registros recentes.';

  @override
  String get reminder => 'Lembrete privado';

  @override
  String get reminderHint =>
      'Na data de início prevista, sem detalhes pessoais.';

  @override
  String get reminderBody => 'Reserve um momento para você.';

  @override
  String get reminderError =>
      'Não foi possível agendar o lembrete. Verifique as permissões de notificação.';

  @override
  String get reminderTime => 'Horário do lembrete';

  @override
  String get lengthError =>
      'Use dias inteiros. A menstruação não pode durar mais que o ciclo.';

  @override
  String get cycleDetails => 'Registros diários';

  @override
  String get areaIconTitle => 'Ícone da área';

  @override
  String get areaQuestionLabel => 'Pergunta para a nota';

  @override
  String get areaQuestionHint => 'O que mais marcou o dia?';

  @override
  String get areaWorkPrompt => 'O que deu certo hoje?';

  @override
  String get areaSportPrompt => 'Como foi o treino?';

  @override
  String get areaLovePrompt => 'O que nos aproximou hoje?';

  @override
  String get areaSleepPrompt => 'Como você dormiu?';

  @override
  String get areaPreviewTitle => 'Prévia do cartão no diário';

  @override
  String get areaCreate => 'Criar área';

  @override
  String get areaCreated => 'Área adicionada';

  @override
  String get areaFieldsTitle => 'Campos diários';

  @override
  String get areaAddField => 'Adicionar campo';

  @override
  String get areaEditField => 'Editar campo';

  @override
  String get areaRemoveField => 'Remover campo';

  @override
  String get areaRemoveFieldHint =>
      'O campo não aparecerá mais nos novos registros. As respostas anteriores serão mantidas.';

  @override
  String get areaFieldName => 'Nome do campo';

  @override
  String get areaFieldDuplicate => 'Já existe um campo com esse nome';

  @override
  String get areaFieldKind => 'Tipo de resposta';

  @override
  String get areaFieldNumber => 'Número';

  @override
  String get areaFieldText => 'Texto';

  @override
  String get areaFieldYesNo => 'Sim ou não';

  @override
  String get areaYes => 'Sim';

  @override
  String get areaNo => 'Não';

  @override
  String get areaFocus => 'Tempo de foco';

  @override
  String get areaMeetings => 'Número de reuniões';

  @override
  String get areaDistance => 'Distância';

  @override
  String get areaTogether => 'Tempo juntos';

  @override
  String get areaKm => 'km';

  @override
  String get areaExpandNote => 'Expandir nota';

  @override
  String get areaApplyNote => 'Voltar ao registro do dia';

  @override
  String get areaDecimalHint =>
      'Digite um número de 0 a 999999 com até três casas decimais.';

  @override
  String get areaNoteLimit => 'Até 2.000 caracteres';

  @override
  String get areaPreviousField => 'Campo de um registro anterior';

  @override
  String get areaAnswerHint => 'Sua resposta';

  @override
  String get areaFieldSample => 'Prévia no diário';

  @override
  String get areaFieldOptional => 'Todos os campos são opcionais.';

  @override
  String get areaFieldAdded => 'Campo adicionado';

  @override
  String get areaGood => 'Bom';

  @override
  String get cycleNoEstimate =>
      'Para obter uma estimativa, informe a data de início e a duração habitual do ciclo ou registre quatro datas de início.';

  @override
  String get cycleMissed =>
      'A data prevista já passou. Adicione as datas que faltam para atualizar a estimativa.';

  @override
  String get cycleOpen => 'Quando a menstruação terminar, marque o último dia.';

  @override
  String get privateOnly =>
      'Os dados são salvos separadamente do diário. Os demais registros do dia ficam como estão.';

  @override
  String get editCheckIn => 'Editar registros do dia';

  @override
  String get privateDraft =>
      'Inclui as alterações que você ainda não salvou para esta data.';

  @override
  String get privateNoData => 'Nenhum registro nesta data';

  @override
  String get editCounter => 'Alterar quantidade';

  @override
  String get privateCounterHint =>
      'Escolha uma data para adicionar eventos ou alterar a quantidade. Zere o contador para remover a marcação.';

  @override
  String get privateRestore =>
      'Reative o acompanhamento para ver o histórico. Os lembretes precisam ser reativados separadamente.';

  @override
  String get privateCounterHidden =>
      'Para ver o contador em “Meu dia”, exiba a área “Relacionamentos”.';

  @override
  String get voiceTitle => 'Nota de voz';

  @override
  String get voiceStart => 'Iniciar gravação';

  @override
  String get voiceRecording => 'Gravando';

  @override
  String get voicePaused => 'Gravação pausada';

  @override
  String get voiceResume => 'Retomar gravação';

  @override
  String get voicePause => 'Pausar gravação';

  @override
  String get voiceFinish => 'Finalizar gravação';

  @override
  String get voicePlay => 'Ouvir gravação';

  @override
  String get voicePausePlay => 'Pausar reprodução';

  @override
  String get voiceRedo => 'Gravar de novo';

  @override
  String get voiceHint =>
      'A sincronização do áudio exige autorização separada. Você pode adicionar texto ao registro.';

  @override
  String get voicePermission =>
      'Para gravar uma nota de voz, permita que o Denoti acesse o microfone nas configurações do sistema.';

  @override
  String get voiceInterrupted =>
      'Gravação interrompida. Ouça o áudio antes de continuar.';

  @override
  String get voiceTooShort => 'Gravação muito curta. Tente de novo.';

  @override
  String get voiceLimit => 'Você atingiu o limite de 10 minutos de gravação.';

  @override
  String get voiceUnavailable =>
      'Nenhum microfone disponível. Verifique o dispositivo de entrada.';

  @override
  String get voiceError => 'Áudio indisponível. Tente de novo.';

  @override
  String get voiceDraftSaved => 'Gravação de voz salva no rascunho do dia';

  @override
  String get mediaNoSpace =>
      'Espaço insuficiente. Libere espaço e tente de novo.';

  @override
  String get mediaAttach => 'Anexar ao registro';

  @override
  String get mediaDiscardTitle => 'Descartar alterações?';

  @override
  String get mediaDiscardHint =>
      'As alterações não salvas neste anexo serão perdidas. Seu registro permanecerá como estava.';

  @override
  String get mediaDiscard => 'Descartar alterações';

  @override
  String get inkTitle => 'Nota manuscrita';

  @override
  String get inkPen => 'Caneta';

  @override
  String get inkEraser => 'Borracha';

  @override
  String get inkUndo => 'Desfazer';

  @override
  String get inkRedo => 'Refazer';

  @override
  String get inkClear => 'Limpar tela';

  @override
  String get inkPreview => 'Prévia';

  @override
  String get inkEdit => 'Editar desenho';

  @override
  String get inkHint =>
      'Escreva com uma caneta digital, o dedo ou o mouse. A nota será salva como desenho.';

  @override
  String get inkError => 'Não foi possível abrir o desenho.';

  @override
  String get inkColor => 'Cor da caneta';

  @override
  String get inkSize => 'Espessura do traço';

  @override
  String get inkLimit =>
      'Limite de traços atingido. Desfaça um traço ou limpe a tela.';

  @override
  String get mediaVoice => 'Voz';

  @override
  String get mediaInk => 'À mão';

  @override
  String get mediaRemove => 'Remover anexo';

  @override
  String get mediaRemoveHint => 'As outras notas serão mantidas.';

  @override
  String get mediaOpenError => 'Não foi possível abrir o anexo. Tente de novo.';

  @override
  String get mediaMicUsage =>
      'O Denoti usa o microfone para gravar notas de voz e anexá-las ao seu dia. A sincronização do áudio exige autorização separada.';

  @override
  String get voicePlaying => 'Reproduzindo';

  @override
  String get journalPromptTitle => 'Lembretes do diário';

  @override
  String get journalPromptQuestion =>
      'Quando você quer receber um lembrete para escrever?';

  @override
  String get journalPromptBody =>
      'Como foi seu dia? É hora de fazer uma anotação.';

  @override
  String get journalMorning => 'Manhã';

  @override
  String get journalNoon => 'Almoço';

  @override
  String get journalEvening => 'Noite';

  @override
  String get journalCustomTime => 'Horário personalizado';

  @override
  String get journalWeekdays => 'Dias da semana';

  @override
  String get journalChooseDay => 'Escolha pelo menos um dia da semana.';

  @override
  String get journalSkipSaved =>
      'Pausar lembretes após salvar o registro do dia';

  @override
  String get journalSameTime =>
      'Se dois horários coincidirem, você receberá uma única notificação.';

  @override
  String get journalCustomHint =>
      'Você pode combinar um horário personalizado com outros lembretes.';

  @override
  String get journalChooseTime => 'Escolha a hora e os minutos.';

  @override
  String get journalPermissionHint =>
      'Permita as notificações do Denoti para receber lembretes.';

  @override
  String get journalTimeHint => 'Você pode escolher mais de uma opção.';

  @override
  String get journalChooseSlot => 'Escolha um horário para o lembrete.';

  @override
  String get journalSavedToday => 'O registro de hoje já foi salvo.';

  @override
  String get journalOtherReminders => 'Outros lembretes';

  @override
  String get goalsTitle => 'Minhas metas';

  @override
  String get goalNew => 'Nova meta';

  @override
  String get goalCreate => 'Criar meta';

  @override
  String get goalName => 'Nome da meta';

  @override
  String get goalArea => 'Área';

  @override
  String get goalRuleTitle => 'Como fazer o dia contar';

  @override
  String get goalNoteRule =>
      'Escreva uma nota na área escolhida. Só conta um registro por dia.';

  @override
  String get goalWalkRule =>
      'Em “Exercício”, selecione “Caminhada” e informe a duração.';

  @override
  String get goalNoteDays => 'Dias com nota';

  @override
  String get goalWalkFrom => 'Caminhadas de pelo menos';

  @override
  String get goalPrefs => 'Do que você gosta?';

  @override
  String get goalPark => 'Parque';

  @override
  String get goalMusic => 'Música';

  @override
  String get goalFriends => 'Amigos';

  @override
  String get goalPrefsHint => 'As dicas levam em conta essas preferências.';

  @override
  String get goalRemindDays => 'Dias dos lembretes';

  @override
  String get goalRemindHint => 'Você pode progredir em qualquer dia da semana.';

  @override
  String get goalAlertBody => 'É hora de dar um passo em direção à sua meta.';

  @override
  String get goalEnd => 'Encerrar meta';

  @override
  String get goalEndHint =>
      'Você deixará de receber lembretes. O progresso desta semana e das anteriores ficará no histórico.';

  @override
  String get goalEnded => 'Meta encerrada';

  @override
  String get goalAdded => 'Meta adicionada';

  @override
  String get goalThisWeek => 'Esta semana';

  @override
  String get goalLastWeek => 'Semana passada';

  @override
  String get goalEmpty => 'Ainda não há metas ativas';

  @override
  String get goalEmptyHint =>
      'Escolha uma área e decida quantos dias por semana quer dedicar a ela.';

  @override
  String get goalNoAreas =>
      'Para criar uma meta, adicione ou ative uma área em Ajustes.';

  @override
  String get goalIdea => 'Ideia para uma nova meta';

  @override
  String get goalWorkHint => 'Anote o que você conseguiu fazer hoje.';

  @override
  String get goalParkHint => 'Siga um caminho conhecido no parque.';

  @override
  String get goalMusicHint => 'Ouça sua música favorita durante a caminhada.';

  @override
  String get goalFriendsHint => 'Convide seus amigos para caminhar.';

  @override
  String get goalCounted => 'Registros contabilizados';

  @override
  String get goalNoEntries => 'Nenhum registro contabilizado por enquanto';

  @override
  String get goalReward => 'Sua recompensa';

  @override
  String get goalRewardItems => 'Tema “Amanhecer” e som “Ondas”';

  @override
  String get goalRewardHint =>
      'Sua recompensa por atingir a meta foi salva. As opções de personalização ficarão disponíveis mais tarde.';

  @override
  String get goalArchived =>
      'As semanas anteriores estão disponíveis apenas para consulta.';

  @override
  String get goalHistoryEmpty => 'Nenhuma meta na semana passada';

  @override
  String get goalInactive => 'A área está oculta. Os lembretes estão pausados.';

  @override
  String get goalProgressTitle => 'Progresso da meta';

  @override
  String get goalOpenEntry => 'Abrir registro';

  @override
  String get goalCountedToday => 'O dia de hoje já foi contabilizado';

  @override
  String get calendarFirstTitle => 'Seus registros aparecerão aqui';

  @override
  String get calendarFirstHint =>
      'Crie seu primeiro registro para encontrá-lo depois pela data.';

  @override
  String get calendarFirstAction => 'Criar o primeiro registro';

  @override
  String get calendarNoMatches =>
      'Nenhum registro na área selecionada neste mês.';

  @override
  String get calendarClearFilter => 'Mostrar todas as áreas';

  @override
  String get calendarToday => 'Ir para hoje';

  @override
  String get archiveWeek => 'Estatísticas da semana';

  @override
  String get archiveWeekEmpty => 'Nenhum registro nesta semana.';

  @override
  String statsRatedOf(String count, String total) {
    return 'Dias avaliados · $count de $total';
  }

  @override
  String statsHighDays(String count, String total) {
    return 'Você deu nota 4 ou 5 em $count de $total dias.';
  }

  @override
  String get statsViewEntries => 'Ver todos os registros';

  @override
  String get statsBestMonth => 'Melhor mês';

  @override
  String get statsStreak => 'Maior sequência (dias)';

  @override
  String get statsUnrated => 'Registros sem nota';

  @override
  String get statsRatings => 'Notas';

  @override
  String get statsPrevious => 'Período anterior';

  @override
  String get statsNext => 'Próximo período';

  @override
  String get statsCurrent => 'Período atual';

  @override
  String get statsPeriod => 'Período do resumo';

  @override
  String statsThrough(String date) {
    return 'Até $date, inclusive';
  }

  @override
  String get statsYearEmpty => 'Nenhum registro neste ano';

  @override
  String get statsSample => 'Exemplo · Resumo semanal';

  @override
  String get statsStart => 'O que melhora seu humor?';

  @override
  String get statsHint =>
      'Avalie seu dia e anote o que fez. Em alguns dias, você verá quando se sentiu melhor.';

  @override
  String get statsChange =>
      'Em comparação com os mesmos dias da semana anterior';

  @override
  String get statsInsight => 'Resumo da semana';

  @override
  String statsPeak(String score) {
    return 'Melhor humor · $score de 5';
  }

  @override
  String get statsNoRatings => 'Dê uma nota ao seu humor para ver a média.';

  @override
  String get statsFieldSummary => 'Campos adicionais';

  @override
  String get statsAverage => 'Média';

  @override
  String get statsWalks => 'Caminhadas';

  @override
  String get statsWalkTime => 'Tempo de caminhada';

  @override
  String get statsTimedWalks => 'Caminhadas com duração informada';

  @override
  String get statsScaleNote => 'Só são comparadas notas da mesma escala.';

  @override
  String get statsNoAreaScore => 'Não há notas para esta área neste período.';

  @override
  String get statsRelated => 'Registros relacionados';

  @override
  String get statsWalkMood => 'Caminhadas e humor';

  @override
  String get statsWithWalk => 'Caminhada marcada';

  @override
  String get statsNoWalkMark => 'Sem caminhada marcada';

  @override
  String get statsWalkMissing =>
      'Para comparar, dê uma nota ao seu humor nos dias com e sem caminhada marcada.';

  @override
  String get statsWalkCaution =>
      'Uma semana é pouco para tirar conclusões. Talvez você também tenha caminhado em outros dias sem marcar.';

  @override
  String get statsLocalTip => 'Com base nos seus registros · Neste dispositivo';

  @override
  String statsWalkIdea(String minutes) {
    return 'Que tal uma caminhada de $minutes minutos? Depois, dê uma nota ao seu humor.';
  }

  @override
  String get statsWalkPlan => 'Ver plano de caminhadas';

  @override
  String get statsCreateWalk => 'Planejar uma caminhada';

  @override
  String get statsEnableSport =>
      'Ative a área “Exercício” para planejar uma caminhada.';

  @override
  String get statsWalkDiff => 'Diferença entre as notas médias de humor';

  @override
  String get statsRatedDays => 'Dias com nota';

  @override
  String get statsWalkDays => 'Dias com caminhada marcada';

  @override
  String get statsLowest => 'Menor nota de humor';

  @override
  String get planWhenAlert => 'Quando me avisar';

  @override
  String get planAlertPast => 'O horário do lembrete já passou.';

  @override
  String get planAlertMissing =>
      'Esse horário não existe nessa data por causa da mudança de horário.';

  @override
  String get planAlertNone => 'Não há notificações futuras para esta tarefa.';

  @override
  String get planAlertSkip => 'Salvar sem notificação?';

  @override
  String get planAlertLater => 'Apenas os lembretes futuros serão agendados.';

  @override
  String get planAlertFull =>
      'A fila de notificações está cheia. Abra o Denoti mais perto da data da tarefa para atualizar a programação.';

  @override
  String get planSaved => 'Tarefa salva';

  @override
  String get planAlertScheduled => 'Notificação agendada';

  @override
  String get planAlertNotSet => 'Notificação não agendada';

  @override
  String planMinutesBefore(String minutes) {
    return '$minutes minutos antes';
  }

  @override
  String get planHourBefore => '1 hora antes';

  @override
  String get repeatReminderMonth =>
      'Se o mês não tiver o dia escolhido, o lembrete fica para o último dia do mês. As próximas datas não mudam.';

  @override
  String get repeatAlarmMonth =>
      'Se o mês não tiver o dia escolhido, o alarme toca no último dia do mês. As próximas datas não mudam.';

  @override
  String get repeatTaskCount =>
      'Cada tarefa agendada conta uma vez, mesmo que você a pule.';

  @override
  String get repeatReminderCount =>
      'Cada horário do lembrete conta separadamente. A pausa não prolonga a programação.';

  @override
  String get repeatAlarmCount =>
      'Cada alarme agendado conta uma vez. Adiar o alarme não acrescenta outra repetição.';

  @override
  String repeatSlotsPerDay(String times, String days) {
    return 'Avisos por dia – $times · Dias agendados – $days';
  }

  @override
  String get repeatLastAlert => 'Última notificação';

  @override
  String get repeatLastAlarm => 'Último alarme';

  @override
  String get soundRemoveFailed =>
      'Não foi possível excluir o som. Tente novamente.';

  @override
  String get soundFromArea => 'Som da área';

  @override
  String get soundFromGroup => 'Som do grupo';

  @override
  String get soundForReminder => 'Para este lembrete';

  @override
  String get scheduleStartHint => 'A programação começa neste dia.';

  @override
  String get scheduleEndTitle => 'Data de término';

  @override
  String get scheduleEndHint => 'Este dia faz parte da programação.';

  @override
  String get scheduleChooseEnd => 'Escolha uma data';

  @override
  String scheduleTaskAt(String time) {
    return 'Tarefa · $time';
  }

  @override
  String get scheduleStartInvalid =>
      'Escolha uma data de início igual ou anterior à data de término.';

  @override
  String get notesAllTab => 'Todas';

  @override
  String get notesFolders => 'Pastas';

  @override
  String get notesFolder => 'Pasta';

  @override
  String get notesFolderName => 'Nome da pasta';

  @override
  String get notesUnfiled => 'Sem pasta';

  @override
  String get notesMyFolders => 'Minhas pastas';

  @override
  String get notesByDate => 'Por data';

  @override
  String get notesNewFolder => 'Nova pasta';

  @override
  String get notesEditFolder => 'Editar pasta';

  @override
  String get notesFolderColor => 'Cor da pasta';

  @override
  String get notesMoveFolder => 'Mover pasta';

  @override
  String get notesMove => 'Mover para pasta';

  @override
  String get notesDeleteFolder => 'Excluir pasta?';

  @override
  String get notesDeleteFolderHint =>
      'As notas irão para «Sem pasta». As subpastas subirão um nível.';

  @override
  String get notesSorting => 'Ordenação';

  @override
  String get notesSortName => 'Por nome';

  @override
  String get notesSortChanged => 'Modificação';

  @override
  String get notesSortNew => 'Mais recentes primeiro';

  @override
  String get notesSortOld => 'Mais antigas primeiro';

  @override
  String get notesSortManual => 'Ordem personalizada';

  @override
  String get notesFolderSearch => 'Buscar pastas';

  @override
  String get notesEmptyFolder => 'Pasta vazia';

  @override
  String get notesSubfolders => 'Subpastas';

  @override
  String get notesLinkDay => 'Vincular a um dia';

  @override
  String get notesCreate => 'Criar nota';

  @override
  String get notesEmptyTitle => 'Registre seu primeiro pensamento';

  @override
  String get notesEmptyBody => 'Comece com poucas palavras.';

  @override
  String get notesSearch => 'Pesquisar nas notas';

  @override
  String get notesPinned => 'Fixadas';

  @override
  String get notesRecent => 'Recentes';

  @override
  String get notesResults => 'Resultados da pesquisa';

  @override
  String get notesNoResults => 'Nenhuma nota encontrada';

  @override
  String get notesClearSearch => 'Limpar pesquisa';

  @override
  String get notesTitle => 'Título';

  @override
  String get notesBody => 'Escreva o que está pensando…';

  @override
  String get notesSaving => 'Salvando…';

  @override
  String get notesSaveError =>
      'Não foi possível salvar a nota. Seu texto continua no editor.';

  @override
  String get notesPin => 'Fixar nota';

  @override
  String get notesUnpin => 'Desafixar nota';

  @override
  String get notesDelete => 'Excluir nota';

  @override
  String get notesDeleteTitle => 'Excluir esta nota?';

  @override
  String get notesDeleteBody =>
      'A nota e seus vínculos serão excluídos. Seu diário e suas tarefas permanecerão inalterados.';

  @override
  String get notesActionError =>
      'Não foi possível atualizar as notas. Tente novamente.';

  @override
  String get notesEmptyError =>
      'Adicione um título ou texto para salvar a nota.';

  @override
  String get notesEdit => 'Editar nota';

  @override
  String get noteLink => 'Vincular';

  @override
  String get noteLinkTitle => 'Vincular nota';

  @override
  String get noteLinkHint => 'Você pode adicionar vários vínculos.';

  @override
  String get noteUnlink => 'Desvincular';

  @override
  String get noteLinkTask => 'Escolher tarefa';

  @override
  String get noteLinkArea => 'Escolher área';

  @override
  String get noteLinkDay => 'Escolher dia';

  @override
  String get noteLinkSeries => 'Toda a série';

  @override
  String get noteLinkOnce => 'Só esta vez';

  @override
  String get noteLinkDayHint =>
      'Vincular um dia não altera a avaliação dele nem as estatísticas.';

  @override
  String get noteLinkNoResults => 'Nenhum resultado';

  @override
  String get notesForDay => 'Notas do dia';

  @override
  String get notesAll => 'Todas as notas';

  @override
  String get notesLinkExisting => 'Vincular nota existente';

  @override
  String get notesNoneForDay => 'Ainda não há notas para este dia';

  @override
  String get notesLinkEmpty => 'Não há outras notas para vincular';

  @override
  String get notesUnlinkDayHint =>
      'A nota continuará na lista e manterá os outros vínculos.';

  @override
  String get notesForDayFilter => 'Este dia';

  @override
  String get notesForArea => 'Notas da área';

  @override
  String get notesAllInArea => 'Todas da área';

  @override
  String notesOnDate(String date) {
    return 'De $date';
  }

  @override
  String get notesNoneForArea => 'Ainda não há notas nesta área';

  @override
  String get notesNoneForAreaDay =>
      'Não há notas nesta área para o dia selecionado';

  @override
  String get notesUnlinkAreaHint =>
      'A nota e os demais vínculos serão mantidos.';

  @override
  String get notesInactiveArea =>
      'Esta área está oculta ou foi excluída. Restaure-a em “Meu dia” para vincular notas.';

  @override
  String get notesCreateHere => 'Criar aqui';

  @override
  String get notesNoActiveAreas =>
      'Adicione uma área em “Dia” para vincular notas.';

  @override
  String get notesLinkAreaDay =>
      'A nota será vinculada à área e ao dia selecionado.';

  @override
  String get notesForTask => 'Notas da tarefa';

  @override
  String get notesThisOccurrence => 'Esta vez';

  @override
  String get notesNoneForTask => 'Ainda não há notas para esta tarefa';

  @override
  String get notesNoneForOccurrence =>
      'Ainda não há notas para esta ocorrência';

  @override
  String get notesNoneForSeries => 'Ainda não há notas para toda a série';

  @override
  String get notesUnlinkTaskHint =>
      'A nota e os demais vínculos serão mantidos.';

  @override
  String get notesUnlinkSeriesHint =>
      'A nota deixará de valer para toda a série. Os vínculos com ocorrências individuais serão mantidos.';

  @override
  String get notesAttachSeriesHint =>
      'A nota estará disponível em todas as ocorrências desta tarefa.';

  @override
  String get notesAttachOccurrenceHint =>
      'A nota será vinculada apenas a esta ocorrência.';

  @override
  String get notesTaskUnavailable =>
      'Esta ocorrência não está mais disponível.';

  @override
  String get notesTaskCalendarHint =>
      'Escolha um dia em que a tarefa esteja agendada.';

  @override
  String get notesTextMode => 'Texto';

  @override
  String get notesReadMode => 'Ler';

  @override
  String get notesFormatting => 'Formatação';

  @override
  String get notesPlain => 'Sem formatação';

  @override
  String get notesHeading => 'Título';

  @override
  String get notesBold => 'Negrito';

  @override
  String get notesItalic => 'Itálico';

  @override
  String get notesBullets => 'Lista com marcadores';

  @override
  String get notesNumbered => 'Lista numerada';

  @override
  String get notesChecklist => 'Lista de verificação';

  @override
  String get notesQuote => 'Citação';

  @override
  String get notesCode => 'Código';

  @override
  String get notesStrike => 'Tachado';

  @override
  String get notesLargerText => 'Ampliar texto';

  @override
  String get notesNormalText => 'Tamanho normal do texto';

  @override
  String notesChecklistProgress(int done, int total) {
    return '$done de $total';
  }

  @override
  String get notesUndo => 'Desfazer';

  @override
  String get notesRedo => 'Refazer';

  @override
  String get notesImportFile => 'Importar .md';

  @override
  String get notesExportFile => 'Salvar em .md';

  @override
  String get notesFilePreview => 'Somente leitura';

  @override
  String get notesFileCopyHint =>
      'O Denoti adicionará uma cópia. O arquivo original não será alterado.';

  @override
  String get notesFileAdd => 'Adicionar às notas';

  @override
  String get notesFileInvalid =>
      'Escolha um arquivo de texto .md ou .markdown com codificação UTF-8.';

  @override
  String get notesFileTooLarge => 'Escolha um arquivo de até 2 MB.';

  @override
  String get notesFileEmpty => 'O arquivo não contém texto.';

  @override
  String get notesFileReadError => 'Não foi possível ler o arquivo.';

  @override
  String get notesFileChooseAnother => 'Escolher outro arquivo';

  @override
  String get notesFileWriteError =>
      'Não foi possível salvar o arquivo. Escolha outro local ou tente novamente.';

  @override
  String get notesFileSaved => 'Arquivo salvo';

  @override
  String get notesFileExportTitle => 'Salvar como arquivo';

  @override
  String get notesFileExportHint =>
      'O arquivo conterá apenas o título e o texto. Os vínculos ficarão no Denoti. A senha do aplicativo não protegerá o arquivo.';

  @override
  String get notesFileBack => 'Voltar à nota';

  @override
  String get notesFileName => 'Nome do arquivo';

  @override
  String get notesFileDuplicate =>
      'Esta nota já existe. Se continuar, outra cópia será criada.';

  @override
  String get notesFileUnsupported =>
      'A seleção de arquivos não está disponível neste dispositivo.';

  @override
  String get hideKeyboard => 'Ocultar teclado';

  @override
  String get localDevice => 'Registros só neste dispositivo';

  @override
  String get settingsDevice => 'Neste dispositivo';

  @override
  String get storagePrivacy =>
      'As entradas ficam salvas neste dispositivo. Com sua permissão, o Denoti sincroniza alterações entre dispositivos verificados com criptografia de ponta a ponta. O servidor exclui as alterações após a confirmação de que foram salvas ou, no máximo, após 30 dias.';

  @override
  String get welcomeTasksDetail => 'Tarefas únicas e recorrentes.';

  @override
  String get subtaskList => 'Subtarefas';

  @override
  String get subtaskAdd => 'Adicionar subtarefa';

  @override
  String get subtaskEdit => 'Editar subtarefa';

  @override
  String get subtaskDetails => 'Descrição';

  @override
  String get subtaskClose => 'Concluir subtarefa';

  @override
  String get subtaskRemoved => 'Subtarefa concluída';

  @override
  String get areaCloseToday => 'Marcar como concluída neste dia';

  @override
  String get areaReopenToday => 'Desmarcar conclusão';

  @override
  String get areaClosedToday => 'Área concluída neste dia';

  @override
  String get areaUndo => 'Desfazer';

  @override
  String get timerNotifications => 'Notificações do temporizador';

  @override
  String get timerLockScreen => 'Mostrar na Tela Bloqueada';

  @override
  String get timerLockDenied =>
      'Permita as Atividades ao Vivo do Denoti nos Ajustes do iPhone.';

  @override
  String get timerLockFailed =>
      'Não foi possível mostrar o temporizador na Tela Bloqueada.';

  @override
  String get timerNextTask => 'Próxima';

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerResume => 'Retomar';

  @override
  String get timerEndedBody =>
      'O tempo acabou. Confira o temporizador no Denoti.';

  @override
  String get buildLabel => 'Compilação';

  @override
  String get workTimer => 'Temporizador';

  @override
  String get workEndTime => 'Horário de término';

  @override
  String get workTimerReset => 'Zerar temporizador';

  @override
  String get workTimerResetHint =>
      'O temporizador e o tempo acumulado serão zerados.';

  @override
  String get workTimerExpired => 'O tempo acabou';

  @override
  String get workTimerAlert => 'Avisar quando o tempo acabar';

  @override
  String get workTimerRunning => 'Em andamento';

  @override
  String get subtaskClearConfirm =>
      'Concluir esta tarefa e manter as subtarefas?';

  @override
  String get workScheduleConfirm =>
      'Ao alterar a programação, algumas repetições serão excluídas junto com seus temporizadores e subtarefas. Salvar alterações?';

  @override
  String get healthIntegrations => 'Integrações';

  @override
  String get healthAutoImport => 'Adicionar automaticamente ao diário';

  @override
  String get healthAutoHint =>
      'A duração do sono, o tipo e a duração de cada treino serão atualizados automaticamente, inclusive nos dias anteriores. Com a sincronização ativada, esses dados serão enviados aos seus dispositivos de confiança.';

  @override
  String get healthAutoRemove =>
      'Remover do diário e dos dispositivos sincronizados os totais automáticos das categorias desativadas? Os registros manuais serão mantidos.';

  @override
  String get healthTitle => 'Apple Health';

  @override
  String get healthWorkouts => 'Treinos';

  @override
  String get healthHint =>
      'Veja os dados selecionados neste iPhone. O Denoti não os salva no seu diário nem os envia a um servidor.';

  @override
  String get healthGarminTitle => 'Garmin Connect → Apple Health';

  @override
  String get healthGarminGuide =>
      'No app Saúde, acesse seu perfil → Apps e Serviços → Connect. Permita que o Connect registre o sono e os treinos. Mantenha o Garmin Connect aberto enquanto sincroniza o relógio. No Denoti, permita a leitura dos dados selecionados.';

  @override
  String get healthSourceReview =>
      'Volte ao Denoti. A prévia aberta será atualizada automaticamente. Se duas fontes mostrarem o mesmo treino, adicione-o apenas uma vez.';

  @override
  String get healthSources => 'Fontes de dados';

  @override
  String get healthSourceSetup => 'Como conectar apps';

  @override
  String get healthStravaGuide =>
      'No Strava, acesse Você → Configurações → Gerenciar apps e dispositivos → Health. Toque em “+” → “Connect”, permita o registro dos treinos e ative “Send to Health”.';

  @override
  String get healthPolarGuide =>
      'No Polar Flow, acesse Mais → Configurações gerais e ative o Apple Health. Permita o registro do sono e dos treinos. Se não aparecerem dados, toque em “Sincronizar agora”.';

  @override
  String get healthOuraGuide =>
      'No menu do Oura, acesse Configurações → Compartilhamento de dados → Apple Health e ative “Connect to Health”. Permita o registro dos treinos e do sono, incluindo os estágios do sono. O Gen3 e os modelos mais recentes exigem uma assinatura ativa da Oura.';

  @override
  String get healthSleepStages => 'Estágios do sono';

  @override
  String get healthSleepCore => 'Sono leve';

  @override
  String get healthSleepDeep => 'Sono profundo';

  @override
  String get healthSleepREM => 'Sono REM';

  @override
  String get healthSleepUnspecified => 'Estágio não especificado';

  @override
  String get healthAllSources => 'Todas as fontes';

  @override
  String get healthWorkoutDuplicate =>
      'É possível que várias fontes tenham registrado o mesmo treino. Escolha o registro que deseja adicionar.';

  @override
  String get healthRead => 'Solicitar acesso e visualizar';

  @override
  String get healthUnavailable =>
      'O app Saúde da Apple não está disponível neste dispositivo.';

  @override
  String get healthEmpty => 'Nenhum registro disponível';

  @override
  String get healthHelp =>
      'Confira o acesso do Denoti em Saúde → Perfil → Apps. Você ainda pode inserir dados manualmente.';

  @override
  String get healthError => 'Não foi possível ler os dados. Tente novamente.';

  @override
  String get healthCancelled => 'Solicitação cancelada.';

  @override
  String get healthSleepWindow =>
      'O sono noturno conta para o dia em que você acorda. Você pode adicionar os cochilos separadamente.';

  @override
  String get healthOverlap =>
      'Treinos com horários sobrepostos ficam fora do total.';

  @override
  String get healthWalking => 'Caminhada';

  @override
  String get healthRunning => 'Corrida';

  @override
  String get healthCycling => 'Ciclismo';

  @override
  String get healthSwimming => 'Natação';

  @override
  String get healthOtherWorkout => 'Outro treino';

  @override
  String get healthTotal => 'Total';

  @override
  String get healthPreview => 'Visualizar';

  @override
  String get healthKm => 'km';

  @override
  String get healthStrength => 'Treino de força';

  @override
  String get healthHiking => 'Caminhada em trilha';

  @override
  String get healthYoga => 'Ioga';

  @override
  String get healthHiit => 'Intervalos de alta intensidade';

  @override
  String get healthElliptical => 'Elíptico';

  @override
  String get healthRowing => 'Remo';

  @override
  String get healthPilates => 'Pilates';

  @override
  String get healthAdd => 'Adicionar ao dia';

  @override
  String get healthSkip => 'Ignorar';

  @override
  String get healthAdded => 'Adicionado ao dia';

  @override
  String get healthSkipped => 'Ignorado';

  @override
  String get healthKeep => 'Manter registro manual';

  @override
  String get healthSeparate => 'Contar separadamente';

  @override
  String get healthConflict => 'Já foi contabilizado?';

  @override
  String get healthConflictHint =>
      'Se for outro treino, conte-o separadamente. Seu registro e o cronômetro permanecerão inalterados.';

  @override
  String get healthManual => 'Registro manual';

  @override
  String get healthReplace => 'Substituir o treino com horário sobreposto?';

  @override
  String get healthReplaceHint =>
      'Apenas o treino selecionado será incluído no total.';

  @override
  String get healthShowSport => 'Mostrar “Exercício” em “Meu dia”';

  @override
  String get healthClear => 'Limpar escolhas de treinos';

  @override
  String get healthClearHint =>
      'Remover todas as escolhas salvas para este diário neste iPhone? Os registros do app Saúde e os registros manuais permanecerão inalterados.';

  @override
  String get healthMissing =>
      'Alguns treinos confirmados estão indisponíveis. Confira seus registros e permissões no app Saúde.';

  @override
  String get healthClearDay => 'Limpar escolhas deste dia';

  @override
  String get healthClearDayHint =>
      'Limpar as escolhas de treinos deste dia neste iPhone? Os registros manuais e os dados do app Saúde permanecerão inalterados.';

  @override
  String get healthWorkoutHint =>
      'Neste iPhone, apenas os treinos confirmados aparecem em “Exercício”. Seus dados de saúde nunca são enviados ao servidor.';

  @override
  String get healthFrom => 'Do app Saúde da Apple';

  @override
  String get healthReview => 'Revisar treinos';

  @override
  String get healthNight => 'Sono noturno';

  @override
  String get healthNap => 'Cochilo';

  @override
  String get healthReviewSleep => 'Revisar sono';

  @override
  String get healthSleepHint =>
      'Neste iPhone, só os registros confirmados aparecem em “Sono”. Os dados ficam no dispositivo.';

  @override
  String get healthSleepManual =>
      'Já existe um registro manual. Você pode mantê-lo ou mostrar separadamente o sono do app Saúde. O tempo será contado só uma vez.';

  @override
  String get healthSleepSeparate => 'Mostrar separadamente';

  @override
  String get healthSleepOverlap =>
      'Escolha uma fonte para cada período de sono.';

  @override
  String get healthSleepReplace =>
      'Substituir a fonte escolhida para este período de sono?';

  @override
  String get healthShowSleep => 'Mostrar “Sono” em “Meu dia”';

  @override
  String get healthSleepMissing =>
      'Alguns registros de sono estão indisponíveis. Confira os registros e as permissões no app Saúde.';

  @override
  String get healthClearSleep => 'Limpar seleção de sono';

  @override
  String get healthClearSleepDay => 'Limpar seleção de sono deste dia';

  @override
  String get healthClearSleepHint =>
      'Limpar a seleção de sono deste diário neste iPhone? Os registros manuais e os dados do app Saúde permanecerão inalterados.';

  @override
  String get healthClearSleepDayHint =>
      'Limpar a seleção de sono deste dia? Os registros manuais e os dados do app Saúde permanecerão inalterados.';

  @override
  String get healthAsNap => 'Marcar como cochilo';

  @override
  String get healthAsNight => 'Marcar como sono noturno';
}
