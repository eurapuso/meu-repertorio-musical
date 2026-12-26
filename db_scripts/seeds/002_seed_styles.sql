-- SEED: Estilos do Acervo
BEGIN;

INSERT INTO tbl_styles (name_style) VALUES
('Blues'),
('Gospel'),
('Iansa'),
('Iemanja'),
('Jazz'),
('MPB'),
('Oxossi'),
('Oxum'),
('Pagode'),
('R&B'),
('Rap'),
('Rezo'),
('Sertanejo'),
('Soul'),
('Umbanda'),
('boogie'),
('bossa nova'),
('espanhol'),
('folk'),
('forró'),
('hip hop'),
('infantil'),
('ingles'),
('maria'),
('pop'),
('portugues'),
('reggae'),
('rock'),
('romantica'),
('sagrado feminino'),
('samba'),
('soundtrack'),
('trans')
ON CONFLICT (name_style) DO NOTHING;

COMMIT;
