import { Component, computed, inject, signal, viewChild, ElementRef } from '@angular/core';
import { FormsModule } from '@angular/forms';
import {
  LucideCheck,
  LucidePencil,
  LucidePlus,
  LucideRefreshCw,
  LucideX,
  LucideCalendarDays,
  LucideListChecks,
} from '@lucide/angular';
import { DataService, Tarefa } from './data.service';

export function dia(offset = 0) {
  const d = new Date();
  d.setDate(d.getDate() + offset);
  return [d.getFullYear(), d.getMonth() + 1, d.getDate()]
    .map((n) => String(n).padStart(2, '0'))
    .join('-');
}

@Component({
  selector: 'app-root',
  templateUrl: './app.html',
  styleUrl: './app.css',
  imports: [
    FormsModule,
    LucideCheck,
    LucidePencil,
    LucidePlus,
    LucideRefreshCw,
    LucideX,
    LucideCalendarDays,
    LucideListChecks,
  ],
})
export class App {
  protected api = inject(DataService);
  private campo = viewChild.required<ElementRef<HTMLInputElement>>('campo');
  protected dataAtual = signal(dia());
  protected subtitulo = computed(() =>
    new Date(this.dataAtual() + 'T12:00').toLocaleDateString('pt-BR', {
      weekday: 'long',
      day: 'numeric',
      month: 'long',
    }),
  );
  protected filtros = ['Hoje', 'Amanhã', 'Todas'];
  protected filtro = signal(0);
  protected tarefas = signal<Tarefa[]>([]);
  protected visiveis = computed(() => {
    const filtro = this.filtro();
    const data = filtro === 0 ? this.dataAtual() : dia(1);
    return this.tarefas()
      .filter((t) => filtro === 2 || t.data.startsWith(data))
      .sort((a, b) => Number(a.concluido) - Number(b.concluido));
  });
  protected feitas = computed(() => this.visiveis().filter((t) => t.concluido).length);
  protected erro = signal('');
  protected ocupado = signal(false);
  protected pronto = signal(false);
  protected titulo = '';
  protected data = dia();
  protected edicao?: string;

  constructor() {
    void this.iniciar();
  }

  protected iniciar() {
    return this.executar(async () => {
      await this.api.iniciar();
      this.pronto.set(true);
    });
  }

  protected async executar(acao?: () => Promise<unknown>) {
    if (this.ocupado()) return;
    this.ocupado.set(true);
    this.erro.set('');
    try {
      await acao?.();
      this.dataAtual.set(dia());
      if (this.api.demo() || this.api.nome()) this.tarefas.set(await this.api.listar());
      else this.tarefas.set([]);
    } catch {
      this.erro.set('Não foi possível sincronizar. Confira a conexão e tente novamente.');
    } finally {
      this.ocupado.set(false);
    }
  }

  protected trocar(indice: number) {
    this.filtro.set(indice);
    this.cancelar();
    void this.executar();
  }

  protected editar(t: Tarefa) {
    this.titulo = t.titulo;
    this.data = t.data.slice(0, 10);
    this.edicao = t.id;
    this.campo().nativeElement.focus();
  }

  protected cancelar() {
    this.edicao = undefined;
    this.titulo = '';
    this.data = dia(this.filtro() === 1 ? 1 : 0);
  }

  protected salvar() {
    const titulo = this.titulo.trim();
    if (titulo.length < 3 || !this.data) return;
    return this.executar(async () => {
      await this.api.salvar(titulo, this.data, this.edicao);
      if (!this.edicao) this.filtro.set(this.data === dia() ? 0 : this.data === dia(1) ? 1 : 2);
      this.cancelar();
    });
  }
}
