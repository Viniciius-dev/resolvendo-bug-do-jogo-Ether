# resolvendo-bug-do-jogo-Ether
Erro encontrado: No cliente Ether 2050 v1.0.111 (Godot 4.7.2, padrão Vulkan Forward+)
Resumo do relatório (o que causava o erro e o que mudamos)
Erro encontrado: No cliente Ether 2050 v1.0.111 (Godot 4.7.2, padrão Vulkan Forward+), GPUs integradas AMD (AMD Radeon(TM) Graphics, 768 MiB de heap local, maxMemoryAllocationCount = 4096) estouram o limite de objetos/memória do Vulkan durante o streaming do mundo e efeitos (fx_skills_agile, fx_bosses, fx_raio, fx_combat_text). Isso gera centenas de erros VkResult error -10 (VK_ERROR_TOO_MANY_OBJECTS), retorna RID() vazio e fecha o jogo com 0xC0000005 (Access Violation).
O que mudamos: Sem modificar executáveis nem .pck, adicionamos o override.cfg para usar Direct3D 12 (d3d12), que mantém o pipeline Forward+ completo e elimina a limitação de 4096 objetos do Vulkan.
