--
-- PostgreSQL database dump
--

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-06 19:01:47

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- TOC entry 5 (class 2615 OID 2200)
-- Name: public; Type: SCHEMA; Schema: -; Owner: -
--

-- *not* creating schema, since initdb creates it


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 225 (class 1259 OID 17043)
-- Name: admin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.admin (
    id_pengelola integer NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL
);


--
-- TOC entry 237 (class 1259 OID 17198)
-- Name: detail_pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.detail_pesanan (
    id_pesanan integer NOT NULL,
    id_menu integer NOT NULL,
    jumlah_porsi integer NOT NULL,
    harga_satuan_historis numeric(12,2) NOT NULL,
    subtotal numeric(14,2) NOT NULL,
    CONSTRAINT chk_detail_harga CHECK ((harga_satuan_historis >= (0)::numeric)),
    CONSTRAINT chk_detail_porsi CHECK ((jumlah_porsi > 0)),
    CONSTRAINT chk_detail_subtotal CHECK ((subtotal >= (0)::numeric))
);


--
-- TOC entry 232 (class 1259 OID 17124)
-- Name: komposisi_paket; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.komposisi_paket (
    id_paket integer NOT NULL,
    id_menu_satuan integer NOT NULL,
    jumlah_item integer DEFAULT 1 NOT NULL,
    CONSTRAINT chk_komposisi_jumlah CHECK ((jumlah_item > 0))
);


--
-- TOC entry 227 (class 1259 OID 17070)
-- Name: kurir; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kurir (
    id_pengelola integer NOT NULL,
    no_sim character varying(20) NOT NULL,
    jenis_kendaraan character varying(50) NOT NULL
);


--
-- TOC entry 229 (class 1259 OID 17086)
-- Name: menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.menu (
    id_menu integer NOT NULL,
    nama_menu character varying(100) NOT NULL,
    kategori character varying(30) NOT NULL,
    deskripsi text,
    CONSTRAINT chk_menu_kategori CHECK (((kategori)::text = ANY ((ARRAY['Menu Satuan'::character varying, 'Paket Catering'::character varying])::text[])))
);


--
-- TOC entry 228 (class 1259 OID 17085)
-- Name: menu_id_menu_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.menu_id_menu_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5211 (class 0 OID 0)
-- Dependencies: 228
-- Name: menu_id_menu_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.menu_id_menu_seq OWNED BY public.menu.id_menu;


--
-- TOC entry 230 (class 1259 OID 17098)
-- Name: menu_satuan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.menu_satuan (
    id_menu integer NOT NULL,
    porsi_standar character varying(50) NOT NULL
);


--
-- TOC entry 231 (class 1259 OID 17110)
-- Name: paket_catering; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paket_catering (
    id_menu integer NOT NULL,
    jumlah_minimal_order integer DEFAULT 1 NOT NULL,
    CONSTRAINT chk_paket_minimal CHECK ((jumlah_minimal_order >= 1))
);


--
-- TOC entry 220 (class 1259 OID 16984)
-- Name: pelanggan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pelanggan (
    id_pelanggan integer NOT NULL,
    nama_pelanggan character varying(100) NOT NULL,
    no_telepon character varying(15) NOT NULL,
    alamat text NOT NULL
);


--
-- TOC entry 219 (class 1259 OID 16983)
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pelanggan_id_pelanggan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5212 (class 0 OID 0)
-- Dependencies: 219
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pelanggan_id_pelanggan_seq OWNED BY public.pelanggan.id_pelanggan;


--
-- TOC entry 222 (class 1259 OID 17010)
-- Name: pelanggan_instansi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pelanggan_instansi (
    id_pelanggan integer NOT NULL,
    nama_instansi character varying(100) NOT NULL,
    npwp character varying(20) NOT NULL,
    nama_kontak_person character varying(100) NOT NULL
);


--
-- TOC entry 221 (class 1259 OID 16996)
-- Name: pelanggan_perorangan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pelanggan_perorangan (
    id_pelanggan integer NOT NULL,
    nik character(16) NOT NULL
);


--
-- TOC entry 239 (class 1259 OID 17222)
-- Name: pembayaran; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pembayaran (
    id_pembayaran integer NOT NULL,
    id_pesanan integer NOT NULL,
    tgl_pembayaran timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    jenis_pembayaran character varying(20) NOT NULL,
    jumlah_bayar numeric(12,2) NOT NULL,
    metode_pembayaran character varying(30) NOT NULL,
    status_verifikasi character varying(25) DEFAULT 'Menunggu Verifikasi'::character varying NOT NULL,
    CONSTRAINT chk_pembayaran_jenis CHECK (((jenis_pembayaran)::text = ANY ((ARRAY['DP'::character varying, 'Pelunasan'::character varying])::text[]))),
    CONSTRAINT chk_pembayaran_jumlah CHECK ((jumlah_bayar > (0)::numeric)),
    CONSTRAINT chk_pembayaran_metode CHECK (((metode_pembayaran)::text = ANY ((ARRAY['Transfer Bank'::character varying, 'Tunai'::character varying, 'QRIS'::character varying, 'E-Wallet'::character varying])::text[]))),
    CONSTRAINT chk_pembayaran_verifikasi CHECK (((status_verifikasi)::text = ANY ((ARRAY['Menunggu Verifikasi'::character varying, 'Terverifikasi'::character varying, 'Ditolak'::character varying])::text[])))
);


--
-- TOC entry 238 (class 1259 OID 17221)
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pembayaran_id_pembayaran_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5213 (class 0 OID 0)
-- Dependencies: 238
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pembayaran_id_pembayaran_seq OWNED BY public.pembayaran.id_pembayaran;


