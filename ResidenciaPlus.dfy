/*
 * Projeto: Residencia+
 * Unidade curricular: Requisitos e Especificacoes de Software
 * Terceira entrega - Especificacao e verificacao formal
 *
 * Caso de uso: UC-03 - Solicitar troca de limpeza
 *
 * Feature: Solicitar troca de duas atribuicoes de limpeza
 *
 * Como residente do piso
 * Quero comparar as duas datas e enviar um pedido de troca
 * Para que o colega possa decidir antes de alterar a escala
 *
 * Background:
 * Given que Ines esta autenticada no piso 2
 * And que existe uma escala publicada para dezembro de 2026
 * And que Ines tem uma limpeza atribuida em 10/12/2026
 *
 * Scenario: Enviar pedido de troca com ambas as datas visiveis
 * Given que Paulo tem uma limpeza elegivel em 17/12/2026
 * When Ines seleciona a sua atribuicao de 10/12/2026
 * And escolhe Paulo e a atribuicao de 17/12/2026
 * Then o sistema apresenta 10/12/2026 e 17/12/2026 no resumo
 * And identifica Ines e Paulo como intervenientes
 * When Ines confirma o envio
 * Then o sistema regista um pedido com estado "Pendente"
 * And disponibiliza o pedido a Paulo
 * And mantem inalterados os responsaveis da escala publicada
 *
 * Scenario: Nao enviar sem atribuicao elegivel do colega
 * Given que Paulo nao tem atribuicoes elegiveis para troca
 * When Ines seleciona Paulo como destinatario
 * Then o sistema informa que nao existe atribuicao elegivel
 * And nao permite confirmar o envio do pedido
 * And nao regista qualquer pedido de troca
 *
 * Scenario: Rejeitar proposta baseada numa atribuicao desatualizada
 * Given que Ines visualizou a atribuicao de Paulo em 17/12/2026
 * And que essa atribuicao foi alterada antes da confirmacao
 * When Ines tenta confirmar o envio da proposta antiga
 * Then o sistema informa que a atribuicao foi alterada
 * And nao regista o pedido desatualizado
 * And solicita que Ines consulte novamente as atribuicoes
 *
 * Fonte: Segunda entrega, seccao 4.3, paginas 11-12.
 */




 /*
 * RASTREABILIDADE: BDD -> DAFNY
 *
 * BACKGROUND
 *
 * B1 - Ines autenticada no piso 2:
 *      Residente, CriarResidentes() e PropostaElegivel().
 *      A autenticacao e assumida, nao implementada.
 *
 * B2 - Escala publicada para dezembro de 2026:
 *      EscalaMensal e CriarEscala().
 *
 * B3 - Ines tem limpeza em 10/12/2026:
 *      Atribuicao 101 em CriarEscala().
 *
 *
 * CENARIO 1 - Envio bem-sucedido
 *
 * Given: Paulo tem uma atribuicao elegivel.
 *        TemAtribuicaoElegivel() e ConsultarElegibilidade().
 *
 * When: Ines seleciona as duas atribuicoes.
 *       PropostaTroca.
 *
 * Then: As duas datas e os intervenientes sao identificados.
 *       Campos propria, colega, remetenteId e destinatarioId.
 *       Assertions em Cenario1().
 *       A apresentacao grafica nao e modelada.
 *
 * When: Ines confirma o envio.
 *       CriarPedidoTroca().
 *
 * Then: O pedido fica pendente.
 *       Resultado Enviado e estado Pendente.
 *
 * Then: O pedido fica disponivel para Paulo.
 *       ConsultarPedidosRecebidos().
 *
 * Then: A escala permanece inalterada.
 *       ensures escala == old(escala).
 *
 *
 * CENARIO 2 - Ausencia de atribuicao elegivel
 *
 * Given: Paulo nao possui atribuicoes elegiveis.
 *        TemAtribuicaoElegivel() == false.
 *
 * When: Ines seleciona Paulo.
 *       ConsultarElegibilidade().
 *
 * Then: O sistema identifica a falta de elegibilidade.
 *       Resultado false na consulta.
 *
 * Then: O envio nao e permitido.
 *       PropostaElegivel() e resultado PropostaNaoElegivel.
 *
 * Then: Nenhum pedido e registado.
 *       ensures resultado != Enviado ==>
 *               pedidos == old(pedidos).
 *
 *
 * CENARIO 3 - Proposta desatualizada
 *
 * Given: Ines visualizou a atribuicao original de Paulo.
 *        PropostaTroca guarda os dados originais.
 *
 * Given: A atribuicao foi posteriormente alterada.
 *        AlterarDataAtribuicao().
 *
 * When: Ines tenta confirmar a proposta antiga.
 *       CriarPedidoTroca().
 *
 * Then: O sistema identifica a desatualizacao.
 *       PropostaAtual() == false.
 *       Resultado PropostaDesatualizada.
 *
 * Then: O pedido desatualizado nao e registado.
 *       ensures resultado != Enviado ==>
 *               pedidos == old(pedidos).
 *
 * Then: Ines deve consultar novamente as atribuicoes.
 *       PropostaDesatualizada sinaliza essa necessidade.
 *       A mensagem e a navegacao nao sao modeladas.
 */


 /*
 * PRESSUPOSTOS, DECISOES E LIMITACOES DO MODELO
 *
 * 1. Modelo centralizado
 *    O estado do sistema encontra-se numa unica classe,
 *    ResidenciaPlus, que agrega residentes, escala e pedidos.
 *
 * 2. Autenticacao
 *    Assume-se que a identidade do residente foi previamente
 *    autenticada. O modelo nao implementa sessoes nem passwords.
 *
 * 3. Ambito da escala
 *    O modelo representa uma escala mensal de um unico piso.
 *    Nao representa varias escalas em simultaneo.
 *
 * 4. Validacao das datas
 *    Os meses pertencem ao intervalo de 1 a 12 e os dias
 *    ao intervalo de 1 a 31.
 *    Nao se verifica o numero especifico de dias de cada
 *    mes nem os anos bissextos.
 *
 * 5. Elegibilidade
 *    A elegibilidade de uma atribuicao e representada
 *    por um valor booleano.
 *    As regras que determinam esse valor nao sao modeladas.
 *
 * 6. Controlo de versoes
 *    Cada alteracao de data incrementa a versao da atribuicao.
 *    A proposta conserva os dados observados anteriormente,
 *    permitindo identificar propostas desatualizadas.
 *
 * 7. Concorrencia
 *    As operacoes sao executadas sequencialmente.
 *    Uma alteracao entre a consulta e a confirmacao e
 *    simulada explicitamente no Cenario3().
 *
 * 8. Interface grafica
 *    As datas, os intervenientes e os resultados das operacoes
 *    sao representados por dados formais.
 *    A apresentacao visual e as mensagens nao sao verificadas.
 *
 * 9. Ciclo de vida dos pedidos
 *    O ambito principal corresponde ao UC-03: solicitar troca.
 *    A aceitacao, recusa, cancelamento e invalidacao dos
 *    pedidos nao sao implementados nesta fase.
 *
 * 10. Pedidos existentes
 *     Uma alteracao da escala pode tornar desatualizado um
 *     pedido anteriormente registado.
 *     A sua revalidacao antes da aceitacao pertence a outro
 *     caso de uso.
 *
 * 11. Prioridade de rejeicao
 *     Quando uma proposta e simultaneamente desatualizada
 *     e nao elegivel, a desatualizacao tem prioridade.
 *
 * 12. Persistencia e controlo de acessos
 *     O estado e mantido em memoria.
 *     A base de dados e os mecanismos reais de autorizacao
 *     nao fazem parte da verificacao formal.
 */

