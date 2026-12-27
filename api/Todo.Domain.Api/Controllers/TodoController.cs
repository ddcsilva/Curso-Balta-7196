using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Todo.Domain.Commands;
using Todo.Domain.Commands.Contracts;
using Todo.Domain.Entities;
using Todo.Domain.Handlers;
using Todo.Domain.Repositories;

namespace Todo.Domain.Api.Controllers;

[Authorize, ApiController, Route("v1/todos")]
public class TodoController(ITarefaRepository repository, TarefaHandler handler) : ControllerBase
{
    public record Nova([Required, StringLength(160, MinimumLength = 3)] string Titulo,
                       [Required] DateOnly? Data);
    public record Edicao(Guid Id, [Required, StringLength(160, MinimumLength = 3)] string Titulo);
    public record Marcacao(Guid Id);

    private string Usuario => User.Identity.AuthenticationType == "Demo"
        ? "demo-local"
        : "firebase:" + User.FindFirst("sub").Value;

    [HttpGet]
    public IEnumerable<Tarefa> Todas() => repository.RetornarTodas(Usuario);

    [HttpGet("concluidas")]
    public IEnumerable<Tarefa> Concluidas() => repository.RetornarTodasConcluidas(Usuario);

    [HttpGet("nao-concluidas")]
    public IEnumerable<Tarefa> Pendentes() => repository.RetornarTodasNaoConcluidas(Usuario);

    [HttpGet("{estado}/{periodo}")]
    public IActionResult PorPeriodo(string estado, string periodo)
    {
        if (estado is not ("concluidas" or "nao-concluidas") || periodo is not ("hoje" or "amanha"))
            return NotFound();
        var data = periodo == "hoje" ? DateTime.Today : DateTime.Today.AddDays(1);
        return Ok(repository.RetornarTodasPorPeriodo(Usuario, data, estado == "concluidas"));
    }

    [HttpPost]
    public IActionResult Criar(Nova tarefa) => Responder(handler.Handle(
        new CriarTarefaCommand(tarefa.Titulo.Trim(), tarefa.Data.Value.ToDateTime(TimeOnly.MinValue), Usuario)));

    [HttpPut]
    public IActionResult Atualizar(Edicao tarefa) => Responder(handler.Handle(
        new AtualizarTarefaCommand(tarefa.Id, tarefa.Titulo.Trim(), Usuario)));

    [HttpPut("marcar-como-concluida")]
    public IActionResult Concluir(Marcacao tarefa) => Responder(handler.Handle(
        new MarcarComoConcluidaCommand { Id = tarefa.Id, Usuario = Usuario }));

    [HttpPut("marcar-como-nao-concluida")]
    public IActionResult Reabrir(Marcacao tarefa) => Responder(handler.Handle(
        new MarcarComoNaoConcluidaCommand { Id = tarefa.Id, Usuario = Usuario }));

    private IActionResult Responder(ICommandResult result)
    {
        var resposta = (GenericCommandResult)result;
        if (resposta.Success) return Ok(resposta);
        return resposta.Data == null ? NotFound(resposta) : BadRequest(resposta);
    }
}
