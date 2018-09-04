IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('Type', 'australia','australia','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'australia' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','australia','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'australia' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','オーストラリア','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'オーストラリア' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','호주','ko-KR')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'호주' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','ออสเตรเลีย','th-TH')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'ออสเตรเลีย' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','澳洲','zh-CN')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'澳洲' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'australia' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'australia','澳洲','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'澳洲' Where wType ='TT_LOCATION' AND wCode ='australia' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','Korea','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Korea' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','Korea','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Korea' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','韓国','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'韓国' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','한국','ko-KR')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'한국' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','เกาหลี','th-TH')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'เกาหลี' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','韩国','zh-CN')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'韩国' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'korea' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'korea','韓國','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'韓國' Where wType ='TT_LOCATION' AND wCode ='korea' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','Macau','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Macau' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','Macau','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Macau' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','マカオ','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'マカオ' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','마카오','ko-KR')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'마카오' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','มาเก๊า','th-TH')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'มาเก๊า' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','澳门','zh-CN')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'澳门' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'macau' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'macau','澳門','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'澳門' Where wType ='TT_LOCATION' AND wCode ='macau' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','Manila','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Manila' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','Manila','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Manila' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','Manila','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Manila' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','필리핀','ko-KR')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'필리핀' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','Manila','th-TH')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Manila' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','馬尼拉','zh-CN')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'馬尼拉' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'manila' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'manila','馬尼拉','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'馬尼拉' Where wType ='TT_LOCATION' AND wCode ='manila' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','Philippines','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Philippines' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','Philippines','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Philippines' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','フィリピン','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'フィリピン' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','필리핀','ko-KR')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'필리핀' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','ฟิลิปปินส์','th-TH')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'ฟิลิปปินส์' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'zh-CN' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','菲律宾','zh-CN')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'菲律宾' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'philippines' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'philippines','菲律賓','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'菲律賓' Where wType ='TT_LOCATION' AND wCode ='philippines' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'vietnam' AND mlu.wLang = 'en-GB' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'vietnam','Vietnam','en-GB')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Vietnam' Where wType ='TT_LOCATION' AND wCode ='vietnam' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'vietnam' AND mlu.wLang = 'en-US' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'vietnam','Vietnam','en-US')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Vietnam' Where wType ='TT_LOCATION' AND wCode ='vietnam' AND wLang = 'en-US'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'vietnam' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'vietnam','Vietnam','ja-JP')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'Vietnam' Where wType ='TT_LOCATION' AND wCode ='vietnam' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = 'vietnam' AND mlu.wLang = 'zh-TW' AND mlu.wType = 'TT_LOCATION')
BEGIN

INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_LOCATION', 'vietnam','越南','zh-TW')
END

ELSE BEGIN
UPDATE mLookUpLang SET wTitle = N'越南' Where wType ='TT_LOCATION' AND wCode ='vietnam' AND wLang = 'zh-TW'
END