datatype EstadoPedido =
    Pendente |
    Aceite |
    Recusado |
    Cancelado |
    Invalidado

datatype Residente = Residente(
    id: nat,
    nome: string,
    piso: nat
)

datatype ResultadoEnvio =
    Enviado |
    PropostaNaoElegivel |
    PropostaDesatualizada

datatype ResultadoPublicacao =
    Publicada |
    EscalaIncompleta |
    ConflitoIndisponibilidade |
    NaoAutorizado

datatype Indisponibilidade = Indisponibilidade(
    residenteId: nat,
    dia: nat
)

datatype Atribuicao = Atribuicao(
    id: nat,
    residenteId: nat,
    dia: nat,
    versao: nat,
    elegivel: bool
)

datatype EscalaMensal = EscalaMensal(
    piso: nat,
    mes: nat,
    ano: nat,
    publicada: bool,
    atribuicoes: map<nat, Atribuicao>
)

datatype PropostaTroca = PropostaTroca(
    remetenteId: nat,
    destinatarioId: nat,
    propria: Atribuicao,
    colega: Atribuicao
)

datatype PedidoTroca = PedidoTroca(
    id: nat,
    proposta: PropostaTroca,
    estado: EstadoPedido
)


predicate EscalaValida(escala: EscalaMensal)
{
    1 <= escala.mes <= 12 &&

    (forall id ::
        id in escala.atribuicoes ==>
        (
            escala.atribuicoes[id].id == id &&
            1 <= escala.atribuicoes[id].dia <= 31
        )
    )
}

predicate DadosValidos(
    residentes: map<nat, Residente>,
    escala: EscalaMensal
)
{
    EscalaValida(escala) &&

    (forall id ::
        id in residentes ==>
        residentes[id].id == id
    ) &&

    (forall id ::
        id in escala.atribuicoes ==>
        (
            escala.atribuicoes[id].residenteId in residentes &&

            residentes[
                escala.atribuicoes[id].residenteId
            ].piso == escala.piso
        )
    )
}

predicate PropostaElegivel(
    residentes: map<nat, Residente>,
    escala: EscalaMensal,
    p: PropostaTroca
)
{
    escala.publicada &&

    p.remetenteId in residentes &&
    p.destinatarioId in residentes &&

    p.remetenteId != p.destinatarioId &&

    residentes[p.remetenteId].piso == escala.piso &&
    residentes[p.destinatarioId].piso == escala.piso &&

    p.propria.residenteId == p.remetenteId &&
    p.colega.residenteId == p.destinatarioId &&

    p.propria.id != p.colega.id &&

    p.propria.elegivel &&
    p.colega.elegivel
}

