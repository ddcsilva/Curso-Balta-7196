import { inject, Injectable, signal } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { firstValueFrom } from 'rxjs';
import type { Auth } from 'firebase/auth';

export type Tarefa = { id: string; titulo: string; data: string; concluido: boolean };
export const API = 'http://127.0.0.1:5196';
const url = API + '/v1/todos';

@Injectable({ providedIn: 'root' })
export class DataService {
  private http = inject(HttpClient);
  private auth?: Auth;
  readonly demo = signal(false);
  readonly nome = signal('');

  async iniciar() {
    const health = await firstValueFrom(this.http.get<{ demo: boolean }>(API + '/health'));
    this.demo.set(health.demo);
    if (health.demo) return;
    const config = await firstValueFrom(this.http.get<object>('/firebase.json'));
    const { initializeApp, getApps } = await import('firebase/app');
    const { getAuth } = await import('firebase/auth');
    this.auth = getAuth(getApps()[0] ?? initializeApp(config));
    await this.auth.authStateReady();
    this.nome.set(this.auth.currentUser?.displayName || this.auth.currentUser?.email || '');
  }

  async entrar() {
    const { GoogleAuthProvider, signInWithPopup } = await import('firebase/auth');
    const { user } = await signInWithPopup(this.auth!, new GoogleAuthProvider());
    this.nome.set(user.displayName || user.email || 'Minha conta');
  }

  async sair() {
    await this.auth!.signOut();
    this.nome.set('');
  }

  private async opcoes(): Promise<{ headers: Record<string, string>; timeout: number }> {
    const token = await this.auth?.currentUser?.getIdToken();
    return { headers: token ? { Authorization: 'Bearer ' + token } : {}, timeout: 10000 };
  }
  async listar() {
    return firstValueFrom(this.http.get<Tarefa[]>(url, await this.opcoes()));
  }
  async salvar(titulo: string, data: string, id?: string) {
    const options = await this.opcoes();
    return firstValueFrom(
      id
        ? this.http.put(url, { id, titulo }, options)
        : this.http.post(url, { titulo, data }, options),
    );
  }
  async alternar(tarefa: Tarefa) {
    const rota = tarefa.concluido ? 'marcar-como-nao-concluida' : 'marcar-como-concluida';
    return firstValueFrom(this.http.put(url + '/' + rota, { id: tarefa.id }, await this.opcoes()));
  }
}
