import { Component, inject } from '@angular/core';
import { FormBuilder, Validators } from '@angular/forms';
import { Router } from '@angular/router';
import { Event } from '../../../models/event.model';
import { Committee } from '../../../models/committee.model';
import { CommitteeService } from '../../../services/committee.service';
import { EventService } from '../../../services/event.service';
import { NotificationService } from '../../../services/notification.service';

@Component({
  selector: 'app-event-create',
  standalone: false,
  templateUrl: './event-create.component.html',
  styleUrl: './event-create.component.css'
})
export class EventCreateComponent {
  private fb = inject(FormBuilder);

  submitting = false;
  errorMessage = '';
  committees: Committee[] = [];

  eventForm = this.fb.group({
    eventName: ['', Validators.required],
    description: [''],
    eventDate: ['', Validators.required],
    location: ['', Validators.required],
    status: ['PLANNED'],
    maxParticipants: [50, [Validators.required, Validators.min(1), Validators.pattern(/^\d+$/)]],
    committeeId: [null as number | null, Validators.required],
    categoryId: [null as number | null]
  });

  constructor(
    private eventService: EventService,
    private committeeService: CommitteeService,
    private notificationService: NotificationService,
    private router: Router
  ) {}

  ngOnInit(): void {
    const draft = this.router.parseUrl(this.router.url).queryParams;
    this.eventForm.patchValue({ eventName: draft['name'] || '', location: draft['location'] || '', eventDate: draft['date'] || '' });
    this.committeeService.getCommittees().subscribe({
      next: committees => {
        this.committees = committees;
        if (committees.length === 1) this.eventForm.patchValue({committeeId: committees[0].id});
        if (!committees.length) this.errorMessage = 'A campus administrator must create a committee first.';
      },
      error: () => { this.errorMessage = 'Unable to load committees. Please refresh.'; }
    });
  }

  onSubmit(): void {
    if (this.submitting) return;
    if (this.eventForm.invalid) {
      this.eventForm.markAllAsTouched();
      this.errorMessage = 'Choose a committee and enter a name, venue, date and positive whole-number capacity';
      return;
    }

    this.submitting = true;
    this.errorMessage = '';
    this.eventService.createEvent(this.eventForm.getRawValue() as Event).subscribe({
      next: () => {
        this.submitting = false;
        this.notificationService.add({
          title: 'Event Created',
          message: 'Event created successfully.',
          level: 'success',
          actionRoute: '/events'
        });
        this.router.navigate(['/events']);
      },
      error: (err) => {
        this.submitting = false;
        const message = err?.error?.message || 'Unable to create event. Check Committee ID and data values.';
        this.errorMessage = message;
        this.notificationService.add({
          title: 'Event Creation Failed',
          message,
          level: 'error',
          actionRoute: '/events/create'
        });
      }
    });
  }

}
