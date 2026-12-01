"""Gera 02_dados.sql com dados fictícios para o banco de demonstração.

Data de referência: 01/12/2026. Dois anos de movimento (dez/2024 a nov/2026).
Semente fixa: rodar de novo gera exatamente os mesmos dados.
Uso: python gerar_dados.py  ->  cria 02a a 02d na mesma pasta.
"""
import random
from datetime import date, timedelta
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path

random.seed(20261201)
HOJE = date(2026, 12, 1)
INICIO = date(2024, 12, 1)

def d2(v):
    return Decimal(v).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)

def aaaammdd(d):
    return d.strftime("%Y%m%d") if d else None

def lit(v):
    if v is None:
        return "NULL"
    if isinstance(v, (int, Decimal)):
        return str(v)
    if isinstance(v, date):
        return "'" + v.isoformat() + "'"
    return "'" + str(v).replace("'", "''") + "'"

def insert(tabela, linhas, lote=500):
    out = []
    for i in range(0, len(linhas), lote):
        vals = ",\n".join("(" + ",".join(lit(c) for c in l) + ")" for l in linhas[i:i + lote])
        out.append(f"INSERT INTO {tabela} VALUES\n{vals};\n")
    return "".join(out)

# ---------- documentos fictícios com dígitos válidos ----------
def cpf():
    n = [random.randint(0, 9) for _ in range(9)]
    for k in (10, 11):
        s = sum(a * b for a, b in zip(n, range(k, 1, -1)))
        n.append(0 if s % 11 < 2 else 11 - s % 11)
    s = "".join(map(str, n))
    return f"{s[:3]}.{s[3:6]}.{s[6:9]}-{s[9:]}"

def cnpj():
    n = [random.randint(0, 9) for _ in range(8)] + [0, 0, 0, 1]
    for pesos in ([5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2], [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2]):
        s = sum(a * b for a, b in zip(n, pesos))
        n.append(0 if s % 11 < 2 else 11 - s % 11)
    s = "".join(map(str, n))
    return f"{s[:2]}.{s[2:5]}.{s[5:8]}/{s[8:12]}-{s[12:]}"

def fone():
    return f"(11) 9{random.randint(1000, 9999)}-{random.randint(1000, 9999)}"

def data_aleatoria(ini, fim):
    return ini + timedelta(days=random.randint(0, (fim - ini).days))

sql = ["-- Dados fictícios gerados por gerar_dados.py (data de referência 01/12/2026)\n",
       "-- Uso: psql -d erp_demo -f 02_dados.sql\n\n"]

# ---------- cidades ----------
cidades = [
    (1, "SAO PAULO", "SP", "3550308"), (2, "GUARULHOS", "SP", "3518800"),
    (3, "OSASCO", "SP", "3534401"), (4, "SANTO ANDRE", "SP", "3547809"),
    (5, "SAO BERNARDO DO CAMPO", "SP", "3548708"), (6, "CAMPINAS", "SP", "3509502"),
    (7, "JUNDIAI", "SP", "3525904"), (8, "SOROCABA", "SP", "3552205"),
    (9, "CURITIBA", "PR", "4106902"), (10, "BELO HORIZONTE", "MG", "3106200"),
    (11, "RIO DE JANEIRO", "RJ", "3304557"), (12, "POUSO ALEGRE", "MG", "3152501"),
]
sql.append(insert("TB_CID", cidades))
cid_peso = [30, 10, 8, 8, 8, 8, 6, 6, 4, 4, 4, 4]
cid_uf = {c[0]: c[2] for c in cidades}

# ---------- vendedores ----------
vendedores = [
    (1, "CARLOS MENDES", d2(3.0), "S"), (2, "PATRICIA ALVES", d2(3.0), "S"),
    (3, "ROBERTO LIMA", d2(2.5), "S"), (4, "FERNANDA COSTA", d2(3.5), "S"),
    (5, "MARCOS SOUZA", d2(2.5), "S"), (6, "JULIANA ROCHA", d2(3.0), "S"),
    (7, "ANDRE PEREIRA", d2(2.0), "N"), (8, "VENDA BALCAO", d2(1.0), "S"),
]
sql.append(insert("TB_VEND", vendedores))