predicate PropostaAtual(
    escala: EscalaMensal,
    p: PropostaTroca
)
{
    p.propria.id in escala.atribuicoes &&
    p.colega.id in escala.atribuicoes &&

    escala.atribuicoes[p.propria.id] == p.propria &&
    escala.atribuicoes[p.colega.id] == p.colega
}

predicate TemAtribuicaoElegivel(
    escala: EscalaMensal,
    residenteId: nat
)
{
    exists id ::
        id in escala.atribuicoes &&
        escala.atribuicoes[id].residenteId == residenteId &&
        escala.atribuicoes[id].elegivel
}

predicate PedidosValidos(
    residentes: map<nat, Residente>,
    escala: EscalaMensal,
    pedidos: seq<PedidoTroca>
)
{
    forall i :: 0 <= i < |pedidos| ==>
    (
        pedidos[i].id == i + 1 &&

        PropostaElegivel(
            residentes,
            escala,
            pedidos[i].proposta
        )
    )
}

predicate EscalaCompleta(
    escala: EscalaMensal,
    diasPrevistos: set<nat>
)
{
    forall d :: d in diasPrevistos ==>
        exists id ::
            id in escala.atribuicoes &&
            escala.atribuicoes[id].dia == d
}

predicate SemConflitosIndisponibilidade(
    escala: EscalaMensal,
    indisps: set<Indisponibilidade>
)
{
    forall id :: id in escala.atribuicoes ==>
        Indisponibilidade(
            escala.atribuicoes[id].residenteId,
            escala.atribuicoes[id].dia
        ) !in indisps
}

predicate EscalaPublicavel(
    residentes: map<nat, Residente>,
    escala: EscalaMensal,
    diasPrevistos: set<nat>,
    indisps: set<Indisponibilidade>
)
{
    DadosValidos(residentes, escala) &&
    EscalaCompleta(escala, diasPrevistos) &&
    SemConflitosIndisponibilidade(escala, indisps)
}

class ResidenciaPlus
{
    var residentes: map<nat, Residente>
    var escala: EscalaMensal
    var pedidos: seq<PedidoTroca>

    ghost predicate Valid()
    reads this
{
    DadosValidos(residentes, escala) &&
    PedidosValidos(residentes, escala, pedidos)
}

    constructor(
        rs: map<nat, Residente>,
        e: EscalaMensal
    )
        requires DadosValidos(rs, e)
        ensures Valid()
        ensures residentes == rs
        ensures escala == e
        ensures pedidos == []
    {
        residentes := rs;
        escala := e;
        pedidos := [];
    }

    method ConsultarPedidosRecebidos(residenteId: nat)
    returns (recebidos: set<PedidoTroca>)

    requires Valid()
    requires residenteId in residentes

    ensures Valid()

    ensures recebidos ==
        (set p | p in pedidos &&
            p.proposta.destinatarioId == residenteId)
{
    recebidos :=
        set p | p in pedidos &&
            p.proposta.destinatarioId == residenteId;
}

    method CriarPedidoTroca(p: PropostaTroca)
    returns (resultado: ResultadoEnvio)

    requires Valid()

    modifies this

    ensures Valid()

    ensures escala == old(escala)
    ensures residentes == old(residentes)

    ensures (resultado == Enviado) <==>
        (PropostaAtual(escala, p) &&
         PropostaElegivel(residentes, escala, p))

    ensures (resultado == PropostaDesatualizada) <==>
        !PropostaAtual(escala, p)

    ensures (resultado == PropostaNaoElegivel) <==>
        (PropostaAtual(escala, p) &&
         !PropostaElegivel(residentes, escala, p))

    ensures resultado == Enviado ==>
        pedidos == old(pedidos) +
        [PedidoTroca(
            |old(pedidos)| + 1,
            p,
            Pendente
        )]

    ensures resultado != Enviado ==>
        pedidos == old(pedidos)
{
    if !PropostaAtual(escala, p)
    {
        resultado := PropostaDesatualizada;
    }
    else if !PropostaElegivel(residentes, escala, p)
    {
        resultado := PropostaNaoElegivel;
    }
    else
    {
        var novoPedido := PedidoTroca(
            |pedidos| + 1,
            p,
            Pendente
        );

        pedidos := pedidos + [novoPedido];

        resultado := Enviado;
    }
}

method AlterarDataAtribuicao(
    atribuicaoId: nat,
    novoDia: nat
)
    requires Valid()
    requires atribuicaoId in escala.atribuicoes
    requires 1 <= novoDia <= 31

    modifies this

    ensures Valid()
    ensures residentes == old(residentes)
    ensures pedidos == old(pedidos)

    ensures escala.piso == old(escala.piso)
    ensures escala.mes == old(escala.mes)
    ensures escala.ano == old(escala.ano)
    ensures escala.publicada == old(escala.publicada)

