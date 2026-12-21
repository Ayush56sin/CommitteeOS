import { Event } from '../models/event.model';

function escapeField(text = '') {
  return text.replace(/\\/g, '\\\\').replace(/\r\n?|\n/g, '\\n').replace(/[,;]/g, '\\$&');
}

export function calendarText(event: Event) {
  const date = new Date(event.eventDate);
  if (isNaN(date.getTime())) throw new Error('Missing event date');
  const stamp = new Date().toISOString().replace(/[-:]/g,'').split('.')[0] + 'Z';
  const start = event.eventDate.match(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}/)?.[0].replace(/[-:]/g,'');
  const local = start && !/(Z|[+-]\d\d:\d\d)$/i.test(event.eventDate);
  const utc = date.toISOString().replace(/[-:]/g,'').split('.')[0] + 'Z';
  return ['BEGIN:VCALENDAR','VERSION:2.0','PRODID:-//CommitteeOS//Campus events//EN','BEGIN:VEVENT',
    'UID:event-'+(event.id ?? utc)+'@'+location.hostname,'DTSTAMP:'+stamp,
    'DTSTART:'+(local ? start+'00' : utc),'SUMMARY:'+escapeField(event.eventName),
    'LOCATION:'+escapeField(event.location),'DESCRIPTION:'+escapeField(event.description),
    'END:VEVENT','END:VCALENDAR',''].join('\r\n');
}

export function downloadCalendar(event: Event) {
  const link = document.createElement('a');
  link.href = URL.createObjectURL(new Blob([calendarText(event)], {type:'text/calendar;charset=utf-8'}));
  link.download = 'campus-event.ics';
  link.click();
  setTimeout(() => URL.revokeObjectURL(link.href), 1000);
}