# ---------- grupos ----------
grupos = [
    (1, "CIMENTO E ARGAMASSA"), (2, "TIJOLOS E BLOCOS"), (3, "FERRAGENS"),
    (4, "HIDRAULICA"), (5, "ELETRICA"), (6, "TINTAS"), (7, "MADEIRAS"),
    (8, "PISOS E REVESTIMENTOS"), (9, "LOUCAS E METAIS"), (10, "FERRAMENTAS"),
    (11, "TELHAS"), (12, "AREIA E PEDRA"),
]
sql.append(insert("TB_GRU", grupos))

# ---------- fornecedores ----------
pref_for = ["DISTRIBUIDORA", "INDUSTRIA", "COMERCIAL", "FABRICA", "ATACADO"]
nomes_for = ["NOVA ERA", "CENTRAL", "UNIAO", "BANDEIRANTE", "PAULISTA", "PROGRESSO",
             "ALIANCA", "ESTRELA", "HORIZONTE", "PRIMAVERA", "SANTA CLARA", "SAO JORGE",
             "BOA VISTA", "IPIRANGA", "TIETE", "MANTIQUEIRA", "SERRA AZUL", "VALE VERDE",
             "LITORAL", "PLANALTO"]
fornecedores = []
for i in range(1, 41):
    nome = f"{random.choice(pref_for)} {random.choice(nomes_for)} LTDA"
    fornecedores.append((i, nome, cnpj(), fone(), random.choices([c[0] for c in cidades], cid_peso)[0],
                         "S" if i <= 36 else "N"))
sql.append(insert("TB_FOR", fornecedores))