    ensures escala.atribuicoes ==
        old(escala.atribuicoes)[atribuicaoId :=
            Atribuicao(
                atribuicaoId,
                old(escala.atribuicoes[atribuicaoId].residenteId),
                novoDia,
                old(escala.atribuicoes[atribuicaoId].versao) + 1,
                old(escala.atribuicoes[atribuicaoId].elegivel)
            )
        ]
{
    var anterior := escala.atribuicoes[atribuicaoId];

    var atualizada := Atribuicao(
        anterior.id,
        anterior.residenteId,
        novoDia,
        anterior.versao + 1,
        anterior.elegivel
    );

    escala := EscalaMensal(
        escala.piso,
        escala.mes,
        escala.ano,
        escala.publicada,
        escala.atribuicoes[atribuicaoId := atualizada]
    );
}

method ConsultarElegibilidade(
    remetenteId: nat,
    destinatarioId: nat
)
    returns (disponivel: bool)

    requires Valid()

    ensures Valid()

    ensures disponivel <==>
        (
            escala.publicada &&
            remetenteId in residentes &&
            destinatarioId in residentes &&
            remetenteId != destinatarioId &&
            residentes[remetenteId].piso == escala.piso &&
            residentes[destinatarioId].piso == escala.piso &&
            TemAtribuicaoElegivel(escala, destinatarioId)
        )
{
        disponivel :=
        escala.publicada &&
        remetenteId in residentes &&
        destinatarioId in residentes &&
        remetenteId != destinatarioId &&
        residentes[remetenteId].piso == escala.piso &&
        residentes[destinatarioId].piso == escala.piso &&
        TemAtribuicaoElegivel(escala, destinatarioId);
}

    method AtribuirLimpeza(
        atribuicaoId: nat,
        residenteId: nat,
        dia: nat,
        elegivel: bool,
        indisps: set<Indisponibilidade>
    )
        returns (ok: bool)

        requires Valid()
        requires !escala.publicada

        modifies this

        ensures Valid()
        ensures residentes == old(residentes)
        ensures pedidos == old(pedidos)

        ensures ok <==> (
            1 <= dia <= 31 &&
            residenteId in residentes &&
            residentes[residenteId].piso == escala.piso &&
            Indisponibilidade(residenteId, dia) !in indisps
        )

        ensures ok ==>
            escala == EscalaMensal(
                old(escala.piso),
                old(escala.mes),
                old(escala.ano),
                false,
                old(escala.atribuicoes)[atribuicaoId := Atribuicao(
                    atribuicaoId,
                    residenteId,
                    dia,
                    if atribuicaoId in old(escala.atribuicoes)
                        then old(escala.atribuicoes[atribuicaoId].versao) + 1
                        else 1,
                    elegivel
                )]
            )

        ensures !ok ==> escala == old(escala)
    {
        if !(1 <= dia <= 31) ||
           !(residenteId in residentes) ||
           residentes[residenteId].piso != escala.piso ||
           Indisponibilidade(residenteId, dia) in indisps
        {
            ok := false;
        }
        else
        {
            var novaVersao :=
                if atribuicaoId in escala.atribuicoes
                    then escala.atribuicoes[atribuicaoId].versao + 1
                    else 1;

            var novaAtribuicao := Atribuicao(
                atribuicaoId,
                residenteId,
                dia,
                novaVersao,
                elegivel
            );

            escala := EscalaMensal(
                escala.piso,
                escala.mes,
                escala.ano,
                false,
                escala.atribuicoes[atribuicaoId := novaAtribuicao]
            );

            ok := true;
        }
    }

    method PublicarEscala(
        autorId: nat,
        delegadoAutorizadoId: nat,
        diasPrevistos: set<nat>,
        indisps: set<Indisponibilidade>
    )
        returns (resultado: ResultadoPublicacao)

        requires Valid()
        requires !escala.publicada

        modifies this

        ensures Valid()
        ensures residentes == old(residentes)
        ensures pedidos == old(pedidos)

        ensures (resultado == Publicada) <==> (
            autorId == delegadoAutorizadoId &&
            EscalaCompleta(old(escala), diasPrevistos) &&
            SemConflitosIndisponibilidade(old(escala), indisps)
        )

        ensures (resultado == NaoAutorizado) <==>
            (autorId != delegadoAutorizadoId)

        ensures (resultado == EscalaIncompleta) <==> (
            autorId == delegadoAutorizadoId &&
            !EscalaCompleta(old(escala), diasPrevistos)
        )

        ensures (resultado == ConflitoIndisponibilidade) <==> (
            autorId == delegadoAutorizadoId &&
            EscalaCompleta(old(escala), diasPrevistos) &&
            !SemConflitosIndisponibilidade(old(escala), indisps)
        )

        ensures resultado == Publicada ==> (
            escala.publicada &&
            escala.piso == old(escala.piso) &&
            escala.mes == old(escala.mes) &&
            escala.ano == old(escala.ano) &&
            escala.atribuicoes == old(escala.atribuicoes) &&
            EscalaPublicavel(residentes, escala, diasPrevistos, indisps)
        )

        ensures resultado != Publicada ==> escala == old(escala)
    {
        if autorId != delegadoAutorizadoId
        {
            resultado := NaoAutorizado;
        }
        else if !EscalaCompleta(escala, diasPrevistos)
        {
            resultado := EscalaIncompleta;
        }
        else if !SemConflitosIndisponibilidade(escala, indisps)
        {
            resultado := ConflitoIndisponibilidade;
        }
        else
        {
            escala := EscalaMensal(
                escala.piso,
                escala.mes,
                escala.ano,
                true,
                escala.atribuicoes
            );

            resultado := Publicada;
        }
    }
}

