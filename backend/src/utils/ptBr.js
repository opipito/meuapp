const MESES_PT = [
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro'
];

const PAISES_PT = {
  US: 'Estados Unidos',
  USA: 'Estados Unidos',
  'UNITED STATES': 'Estados Unidos',
  'UNITED STATES OF AMERICA': 'Estados Unidos',
  GB: 'Reino Unido',
  UK: 'Reino Unido',
  'UNITED KINGDOM': 'Reino Unido',
  ENGLAND: 'Reino Unido',
  BR: 'Brasil',
  BRAZIL: 'Brasil',
  IT: 'Itália',
  ITALY: 'Itália',
  FR: 'França',
  FRANCE: 'França',
  DE: 'Alemanha',
  GERMANY: 'Alemanha',
  ES: 'Espanha',
  SPAIN: 'Espanha',
  JP: 'Japão',
  JAPAN: 'Japão',
  KR: 'Coreia do Sul',
  'SOUTH KOREA': 'Coreia do Sul',
  CA: 'Canadá',
  CANADA: 'Canadá',
  AU: 'Austrália',
  AUSTRALIA: 'Austrália',
  MX: 'México',
  MEXICO: 'México',
  AR: 'Argentina',
  ARGENTINA: 'Argentina',
  PT: 'Portugal',
  PORTUGAL: 'Portugal',
  CL: 'Chile',
  CHILE: 'Chile',
  CO: 'Colômbia',
  COLOMBIA: 'Colômbia'
};

const DEPARTAMENTOS_PT = {
  Acting: 'Atuação',
  Directing: 'Direção',
  Writing: 'Roteiro',
  Production: 'Produção',
  Creator: 'Criador'
};

function formatarDataPtBr(dateStr) {
  if (!dateStr || typeof dateStr !== 'string') return '';
  const iso = dateStr.trim().match(/^(\d{4})-(\d{2})-(\d{2})/);
  if (iso) {
    const ano = Number(iso[1]);
    const mes = Number(iso[2]);
    const dia = Number(iso[3]);
    if (mes >= 1 && mes <= 12 && dia >= 1 && dia <= 31) {
      return `${dia} de ${MESES_PT[mes - 1]} de ${ano}`;
    }
  }
  const parsed = new Date(dateStr);
  if (Number.isNaN(parsed.getTime())) return dateStr;
  return `${parsed.getUTCDate()} de ${MESES_PT[parsed.getUTCMonth()]} de ${parsed.getUTCFullYear()}`;
}

function calcularIdadePtBr(birthday, deathday = null) {
  if (!birthday) return '';
  const nasc = new Date(birthday);
  if (Number.isNaN(nasc.getTime())) return '';
  const ref = deathday ? new Date(deathday) : new Date();
  if (Number.isNaN(ref.getTime())) return '';

  let idade = ref.getUTCFullYear() - nasc.getUTCFullYear();
  const m = ref.getUTCMonth() - nasc.getUTCMonth();
  if (m < 0 || (m === 0 && ref.getUTCDate() < nasc.getUTCDate())) {
    idade -= 1;
  }
  if (idade < 0) return '';
  return idade === 1 ? '1 ano' : `${idade} anos`;
}

function traduzirPaisPtBr(input) {
  if (!input || typeof input !== 'string') return '';
  const trimmed = input.trim();
  const upper = trimmed.toUpperCase();
  if (PAISES_PT[upper]) return PAISES_PT[upper];

  // Texto livre com vírgulas (ex.: "Hollywood, Los Angeles, California, USA")
  const partes = trimmed.split(',').map((p) => p.trim()).filter(Boolean);
  if (partes.length > 1) {
    const ultima = partes[partes.length - 1].toUpperCase();
    if (PAISES_PT[ultima]) {
      partes[partes.length - 1] = PAISES_PT[ultima];
      return partes.join(', ');
    }
  }
  return trimmed;
}

function formatarNascimentoPtBr(birthday, deathday, placeOfBirth) {
  const partes = [];
  const data = formatarDataPtBr(birthday);
  if (data) partes.push(data);
  const idade = calcularIdadePtBr(birthday, deathday);
  if (idade) partes.push(idade);
  const local = traduzirPaisPtBr(placeOfBirth);
  if (local) partes.push(local);
  if (partes.length === 0) return '';
  return `Nascimento: ${partes.join(' • ')}`;
}

function formatarContagemTitulosPtBr(count, sinceYear) {
  const n = Number(count) || 0;
  const label = n === 1 ? '1 título' : `${n} títulos`;
  if (sinceYear) return `${label} • desde ${sinceYear}`;
  return label;
}

function traduzirDepartamentoPtBr(dept) {
  if (!dept) return '';
  return DEPARTAMENTOS_PT[dept] || dept;
}

module.exports = {
  formatarDataPtBr,
  calcularIdadePtBr,
  traduzirPaisPtBr,
  formatarNascimentoPtBr,
  formatarContagemTitulosPtBr,
  traduzirDepartamentoPtBr
};