--
-- TOC entry 224 (class 1259 OID 17027)
-- Name: pengelola; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengelola (
    id_pengelola integer NOT NULL,
    nama_pengelola character varying(100) NOT NULL,
    no_telepon character varying(15) NOT NULL,
    peran character varying(20) NOT NULL,
    id_supervisor integer,
    CONSTRAINT chk_pengelola_peran CHECK (((peran)::text = ANY ((ARRAY['Admin'::character varying, 'Tim Dapur'::character varying, 'Kurir'::character varying, 'Koordinator'::character varying])::text[])))
);


--
-- TOC entry 223 (class 1259 OID 17026)
-- Name: pengelola_id_pengelola_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pengelola_id_pengelola_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5214 (class 0 OID 0)
-- Dependencies: 223
-- Name: pengelola_id_pengelola_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pengelola_id_pengelola_seq OWNED BY public.pengelola.id_pengelola;


--
-- TOC entry 241 (class 1259 OID 17247)
-- Name: pengeluaran_operasional; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengeluaran_operasional (
    id_pengeluaran integer NOT NULL,
    id_pengelola integer NOT NULL,
    tgl_pengeluaran date DEFAULT CURRENT_DATE NOT NULL,
    kategori_biaya character varying(50) NOT NULL,
    jumlah_biaya numeric(12,2) NOT NULL,
    keterangan text,
    CONSTRAINT chk_pengeluaran_jumlah CHECK ((jumlah_biaya > (0)::numeric)),
    CONSTRAINT chk_pengeluaran_kategori CHECK (((kategori_biaya)::text = ANY ((ARRAY['Bahan Baku'::character varying, 'Gas & Listrik'::character varying, 'Kemasan'::character varying, 'Transportasi'::character varying, 'Lainnya'::character varying])::text[])))
);


--
-- TOC entry 240 (class 1259 OID 17246)
-- Name: pengeluaran_operasional_id_pengeluaran_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pengeluaran_operasional_id_pengeluaran_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5215 (class 0 OID 0)
-- Dependencies: 240
-- Name: pengeluaran_operasional_id_pengeluaran_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pengeluaran_operasional_id_pengeluaran_seq OWNED BY public.pengeluaran_operasional.id_pengeluaran;


--
-- TOC entry 234 (class 1259 OID 17145)
-- Name: pengiriman; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengiriman (
    id_pengiriman integer NOT NULL,
    id_kurir integer NOT NULL,
    tgl_pengiriman date NOT NULL,
    waktu_pengiriman time without time zone NOT NULL,
    alamat_pengiriman text NOT NULL,
    label_wadah character varying(100) NOT NULL,
    status_pengiriman character varying(25) DEFAULT 'Dijadwalkan'::character varying NOT NULL,
    CONSTRAINT chk_pengiriman_status CHECK (((status_pengiriman)::text = ANY ((ARRAY['Dijadwalkan'::character varying, 'Dalam Perjalanan'::character varying, 'Terkirim'::character varying, 'Dibatalkan'::character varying])::text[])))
);


--
-- TOC entry 233 (class 1259 OID 17144)
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pengiriman_id_pengiriman_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5216 (class 0 OID 0)
-- Dependencies: 233
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pengiriman_id_pengiriman_seq OWNED BY public.pengiriman.id_pengiriman;


--
-- TOC entry 236 (class 1259 OID 17168)
-- Name: pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pesanan (
    id_pesanan integer NOT NULL,
    id_pelanggan integer NOT NULL,
    id_pengelola integer NOT NULL,
    id_pengiriman integer,
    tgl_pemesanan timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    tgl_acara date NOT NULL,
    catatan_kustomisasi text,
    CONSTRAINT chk_pesanan_tgl_acara CHECK ((tgl_acara >= date(tgl_pemesanan)))
);


--
-- TOC entry 235 (class 1259 OID 17167)
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pesanan_id_pesanan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5217 (class 0 OID 0)
-- Dependencies: 235
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pesanan_id_pesanan_seq OWNED BY public.pesanan.id_pesanan;


--
-- TOC entry 243 (class 1259 OID 17269)
-- Name: riwayat_harga_menu; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.riwayat_harga_menu (
    id_riwayat_harga integer NOT NULL,
    id_menu integer NOT NULL,
    harga_berlaku numeric(12,2) NOT NULL,
    tgl_mulai date DEFAULT CURRENT_DATE NOT NULL,
    tgl_selesai date,
    CONSTRAINT chk_harga_berlaku CHECK ((harga_berlaku >= (0)::numeric)),
    CONSTRAINT chk_harga_periode CHECK (((tgl_selesai IS NULL) OR (tgl_selesai >= tgl_mulai)))
);


--
-- TOC entry 242 (class 1259 OID 17268)
-- Name: riwayat_harga_menu_id_riwayat_harga_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.riwayat_harga_menu_id_riwayat_harga_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5218 (class 0 OID 0)
-- Dependencies: 242
-- Name: riwayat_harga_menu_id_riwayat_harga_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.riwayat_harga_menu_id_riwayat_harga_seq OWNED BY public.riwayat_harga_menu.id_riwayat_harga;


--
-- TOC entry 245 (class 1259 OID 17288)
-- Name: riwayat_status_pesanan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.riwayat_status_pesanan (
    id_riwayat_status integer NOT NULL,
    id_pesanan integer NOT NULL,
    status_pesanan character varying(25) NOT NULL,
    waktu_perubahan timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    catatan_perubahan text,
    CONSTRAINT chk_riwayatstatus_status CHECK (((status_pesanan)::text = ANY ((ARRAY['Pending'::character varying, 'DP Paid'::character varying, 'In Prep'::character varying, 'On Delivery'::character varying, 'Completed'::character varying, 'Cancelled'::character varying])::text[])))
);


--
-- TOC entry 244 (class 1259 OID 17287)
-- Name: riwayat_status_pesanan_id_riwayat_status_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.riwayat_status_pesanan_id_riwayat_status_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5219 (class 0 OID 0)
-- Dependencies: 244
-- Name: riwayat_status_pesanan_id_riwayat_status_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.riwayat_status_pesanan_id_riwayat_status_seq OWNED BY public.riwayat_status_pesanan.id_riwayat_status;