function CriarResidentes(): map<nat, Residente>
{
    map[
        1 := Residente(1, "Ines", 2),
        2 := Residente(2, "Paulo", 2),
        3 := Residente(3, "Miguel", 2)
    ]
}

function CriarEscala(): EscalaMensal
{
    EscalaMensal(
        2,
        12,
        2026,
        true,
        map[
            101 := Atribuicao(101, 1, 10, 1, true),
            102 := Atribuicao(102, 2, 17, 1, true),
            103 := Atribuicao(103, 3, 24, 1, true)
        ]
    )
}

method Cenario1()
{
    var residentes := CriarResidentes();
    var escala := CriarEscala();

    var ines := residentes[1];
    var paulo := residentes[2];

    // GIVEN
    var sistema := new ResidenciaPlus(residentes, escala);

    assert sistema.Valid();
    assert sistema.escala.publicada;
    assert sistema.pedidos == [];

    // Demonstrar a elegibilidade da atribuicao do Paulo
assert 102 in sistema.escala.atribuicoes;

assert sistema.escala.atribuicoes[102].residenteId
    == paulo.id;

assert sistema.escala.atribuicoes[102].elegivel;

assert TemAtribuicaoElegivel(sistema.escala, paulo.id);

// WHEN - Ines seleciona Paulo
var disponivel :=
    sistema.ConsultarElegibilidade(ines.id, paulo.id);

assert disponivel;

    var proposta := PropostaTroca(
        ines.id,
        paulo.id,
        sistema.escala.atribuicoes[101],
        sistema.escala.atribuicoes[102]
    );

    assert PropostaElegivel(
        sistema.residentes, sistema.escala, proposta
    );

    assert PropostaAtual(sistema.escala, proposta);

    // THEN - Dados apresentados no resumo
    assert proposta.propria.dia == 10;
    assert proposta.colega.dia == 17;
    assert proposta.remetenteId == ines.id;
    assert proposta.destinatarioId == paulo.id;

    var escalaAntes := sistema.escala;

    // WHEN - Ines confirma o envio
    var resultado := sistema.CriarPedidoTroca(proposta);

    // THEN - Pedido registado
    assert resultado == Enviado;
    assert |sistema.pedidos| == 1;
    assert sistema.pedidos[0].estado == Pendente;
    assert sistema.pedidos[0].proposta == proposta;

    // Pedido disponibilizado ao Paulo
    assert sistema.pedidos[0].proposta.destinatarioId
        == paulo.id;

    var recebidos :=
        sistema.ConsultarPedidosRecebidos(paulo.id);

    assert recebidos == {sistema.pedidos[0]};
    assert |recebidos| == 1;

    // Escala permanece inalterada
    assert sistema.escala == escalaAntes;
    assert sistema.Valid();

    print "Cenario 1 verificado com sucesso.\n";
}

method Cenario2()
{
    var residentes := CriarResidentes();
    var escala := CriarEscala();

    var ines := residentes[1];
    var paulo := residentes[2];

    var limpezaInes := escala.atribuicoes[101];

    // GIVEN
    var limpezaNaoElegivel := Atribuicao(
        102, paulo.id, 17, 1, false
    );

    var atribuicoesC2 :=
        escala.atribuicoes[102 := limpezaNaoElegivel];

    var escalaC2 := EscalaMensal(
        2, 12, 2026, true, atribuicoesC2
    );

    assert DadosValidos(residentes, escalaC2);

    assert !TemAtribuicaoElegivel(escalaC2, paulo.id);

// Demonstrar que Ines possui uma atribuicao elegivel
assert 101 in escalaC2.atribuicoes;

assert escalaC2.atribuicoes[101].residenteId
    == ines.id;

assert escalaC2.atribuicoes[101].elegivel;

assert TemAtribuicaoElegivel(escalaC2, ines.id);

    var sistemaC2 :=
        new ResidenciaPlus(residentes, escalaC2);

    assert sistemaC2.Valid();
    assert sistemaC2.pedidos == [];

    // WHEN - Ines seleciona Paulo
    var disponivel :=
        sistemaC2.ConsultarElegibilidade(
            ines.id, paulo.id
        );

    // THEN - Paulo nao possui atribuicoes elegiveis
    assert !disponivel;

    var propostaInvalida := PropostaTroca(
        ines.id,
        paulo.id,
        limpezaInes,
        limpezaNaoElegivel
    );

    assert PropostaAtual(escalaC2, propostaInvalida);

    assert !PropostaElegivel(
        residentes, escalaC2, propostaInvalida
    );

    var escalaAntesC2 := sistemaC2.escala;

    // Tentativa adicional de envio
    var resultado :=
        sistemaC2.CriarPedidoTroca(propostaInvalida);

    assert resultado == PropostaNaoElegivel;
    assert sistemaC2.pedidos == [];
    assert sistemaC2.escala == escalaAntesC2;
    assert sistemaC2.Valid();

    print "Cenario 2 verificado com sucesso.\n";
}

