using System;
using System.Linq;
using Microsoft.VisualStudio.TestTools.UnitTesting;
using Todo.Domain.Commands;
using Todo.Domain.Entities;
using Todo.Domain.Handlers;
using Todo.Domain.Tests.Repositories;

namespace Todo.Domain.Tests.HandlerTests;

[TestClass]
public class AlterarTarefaTests
{
    private readonly FakeTarefaRepository repo = new();
    private readonly Tarefa tarefa = new("Estudar Angular", DateTime.Today, "usuarioA");
    private readonly TarefaHandler handler;

    public AlterarTarefaTests()
    {
        repo.Inserir(tarefa);
        handler = new TarefaHandler(repo);
    }

    [TestMethod]
    public void ReabrirUmaTarefaConcluida()
    {
        handler.Handle(new MarcarComoConcluidaCommand { Id = tarefa.Id, Usuario = tarefa.Usuario });
        Assert.IsTrue(tarefa.Concluido);
        handler.Handle(new MarcarComoNaoConcluidaCommand { Id = tarefa.Id, Usuario = tarefa.Usuario });
        Assert.IsFalse(tarefa.Concluido);
    }

    [TestMethod]
    public void EditarSemDuplicar()
    {
        handler.Handle(new AtualizarTarefaCommand(tarefa.Id, "Revisar Angular", tarefa.Usuario));
        Assert.AreEqual("Revisar Angular", repo.RetornarTodas(tarefa.Usuario).Single().Titulo);
    }

    [TestMethod]
    public void OutroUsuarioNaoPodeAlterarATarefa()
    {
        var resultado = (GenericCommandResult)handler.Handle(
            new AtualizarTarefaCommand(tarefa.Id, "Outra tarefa", "usuarioB"));
        Assert.IsFalse(resultado.Success);
        Assert.AreEqual("Estudar Angular", tarefa.Titulo);
    }
}