# ---------- produtos ----------
catalogo = {
    1: [("CIMENTO CP II 50KG", "SC", 28, 38, "25232910"), ("ARGAMASSA AC-I 20KG", "SC", 9, 15, "32149000"),
        ("ARGAMASSA AC-III 20KG", "SC", 22, 34, "32149000"), ("CAL HIDRATADA 20KG", "SC", 11, 18, "25222000"),
        ("REJUNTE FLEXIVEL 1KG", "UN", 6, 11, "32149000")],
    2: [("TIJOLO BAIANO 9 FUROS", "MIL", 650, 890, "69041000"), ("BLOCO CONCRETO 14X19X39", "UN", 2.6, 4.2, "68101900"),
        ("BLOCO CERAMICO 14X19X29", "UN", 1.4, 2.3, "69041000"), ("TIJOLO MACICO", "MIL", 520, 760, "69041000")],
    3: [("VERGALHAO CA50 10MM 12M", "BR", 42, 61, "72142000"), ("VERGALHAO CA50 8MM 12M", "BR", 27, 39, "72142000"),
        ("ARAME RECOZIDO 1KG", "KG", 14, 22, "72171090"), ("PREGO 18X27 1KG", "KG", 13, 21, "73170090"),
        ("TELA SOLDADA 2X3M", "UN", 48, 72, "73142000")],
    4: [("TUBO PVC 100MM 6M", "BR", 58, 85, "39172300"), ("TUBO PVC 25MM 6M", "BR", 13, 21, "39172300"),
        ("CAIXA D AGUA 1000L", "UN", 340, 499, "39251000"), ("REGISTRO GAVETA 3/4", "UN", 32, 52, "84818095"),
        ("JOELHO PVC 25MM", "UN", 0.9, 1.9, "39174090")],
    5: [("FIO FLEXIVEL 2,5MM 100M", "RL", 160, 239, "85444900"), ("FIO FLEXIVEL 4MM 100M", "RL", 250, 369, "85444900"),
        ("DISJUNTOR BIPOLAR 32A", "UN", 38, 62, "85362000"), ("TOMADA 2P+T 10A", "UN", 6, 12, "85366900"),
        ("LAMPADA LED 9W", "UN", 5, 10, "85395200")],
    6: [("TINTA ACRILICA BRANCA 18L", "LT", 210, 319, "32091010"), ("TINTA ESMALTE 3,6L", "LT", 58, 89, "32081010"),
        ("MASSA CORRIDA 25KG", "LT", 48, 75, "32149000"), ("SELADOR ACRILICO 18L", "LT", 110, 169, "32091010")],
    7: [("TABUA PINUS 30CM 3M", "UN", 32, 49, "44071100"), ("CAIBRO 5X6 3M", "UN", 18, 29, "44071100"),
        ("COMPENSADO 15MM", "UN", 95, 145, "44123100")],
    8: [("PISO CERAMICO 60X60", "M2", 32, 54, "69072100"), ("PORCELANATO 80X80", "M2", 68, 109, "69072100"),
        ("REVESTIMENTO PAREDE 30X60", "M2", 28, 46, "69072100")],
    9: [("VASO SANITARIO C/ CAIXA", "UN", 290, 449, "69101000"), ("TORNEIRA COZINHA", "UN", 62, 99, "84818019"),
        ("CHUVEIRO ELETRICO", "UN", 75, 119, "85161000"), ("PIA INOX 1,20M", "UN", 190, 289, "73241000")],
    10: [("CARRINHO DE MAO", "UN", 160, 249, "87168000"), ("PA DE BICO", "UN", 32, 52, "82011000"),
         ("TRENA 5M", "UN", 14, 26, "90178010"), ("ESQUADRO 30CM", "UN", 15, 27, "90178010")],
    11: [("TELHA FIBROCIMENTO 2,44M", "UN", 42, 66, "68114000"), ("TELHA CERAMICA ROMANA", "MIL", 1450, 2090, "69051000"),
         ("CUMEEIRA FIBROCIMENTO", "UN", 21, 34, "68114000")],
    12: [("AREIA MEDIA M3", "M3", 95, 145, "25051000"), ("PEDRA BRITA 1 M3", "M3", 105, 160, "25171000"),
         ("PEDRISCO M3", "M3", 100, 150, "25171000")],
}
variantes = ["", " - LINHA ECONOMICA", " - PREMIUM", " - CX FECHADA", " - PROMOCIONAL"]
produtos = []
cd = 1
for gru, itens in catalogo.items():
    for (ds, un, cus, ven, ncm) in itens:
        for var in variantes:
            if cd > 300:
                break
            fator = {"": 1, " - LINHA ECONOMICA": 0.85, " - PREMIUM": 1.3,
                     " - CX FECHADA": 1.1, " - PROMOCIONAL": 0.95}[var]
            vc = d2(cus * fator * random.uniform(0.95, 1.05))
            vv = d2(ven * fator * random.uniform(0.95, 1.05))
            qmin = d2(random.choice([5, 10, 20, 50, 100]))
            qest = d2(max(0, float(qmin) * random.uniform(0.1, 6)))
            produtos.append([cd, (ds + var)[:60], gru, un, vc, vv, qest, qmin, ncm,
                             random.randint(1, 40), "S" if random.random() > 0.05 else "N"])
            cd += 1
sql.append(insert("CAD_PROD", produtos))
prod_ativos = [p for p in produtos if p[10] == "S"]

# ---------- clientes ----------
nomes = ["JOSE", "MARIA", "ANTONIO", "ANA", "JOAO", "FRANCISCA", "PAULO", "ADRIANA", "LUIZ",
         "JULIANA", "MARCOS", "MARCIA", "RAFAEL", "ALINE", "PEDRO", "SANDRA", "LUCAS", "CAMILA",
         "RICARDO", "SIMONE", "EDUARDO", "PATRICIA", "FABIO", "VANESSA", "RODRIGO", "TATIANE"]
sobrenomes = ["SILVA", "SANTOS", "OLIVEIRA", "SOUZA", "RODRIGUES", "FERREIRA", "ALVES", "PEREIRA",
              "LIMA", "GOMES", "COSTA", "RIBEIRO", "MARTINS", "CARVALHO", "ARAUJO", "MELO",
              "BARBOSA", "CARDOSO", "NASCIMENTO", "TEIXEIRA", "MOREIRA", "CORREIA", "DIAS"]
