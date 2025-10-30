const http = require('http');

const BASE_URL = 'http://localhost:3000';

// Dados do funcionário Alexandre Custódio
const funcionarioData = {
  name: "Alexandre Custódio",
  email: "alexandre.custodio@gmw.com",
  orgRole: "DESENVOLVEDOR",
  tipoContrato: "CLT",
  valorHora: 85.0,
  telefone: "11987654321",
  endereco: "Rua das Flores, 123 - São Paulo/SP"
};

// Dados do lançamento de horas
const lancamentoData = {
  funcionarioId: "", // Será preenchido após criar o funcionário
  projetoId: "", // Será preenchido com um projeto existente
  data: "2025-10-23",
  horas: 8.0,
  descricao: "Desenvolvimento de funcionalidades do sistema GMW Intranet - correções na tela de alocação e lançamento de horas",
  valorTotal: 680.0 // 8 horas * R$ 85,00
};

// Função para fazer requisições HTTP
function makeRequest(url, options = {}) {
  return new Promise((resolve, reject) => {
    const urlObj = new URL(url);
    const isHttps = urlObj.protocol === 'https:';
    const client = isHttps ? require('https') : http;
    
    const requestOptions = {
      hostname: urlObj.hostname,
      port: urlObj.port || (isHttps ? 443 : 80),
      path: urlObj.pathname + urlObj.search,
      method: options.method || 'GET',
      headers: options.headers || {}
    };
    
    const req = client.request(requestOptions, (res) => {
      let data = '';
      
      res.on('data', (chunk) => {
        data += chunk;
      });
      
      res.on('end', () => {
        try {
          const jsonData = data ? JSON.parse(data) : {};
          resolve({
            ok: res.statusCode >= 200 && res.statusCode < 300,
            status: res.statusCode,
            headers: res.headers,
            json: () => Promise.resolve(jsonData),
            text: () => Promise.resolve(data)
          });
        } catch (error) {
          resolve({
            ok: res.statusCode >= 200 && res.statusCode < 300,
            status: res.statusCode,
            headers: res.headers,
            json: () => Promise.resolve({}),
            text: () => Promise.resolve(data)
          });
        }
      });
    });
    
    req.on('error', reject);
    
    if (options.body) {
      req.write(options.body);
    }
    
    req.end();
  });
}

async function cadastrarFuncionarioELancamento() {
  try {
    console.log('🚀 Iniciando cadastro do funcionário Alexandre Custódio...\n');

    // 1. Fazer login para obter token
    console.log('1. Fazendo login...');
    const loginResponse = await makeRequest(`${BASE_URL}/api/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        email: 'admin@gmw.com',
        password: 'admin123'
      })
    });

    if (!loginResponse.ok) {
      throw new Error(`Erro no login: ${loginResponse.status}`);
    }

    const cookies = loginResponse.headers['set-cookie'];
    console.log('✅ Login realizado com sucesso\n');

    // 2. Cadastrar funcionário
    console.log('2. Cadastrando funcionário Alexandre Custódio...');
    const funcionarioResponse = await makeRequest(`${BASE_URL}/api/funcionarios`, {
      method: 'POST',
      headers: { 
        'Content-Type': 'application/json',
        'Cookie': cookies
      },
      body: JSON.stringify(funcionarioData)
    });

    if (!funcionarioResponse.ok) {
      const errorText = await funcionarioResponse.text();
      throw new Error(`Erro ao cadastrar funcionário: ${funcionarioResponse.status} - ${errorText}`);
    }

    const funcionarioResult = await funcionarioResponse.json();
    console.log('✅ Funcionário cadastrado com sucesso!');
    console.log(`   ID: ${funcionarioResult.data.id}`);
    console.log(`   Nome: ${funcionarioResult.data.name}`);
    console.log(`   Email: ${funcionarioResult.data.email}\n`);

    // 3. Buscar projetos disponíveis
    console.log('3. Buscando projetos disponíveis...');
    const projetosResponse = await makeRequest(`${BASE_URL}/api/projetos`, {
      headers: { 'Cookie': cookies }
    });

    if (!projetosResponse.ok) {
      throw new Error(`Erro ao buscar projetos: ${projetosResponse.status}`);
    }

    const projetosResult = await projetosResponse.json();
    const projetos = projetosResult.data || [];
    
    if (projetos.length === 0) {
      throw new Error('Nenhum projeto encontrado para fazer o lançamento');
    }

    const projeto = projetos[0]; // Usar o primeiro projeto disponível
    console.log(`✅ Projeto selecionado: ${projeto.nome} (ID: ${projeto.id})\n`);

    // 4. Fazer lançamento de horas
    console.log('4. Fazendo lançamento de horas...');
    lancamentoData.funcionarioId = funcionarioResult.data.id;
    lancamentoData.projetoId = projeto.id;

    const lancamentoResponse = await makeRequest(`${BASE_URL}/api/lancamentos`, {
      method: 'POST',
      headers: { 
        'Content-Type': 'application/json',
        'Cookie': cookies
      },
      body: JSON.stringify(lancamentoData)
    });

    if (!lancamentoResponse.ok) {
      const errorText = await lancamentoResponse.text();
      throw new Error(`Erro ao fazer lançamento: ${lancamentoResponse.status} - ${errorText}`);
    }

    const lancamentoResult = await lancamentoResponse.json();
    console.log('✅ Lançamento de horas realizado com sucesso!');
    console.log(`   Funcionário: ${funcionarioData.name}`);
    console.log(`   Projeto: ${projeto.nome}`);
    console.log(`   Data: ${lancamentoData.data}`);
    console.log(`   Horas: ${lancamentoData.horas}h`);
    console.log(`   Valor Total: R$ ${lancamentoData.valorTotal.toFixed(2)}`);
    console.log(`   Descrição: ${lancamentoData.descricao}\n`);

    console.log('🎉 Cadastro e lançamento concluídos com sucesso!');
    console.log('\n📋 Resumo:');
    console.log(`   • Funcionário: ${funcionarioData.name} (${funcionarioData.email})`);
    console.log(`   • Cargo: ${funcionarioData.orgRole}`);
    console.log(`   • Tipo de Contrato: ${funcionarioData.tipoContrato}`);
    console.log(`   • Valor por Hora: R$ ${funcionarioData.valorHora.toFixed(2)}`);
    console.log(`   • Lançamento: ${lancamentoData.horas}h em ${projeto.nome}`);
    console.log(`   • Valor Total: R$ ${lancamentoData.valorTotal.toFixed(2)}`);

  } catch (error) {
    console.error('❌ Erro durante o processo:', error.message);
    process.exit(1);
  }
}

// Executar o script
cadastrarFuncionarioELancamento();






