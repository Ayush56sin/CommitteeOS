import { FormsModule } from '@angular/forms';
import { provideHttpClient } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { ComponentFixture, TestBed } from '@angular/core/testing';

import { CommitteeApplicationsComponent } from './committee-applications.component';

describe('CommitteeApplicationsComponent', () => {
  let component: CommitteeApplicationsComponent;
  let fixture: ComponentFixture<CommitteeApplicationsComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      imports: [FormsModule],
      providers: [provideHttpClient(), provideHttpClientTesting()],
      declarations: [CommitteeApplicationsComponent]
    })
    .compileComponents();

    fixture = TestBed.createComponent(CommitteeApplicationsComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('shows an empty list after loading committees', () => {
    const http = TestBed.inject(HttpTestingController);
    const request = http.expectOne(req => req.url.endsWith('/api/committees'));
    expect(request.request.method).toBe('GET');
    request.flush({ data: [] });
    expect(component.isLoadingCommittees).toBeFalse();
    expect(component.committees).toEqual([]);
    http.verify();
  });
});