ramos_pj = ["CONSTRUTORA", "EMPREITEIRA", "REFORMAS", "ENGENHARIA", "INCORPORADORA",
            "MATERIAIS", "ACABAMENTOS", "INSTALACOES"]
ruas = ["RUA DAS FLORES", "AV BRASIL", "RUA SAO PAULO", "RUA DO COMERCIO", "AV DAS NACOES",
        "RUA SETE DE SETEMBRO", "RUA XV DE NOVEMBRO", "AV PAULISTA", "RUA DOS ANDRADAS"]
clientes = []
for i in range(1, 201):
    pj = random.random() < 0.65
    if pj:
        nome = f"{random.choice(ramos_pj)} {random.choice(sobrenomes)} {random.choice(['LTDA', 'ME', 'EIRELI', 'LTDA ME'])}"
        fant = nome.split(" ")[0] + " " + nome.split(" ")[1]
        doc = cnpj()
        lim = d2(random.choice([5000, 10000, 20000, 50000, 80000]))
    else:
        s1, s2 = random.sample(sobrenomes, 2)
        nome = f"{random.choice(nomes)} {s1} {s2}"
        fant = nome.split(" ")[0]
        doc = cpf()
        lim = d2(random.choice([1000, 2000, 3000, 5000]))
    email = (fant.split(" ")[-1].lower() + str(i) + "@" + random.choice(["gmail.com", "hotmail.com", "email.com.br"]))
    dt = data_aleatoria(date(2015, 1, 1), date(2026, 6, 30))
    clientes.append([i, nome[:60], fant[:40], "J" if pj else "F", doc, fone(), email,
                     f"{random.choice(ruas)}, {random.randint(10, 3000)}",
                     random.choices([c[0] for c in cidades], cid_peso)[0], lim,
                     "S" if random.random() > 0.06 else "N", aaaammdd(dt)])
# duplicados típicos de sistema antigo (mesmo cliente cadastrado duas vezes)
for k, orig in enumerate(random.sample(clientes[:150], 6)):
    dup = list(orig)
    dup[0] = 201 + k
    dup[1] = dup[1] + " "              # espaço sobrando no nome
    dup[11] = aaaammdd(data_aleatoria(date(2020, 1, 1), date(2026, 6, 30)))
    clientes.append(dup)
sql.append(insert("TB_CLI", clientes))

ativos = [c for c in clientes if c[10] == "S" and c[0] <= 200]
# perfil de compra e de pagamento por cliente
freq = {c[0]: random.choice([0.2, 0.5, 1, 1, 2, 4]) for c in ativos}
mau_pagador = {c[0] for c in random.sample(ativos, 18)}
sumiu = {c[0] for c in random.sample([c for c in ativos if c[0] not in mau_pagador], 25)}
corte_sumiu = {cid: data_aleatoria(date(2025, 6, 1), date(2026, 8, 15)) for cid in sumiu}