method Cenario3()
{
    var residentes := CriarResidentes();
    var escala := CriarEscala();

    var ines := residentes[1];
    var paulo := residentes[2];

    // GIVEN
    var sistemaC3 :=
        new ResidenciaPlus(residentes, escala);

    assert sistemaC3.Valid();
    assert sistemaC3.pedidos == [];

    var propostaC3 := PropostaTroca(
        ines.id,
        paulo.id,
        sistemaC3.escala.atribuicoes[101],
        sistemaC3.escala.atribuicoes[102]
    );

    assert PropostaAtual(sistemaC3.escala, propostaC3);
    assert propostaC3.colega.dia == 17;
    assert propostaC3.colega.versao == 1;

    sistemaC3.AlterarDataAtribuicao(102, 20);

    assert sistemaC3.escala.atribuicoes[102].dia == 20;
    assert sistemaC3.escala.atribuicoes[102].versao == 2;

    assert propostaC3.colega.dia == 17;
    assert propostaC3.colega.versao == 1;

    assert PropostaElegivel(
        sistemaC3.residentes,
        sistemaC3.escala,
        propostaC3
    );

    assert !PropostaAtual(sistemaC3.escala, propostaC3);

    var escalaAntesC3 := sistemaC3.escala;

    // WHEN
    var sucessoC3 :=
        sistemaC3.CriarPedidoTroca(propostaC3);

    // THEN
    assert sucessoC3 == PropostaDesatualizada;
    assert sistemaC3.pedidos == [];
    assert sistemaC3.escala == escalaAntesC3;
    assert sistemaC3.escala.atribuicoes[102].dia == 20;
    assert sistemaC3.Valid();

    print "Cenario 3 verificado com sucesso.\n";
}

method VerificarPropriedadesComplementares()
{
    var residentes := CriarResidentes();

var ines := residentes[1];
var paulo := residentes[2];
var miguel := residentes[3];

    var escala := CriarEscala();

var atribuicoes := escala.atribuicoes;

var limpezaInes := atribuicoes[101];
var limpezaPaulo := atribuicoes[102];
var limpezaMiguel := atribuicoes[103];

    assert escala.piso == 2;
    assert escala.mes == 12;
    assert escala.ano == 2026;
    assert escala.publicada;

    assert |escala.atribuicoes| == 3;

    assert 102 in escala.atribuicoes;
    assert escala.atribuicoes[102].dia == 17;

    assert forall id ::
        id in escala.atribuicoes ==>
        escala.atribuicoes[id].dia >= 1 &&
        escala.atribuicoes[id].dia <= 31;
    assert EscalaValida(escala);
    assert DadosValidos(residentes, escala);

    var sistema := new ResidenciaPlus(residentes, escala);

    assert sistema.Valid();
    assert sistema.residentes == residentes;
    assert sistema.escala == escala;
    
    var proposta := PropostaTroca(
    ines.id,
    paulo.id,
    limpezaInes,
    limpezaPaulo
);

    var pedido := PedidoTroca(
        1,
        proposta,
        Pendente
    );

    assert pedido.estado == Pendente;

    assert pedido.proposta.remetenteId == ines.id;
    assert pedido.proposta.destinatarioId == paulo.id;

    assert pedido.proposta.propria.dia == 10;
    assert pedido.proposta.colega.dia == 17;

    assert sistema.pedidos == [];
    assert |sistema.pedidos| == 0;

    // Cenario positivo
assert PropostaElegivel(
    residentes, escala, proposta
);

// Cenario negativo
var limpezaNaoElegivel := Atribuicao(
    102, paulo.id, 17, 1, false
);

var propostaInvalida := PropostaTroca(
    ines.id,
    paulo.id,
    limpezaInes,
    limpezaNaoElegivel
);

assert !PropostaElegivel(
    residentes, escala, propostaInvalida
);

// Proposta atual
assert PropostaAtual(escala, proposta);

// Alteracao da atribuicao do Paulo
var limpezaAlterada := Atribuicao(
    102, paulo.id, 20, 2, true
);

// Atualizacao do mapa de atribuicoes
var atribuicoesAtualizadas :=
    atribuicoes[102 := limpezaAlterada];

// Nova escala mensal
var escalaAtualizada := EscalaMensal(
    2, 12, 2026, true,
    atribuicoesAtualizadas
);

// A escala continua valida
assert DadosValidos(
    residentes, escalaAtualizada
);

// A proposta antiga deixou de estar atualizada
assert !PropostaAtual(
    escalaAtualizada, proposta
);
    // Preparacao do estado para as verificacoes complementares
// Enviar pedido de troca com ambas as datas visiveis

// GIVEN
assert sistema.Valid();
assert sistema.escala.publicada;
assert sistema.pedidos == [];

assert PropostaElegivel(
    sistema.residentes,
    sistema.escala,
    proposta
);

assert PropostaAtual(sistema.escala, proposta);

// Resumo da proposta
assert proposta.propria.dia == 10;
assert proposta.colega.dia == 17;
assert proposta.remetenteId == ines.id;
assert proposta.destinatarioId == paulo.id;

var escalaAntes := sistema.escala;

// WHEN
var sucesso := sistema.CriarPedidoTroca(proposta);

// THEN
assert sucesso == Enviado;
assert |sistema.pedidos| == 1;

assert sistema.pedidos[0].estado == Pendente;
assert sistema.pedidos[0].proposta == proposta;

assert sistema.pedidos[0].proposta.destinatarioId
    == paulo.id;

assert sistema.escala == escalaAntes;
assert sistema.Valid();
//Cenario3();

// Verificacao da existencia de atribuicoes elegiveis

// Cenario 1: Paulo tem uma atribuicao elegivel
assert TemAtribuicaoElegivel(escala, paulo.id);

// Cenario 3: Paulo tem uma atribuicao elegivel
// mesmo depois da alteracao da data
assert TemAtribuicaoElegivel(
    escalaAtualizada, paulo.id
);

// Residente inexistente
assert !TemAtribuicaoElegivel(escala, 999);

print "Consulta de elegibilidade verificada.\n";


// Consulta de elegibilidade atraves do sistema

var disponivelC1 :=
    sistema.ConsultarElegibilidade(ines.id, paulo.id);

assert disponivelC1;



// Tentativa de troca consigo proprio
var consigoProprio :=
    sistema.ConsultarElegibilidade(ines.id, ines.id);

assert !consigoProprio;

// Tentativa de consultar um residente inexistente
var inexistente :=
    sistema.ConsultarElegibilidade(ines.id, 999);

assert !inexistente;

print "Operacao de consulta verificada.\n";



// Consulta dos pedidos recebidos

var pedidosAntesConsulta := sistema.pedidos;

// Paulo recebeu o pedido da Ines
assert |sistema.pedidos| == 1;

assert sistema.pedidos[0].proposta.destinatarioId
    == paulo.id;

var recebidosPaulo :=
    sistema.ConsultarPedidosRecebidos(paulo.id);

assert recebidosPaulo == {sistema.pedidos[0]};

assert |recebidosPaulo| == 1;
assert sistema.pedidos[0] in recebidosPaulo;

// Ines enviou um pedido, mas nao recebeu nenhum
var recebidosInes :=
    sistema.ConsultarPedidosRecebidos(ines.id);

assert recebidosInes == {};

// Miguel nao recebeu nenhum pedido
var recebidosMiguel :=
    sistema.ConsultarPedidosRecebidos(miguel.id);

assert recebidosMiguel == {};

// A consulta nao altera os pedidos existentes
assert sistema.pedidos == pedidosAntesConsulta;
assert sistema.Valid();

print "Consulta de pedidos recebidos verificada.\n";


// Cenario complementar - Preservacao de pedidos existentes

assert |sistema.pedidos| == 1;
assert sistema.Valid();

var pedidosExistentes := sistema.pedidos;

// Alterar a atribuicao do Paulo
sistema.AlterarDataAtribuicao(102, 20);

assert sistema.Valid();
assert sistema.pedidos == pedidosExistentes;
assert !PropostaAtual(sistema.escala, proposta);

var escalaAntesRejeicao := sistema.escala;

// Tentar enviar novamente a proposta antiga
var resultadoRejeicao :=
    sistema.CriarPedidoTroca(proposta);

// Verificar que a proposta foi rejeitada
assert resultadoRejeicao == PropostaDesatualizada;

// Verificar que o pedido anterior foi preservado
assert sistema.pedidos == pedidosExistentes;
assert |sistema.pedidos| == 1;

// Verificar que a escala nao sofreu novas alteracoes
assert sistema.escala == escalaAntesRejeicao;
assert sistema.Valid();

print "Preservacao de pedidos existentes verificada.\n";
    print "Escala mensal verificada com sucesso.\n";
}

