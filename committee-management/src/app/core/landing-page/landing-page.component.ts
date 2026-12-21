import { Component, OnInit, inject } from '@angular/core';
import { ActivatedRoute } from '@angular/router';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { Committee } from '../../models/committee.model';
import { Event } from '../../models/event.model';
import { CommitteeService } from '../../services/committee.service';
import { EventService } from '../../services/event.service';
import { AuthService } from '../../services/auth.service';
import { downloadCalendar } from '../../services/calendar';

@Component({
  selector: 'app-landing-page',
  standalone: false,
  templateUrl: './landing-page.component.html',
  styleUrl: './landing-page.component.css'
})
export class LandingPageComponent implements OnInit {
  readonly auth = inject(AuthService);
  private readonly groups = inject(CommitteeService);
  private readonly schedule = inject(EventService);
  committees: Committee[] = [];
  events: Event[] = [];
  view = 'events';
  spotlight = 0;
  cycle(step: number) {
    if (!this.events.length) return;
    this.spotlight = (this.spotlight + step + this.events.length) % this.events.length;
  }
  query = '';
  loadingEvents = false;
  loadingCommittees = false;
  eventsFailed = false;
  committeesFailed = false;
  download = downloadCalendar;
  readonly tasks = [
    'Confirm a faculty sponsor and budget',
    'Reserve the venue and check its capacity',
    'Publish the event and invite students',
    'Review registrations and assign volunteers',
    'Start QR check-in at the venue',
    'Reconcile attendance and collect feedback'
  ];
  done = new Set<number>();
  title = '';
  venue = '';
  date = '';
  constructor() {
    inject(ActivatedRoute).fragment.pipe(takeUntilDestroyed()).subscribe(fragment => {
      if (fragment === 'events' || fragment === 'committees') this.choose(fragment);
    });
  }
  ngOnInit() {
    this.loadEvents();
    this.loadCommittees();
  }
  choose(view: string) {
    this.view = view;
    this.query = '';
  }
  loadEvents() {
    this.loadingEvents = true;
    this.eventsFailed = false;
    this.schedule.getEvents().subscribe({
      next: items => {
        this.spotlight = 0;
        this.events = items.filter(e => !['CANCELLED','COMPLETED'].includes(e.status?.toUpperCase() || '')
          && Date.parse(e.eventDate) >= Date.now()).sort((a,b) => Date.parse(a.eventDate)-Date.parse(b.eventDate));
        this.loadingEvents = false;
      },
      error: () => { this.eventsFailed = true; this.loadingEvents = false; }
    });
  }
  loadCommittees() {
    this.loadingCommittees = true;
    this.committeesFailed = false;
    this.groups.getCommittees().subscribe({
      next: items => {
        this.committees = [...items].sort((a,b) => a.committeeName.localeCompare(b.committeeName));
        this.loadingCommittees = false;
      },
      error: () => { this.committeesFailed = true; this.loadingCommittees = false; }
    });
  }
  matches(...values: (string | undefined)[]) {
    return values.join(' ').toLowerCase().includes(this.query.trim().toLowerCase());
  }
  get results() {
    return this.events.filter(e => this.matches(e.eventName,e.location,e.description));
  }
  get directory() {
    return this.committees.filter(c => this.matches(c.committeeName,c.committeeInfo,c.facultyInchargeName));
  }
  get staff() { return ['ADMIN','FACULTY'].includes(this.auth.getCurrentRole()); }
  toggle(i: number) { if (this.done.has(i)) this.done.delete(i); else this.done.add(i); }
  print() { window.print(); }
}
