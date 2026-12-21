package com.example;

import com.example.Service.EventParticipantsService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;

import java.util.UUID;
import java.util.concurrent.*;
import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
class EventCapacityTest {
    @Autowired JdbcTemplate sql;
    @Autowired EventParticipantsService service;

    @Test
    void twoApprovalsShareOneSeat() throws Exception {
        String prefix = UUID.randomUUID().toString();
        int group = sql.queryForObject("insert into committee(committee_name) values (?) returning committee_id", Integer.class, prefix);
        try {
            int event = sql.queryForObject("insert into events(event_name,event_date,committee_id,max_participants) values ('Workshop',now()+interval '3 days',?,1) returning event_id", Integer.class, group);
            int[] ids = new int[2];
            for (int i=0; i<2; i++) {
                int login = sql.queryForObject("insert into login(email,password,role) values (?, 'disabled-test-only','STUDENT') returning login_id", Integer.class, prefix+i+"@example.test");
                int user = sql.queryForObject("insert into users(name,login_id) values ('Test',?) returning user_id", Integer.class,login);
                ids[i] = service.registerParticipant(event,user).getParticipantId();
            }
            var gate = new CyclicBarrier(2);
            try (var pool = Executors.newFixedThreadPool(2)) {
                var first = pool.submit(() -> approve(ids[0],gate));
                var second = pool.submit(() -> approve(ids[1],gate));
                assertNotEquals(first.get(20,TimeUnit.SECONDS),second.get(20,TimeUnit.SECONDS));
            }
            assertEquals(1L,service.getRegisteredParticipantsCount(event));
            sql.update("update events set status='CANCELLED' where event_id=?",event);
            Integer pending = sql.queryForObject("select ep_id from event_registrations where event_id=? and status='PENDING'",Integer.class,event);
            assertThrows(IllegalStateException.class, () -> service.approveRegistration(pending));
        } finally {
            sql.update("delete from event_registrations where event_id in (select event_id from events where committee_id=?)",group);
            sql.update("delete from events where committee_id=?",group);
            sql.update("delete from committee where committee_id=?",group);
            sql.update("delete from users where login_id in (select login_id from login where email like ?)",prefix+"%@example.test");
            sql.update("delete from login where email like ?",prefix+"%@example.test");
        }
    }

    private boolean approve(int id, CyclicBarrier gate) throws Exception {
        gate.await(5,TimeUnit.SECONDS);
        try {
            service.approveRegistration(id);
            return true;
        } catch (IllegalStateException full) {
            assertTrue(full.getMessage().contains("capacity"));
            return false;
        }
    }
}