method CenarioEscalaNaoPublicada()
{
    var residentes := CriarResidentes();
    var escala := CriarEscala();

    var ines := residentes[1];
    var paulo := residentes[2];

    // GIVEN - Escala ainda nao publicada
    var escalaRascunho := EscalaMensal(
        escala.piso,
        escala.mes,
        escala.ano,
        false,
        escala.atribuicoes
    );

    assert DadosValidos(residentes, escalaRascunho);

    var sistema := new ResidenciaPlus(
        residentes, escalaRascunho
    );

    assert sistema.Valid();
    assert !sistema.escala.publicada;
    assert sistema.pedidos == [];

    // WHEN - Ines consulta a elegibilidade de Paulo
    var disponivel :=
        sistema.ConsultarElegibilidade(ines.id, paulo.id);

    assert !disponivel;

    var proposta := PropostaTroca(
        ines.id,
        paulo.id,
        escalaRascunho.atribuicoes[101],
        escalaRascunho.atribuicoes[102]
    );

    assert PropostaAtual(sistema.escala, proposta);

    assert !PropostaElegivel(
        sistema.residentes, sistema.escala, proposta
    );

    var escalaAntes := sistema.escala;

    // WHEN - Tentativa de envio
    var resultado := sistema.CriarPedidoTroca(proposta);

    // THEN - Pedido rejeitado
    assert resultado == PropostaNaoElegivel;
    assert sistema.pedidos == [];
    assert sistema.escala == escalaAntes;
    assert sistema.Valid();

    print "Escala nao publicada: pedido rejeitado.\n";
}