--
-- TOC entry 226 (class 1259 OID 17058)
-- Name: tim_dapur; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tim_dapur (
    id_pengelola integer NOT NULL,
    spesialisasi_masakan character varying(100) NOT NULL
);


--
-- TOC entry 4934 (class 2604 OID 17089)
-- Name: menu id_menu; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu ALTER COLUMN id_menu SET DEFAULT nextval('public.menu_id_menu_seq'::regclass);


--
-- TOC entry 4932 (class 2604 OID 16987)
-- Name: pelanggan id_pelanggan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan ALTER COLUMN id_pelanggan SET DEFAULT nextval('public.pelanggan_id_pelanggan_seq'::regclass);


--
-- TOC entry 4941 (class 2604 OID 17225)
-- Name: pembayaran id_pembayaran; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran ALTER COLUMN id_pembayaran SET DEFAULT nextval('public.pembayaran_id_pembayaran_seq'::regclass);


--
-- TOC entry 4933 (class 2604 OID 17030)
-- Name: pengelola id_pengelola; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengelola ALTER COLUMN id_pengelola SET DEFAULT nextval('public.pengelola_id_pengelola_seq'::regclass);


--
-- TOC entry 4944 (class 2604 OID 17250)
-- Name: pengeluaran_operasional id_pengeluaran; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengeluaran_operasional ALTER COLUMN id_pengeluaran SET DEFAULT nextval('public.pengeluaran_operasional_id_pengeluaran_seq'::regclass);


--
-- TOC entry 4937 (class 2604 OID 17148)
-- Name: pengiriman id_pengiriman; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman ALTER COLUMN id_pengiriman SET DEFAULT nextval('public.pengiriman_id_pengiriman_seq'::regclass);


--
-- TOC entry 4939 (class 2604 OID 17171)
-- Name: pesanan id_pesanan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan ALTER COLUMN id_pesanan SET DEFAULT nextval('public.pesanan_id_pesanan_seq'::regclass);


--
-- TOC entry 4946 (class 2604 OID 17272)
-- Name: riwayat_harga_menu id_riwayat_harga; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_harga_menu ALTER COLUMN id_riwayat_harga SET DEFAULT nextval('public.riwayat_harga_menu_id_riwayat_harga_seq'::regclass);


--
-- TOC entry 4948 (class 2604 OID 17291)
-- Name: riwayat_status_pesanan id_riwayat_status; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_status_pesanan ALTER COLUMN id_riwayat_status SET DEFAULT nextval('public.riwayat_status_pesanan_id_riwayat_status_seq'::regclass);


--
-- TOC entry 5185 (class 0 OID 17043)
-- Dependencies: 225
-- Data for Name: admin; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.admin VALUES (2, 'rizky_admin', '$2b$12$k9Qe1ZxX7mPq3vLw8sYtUeJ5nA2dF6hB0cR4gT1yV3oW9iK7lM5u1');
INSERT INTO public.admin VALUES (3, 'sari_admin', '$2b$12$k9Qe1ZxX7mPq3vLw8sYtUeJ5nA2dF6hB0cR4gT1yV3oW9iK7lM5u2');
INSERT INTO public.admin VALUES (4, 'tono_admin', '$2b$12$k9Qe1ZxX7mPq3vLw8sYtUeJ5nA2dF6hB0cR4gT1yV3oW9iK7lM5u3');
INSERT INTO public.admin VALUES (5, 'maya_admin', '$2b$12$k9Qe1ZxX7mPq3vLw8sYtUeJ5nA2dF6hB0cR4gT1yV3oW9iK7lM5u4');
INSERT INTO public.admin VALUES (6, 'dimas_admin', '$2b$12$k9Qe1ZxX7mPq3vLw8sYtUeJ5nA2dF6hB0cR4gT1yV3oW9iK7lM5u5');


--
-- TOC entry 5197 (class 0 OID 17198)
-- Dependencies: 237
-- Data for Name: detail_pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.detail_pesanan VALUES (1, 6, 50, 35000.00, 1750000.00);
INSERT INTO public.detail_pesanan VALUES (2, 7, 100, 55000.00, 5500000.00);
INSERT INTO public.detail_pesanan VALUES (2, 5, 100, 4000.00, 400000.00);
INSERT INTO public.detail_pesanan VALUES (3, 8, 30, 40000.00, 1200000.00);
INSERT INTO public.detail_pesanan VALUES (4, 6, 200, 35000.00, 7000000.00);
INSERT INTO public.detail_pesanan VALUES (4, 3, 20, 25000.00, 500000.00);
INSERT INTO public.detail_pesanan VALUES (5, 9, 60, 30000.00, 1800000.00);
INSERT INTO public.detail_pesanan VALUES (6, 2, 40, 18000.00, 720000.00);
INSERT INTO public.detail_pesanan VALUES (6, 1, 40, 5000.00, 200000.00);


--
-- TOC entry 5192 (class 0 OID 17124)
-- Dependencies: 232
-- Data for Name: komposisi_paket; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.komposisi_paket VALUES (6, 1, 1);
INSERT INTO public.komposisi_paket VALUES (6, 2, 1);
INSERT INTO public.komposisi_paket VALUES (6, 4, 1);
INSERT INTO public.komposisi_paket VALUES (6, 5, 1);
INSERT INTO public.komposisi_paket VALUES (7, 1, 1);
INSERT INTO public.komposisi_paket VALUES (7, 2, 1);
INSERT INTO public.komposisi_paket VALUES (7, 3, 1);
INSERT INTO public.komposisi_paket VALUES (7, 4, 1);
INSERT INTO public.komposisi_paket VALUES (7, 5, 1);
INSERT INTO public.komposisi_paket VALUES (8, 1, 1);
INSERT INTO public.komposisi_paket VALUES (8, 3, 1);
INSERT INTO public.komposisi_paket VALUES (8, 5, 1);
INSERT INTO public.komposisi_paket VALUES (9, 1, 1);
INSERT INTO public.komposisi_paket VALUES (9, 2, 1);
INSERT INTO public.komposisi_paket VALUES (9, 5, 1);
INSERT INTO public.komposisi_paket VALUES (10, 1, 2);
INSERT INTO public.komposisi_paket VALUES (10, 2, 1);
INSERT INTO public.komposisi_paket VALUES (10, 3, 1);
INSERT INTO public.komposisi_paket VALUES (10, 4, 1);
INSERT INTO public.komposisi_paket VALUES (10, 5, 1);