# ---------- pedidos, itens, notas e contas a receber ----------
pedidos, itens, nf_cab, nf_ite, cr = [], [], [], [], []
nr_ped, nr_nf, nr_tit = 10000, 5000, 70000
dia = INICIO
while dia < HOJE:
    if dia.weekday() < 6:  # seg a sáb
        sazonal = 1.25 if dia.month in (3, 4, 9, 10) else (0.7 if dia.month in (12, 1) else 1)
        crescimento = 1 + (dia - INICIO).days / 730 * 0.15
        for c in ativos:
            if c[0] in sumiu and dia > corte_sumiu[c[0]]:
                continue
            if random.random() < freq[c[0]] / 26 * sazonal * crescimento:
                nr_ped += 1
                vend = random.choices([v[0] for v in vendedores],
                                      [14, 14, 10, 16, 10, 12, 4 if dia < date(2026, 3, 1) else 0, 20])[0]
                n_it = random.choices([1, 2, 3, 4, 5, 6], [20, 25, 20, 15, 12, 8])[0]
                tot = Decimal("0")
                linhas = []
                for k, p in enumerate(random.sample(prod_ativos, n_it), start=1):
                    q = d2(random.choice([1, 1, 2, 3, 5, 10, 20, 50]) if p[3] in ("UN", "SC", "KG", "LT", "BR", "M2")
                           else random.choice([1, 1, 2, 3]))
                    vu = d2(float(p[5]) * (1 + (dia - INICIO).days / 730 * 0.08))
                    vt = d2(q * vu)
                    tot += vt
                    linhas.append((nr_ped, k, p[0], q, vu, vt, p))
                desc = d2(tot * Decimal(random.choice([0, 0, 0, 0.02, 0.05]))) if tot > 1000 else d2(0)
                vtot = tot - desc
                cpg = random.choices(["001", "002", "003"], [35, 40, 25])[0]
                if dia > HOJE - timedelta(days=3):
                    st = "A"
                elif random.random() < 0.04:
                    st = "C"
                else:
                    st = "F"
                pedidos.append([nr_ped, c[0], vend, dia, cpg, desc, vtot, st])
                for (np_, k, cdp, q, vu, vt, p) in linhas:
                    itens.append([np_, k, cdp, q, vu, vt])
                if st != "F":
                    continue
                # nota fiscal
                nr_nf += 1
                uf = cid_uf[c[8]]
                grupo_st = all(p[2] in (1,) for *_, p in linhas)
                cfop = "5405" if grupo_st else ("5102" if uf == "SP" else "6102")
                aliq = Decimal("0") if cfop == "5405" else (Decimal("18") if uf == "SP" else Decimal("12"))
                vicms_tot = Decimal("0")
                fator_desc = (vtot / tot) if tot else Decimal("1")
                for (np_, k, cdp, q, vu, vt, p) in linhas:
                    base = d2(vt * fator_desc)
                    vic = d2(base * aliq / 100)
                    vicms_tot += vic
                    nf_ite.append([nr_nf, "001", k, cdp, q, vu, base, aliq, vic])
                st_nf = "C" if random.random() < 0.01 else "N"
                nf_cab.append([nr_nf, "001", nr_ped, c[0], dia, cfop, vtot, d2(vicms_tot), vtot, st_nf])
                if st_nf == "C":
                    continue
                # contas a receber
                nparc = int(cpg[-1])
                prazos = {1: [0], 2: [30, 60], 3: [30, 60, 90]}[nparc]
                nr_tit += 1
                vparc = d2(vtot / nparc)
                for k, pz in enumerate(prazos, start=1):
                    vt = vparc if k < nparc else vtot - vparc * (nparc - 1)
                    ven = dia + timedelta(days=pz)
                    pag = None
                    if ven <= HOJE:
                        recente = ven > HOJE - timedelta(days=150)
                        if c[0] in mau_pagador:
                            atraso = random.choice([0, 15, 40, 70, 120])
                            if recente and random.random() < 0.45:
                                atraso = None          # calote recente, ainda em aberto
                        else:
                            atraso = random.choices([0, 0, 0, 2, 5, 10, 25], [40, 20, 10, 10, 8, 5, 4])[0]
                            if recente and random.random() < 0.008:
                                atraso = None
                        if atraso is not None and ven + timedelta(days=atraso) <= HOJE:
                            pag = ven + timedelta(days=atraso)
                    if pag:
                        dias_atraso = (pag - ven).days
                        jur = d2(vt * Decimal("0.02") * dias_atraso / 30) if dias_atraso > 5 else d2(0)
                        cr.append([nr_tit, k, c[0], nr_ped, dia, aaaammdd(ven), aaaammdd(pag), vt, vt + jur, jur, "P"])
                    else:
                        cr.append([nr_tit, k, c[0], nr_ped, dia, aaaammdd(ven), None, vt, d2(0), d2(0), "A"])
    dia += timedelta(days=1)

sql.append(insert("MOV_PED", pedidos))
sql.append(insert("MOV_PEDIT", itens))
sql.append(insert("NF_CAB", nf_cab))
sql.append(insert("NF_ITE", nf_ite))
sql.append(insert("CR_TIT", cr))