method CenarioPublicacaoValida()
{
    var residentes := CriarResidentes();
    var ines := residentes[1];
    var paulo := residentes[2];
    var miguel := residentes[3];

    var escalaRascunho := EscalaMensal(2, 12, 2026, false, map[]);
    var diasPrevistos := {10, 17, 24};
    var indisps := {Indisponibilidade(ines.id, 17)};

    var sistema := new ResidenciaPlus(residentes, escalaRascunho);

    var ok1 := sistema.AtribuirLimpeza(101, ines.id, 10, true, indisps);
    var ok2 := sistema.AtribuirLimpeza(102, paulo.id, 17, true, indisps);
    var ok3 := sistema.AtribuirLimpeza(103, miguel.id, 24, true, indisps);

    assert ok1 && ok2 && ok3;
    assert 101 in sistema.escala.atribuicoes && sistema.escala.atribuicoes[101].dia == 10;
    assert 102 in sistema.escala.atribuicoes && sistema.escala.atribuicoes[102].dia == 17;
    assert 103 in sistema.escala.atribuicoes && sistema.escala.atribuicoes[103].dia == 24;
    assert EscalaCompleta(sistema.escala, diasPrevistos);
    assert SemConflitosIndisponibilidade(sistema.escala, indisps);

    var resultado := sistema.PublicarEscala(miguel.id, miguel.id, diasPrevistos, indisps);

    assert resultado == Publicada;
    assert sistema.escala.publicada;
    assert EscalaPublicavel(sistema.residentes, sistema.escala, diasPrevistos, indisps);
    assert sistema.Valid();

    print "Cenario de publicacao valida verificado com sucesso.\n";
}

method CenarioPublicacaoIncompleta()
{
    var residentes := CriarResidentes();
    var ines := residentes[1];
    var miguel := residentes[3];

    var escalaRascunho := EscalaMensal(2, 12, 2026, false, map[]);
    var diasPrevistos := {10, 17};
    var indisps: set<Indisponibilidade> := {};

    var sistema := new ResidenciaPlus(residentes, escalaRascunho);
    var ok1 := sistema.AtribuirLimpeza(101, ines.id, 10, true, indisps);
    assert ok1;

    var escalaAntes := sistema.escala;
    assert !EscalaCompleta(sistema.escala, diasPrevistos);

    var resultado := sistema.PublicarEscala(miguel.id, miguel.id, diasPrevistos, indisps);

    assert resultado == EscalaIncompleta;
    assert !sistema.escala.publicada;
    assert sistema.escala == escalaAntes;
    assert sistema.Valid();

    print "Cenario de publicacao incompleta rejeitado com sucesso.\n";
}

method CenarioPublicacaoComConflito()
{
    var residentes := CriarResidentes();
    var ines := residentes[1];
    var miguel := residentes[3];

    var escalaConflito := EscalaMensal(
        2, 12, 2026, false,
        map[101 := Atribuicao(101, ines.id, 10, 1, true)]
    );
    var diasPrevistos := {10};
    var indisps := {Indisponibilidade(ines.id, 10)};

    var sistema := new ResidenciaPlus(residentes, escalaConflito);
    var escalaAntes := sistema.escala;

    var okAtrib := sistema.AtribuirLimpeza(101, ines.id, 10, true, indisps);
    assert !okAtrib;
    assert 101 in sistema.escala.atribuicoes;
    assert Indisponibilidade(sistema.escala.atribuicoes[101].residenteId, sistema.escala.atribuicoes[101].dia) in indisps;
    assert !SemConflitosIndisponibilidade(sistema.escala, indisps);

    var resultado := sistema.PublicarEscala(miguel.id, miguel.id, diasPrevistos, indisps);

    assert resultado == ConflitoIndisponibilidade;
    assert !sistema.escala.publicada;
    assert sistema.escala == escalaAntes;
    assert sistema.Valid();

    print "Cenario de publicacao com conflito rejeitado com sucesso.\n";
}

method CenarioPublicacaoNaoAutorizada()
{
    var residentes := CriarResidentes();
    var ines := residentes[1];
    var miguel := residentes[3];

    var escalaRascunho := EscalaMensal(2, 12, 2026, false, map[]);
    var diasPrevistos := {10};
    var indisps: set<Indisponibilidade> := {};

    var sistema := new ResidenciaPlus(residentes, escalaRascunho);
    var ok1 := sistema.AtribuirLimpeza(101, ines.id, 10, true, indisps);
    assert ok1;

    var escalaAntes := sistema.escala;
    var resultado := sistema.PublicarEscala(ines.id, miguel.id, diasPrevistos, indisps);

    assert resultado == NaoAutorizado;
    assert !sistema.escala.publicada;
    assert sistema.escala == escalaAntes;
    assert sistema.Valid();

    print "Cenario de publicacao nao autorizada rejeitado com sucesso.\n";
}


method Main()
{
    Cenario1();
    Cenario2();
    Cenario3();

    CenarioEscalaNaoPublicada();

    VerificarPropriedadesComplementares();

    CenarioPublicacaoValida();
    CenarioPublicacaoIncompleta();
    CenarioPublicacaoComConflito();
    CenarioPublicacaoNaoAutorizada();

    print "Todas as verificacoes concluidas com sucesso.\n";
}