--
-- TOC entry 5187 (class 0 OID 17070)
-- Dependencies: 227
-- Data for Name: kurir; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.kurir VALUES (12, '910120000101', 'Sepeda Motor');
INSERT INTO public.kurir VALUES (13, '910120000102', 'Mobil Boks');
INSERT INTO public.kurir VALUES (14, '910120000103', 'Sepeda Motor');
INSERT INTO public.kurir VALUES (15, '910120000104', 'Mobil Boks');
INSERT INTO public.kurir VALUES (16, '910120000105', 'Sepeda Motor');


--
-- TOC entry 5189 (class 0 OID 17086)
-- Dependencies: 229
-- Data for Name: menu; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.menu VALUES (1, 'Nasi Putih', 'Menu Satuan', 'Nasi putih pulen');
INSERT INTO public.menu VALUES (2, 'Ayam Bakar Madu', 'Menu Satuan', 'Ayam bakar dengan bumbu madu');
INSERT INTO public.menu VALUES (3, 'Rendang Sapi', 'Menu Satuan', 'Rendang sapi khas Padang');
INSERT INTO public.menu VALUES (4, 'Sayur Asem', 'Menu Satuan', 'Sayur asem segar');
INSERT INTO public.menu VALUES (5, 'Es Teh Manis', 'Menu Satuan', 'Es teh manis dalam gelas');
INSERT INTO public.menu VALUES (6, 'Paket Nasi Box Ayam Bakar', 'Paket Catering', 'Nasi box berisi nasi, ayam bakar, sayur, dan minuman');
INSERT INTO public.menu VALUES (7, 'Paket Prasmanan Nusantara', 'Paket Catering', 'Paket prasmanan lengkap untuk acara besar');
INSERT INTO public.menu VALUES (8, 'Paket Hemat Rendang', 'Paket Catering', 'Paket nasi, rendang, dan minuman');
INSERT INTO public.menu VALUES (9, 'Paket Rapat Siang', 'Paket Catering', 'Paket makan siang untuk rapat kantor');
INSERT INTO public.menu VALUES (10, 'Paket Acara Keluarga', 'Paket Catering', 'Paket lengkap untuk acara keluarga');


--
-- TOC entry 5190 (class 0 OID 17098)
-- Dependencies: 230
-- Data for Name: menu_satuan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.menu_satuan VALUES (1, '1 porsi (150 gram)');
INSERT INTO public.menu_satuan VALUES (2, '1 potong (120 gram)');
INSERT INTO public.menu_satuan VALUES (3, '1 potong (100 gram)');
INSERT INTO public.menu_satuan VALUES (4, '1 mangkuk kecil');
INSERT INTO public.menu_satuan VALUES (5, '1 gelas (250 ml)');


--
-- TOC entry 5191 (class 0 OID 17110)
-- Dependencies: 231
-- Data for Name: paket_catering; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.paket_catering VALUES (6, 20);
INSERT INTO public.paket_catering VALUES (7, 50);
INSERT INTO public.paket_catering VALUES (8, 20);
INSERT INTO public.paket_catering VALUES (9, 25);
INSERT INTO public.paket_catering VALUES (10, 30);


--
-- TOC entry 5180 (class 0 OID 16984)
-- Dependencies: 220
-- Data for Name: pelanggan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pelanggan VALUES (1, 'Budi Santoso', '081234567801', 'Jl. Dramaga Raya No. 12, Bogor');
INSERT INTO public.pelanggan VALUES (2, 'Siti Rahmawati', '081234567802', 'Jl. Pajajaran No. 45, Bogor');
INSERT INTO public.pelanggan VALUES (3, 'Andi Pratama', '081234567803', 'Perumahan Taman Yasmin Blok C-7, Bogor');
INSERT INTO public.pelanggan VALUES (4, 'Nanda Putri', '081234567804', 'Jl. Margonda Raya No. 101, Depok');
INSERT INTO public.pelanggan VALUES (5, 'Fajar Ramadhan', '081234567805', 'Jl. Ahmad Yani No. 9, Bekasi');
INSERT INTO public.pelanggan VALUES (6, 'PT Maju Bersama', '021555010101', 'Jl. Sudirman Kav. 21, Jakarta Selatan');
INSERT INTO public.pelanggan VALUES (7, 'CV Berkah Sejahtera', '0251840202', 'Jl. Raya Tajur No. 88, Bogor');
INSERT INTO public.pelanggan VALUES (8, 'Yayasan Cahaya Ilmu', '0251840303', 'Jl. Raya Dramaga Km. 3, Bogor');
INSERT INTO public.pelanggan VALUES (9, 'PT Nusantara Teknologi', '021555020202', 'Jl. TB Simatupang No. 17, Jakarta Selatan');
INSERT INTO public.pelanggan VALUES (10, 'Koperasi Tani Makmur', '0251840404', 'Jl. Raya Ciawi No. 30, Bogor');


