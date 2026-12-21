package com.example.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;
import java.util.Optional;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.example.Entity.EventParticipants;
import com.example.Entity.Events;
import com.example.Entity.Users;
import com.example.Exception.ResourceNotFoundException;
import com.example.Repository.EventParticipantsRepository;
import com.example.Repository.EventsRepository;
import com.example.Repository.UsersRepository;

@Service
@org.springframework.transaction.annotation.Transactional
public class EventParticipantsServiceImpl implements EventParticipantsService {

    @Autowired
    private EventParticipantsRepository eventParticipantsRepository;

    @Autowired
    private EventsRepository eventsRepository;

    @Autowired
    private UsersRepository usersRepository;

    @Override
    public List<EventParticipants> getAllParticipants() {
        return eventParticipantsRepository.findAll();
    }

    @Override
    public Optional<EventParticipants> getParticipantById(Integer id) {
        return eventParticipantsRepository.findById(Objects.requireNonNull(id, "id must not be null"));
    }

    @Override
    public List<EventParticipants> getParticipantsByEvent(Events event) {
        return eventParticipantsRepository.findByEvent(event);
    }

    @Override
    public List<EventParticipants> getParticipantsByUser(Users user) {
        return eventParticipantsRepository.findByUser(user);
    }

    @Override
    public Optional<EventParticipants> getParticipantByEventAndUser(Events event, Users user) {
        return eventParticipantsRepository.findByEventAndUser(event, user);
    }

    @Override
    public List<EventParticipants> getParticipantsByEventId(Integer eventId) {
        return eventParticipantsRepository.findByEventId(eventId);
    }

    @Override
    public List<EventParticipants> getParticipantsByUserId(Integer userId) {
        return eventParticipantsRepository.findByUserId(userId);
    }

    @Override
    public List<EventParticipants> getParticipantsByStatus(EventParticipants.RegistrationStatus status) {
        return eventParticipantsRepository.findByStatus(status);
    }

    @Override
    public List<EventParticipants> getPendingRegistrations() {
        return eventParticipantsRepository.findByStatusOrderByRegisteredAtAsc(EventParticipants.RegistrationStatus.PENDING);
    }

    @Override
    public List<EventParticipants> getParticipantsByAttendance(Boolean attended) {
        return eventParticipantsRepository.findByAttended(attended);
    }

    @Override
    public Long getRegisteredParticipantsCount(Integer eventId) {
        return eventParticipantsRepository.countRegisteredParticipantsByEventId(eventId);
    }

    @Override
    public EventParticipants registerParticipant(Integer eventId, Integer userId) {
        Integer resolvedEventId = Objects.requireNonNull(eventId, "eventId must not be null");
        Integer resolvedUserId = Objects.requireNonNull(userId, "userId must not be null");

        Events event = eventsRepository.lockById(resolvedEventId)
                .orElseThrow(() -> new ResourceNotFoundException("Event not found with id: " + resolvedEventId));
        Users user = usersRepository.findById(resolvedUserId)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + resolvedUserId));

        Optional<EventParticipants> existingRegistration = eventParticipantsRepository.findByEventAndUser(event, user);
        if (existingRegistration.isPresent()) {
            throw new IllegalStateException("User already registered for this event");
        }

        checkAvailability(event);
        EventParticipants participant = new EventParticipants(event, user);
        participant.setStatus(EventParticipants.RegistrationStatus.PENDING);
        participant.setApprovedAt(null);
        participant.setAttended(false);
        return eventParticipantsRepository.save(participant);
    }

    @Override
    public EventParticipants approveRegistration(Integer id) {
        return decide(id, EventParticipants.RegistrationStatus.APPROVED);
    }

    @Override
    public EventParticipants rejectRegistration(Integer id) {
        return decide(id, EventParticipants.RegistrationStatus.REJECTED);
    }

    private void checkAvailability(Events event) {
        if (event.getStatus() == Events.EventStatus.CANCELLED || event.getStatus() == Events.EventStatus.COMPLETED
                || event.getEventDate() == null || !event.getEventDate().isAfter(LocalDateTime.now())) {
            throw new IllegalStateException("Registration has closed for this event");
        }
        Integer capacity = event.getMaxParticipants();
        if (capacity != null && eventParticipantsRepository.countRegisteredParticipantsByEventId(event.getEventId()) >= capacity) {
            throw new IllegalStateException("This event has reached capacity");
        }
    }

    private EventParticipants decide(Integer id, EventParticipants.RegistrationStatus decision) {
        EventParticipants registration = eventParticipantsRepository.lockById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Registration not found"));
        if (registration.getStatus() != EventParticipants.RegistrationStatus.PENDING) {
            throw new IllegalStateException("This application was already reviewed. Refresh the list.");
        }
        if (decision == EventParticipants.RegistrationStatus.APPROVED) {
            // Serialize approvals for different applications competing for the last seat.
            Events event = eventsRepository.lockById(registration.getEvent().getEventId())
                    .orElseThrow(() -> new ResourceNotFoundException("Event not found"));
            checkAvailability(event);
            registration.setApprovedAt(LocalDateTime.now());
        }
        registration.setStatus(decision);
        return registration;
    }

    @Override
    public EventParticipants saveParticipant(EventParticipants participant) {
        if (participant.getEvent() == null || participant.getEvent().getEventId() == null
                || participant.getUser() == null || participant.getUser().getUserId() == null) {
            throw new IllegalArgumentException("An event and student are required");
        }
        return registerParticipant(participant.getEvent().getEventId(), participant.getUser().getUserId());
    }

    @Override
    public void deleteParticipant(Integer id) {
        eventParticipantsRepository.deleteById(Objects.requireNonNull(id, "id must not be null"));
    }

    @Override
    public EventParticipants updateParticipant(Integer id, EventParticipants participantDetails) {
        EventParticipants row = eventParticipantsRepository.lockById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Registration not found"));
        var status = participantDetails.getStatus();
        if (status != null && status != row.getStatus()) {
            if (status == EventParticipants.RegistrationStatus.PENDING) {
                throw new IllegalStateException("Cannot reopen a reviewed application");
            }
            row = decide(id, status);
        }
        if (participantDetails.getAttended() != null) {
            if (participantDetails.getAttended() && row.getStatus() != EventParticipants.RegistrationStatus.APPROVED) {
                throw new IllegalStateException("Attendance requires an approved registration");
            }
            row.setAttended(participantDetails.getAttended());
        }
        return row;
    }
}
