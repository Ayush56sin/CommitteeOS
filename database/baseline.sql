--
-- PostgreSQL database dump
--

-- Dumped from database version 17.5
-- Dumped by pg_dump version 17.5

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: sync_users_identity_from_login(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_users_identity_from_login() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.login_id IS NOT NULL THEN
        SELECT l.email, COALESCE(l.role, 'USER')
        INTO NEW.email, NEW.role
        FROM public.login l
        WHERE l.login_id = NEW.login_id;
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: sync_users_identity_on_login_update(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_users_identity_on_login_update() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE public.users
    SET email = NEW.email,
        role = COALESCE(NEW.role, 'USER')
    WHERE login_id = NEW.login_id;
    RETURN NEW;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: announcements; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.announcements (
    announcement_id integer NOT NULL,
    title text NOT NULL,
    announcement_type character varying(20) DEFAULT 'general'::character varying NOT NULL,
    reference_id integer,
    is_read boolean DEFAULT false NOT NULL,
    is_important boolean DEFAULT false NOT NULL,
    committee_id integer NOT NULL,
    created_by integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_announcements_type CHECK (((announcement_type)::text = ANY ((ARRAY['event'::character varying, 'task'::character varying, 'general'::character varying])::text[])))
);


--
-- Name: announcements_announcement_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.announcements_announcement_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: announcements_announcement_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.announcements_announcement_id_seq OWNED BY public.announcements.announcement_id;


--
-- Name: attendance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.attendance (
    attendance_id integer NOT NULL,
    user_id integer NOT NULL,
    event_id integer NOT NULL,
    status character varying(20) NOT NULL,
    check_in_time timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    check_out_time timestamp without time zone,
    attendance_method character varying(20),
    marked_by integer,
    remarks text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_attendance_method CHECK (((attendance_method)::text = ANY ((ARRAY['QR'::character varying, 'MANUAL'::character varying])::text[]))),
    CONSTRAINT ck_attendance_status CHECK (((status)::text = ANY ((ARRAY['PRESENT'::character varying, 'ABSENT'::character varying, 'LATE'::character varying])::text[])))
);


--
-- Name: attendance_attendance_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.attendance_attendance_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: attendance_attendance_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.attendance_attendance_id_seq OWNED BY public.attendance.attendance_id;


--
-- Name: committee; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.committee (
    committee_id integer NOT NULL,
    committee_name character varying(255) NOT NULL,
    head_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    login_id integer,
    faculty_incharge_name character varying(255),
    faculty_position character varying(255),
    committee_info text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: committee_committee_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.committee_committee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: committee_committee_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.committee_committee_id_seq OWNED BY public.committee.committee_id;


--
-- Name: committee_membership; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.committee_membership (
    membership_id bigint NOT NULL,
    user_id integer NOT NULL,
    committee_id integer NOT NULL,
    status character varying(255) DEFAULT 'PENDING'::character varying NOT NULL,
    applied_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    approved_at timestamp without time zone,
    approved_by integer,
    role_in_committee character varying(50) DEFAULT 'MEMBER'::character varying,
    application_message text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_membership_status CHECK (((status)::text = ANY (ARRAY[('PENDING'::character varying)::text, ('APPROVED'::character varying)::text, ('REJECTED'::character varying)::text])))
);


--
-- Name: committee_membership_membership_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.committee_membership_membership_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: committee_membership_membership_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.committee_membership_membership_id_seq OWNED BY public.committee_membership.membership_id;


--
-- Name: event_category; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_category (
    category_id integer NOT NULL,
    category_name character varying(100) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: event_category_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.event_category_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: event_category_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.event_category_category_id_seq OWNED BY public.event_category.category_id;


--
-- Name: event_feedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_feedback (
    feedback_id integer NOT NULL,
    user_id integer NOT NULL,
    event_id integer NOT NULL,
    rating integer,
    comment text,
    submitted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT event_feedback_rating_check CHECK (((rating >= 1) AND (rating <= 5)))
);


--
-- Name: event_feedback_feedback_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.event_feedback_feedback_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: event_feedback_feedback_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.event_feedback_feedback_id_seq OWNED BY public.event_feedback.feedback_id;


--
-- Name: event_media; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_media (
    media_id integer NOT NULL,
    event_id integer NOT NULL,
    media_type character varying(20) NOT NULL,
    media_url character varying(500) NOT NULL,
    file_size bigint,
    uploaded_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    file_name character varying(255),
    uploaded_by character varying(150),
    CONSTRAINT ck_event_media_type CHECK (((media_type)::text = ANY ((ARRAY['IMAGE'::character varying, 'VIDEO'::character varying, 'DOCUMENT'::character varying, 'AUDIO'::character varying])::text[])))
);


--
-- Name: event_media_media_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.event_media_media_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: event_media_media_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.event_media_media_id_seq OWNED BY public.event_media.media_id;


--
-- Name: event_qr_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_qr_session (
    qr_session_id integer NOT NULL,
    event_id integer NOT NULL,
    qr_token character varying(255) NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    ended_at timestamp without time zone
);


--
-- Name: event_qr_session_qr_session_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.event_qr_session_qr_session_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: event_qr_session_qr_session_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.event_qr_session_qr_session_id_seq OWNED BY public.event_qr_session.qr_session_id;


--
-- Name: event_registrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.event_registrations (
    ep_id integer NOT NULL,
    user_id integer NOT NULL,
    event_id integer NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying NOT NULL,
    registered_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    approved_at timestamp without time zone,
    attended boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_event_registrations_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'APPROVED'::character varying, 'REJECTED'::character varying])::text[])))
);