--
-- TOC entry 5182 (class 0 OID 17010)
-- Dependencies: 222
-- Data for Name: pelanggan_instansi; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pelanggan_instansi VALUES (6, 'PT Maju Bersama', '01.234.567.8-001.000', 'Rina Kusuma');
INSERT INTO public.pelanggan_instansi VALUES (7, 'CV Berkah Sejahtera', '02.345.678.9-002.000', 'Hendra Wijaya');
INSERT INTO public.pelanggan_instansi VALUES (8, 'Yayasan Cahaya Ilmu', '03.456.789.0-003.000', 'Ustadz Malik');
INSERT INTO public.pelanggan_instansi VALUES (9, 'PT Nusantara Teknologi', '04.567.890.1-004.000', 'Laras Ayu');
INSERT INTO public.pelanggan_instansi VALUES (10, 'Koperasi Tani Makmur', '05.678.901.2-005.000', 'Pak Darsono');


--
-- TOC entry 5181 (class 0 OID 16996)
-- Dependencies: 221
-- Data for Name: pelanggan_perorangan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pelanggan_perorangan VALUES (1, '3201010101900001');
INSERT INTO public.pelanggan_perorangan VALUES (2, '3201014502920002');
INSERT INTO public.pelanggan_perorangan VALUES (3, '3201011203950003');
INSERT INTO public.pelanggan_perorangan VALUES (4, '3201015506980004');
INSERT INTO public.pelanggan_perorangan VALUES (5, '3201012009970005');


