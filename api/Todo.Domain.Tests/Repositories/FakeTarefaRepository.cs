using System;
using System.Collections.Generic;
using System.Linq;
using Todo.Domain.Entities;
using Todo.Domain.Repositories;

namespace Todo.Domain.Tests.Repositories;

public class FakeTarefaRepository : ITarefaRepository
{
    private readonly Dictionary<Guid, Tarefa> tarefas = new();
    public void Inserir(Tarefa tarefa) => tarefas.Add(tarefa.Id, tarefa);
    public void Atualizar(Tarefa tarefa) => tarefas[tarefa.Id] = tarefa;
    public Tarefa BuscarPorId(Guid id, string usuario) => RetornarTodas(usuario).SingleOrDefault(t => t.Id == id);
    public IEnumerable<Tarefa> RetornarTodas(string usuario) => tarefas.Values.Where(t => t.Usuario == usuario);
    public IEnumerable<Tarefa> RetornarTodasConcluidas(string usuario) => RetornarTodas(usuario).Where(t => t.Concluido);
    public IEnumerable<Tarefa> RetornarTodasNaoConcluidas(string usuario) => RetornarTodas(usuario).Where(t => !t.Concluido);
    public IEnumerable<Tarefa> RetornarTodasPorPeriodo(string usuario, DateTime data, bool concluido) =>
        RetornarTodas(usuario).Where(t => t.Concluido == concluido && t.Data.Date == data.Date);
}
