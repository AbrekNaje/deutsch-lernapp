-- Foto servisi tabloları (idempotent). DBeaver: Auto-commit açık olmalı.
IF OBJECT_ID('dbo.FotoUsers') IS NULL
CREATE TABLE dbo.FotoUsers(
  Id INT IDENTITY PRIMARY KEY,
  Email NVARCHAR(200) NOT NULL,
  Ad NVARCHAR(100) NOT NULL,
  PassHash VARCHAR(200) NOT NULL,
  Durum VARCHAR(12) NOT NULL DEFAULT 'bekliyor',   -- bekliyor | onayli | kapali
  IsAdmin BIT NOT NULL DEFAULT 0,
  PersonId VARCHAR(40) NULL,                       -- Immich person (kendisi)
  AlbumId VARCHAR(40) NULL,                        -- Immich yükleme albümü
  Olusturma DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='UX_FotoUsers_Email')
  CREATE UNIQUE INDEX UX_FotoUsers_Email ON dbo.FotoUsers(Email);

IF OBJECT_ID('dbo.FotoInvites') IS NULL
CREATE TABLE dbo.FotoInvites(
  Id INT IDENTITY PRIMARY KEY,
  TokenHash CHAR(64) NOT NULL UNIQUE,
  Not_ NVARCHAR(200) NULL,
  Bitis DATETIME2 NOT NULL,
  KullananId INT NULL,
  Olusturma DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

IF OBJECT_ID('dbo.FotoRules') IS NULL
CREATE TABLE dbo.FotoRules(
  Id INT IDENTITY PRIMARY KEY,
  UserId INT NOT NULL REFERENCES dbo.FotoUsers(Id),
  Etiket NVARCHAR(200) NULL,
  PersonIds VARCHAR(1000) NOT NULL,                -- virgülle ayrık Immich person id; hepsi aynı fotoğrafta olmalı
  Olusturma DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

IF OBJECT_ID('dbo.FotoUploads') IS NULL
CREATE TABLE dbo.FotoUploads(
  Id INT IDENTITY PRIMARY KEY,
  UserId INT NOT NULL REFERENCES dbo.FotoUsers(Id),
  AssetId VARCHAR(40) NOT NULL,
  Zaman DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_FotoUploads_User')
  CREATE INDEX IX_FotoUploads_User ON dbo.FotoUploads(UserId, AssetId);

-- v2: gelişmiş kurallar (idempotent)
IF COL_LENGTH('dbo.FotoRules','AnyIds') IS NULL ALTER TABLE dbo.FotoRules ADD AnyIds VARCHAR(1000) NULL;
IF COL_LENGTH('dbo.FotoRules','NoneIds') IS NULL ALTER TABLE dbo.FotoRules ADD NoneIds VARCHAR(1000) NULL;

-- v3: erişim kaydı (kim hangi resme baktı / indirdi)
IF OBJECT_ID('dbo.FotoLog') IS NULL
CREATE TABLE dbo.FotoLog(
  Id BIGINT IDENTITY PRIMARY KEY,
  Zaman DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  UserId INT NULL,
  Olay VARCHAR(30) NOT NULL,      -- giris, giris_hata, kayit, bak, indir, yukle, toplu_uyari, admin
  AssetId VARCHAR(40) NULL,
  Detay NVARCHAR(300) NULL,
  Ip VARCHAR(64) NULL
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_FotoLog_Zaman') CREATE INDEX IX_FotoLog_Zaman ON dbo.FotoLog(Zaman);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_FotoLog_Asset') CREATE INDEX IX_FotoLog_Asset ON dbo.FotoLog(AssetId, Zaman);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_FotoLog_User') CREATE INDEX IX_FotoLog_User ON dbo.FotoLog(UserId, Zaman);

-- v4: yorumlar
IF OBJECT_ID('dbo.FotoComments') IS NULL
CREATE TABLE dbo.FotoComments(
  Id INT IDENTITY PRIMARY KEY,
  AssetId VARCHAR(40) NOT NULL,
  UserId INT NOT NULL REFERENCES dbo.FotoUsers(Id),
  Metin NVARCHAR(1000) NOT NULL,
  Zaman DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
  Duzenlendi DATETIME2 NULL
);
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='IX_FotoComments_Asset') CREATE INDEX IX_FotoComments_Asset ON dbo.FotoComments(AssetId, Zaman);