--
-- TOC entry 5199 (class 0 OID 17222)
-- Dependencies: 239
-- Data for Name: pembayaran; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pembayaran VALUES (1, 1, '2026-11-02 10:00:00', 'DP', 875000.00, 'Transfer Bank', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (2, 1, '2026-11-10 09:00:00', 'Pelunasan', 875000.00, 'QRIS', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (3, 2, '2026-11-04 11:15:00', 'DP', 2950000.00, 'Transfer Bank', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (4, 2, '2026-11-14 08:30:00', 'Pelunasan', 2950000.00, 'Transfer Bank', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (5, 3, '2026-11-09 13:40:00', 'DP', 600000.00, 'E-Wallet', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (6, 4, '2026-11-11 09:20:00', 'DP', 3750000.00, 'Transfer Bank', 'Menunggu Verifikasi');
INSERT INTO public.pembayaran VALUES (7, 5, '2026-11-12 11:00:00', 'DP', 900000.00, 'QRIS', 'Terverifikasi');
INSERT INTO public.pembayaran VALUES (8, 6, '2026-11-14 10:05:00', 'DP', 460000.00, 'Tunai', 'Menunggu Verifikasi');
INSERT INTO public.pembayaran VALUES (9, 6, '2026-11-14 15:00:00', 'Pelunasan', 460000.00, 'Transfer Bank', 'Ditolak');


--
-- TOC entry 5184 (class 0 OID 17027)
-- Dependencies: 224
-- Data for Name: pengelola; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pengelola VALUES (1, 'Dewi Anggraini', '081311110001', 'Koordinator', NULL);
INSERT INTO public.pengelola VALUES (2, 'Rizky Maulana', '081311110002', 'Admin', 1);
INSERT INTO public.pengelola VALUES (3, 'Sari Wulandari', '081311110003', 'Admin', 1);
INSERT INTO public.pengelola VALUES (4, 'Tono Hartono', '081311110004', 'Admin', 1);
INSERT INTO public.pengelola VALUES (5, 'Maya Safitri', '081311110005', 'Admin', 1);
INSERT INTO public.pengelola VALUES (6, 'Dimas Aditya', '081311110006', 'Admin', 1);
INSERT INTO public.pengelola VALUES (7, 'Chef Ratna', '081311110007', 'Tim Dapur', 1);
INSERT INTO public.pengelola VALUES (8, 'Chef Joko', '081311110008', 'Tim Dapur', 1);
INSERT INTO public.pengelola VALUES (9, 'Chef Lestari', '081311110009', 'Tim Dapur', 1);
INSERT INTO public.pengelola VALUES (10, 'Chef Wahyu', '081311110010', 'Tim Dapur', 1);
INSERT INTO public.pengelola VALUES (11, 'Chef Anita', '081311110011', 'Tim Dapur', 1);
INSERT INTO public.pengelola VALUES (12, 'Agus Setiawan', '081311110012', 'Kurir', 1);
INSERT INTO public.pengelola VALUES (13, 'Bayu Nugroho', '081311110013', 'Kurir', 1);
INSERT INTO public.pengelola VALUES (14, 'Candra Wijaya', '081311110014', 'Kurir', 1);
INSERT INTO public.pengelola VALUES (15, 'Eko Prasetyo', '081311110015', 'Kurir', 1);
INSERT INTO public.pengelola VALUES (16, 'Fikri Hidayat', '081311110016', 'Kurir', 1);


--
-- TOC entry 5201 (class 0 OID 17247)
-- Dependencies: 241
-- Data for Name: pengeluaran_operasional; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pengeluaran_operasional VALUES (1, 1, '2026-11-02', 'Bahan Baku', 2500000.00, 'Belanja ayam, beras, dan sayuran untuk pesanan awal November');
INSERT INTO public.pengeluaran_operasional VALUES (2, 1, '2026-11-05', 'Gas & Listrik', 450000.00, 'Isi ulang gas LPG dan token listrik dapur');
INSERT INTO public.pengeluaran_operasional VALUES (3, 2, '2026-11-08', 'Kemasan', 600000.00, 'Pembelian nasi box dan plastik kemasan');
INSERT INTO public.pengeluaran_operasional VALUES (4, 1, '2026-11-10', 'Transportasi', 150000.00, 'BBM kendaraan pengantaran');
INSERT INTO public.pengeluaran_operasional VALUES (5, 2, '2026-11-12', 'Lainnya', 200000.00, 'Perawatan peralatan dapur');
INSERT INTO public.pengeluaran_operasional VALUES (6, 3, '2026-11-13', 'Bahan Baku', 1800000.00, 'Belanja daging sapi dan bumbu untuk rendang');


--
-- TOC entry 5194 (class 0 OID 17145)
-- Dependencies: 234
-- Data for Name: pengiriman; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pengiriman VALUES (1, 12, '2026-11-10', '10:00:00', 'Jl. Dramaga Raya No. 12, Bogor', 'BOX-001', 'Terkirim');
INSERT INTO public.pengiriman VALUES (2, 13, '2026-11-14', '09:30:00', 'Jl. Sudirman Kav. 21, Jakarta Selatan', 'BOX-002', 'Terkirim');
INSERT INTO public.pengiriman VALUES (3, 14, '2026-11-20', '11:00:00', 'Jl. Pajajaran No. 45, Bogor', 'BOX-003', 'Dijadwalkan');
INSERT INTO public.pengiriman VALUES (4, 15, '2026-11-25', '08:00:00', 'Jl. Raya Tajur No. 88, Bogor', 'BOX-004', 'Dijadwalkan');
INSERT INTO public.pengiriman VALUES (5, 16, '2026-11-28', '10:30:00', 'Jl. Raya Dramaga Km. 3, Bogor', 'BOX-005', 'Dijadwalkan');


--
-- TOC entry 5196 (class 0 OID 17168)
-- Dependencies: 236
-- Data for Name: pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pesanan VALUES (1, 1, 2, 1, '2026-11-01 09:15:00', '2026-11-10', 'Tidak pedas, tanpa kacang');
INSERT INTO public.pesanan VALUES (2, 6, 2, 2, '2026-11-03 10:30:00', '2026-11-14', 'Label nama instansi pada setiap kemasan');
INSERT INTO public.pesanan VALUES (3, 2, 3, 3, '2026-11-08 14:00:00', '2026-11-20', NULL);
INSERT INTO public.pesanan VALUES (4, 7, 3, 4, '2026-11-10 08:45:00', '2026-11-25', 'Pengiriman sebelum pukul 09.00');
INSERT INTO public.pesanan VALUES (5, 8, 2, 5, '2026-11-12 09:00:00', '2026-11-28', 'Sebagian porsi tanpa sambal');
INSERT INTO public.pesanan VALUES (6, 3, 4, NULL, '2026-11-13 16:20:00', '2026-11-30', 'Jadwal pengiriman menyusul');


--
-- TOC entry 5203 (class 0 OID 17269)
-- Dependencies: 243
-- Data for Name: riwayat_harga_menu; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.riwayat_harga_menu VALUES (1, 1, 5000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (2, 2, 16000.00, '2026-01-01', '2026-08-31');
INSERT INTO public.riwayat_harga_menu VALUES (3, 2, 18000.00, '2026-09-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (4, 3, 25000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (5, 4, 8000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (6, 5, 4000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (7, 6, 32000.00, '2026-01-01', '2026-09-30');
INSERT INTO public.riwayat_harga_menu VALUES (8, 6, 35000.00, '2026-10-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (9, 7, 55000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (10, 8, 40000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (11, 9, 30000.00, '2026-01-01', NULL);
INSERT INTO public.riwayat_harga_menu VALUES (12, 10, 45000.00, '2026-01-01', NULL);


--
-- TOC entry 5205 (class 0 OID 17288)
-- Dependencies: 245
-- Data for Name: riwayat_status_pesanan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.riwayat_status_pesanan VALUES (1, 1, 'Pending', '2026-11-01 09:15:00', 'Pesanan dibuat');
INSERT INTO public.riwayat_status_pesanan VALUES (2, 1, 'DP Paid', '2026-11-02 10:30:00', 'DP 50% terverifikasi');
INSERT INTO public.riwayat_status_pesanan VALUES (3, 1, 'In Prep', '2026-11-09 15:00:00', 'Mulai persiapan bahan');
INSERT INTO public.riwayat_status_pesanan VALUES (4, 1, 'On Delivery', '2026-11-10 09:45:00', 'Kurir berangkat');
INSERT INTO public.riwayat_status_pesanan VALUES (5, 1, 'Completed', '2026-11-10 11:00:00', 'Pesanan diterima pelanggan');
INSERT INTO public.riwayat_status_pesanan VALUES (6, 2, 'Pending', '2026-11-03 10:30:00', 'Pesanan dibuat');
INSERT INTO public.riwayat_status_pesanan VALUES (7, 2, 'DP Paid', '2026-11-04 11:45:00', 'DP 50% terverifikasi');
INSERT INTO public.riwayat_status_pesanan VALUES (8, 2, 'In Prep', '2026-11-13 14:00:00', 'Mulai persiapan bahan');
INSERT INTO public.riwayat_status_pesanan VALUES (9, 2, 'On Delivery', '2026-11-14 09:15:00', 'Kurir berangkat');
INSERT INTO public.riwayat_status_pesanan VALUES (10, 2, 'Completed', '2026-11-14 10:30:00', 'Pesanan diterima pelanggan');
INSERT INTO public.riwayat_status_pesanan VALUES (11, 3, 'Pending', '2026-11-08 14:00:00', 'Pesanan dibuat');
INSERT INTO public.riwayat_status_pesanan VALUES (12, 3, 'DP Paid', '2026-11-09 14:00:00', 'DP terverifikasi');
INSERT INTO public.riwayat_status_pesanan VALUES (13, 4, 'Pending', '2026-11-10 08:45:00', 'Pesanan dibuat');
INSERT INTO public.riwayat_status_pesanan VALUES (14, 5, 'Pending', '2026-11-12 09:00:00', 'Pesanan dibuat');
INSERT INTO public.riwayat_status_pesanan VALUES (15, 5, 'DP Paid', '2026-11-12 11:30:00', 'DP terverifikasi');
INSERT INTO public.riwayat_status_pesanan VALUES (16, 6, 'Pending', '2026-11-13 16:20:00', 'Pesanan dibuat');


--
-- TOC entry 5186 (class 0 OID 17058)
-- Dependencies: 226
-- Data for Name: tim_dapur; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tim_dapur VALUES (7, 'Masakan Nusantara');
INSERT INTO public.tim_dapur VALUES (8, 'Aneka Lauk dan Gorengan');
INSERT INTO public.tim_dapur VALUES (9, 'Masakan Padang');
INSERT INTO public.tim_dapur VALUES (10, 'Olahan Ayam dan Bakaran');
INSERT INTO public.tim_dapur VALUES (11, 'Minuman dan Hidangan Penutup');


--
-- TOC entry 5220 (class 0 OID 0)
-- Dependencies: 228
-- Name: menu_id_menu_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.menu_id_menu_seq', 13, true);


--
-- TOC entry 5221 (class 0 OID 0)
-- Dependencies: 219
-- Name: pelanggan_id_pelanggan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pelanggan_id_pelanggan_seq', 17, true);


--
-- TOC entry 5222 (class 0 OID 0)
-- Dependencies: 238
-- Name: pembayaran_id_pembayaran_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pembayaran_id_pembayaran_seq', 12, true);


--
-- TOC entry 5223 (class 0 OID 0)
-- Dependencies: 223
-- Name: pengelola_id_pengelola_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengelola_id_pengelola_seq', 21, true);


--
-- TOC entry 5224 (class 0 OID 0)
-- Dependencies: 240
-- Name: pengeluaran_operasional_id_pengeluaran_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengeluaran_operasional_id_pengeluaran_seq', 7, true);


--
-- TOC entry 5225 (class 0 OID 0)
-- Dependencies: 233
-- Name: pengiriman_id_pengiriman_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pengiriman_id_pengiriman_seq', 6, true);


--
-- TOC entry 5226 (class 0 OID 0)
-- Dependencies: 235
-- Name: pesanan_id_pesanan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pesanan_id_pesanan_seq', 10, true);


--
-- TOC entry 5227 (class 0 OID 0)
-- Dependencies: 242
-- Name: riwayat_harga_menu_id_riwayat_harga_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.riwayat_harga_menu_id_riwayat_harga_seq', 15, true);


--
-- TOC entry 5228 (class 0 OID 0)
-- Dependencies: 244
-- Name: riwayat_status_pesanan_id_riwayat_status_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.riwayat_status_pesanan_id_riwayat_status_seq', 17, true);


--
-- TOC entry 4981 (class 2606 OID 17050)
-- Name: admin admin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin
    ADD CONSTRAINT admin_pkey PRIMARY KEY (id_pengelola);


--
-- TOC entry 4983 (class 2606 OID 17052)
-- Name: admin admin_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin
    ADD CONSTRAINT admin_username_key UNIQUE (username);


--
-- TOC entry 4987 (class 2606 OID 17079)
-- Name: kurir kurir_no_sim_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kurir
    ADD CONSTRAINT kurir_no_sim_key UNIQUE (no_sim);


--
-- TOC entry 4989 (class 2606 OID 17077)
-- Name: kurir kurir_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kurir
    ADD CONSTRAINT kurir_pkey PRIMARY KEY (id_pengelola);


--
-- TOC entry 4991 (class 2606 OID 17097)
-- Name: menu menu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu
    ADD CONSTRAINT menu_pkey PRIMARY KEY (id_menu);


--
-- TOC entry 4993 (class 2606 OID 17104)
-- Name: menu_satuan menu_satuan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu_satuan
    ADD CONSTRAINT menu_satuan_pkey PRIMARY KEY (id_menu);


--
-- TOC entry 4995 (class 2606 OID 17118)
-- Name: paket_catering paket_catering_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paket_catering
    ADD CONSTRAINT paket_catering_pkey PRIMARY KEY (id_menu);


--
-- TOC entry 4975 (class 2606 OID 17020)
-- Name: pelanggan_instansi pelanggan_instansi_npwp_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_instansi
    ADD CONSTRAINT pelanggan_instansi_npwp_key UNIQUE (npwp);


--
-- TOC entry 4977 (class 2606 OID 17018)
-- Name: pelanggan_instansi pelanggan_instansi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_instansi
    ADD CONSTRAINT pelanggan_instansi_pkey PRIMARY KEY (id_pelanggan);


--
-- TOC entry 4971 (class 2606 OID 17004)
-- Name: pelanggan_perorangan pelanggan_perorangan_nik_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_perorangan
    ADD CONSTRAINT pelanggan_perorangan_nik_key UNIQUE (nik);


--
-- TOC entry 4973 (class 2606 OID 17002)
-- Name: pelanggan_perorangan pelanggan_perorangan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_perorangan
    ADD CONSTRAINT pelanggan_perorangan_pkey PRIMARY KEY (id_pelanggan);


--
-- TOC entry 4969 (class 2606 OID 16995)
-- Name: pelanggan pelanggan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan
    ADD CONSTRAINT pelanggan_pkey PRIMARY KEY (id_pelanggan);


--
-- TOC entry 5005 (class 2606 OID 17240)
-- Name: pembayaran pembayaran_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT pembayaran_pkey PRIMARY KEY (id_pembayaran);


--
-- TOC entry 4979 (class 2606 OID 17037)
-- Name: pengelola pengelola_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengelola
    ADD CONSTRAINT pengelola_pkey PRIMARY KEY (id_pengelola);


--
-- TOC entry 5007 (class 2606 OID 17262)
-- Name: pengeluaran_operasional pengeluaran_operasional_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengeluaran_operasional
    ADD CONSTRAINT pengeluaran_operasional_pkey PRIMARY KEY (id_pengeluaran);


--
-- TOC entry 4999 (class 2606 OID 17161)
-- Name: pengiriman pengiriman_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT pengiriman_pkey PRIMARY KEY (id_pengiriman);


--
-- TOC entry 5001 (class 2606 OID 17182)
-- Name: pesanan pesanan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT pesanan_pkey PRIMARY KEY (id_pesanan);


--
-- TOC entry 5003 (class 2606 OID 17210)
-- Name: detail_pesanan pk_detail_pesanan; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT pk_detail_pesanan PRIMARY KEY (id_pesanan, id_menu);


--
-- TOC entry 4997 (class 2606 OID 17133)
-- Name: komposisi_paket pk_komposisi_paket; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.komposisi_paket
    ADD CONSTRAINT pk_komposisi_paket PRIMARY KEY (id_paket, id_menu_satuan);


--
-- TOC entry 5009 (class 2606 OID 17281)
-- Name: riwayat_harga_menu riwayat_harga_menu_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_harga_menu
    ADD CONSTRAINT riwayat_harga_menu_pkey PRIMARY KEY (id_riwayat_harga);


--
-- TOC entry 5011 (class 2606 OID 17301)
-- Name: riwayat_status_pesanan riwayat_status_pesanan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_status_pesanan
    ADD CONSTRAINT riwayat_status_pesanan_pkey PRIMARY KEY (id_riwayat_status);


--
-- TOC entry 4985 (class 2606 OID 17064)
-- Name: tim_dapur tim_dapur_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tim_dapur
    ADD CONSTRAINT tim_dapur_pkey PRIMARY KEY (id_pengelola);


--
-- TOC entry 5015 (class 2606 OID 17053)
-- Name: admin fk_admin_pengelola; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.admin
    ADD CONSTRAINT fk_admin_pengelola FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5026 (class 2606 OID 17216)
-- Name: detail_pesanan fk_detail_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT fk_detail_menu FOREIGN KEY (id_menu) REFERENCES public.menu(id_menu) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5027 (class 2606 OID 17211)
-- Name: detail_pesanan fk_detail_pesanan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.detail_pesanan
    ADD CONSTRAINT fk_detail_pesanan FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5013 (class 2606 OID 17021)
-- Name: pelanggan_instansi fk_instansi_pelanggan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_instansi
    ADD CONSTRAINT fk_instansi_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5020 (class 2606 OID 17139)
-- Name: komposisi_paket fk_komposisi_menusatuan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.komposisi_paket
    ADD CONSTRAINT fk_komposisi_menusatuan FOREIGN KEY (id_menu_satuan) REFERENCES public.menu_satuan(id_menu) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5021 (class 2606 OID 17134)
-- Name: komposisi_paket fk_komposisi_paket; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.komposisi_paket
    ADD CONSTRAINT fk_komposisi_paket FOREIGN KEY (id_paket) REFERENCES public.paket_catering(id_menu) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5017 (class 2606 OID 17080)
-- Name: kurir fk_kurir_pengelola; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kurir
    ADD CONSTRAINT fk_kurir_pengelola FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5018 (class 2606 OID 17105)
-- Name: menu_satuan fk_menusatuan_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.menu_satuan
    ADD CONSTRAINT fk_menusatuan_menu FOREIGN KEY (id_menu) REFERENCES public.menu(id_menu) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5019 (class 2606 OID 17119)
-- Name: paket_catering fk_paket_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paket_catering
    ADD CONSTRAINT fk_paket_menu FOREIGN KEY (id_menu) REFERENCES public.menu(id_menu) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5028 (class 2606 OID 17241)
-- Name: pembayaran fk_pembayaran_pesanan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pembayaran
    ADD CONSTRAINT fk_pembayaran_pesanan FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5014 (class 2606 OID 17038)
-- Name: pengelola fk_pengelola_supervisor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengelola
    ADD CONSTRAINT fk_pengelola_supervisor FOREIGN KEY (id_supervisor) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5029 (class 2606 OID 17263)
-- Name: pengeluaran_operasional fk_pengeluaran_pengelola; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengeluaran_operasional
    ADD CONSTRAINT fk_pengeluaran_pengelola FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5022 (class 2606 OID 17162)
-- Name: pengiriman fk_pengiriman_kurir; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengiriman
    ADD CONSTRAINT fk_pengiriman_kurir FOREIGN KEY (id_kurir) REFERENCES public.kurir(id_pengelola) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5012 (class 2606 OID 17005)
-- Name: pelanggan_perorangan fk_perorangan_pelanggan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pelanggan_perorangan
    ADD CONSTRAINT fk_perorangan_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5023 (class 2606 OID 17183)
-- Name: pesanan fk_pesanan_pelanggan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan) REFERENCES public.pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5024 (class 2606 OID 17188)
-- Name: pesanan fk_pesanan_pengelola; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT fk_pesanan_pengelola FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- TOC entry 5025 (class 2606 OID 17193)
-- Name: pesanan fk_pesanan_pengiriman; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pesanan
    ADD CONSTRAINT fk_pesanan_pengiriman FOREIGN KEY (id_pengiriman) REFERENCES public.pengiriman(id_pengiriman) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- TOC entry 5030 (class 2606 OID 17282)
-- Name: riwayat_harga_menu fk_riwayatharga_menu; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_harga_menu
    ADD CONSTRAINT fk_riwayatharga_menu FOREIGN KEY (id_menu) REFERENCES public.menu(id_menu) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5031 (class 2606 OID 17302)
-- Name: riwayat_status_pesanan fk_riwayatstatus_pesanan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.riwayat_status_pesanan
    ADD CONSTRAINT fk_riwayatstatus_pesanan FOREIGN KEY (id_pesanan) REFERENCES public.pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- TOC entry 5016 (class 2606 OID 17065)
-- Name: tim_dapur fk_timdapur_pengelola; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tim_dapur
    ADD CONSTRAINT fk_timdapur_pengelola FOREIGN KEY (id_pengelola) REFERENCES public.pengelola(id_pengelola) ON UPDATE CASCADE ON DELETE CASCADE;


-- Completed on 2026-12-06 19:01:49

--
-- PostgreSQL database dump complete
--


