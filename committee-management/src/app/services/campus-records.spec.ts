import { TestBed } from '@angular/core/testing';
import { provideHttpClient } from '@angular/common/http';
import { provideHttpClientTesting, HttpTestingController } from '@angular/common/http/testing';
import { TaskService } from './task.service';
import { AttendanceService } from './attendance.service';
import { EventService } from './event.service';

describe('Campus records', () => {
  let http: HttpTestingController;
  beforeEach(() => {
    TestBed.configureTestingModule({providers:[provideHttpClient(),provideHttpClientTesting()]});
    http = TestBed.inject(HttpTestingController);
  });
  afterEach(() => http.verify());

  it('retains the published venue, title and cancellation', () => {
    const row = { eventName:'Theatre rehearsal', location:'East hall', status:'CANCELLED' };
    TestBed.inject(EventService).getEvents().subscribe(([event]) =>
      expect(event).toEqual(jasmine.objectContaining(row)));
    http.expectOne(r=>r.url.endsWith('/events')).flush({data:[{eventId:4,...row}]});
  });
  it('keeps the student task and its completion state', () => {
    const row = {title:'Return keys',status:'COMPLETED',priority:'HIGH'};
    TestBed.inject(TaskService).getTasks().subscribe(([task]) =>
      expect(task).toEqual(jasmine.objectContaining(row)));
    http.expectOne(r=>r.url.endsWith('/tasks')).flush({data:[{taskId:8,...row}]});
  });
  it('shows the recorded attendance event and avoids inventing check-ins', () => {
    TestBed.inject(AttendanceService).getAttendanceList().subscribe(([record]) => {
      expect(record.eventTitle).toBe('Design review');
      expect(record.status).toBe('UNKNOWN');
    });
    http.expectOne(r=>r.url.endsWith('/attendance')).flush({data:[{attendanceId:3,event:{eventId:9,eventName:'Design review'}}]});
  });
});
