import { ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { HttpClientTestingModule } from '@angular/common/http/testing';
import { RouterTestingModule } from '@angular/router/testing';

import { LandingPageComponent } from './landing-page.component';

describe('LandingPageComponent', () => {
  let component: LandingPageComponent;
  let fixture: ComponentFixture<LandingPageComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [LandingPageComponent],
      imports: [HttpClientTestingModule, RouterTestingModule],
      schemas: [NO_ERRORS_SCHEMA]
    })
    .compileComponents();

    fixture = TestBed.createComponent(LandingPageComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('searches committees by faculty name without case sensitivity', () => {
    component.committees = [{ committeeName:'Debate', facultyInchargeName:'Asha' }, {committeeName:'Robotics'}];
    component.query = '  ASHA ';
    expect(component.directory.map(c=>c.committeeName)).toEqual(['Debate']);
    component.choose('events');
    expect(component.query).toBe('');
  });

  it('tracks checklist progress and reverses a selection', () => {
    component.toggle(2);
    component.toggle(3);
    component.toggle(2);
    expect([...component.done]).toEqual([3]);
  });

  it('cycles in both directions and wraps at the end', () => {
    component.events = ['Lab','Open mic','Field trip'].map(eventName=>({eventName,eventDate:'2035-04-10'}));
    component.cycle(-1);
    expect(component.spotlight).toBe(2);
    component.cycle(1);
    expect(component.spotlight).toBe(0);
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });
});



