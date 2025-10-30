const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function verificarClientes() {
  try {
    console.log('🔍 VERIFICANDO CLIENTES NO BANCO...');
    console.log('=====================================\n');
    
    const clientes = await prisma.cliente.findMany({
      orderBy: { nome: 'asc' }
    });
    
    console.log(`📊 Total de clientes encontrados: ${clientes.length}`);
    console.log('\n📋 LISTA DE CLIENTES:');
    console.log('======================');
    
    clientes.forEach((cliente, index) => {
      console.log(`${index + 1}. ${cliente.nome} (ID: ${cliente.id})`);
    });
    
    console.log('\n❌ PROBLEMA IDENTIFICADO:');
    console.log('=========================');
    console.log(`Você deveria ter 15 clientes, mas tem ${clientes.length}`);
    console.log('Preciso limpar os clientes duplicados/incorretos');
    
  } catch (error) {
    console.error('❌ Erro ao verificar clientes:', error);
  } finally {
    await prisma.$disconnect();
  }
}

verificarClientes();