# ---------- contas a pagar ----------
cp = []
nr = 90000
despesas_fixas = [("ALUGUEL GALPAO", 18000, 5), ("ENERGIA ELETRICA", 2400, 12), ("AGUA E ESGOTO", 450, 15),
                  ("FOLHA DE PAGAMENTO", 46000, 5), ("CONTABILIDADE", 2200, 10), ("SISTEMA ERP", 690, 20),
                  ("INTERNET E TELEFONE", 520, 18), ("COMBUSTIVEL FROTA", 6500, 25)]
mes = date(2024, 12, 1)
while mes <= date(2027, 1, 1):
    for hist, valor, dia_v in despesas_fixas:
        nr += 1
        ven = date(mes.year, mes.month, dia_v)
        vt = d2(valor * random.uniform(0.95, 1.08))
        pago = ven < HOJE
        cp.append([nr, 1, None, hist, ven, ven if pago else None, vt, vt if pago else d2(0), "P" if pago else "A"])
    # compras de fornecedores
    for _ in range(random.randint(10, 16)):
        nr += 1
        f = random.randint(1, 36)
        emissao = date(mes.year, mes.month, random.randint(1, 28))
        total = d2(random.uniform(3000, 45000))
        np_ = random.choice([1, 2, 3])
        for k in range(1, np_ + 1):
            ven = emissao + timedelta(days=28 * k)
            vt = d2(total / np_)
            pago = ven < HOJE and random.random() > 0.03
            pg = ven + timedelta(days=random.choice([0, 0, 0, 1, 3])) if pago else None
            if pg and pg >= HOJE:
                pg, pago = None, False
            cp.append([nr, k, f, f"COMPRA MERCADORIA NF {random.randint(10000, 99999)}", ven, pg, vt,
                       vt if pago else d2(0), "P" if pago else "A"])
    mes = date(mes.year + (mes.month // 12), mes.month % 12 + 1, 1)
sql.append(insert("CP_TIT", cp))

# ---------- parâmetros (códigos sem explicação, como em sistema antigo) ----------
pars = [("UF_EMP", "SP"), ("PC_JUR", "2.00"), ("DD_CAR", "5"), ("FL_BLQ", "S"), ("DD_BLQ", "30"),
        ("SR_NF", "001"), ("FL_ST", "N"), ("CD_CPGP", "002"), ("PC_DMAX", "5.00"), ("VS_SIS", "4.7.12")]
sql.append(insert("TB_PAR", pars))

# ---------- grava em 4 arquivos menores (ferramentas gráficas travam com arquivo grande) ----------
partes = {
    "02a_dados_cadastros.sql": ["TB_CID", "TB_VEND", "TB_GRU", "TB_FOR", "CAD_PROD", "TB_CLI", "TB_PAR"],
    "02b_dados_pedidos.sql": ["MOV_PED", "MOV_PEDIT"],
    "02c_dados_notas.sql": ["NF_CAB", "NF_ITE"],
    "02d_dados_financeiro.sql": ["CR_TIT", "CP_TIT"],
}
blocos = {}
for b in sql[2:]:
    tab = b.split()[2]
    blocos.setdefault(tab, []).append(b)
for arq, tabs in partes.items():
    txt = ["-- Dados fictícios gerados por gerar_dados.py (data de referência 01/12/2026)\n",
           "-- Pode rodar de novo: apaga antes o que já foi carregado nestas tabelas.\n\nBEGIN;\n"]
    txt += [f"DELETE FROM {t};\n" for t in tabs] + ["\n"]
    for t in tabs:
        txt += blocos.get(t, [])
    txt.append("COMMIT;\n")
    Path(__file__).with_name(arq).write_text("".join(txt), encoding="utf-8")
print(f"clientes={len(clientes)} produtos={len(produtos)} pedidos={len(pedidos)} itens={len(itens)} "
      f"nf={len(nf_cab)} cr={len(cr)} cp={len(cp)}")
