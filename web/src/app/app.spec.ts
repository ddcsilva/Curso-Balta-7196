import { vi } from 'vitest';
import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting, HttpTestingController } from '@angular/common/http/testing';
import { App, dia } from './app';
import { API, DataService } from './data.service';

describe('Agenda', () => {
  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [App],
      providers: [provideHttpClient(), provideHttpClientTesting()],
    });
  });

  it('separa hoje de amanhã na visão inicial', async () => {
    const http = TestBed.inject(HttpTestingController);
    const fixture = TestBed.createComponent(App);
    http.expectOne(API + '/health').flush({ demo: true });
    await fixture.whenStable();
    http.expectOne(API + '/v1/todos').flush([
      { id: '1', titulo: 'Estudar Angular', data: dia(), concluido: false },
      { id: '2', titulo: 'Revisar API', data: dia(1), concluido: false },
    ]);
    await fixture.whenStable();
    await vi.waitFor(() => {
      fixture.detectChanges();
      expect(fixture.nativeElement.textContent).toContain('Estudar Angular');
    });
    expect(fixture.nativeElement.textContent).not.toContain('Revisar API');
    http.verify();
  });

  it('reabre uma tarefa usando o id original', async () => {
    const http = TestBed.inject(HttpTestingController);
    const promise = TestBed.inject(DataService).alternar({
      id: '123',
      titulo: 'Estudar',
      data: dia(),
      concluido: true,
    });
    await Promise.resolve();
    await Promise.resolve();
    const req = http.expectOne(API + '/v1/todos/marcar-como-nao-concluida');
    expect(req.request.method).toBe('PUT');
    expect(req.request.body).toEqual({ id: '123' });
    req.flush({});
    await promise;
    http.verify();
  });
});