--
-- Name: event_registrations_ep_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.event_registrations_ep_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: event_registrations_ep_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.event_registrations_ep_id_seq OWNED BY public.event_registrations.ep_id;


--
-- Name: events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.events (
    event_id integer NOT NULL,
    event_name character varying(100) NOT NULL,
    event_date timestamp without time zone,
    venue character varying(200),
    category_id integer,
    committee_id integer NOT NULL,
    description text,
    status character varying(20) DEFAULT 'PLANNED'::character varying,
    max_participants integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_events_status CHECK (((status)::text = ANY ((ARRAY['PLANNED'::character varying, 'ONGOING'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: events_event_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.events_event_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: events_event_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.events_event_id_seq OWNED BY public.events.event_id;


--
-- Name: login; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.login (
    login_id integer NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    role_id integer,
    role character varying(100) DEFAULT 'USER'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: login_login_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.login_login_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: login_login_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.login_login_id_seq OWNED BY public.login.login_id;


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    role_id integer NOT NULL,
    role_name character varying(100) NOT NULL,
    committee_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: roles_role_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.roles_role_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: roles_role_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.roles_role_id_seq OWNED BY public.roles.role_id;


--
-- Name: task; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.task (
    task_id integer NOT NULL,
    committee_id integer NOT NULL,
    assigned_to integer,
    title character varying(100) NOT NULL,
    status character varying(20) DEFAULT 'PENDING'::character varying,
    created_by integer,
    description text,
    priority character varying(20) DEFAULT 'MEDIUM'::character varying,
    start_date timestamp without time zone,
    end_date timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT ck_task_priority CHECK (((priority)::text = ANY ((ARRAY['LOW'::character varying, 'MEDIUM'::character varying, 'HIGH'::character varying, 'URGENT'::character varying])::text[]))),
    CONSTRAINT ck_task_status CHECK (((status)::text = ANY ((ARRAY['PENDING'::character varying, 'IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[])))
);


--
-- Name: task_task_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.task_task_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: task_task_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.task_task_id_seq OWNED BY public.task.task_id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    name character varying(255) NOT NULL,
    email character varying(255),
    role character varying(100) DEFAULT 'USER'::character varying,
    is_onboarded boolean DEFAULT false,
    department character varying(100),
    year character varying(20),
    interests text,
    login_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    account_status character varying(20)
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: announcements announcement_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements ALTER COLUMN announcement_id SET DEFAULT nextval('public.announcements_announcement_id_seq'::regclass);


--
-- Name: attendance attendance_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance ALTER COLUMN attendance_id SET DEFAULT nextval('public.attendance_attendance_id_seq'::regclass);


--
-- Name: committee committee_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee ALTER COLUMN committee_id SET DEFAULT nextval('public.committee_committee_id_seq'::regclass);


--
-- Name: committee_membership membership_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership ALTER COLUMN membership_id SET DEFAULT nextval('public.committee_membership_membership_id_seq'::regclass);


--
-- Name: event_category category_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_category ALTER COLUMN category_id SET DEFAULT nextval('public.event_category_category_id_seq'::regclass);


--
-- Name: event_feedback feedback_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback ALTER COLUMN feedback_id SET DEFAULT nextval('public.event_feedback_feedback_id_seq'::regclass);


--
-- Name: event_media media_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_media ALTER COLUMN media_id SET DEFAULT nextval('public.event_media_media_id_seq'::regclass);


--
-- Name: event_qr_session qr_session_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_qr_session ALTER COLUMN qr_session_id SET DEFAULT nextval('public.event_qr_session_qr_session_id_seq'::regclass);


--
-- Name: event_registrations ep_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_registrations ALTER COLUMN ep_id SET DEFAULT nextval('public.event_registrations_ep_id_seq'::regclass);


--
-- Name: events event_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events ALTER COLUMN event_id SET DEFAULT nextval('public.events_event_id_seq'::regclass);


--
-- Name: login login_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login ALTER COLUMN login_id SET DEFAULT nextval('public.login_login_id_seq'::regclass);


--
-- Name: roles role_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles ALTER COLUMN role_id SET DEFAULT nextval('public.roles_role_id_seq'::regclass);


--
-- Name: task task_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task ALTER COLUMN task_id SET DEFAULT nextval('public.task_task_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: announcements announcements_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT announcements_pkey PRIMARY KEY (announcement_id);


--
-- Name: attendance attendance_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT attendance_pkey PRIMARY KEY (attendance_id);


--
-- Name: committee committee_committee_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_committee_name_key UNIQUE (committee_name);


--
-- Name: committee_membership committee_membership_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT committee_membership_pkey PRIMARY KEY (membership_id);


--
-- Name: committee committee_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT committee_pkey PRIMARY KEY (committee_id);


--
-- Name: event_category event_category_category_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_category
    ADD CONSTRAINT event_category_category_name_key UNIQUE (category_name);


--
-- Name: event_category event_category_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_category
    ADD CONSTRAINT event_category_pkey PRIMARY KEY (category_id);


--
-- Name: event_feedback event_feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback
    ADD CONSTRAINT event_feedback_pkey PRIMARY KEY (feedback_id);


--
-- Name: event_media event_media_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_media
    ADD CONSTRAINT event_media_pkey PRIMARY KEY (media_id);


--
-- Name: event_qr_session event_qr_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_qr_session
    ADD CONSTRAINT event_qr_session_pkey PRIMARY KEY (qr_session_id);


--
-- Name: event_qr_session event_qr_session_qr_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_qr_session
    ADD CONSTRAINT event_qr_session_qr_token_key UNIQUE (qr_token);


--
-- Name: event_registrations event_registrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_registrations
    ADD CONSTRAINT event_registrations_pkey PRIMARY KEY (ep_id);


--
-- Name: events events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (event_id);


--
-- Name: login login_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login
    ADD CONSTRAINT login_email_key UNIQUE (email);


--
-- Name: login login_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login
    ADD CONSTRAINT login_pkey PRIMARY KEY (login_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (role_id);


--
-- Name: roles roles_role_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_role_name_key UNIQUE (role_name);


--
-- Name: task task_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT task_pkey PRIMARY KEY (task_id);


--
-- Name: event_feedback uk_event_feedback_event_user; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback
    ADD CONSTRAINT uk_event_feedback_event_user UNIQUE (event_id, user_id);


--
-- Name: committee_membership ukki8b30u3ss1cw6rom3iuxyjgk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT ukki8b30u3ss1cw6rom3iuxyjgk UNIQUE (user_id, committee_id);


--
-- Name: committee uq_committee_name; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT uq_committee_name UNIQUE (committee_name);


--
-- Name: event_feedback uq_event_feedback; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback
    ADD CONSTRAINT uq_event_feedback UNIQUE (user_id, event_id);


--
-- Name: event_registrations uq_event_registrations; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_registrations
    ADD CONSTRAINT uq_event_registrations UNIQUE (user_id, event_id);


--
-- Name: committee_membership uq_membership_user_committee; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT uq_membership_user_committee UNIQUE (user_id, committee_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_login_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_login_id_key UNIQUE (login_id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: idx_announcements_committee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_announcements_committee_id ON public.announcements USING btree (committee_id);


--
-- Name: idx_announcements_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_announcements_created_by ON public.announcements USING btree (created_by);


--
-- Name: idx_attendance_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_attendance_event_id ON public.attendance USING btree (event_id);


--
-- Name: idx_attendance_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_attendance_user_id ON public.attendance USING btree (user_id);


--
-- Name: idx_committee_head_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_committee_head_id ON public.committee USING btree (head_id);


--
-- Name: idx_committee_login_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_committee_login_id ON public.committee USING btree (login_id);


--
-- Name: idx_event_feedback_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_feedback_event_id ON public.event_feedback USING btree (event_id);


--
-- Name: idx_event_media_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_media_event_id ON public.event_media USING btree (event_id);


--
-- Name: idx_event_qr_session_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_qr_session_event_id ON public.event_qr_session USING btree (event_id);


--
-- Name: idx_event_qr_session_expires_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_qr_session_expires_at ON public.event_qr_session USING btree (expires_at);


--
-- Name: idx_event_registrations_event_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_registrations_event_id ON public.event_registrations USING btree (event_id);


--
-- Name: idx_event_registrations_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_registrations_status ON public.event_registrations USING btree (status);


--
-- Name: idx_event_registrations_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_event_registrations_user_id ON public.event_registrations USING btree (user_id);


--
-- Name: idx_events_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_events_category_id ON public.events USING btree (category_id);


--
-- Name: idx_events_committee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_events_committee_id ON public.events USING btree (committee_id);


--
-- Name: idx_login_role_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_login_role_id ON public.login USING btree (role_id);


--
-- Name: idx_task_assigned_to; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_assigned_to ON public.task USING btree (assigned_to);


--
-- Name: idx_task_committee_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_task_committee_id ON public.task USING btree (committee_id);


--
-- Name: idx_users_login_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_login_id ON public.users USING btree (login_id);


--
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role ON public.users USING btree (role);


--
-- Name: uq_login_single_admin_role; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_login_single_admin_role ON public.login USING btree (lower(TRIM(BOTH FROM role))) WHERE (lower(TRIM(BOTH FROM role)) = 'admin'::text);


--
-- Name: announcements update_announcements_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_announcements_updated_at BEFORE UPDATE ON public.announcements FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: attendance update_attendance_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_attendance_updated_at BEFORE UPDATE ON public.attendance FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: committee update_committee_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_committee_updated_at BEFORE UPDATE ON public.committee FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: event_category update_event_category_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_event_category_updated_at BEFORE UPDATE ON public.event_category FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: event_feedback update_event_feedback_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_event_feedback_updated_at BEFORE UPDATE ON public.event_feedback FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: event_media update_event_media_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_event_media_updated_at BEFORE UPDATE ON public.event_media FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: event_registrations update_event_registrations_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_event_registrations_updated_at BEFORE UPDATE ON public.event_registrations FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: events update_events_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_events_updated_at BEFORE UPDATE ON public.events FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: login update_login_identity_into_users; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_login_identity_into_users AFTER UPDATE OF email, role ON public.login FOR EACH ROW EXECUTE FUNCTION public.sync_users_identity_on_login_update();


--
-- Name: login update_login_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_login_updated_at BEFORE UPDATE ON public.login FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: roles update_roles_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_roles_updated_at BEFORE UPDATE ON public.roles FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: task update_task_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_task_updated_at BEFORE UPDATE ON public.task FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: users update_users_identity_from_login; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_users_identity_from_login BEFORE INSERT OR UPDATE OF login_id ON public.users FOR EACH ROW EXECUTE FUNCTION public.sync_users_identity_from_login();


--
-- Name: users update_users_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: announcements fk_announcements_committee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT fk_announcements_committee FOREIGN KEY (committee_id) REFERENCES public.committee(committee_id) ON DELETE CASCADE;


--
-- Name: announcements fk_announcements_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.announcements
    ADD CONSTRAINT fk_announcements_created_by FOREIGN KEY (created_by) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: attendance fk_attendance_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT fk_attendance_event FOREIGN KEY (event_id) REFERENCES public.events(event_id) ON DELETE CASCADE;


--
-- Name: attendance fk_attendance_marked_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT fk_attendance_marked_by FOREIGN KEY (marked_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: attendance fk_attendance_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.attendance
    ADD CONSTRAINT fk_attendance_user FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: committee fk_committee_head; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT fk_committee_head FOREIGN KEY (head_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: committee fk_committee_login; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee
    ADD CONSTRAINT fk_committee_login FOREIGN KEY (login_id) REFERENCES public.login(login_id) ON DELETE SET NULL;


--
-- Name: event_feedback fk_event_feedback_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback
    ADD CONSTRAINT fk_event_feedback_event FOREIGN KEY (event_id) REFERENCES public.events(event_id) ON DELETE CASCADE;


--
-- Name: event_feedback fk_event_feedback_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_feedback
    ADD CONSTRAINT fk_event_feedback_user FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: event_media fk_event_media_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_media
    ADD CONSTRAINT fk_event_media_event FOREIGN KEY (event_id) REFERENCES public.events(event_id) ON DELETE CASCADE;


--
-- Name: event_qr_session fk_event_qr_session_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_qr_session
    ADD CONSTRAINT fk_event_qr_session_event FOREIGN KEY (event_id) REFERENCES public.events(event_id) ON DELETE CASCADE;


--
-- Name: event_registrations fk_event_registrations_event; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_registrations
    ADD CONSTRAINT fk_event_registrations_event FOREIGN KEY (event_id) REFERENCES public.events(event_id) ON DELETE CASCADE;


--
-- Name: event_registrations fk_event_registrations_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.event_registrations
    ADD CONSTRAINT fk_event_registrations_user FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: events fk_events_category; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT fk_events_category FOREIGN KEY (category_id) REFERENCES public.event_category(category_id) ON DELETE SET NULL;


--
-- Name: events fk_events_committee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT fk_events_committee FOREIGN KEY (committee_id) REFERENCES public.committee(committee_id) ON DELETE CASCADE;


--
-- Name: login fk_login_role; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.login
    ADD CONSTRAINT fk_login_role FOREIGN KEY (role_id) REFERENCES public.roles(role_id) ON DELETE SET NULL;


--
-- Name: committee_membership fk_membership_approved_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT fk_membership_approved_by FOREIGN KEY (approved_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: committee_membership fk_membership_committee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT fk_membership_committee FOREIGN KEY (committee_id) REFERENCES public.committee(committee_id) ON DELETE CASCADE;


--
-- Name: committee_membership fk_membership_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.committee_membership
    ADD CONSTRAINT fk_membership_user FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: roles fk_roles_committee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT fk_roles_committee FOREIGN KEY (committee_id) REFERENCES public.committee(committee_id) ON DELETE SET NULL;


--
-- Name: task fk_task_assigned_to; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fk_task_assigned_to FOREIGN KEY (assigned_to) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: task fk_task_committee; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fk_task_committee FOREIGN KEY (committee_id) REFERENCES public.committee(committee_id) ON DELETE CASCADE;


--
-- Name: task fk_task_created_by; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.task
    ADD CONSTRAINT fk_task_created_by FOREIGN KEY (created_by) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: users fk_users_login; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_login FOREIGN KEY (login_id) REFERENCES public.login(login_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

INSERT INTO public.roles (role_name) VALUES ('ADMIN'), ('FACULTY'), ('STUDENT');
