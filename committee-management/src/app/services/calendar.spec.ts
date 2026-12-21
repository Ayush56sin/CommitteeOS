import { calendarText } from './calendar';

describe('Campus calendar exports', () => {
  it('preserves campus wall time and escapes punctuation', () => {
    const text = calendarText({eventName:'Arts, design', eventDate:'2031-05-12T12:30',location:'Hall; 2'});
    expect(text).toContain('DTSTART:20310512T123000\r\n');
    expect(text).toContain('SUMMARY:Arts\\, design');
    expect(text).toContain('LOCATION:Hall\\; 2');
  });
  it('converts explicit offsets to UTC', () => {
    expect(calendarText({eventName:'Workshop',eventDate:'2031-05-12T12:30:00+05:30'}))
      .toContain('DTSTART:20310512T070000Z');
  });
});
