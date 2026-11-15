# Testes pendentes

**Seções**: Volume · Internet

## Volume

### T01 – Volume com o controle apontado para o teto
- [ ] Faça: aponte o controle para o teto (ou para trás de você) e aperte uma vez o volume para cima.
- Esperado: o número do volume na tela sobe só 1. Depois aponte para a TV e aperte de novo: se subir 2, o controle está mandando o mesmo aperto duas vezes.

### T02 – Parear o controle de novo
- [ ] Faça: Configurações → Controles remotos e acessórios → TCL_RC902V_M2 → Esquecer. Depois siga o que aparece na tela para parear de novo.
- Esperado: o volume sobe e desce de 1 em 1; o microfone e os botões YouTube e TCL Channel continuam funcionando.

## Internet

### T03 – Quando a TV ficar sem internet de novo
- [ ] Faça: não desligue a TV. Avise o Claude para olhar a TV pelo computador enquanto o problema está acontecendo.
- Esperado: descobrir a causa (Wi-Fi da TV, roteador ou Pi-hole).

### T04 – SmartTube travando ou "sem internet"
- [ ] Faça: quando um vídeo travar no SmartTube, abra o Netflix ou o Jellyfin. Se eles funcionarem, o problema é só do SmartTube: Configurações → Apps → SmartTube beta → Forçar parada → Limpar cache, e abra o SmartTube de novo.
- Esperado: os vídeos voltam a tocar sem parar em 0:59.
