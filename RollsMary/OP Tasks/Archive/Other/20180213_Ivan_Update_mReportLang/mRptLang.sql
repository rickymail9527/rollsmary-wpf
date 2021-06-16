IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','GrpChipB',N'存卡', N'Cash deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Cash deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','GrpChipB',N'存卡', N'預金カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'預金カード' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','GrpChipB',N'存卡', N'입금  ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'입금  ' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','GrpChipB',N'存卡', N'การ์ดเงินสด',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'การ์ดเงินสด' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','GrpChipB',N'存卡', N'存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranMDtl')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranMDtl',N'月息存單', N'Monthly Interest Temporary Loans',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Monthly Interest Temporary Loans' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranMDtl' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranMDtl')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranMDtl',N'月息存單', N'月利預金証',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月利預金証' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranMDtl' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranMDtl')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranMDtl',N'月息存單', N'월간 이자 입금증',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'월간 이자 입금증' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranMDtl' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranMDtl')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranMDtl',N'月息存單', N'บิลฝากดอกเบี้ยประจำเดือน',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'บิลฝากดอกเบี้ยประจำเดือน' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranMDtl' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranMDtl')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranMDtl',N'月息存單', N'月息存單',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月息存單' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranMDtl' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranTypeY')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranTypeY',N'食貨存卡', N'食貨存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'食貨存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeY' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranTypeY')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranTypeY',N'食貨存卡', N'食貨存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'食貨存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeY' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranTypeY')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranTypeY',N'食貨存卡', N'食貨存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'食貨存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeY' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranTypeY')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranTypeY',N'食貨存卡', N'食貨存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'食貨存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeY' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranTypeY')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranTypeY',N'食貨存卡', N'食貨存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'食貨存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeY' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranTypeS')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranTypeS',N'股本存卡', N'Capital Deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Capital Deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeS' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranTypeS')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranTypeS',N'股本存卡', N'資本預金カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'資本預金カード' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeS' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranTypeS')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranTypeS',N'股本存卡', N'주식자본금',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'주식자본금' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeS' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranTypeS')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranTypeS',N'股本存卡', N'บัญชีเงินหุ้น',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'บัญชีเงินหุ้น' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeS' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranTypeS')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranTypeS',N'股本存卡', N'股本存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'股本存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeS' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranTypeH')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranTypeH',N'凍結存款單', N'Blocked certificate of deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Blocked certificate of deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeH' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranTypeH')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranTypeH',N'凍結存款單', N'凍結預金証',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結預金証' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeH' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranTypeH')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranTypeH',N'凍結存款單', N'어카운트 동결 확인증',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'어카운트 동결 확인증' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeH' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranTypeH')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranTypeH',N'凍結存款單', N'อายัดเงินฝาก',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'อายัดเงินฝาก' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeH' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranTypeH')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranTypeH',N'凍結存款單', N'冻结存款单',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'冻结存款单' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeH' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranTypeO')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranTypeO',N'營運卡', N'Operation Card',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Operation Card' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeO' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranTypeO')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranTypeO',N'營運卡', N'運営カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'運営カード' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeO' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranTypeO')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranTypeO',N'營運卡', N'더블게임 카드',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'더블게임 카드' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeO' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranTypeO')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranTypeO',N'營運卡', N'บัญชีใต้โต๊ะ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'บัญชีใต้โต๊ะ' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeO' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranTypeO')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranTypeO',N'營運卡', N'營運卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'營運卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeO' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CustChipTranTypeTB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CustChipTranTypeTB',N'電投客人存卡', N'Telebet Customer Deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Telebet Customer Deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'CustChipTranTypeTB' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CustChipTranTypeTB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CustChipTranTypeTB',N'電投客人存卡', N'テレフォンベット預金カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'テレフォンベット預金カード' WHERE wType = 'GLOBAL' AND wFieldName = 'CustChipTranTypeTB' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CustChipTranTypeTB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CustChipTranTypeTB',N'電投客人存卡', N'전화게임 고객 디파짓',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'전화게임 고객 디파짓' WHERE wType = 'GLOBAL' AND wFieldName = 'CustChipTranTypeTB' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CustChipTranTypeTB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CustChipTranTypeTB',N'電投客人存卡', N'บัญชีการฝากเทเลเบ็ท',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'บัญชีการฝากเทเลเบ็ท' WHERE wType = 'GLOBAL' AND wFieldName = 'CustChipTranTypeTB' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CustChipTranTypeTB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CustChipTranTypeTB',N'電投客人存卡', N'電投客人存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'電投客人存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CustChipTranTypeTB' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'GrpChip')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','GrpChip',N'存單', N'Temporary loans',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Temporary loans' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChip' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'GrpChip')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','GrpChip',N'存單', N'預金証',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'預金証' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChip' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'GrpChip')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','GrpChip',N'存單', N'입금 확인증',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'입금 확인증' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChip' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'GrpChip')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','GrpChip',N'存單', N'ใบฝากเงินมาร์กเกอร์ชั่วคราว',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ใบฝากเงินมาร์กเกอร์ชั่วคราว' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChip' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'GrpChip')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','GrpChip',N'存單', N'存单',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存单' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChip' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'CapitalTranTypeG')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','CapitalTranTypeG',N'團M存卡', N'Group Marker Deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Group Marker Deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeG' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'CapitalTranTypeG')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','CapitalTranTypeG',N'團M存卡', N'グループM預金カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'グループM預金カード' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeG' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'CapitalTranTypeG')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','CapitalTranTypeG',N'團M存卡', N'그룹 마커 디파짓',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'그룹 마커 디파짓' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeG' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'CapitalTranTypeG')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','CapitalTranTypeG',N'團M存卡', N'บัญชีกลุ๊ปเครดิตมาร์เกอร์',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'บัญชีกลุ๊ปเครดิตมาร์เกอร์' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeG' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'CapitalTranTypeG')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','CapitalTranTypeG',N'團M存卡', N'團M存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'團M存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'CapitalTranTypeG' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','',N'總表', N'Summary Table',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Summary Table' WHERE wType = 'GLOBAL' AND wFieldName = '' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','',N'總表', N'一覧表',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'一覧表' WHERE wType = 'GLOBAL' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','',N'總表', N'요약표',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'요약표' WHERE wType = 'GLOBAL' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','',N'總表', N'ตารางสรุปผล',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ตารางสรุปผล' WHERE wType = 'GLOBAL' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','',N'總表', N'總表',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'總表' WHERE wType = 'GLOBAL' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtBFTelbPoints')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','txtBFTelbPoints',N'前累電投積分', N'累計テレフォンベットポイント',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'累計テレフォンベットポイント' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtBFTelbPoints' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtBFTelbPoints')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtBFTelbPoints',N'前累電投積分', N'전화게임 누적 콤프',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'전화게임 누적 콤프' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtBFTelbPoints' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtBFTelbPoints')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','txtBFTelbPoints',N'前累電投積分', N'พ้อยสะสมเทเลเบท',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'พ้อยสะสมเทเลเบท' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtBFTelbPoints' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtBFTelbPoints')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','txtBFTelbPoints',N'前累電投積分', N'前累電投積分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'前累電投積分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtBFTelbPoints' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtTotalPoints')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtTotalPoints',N'積分總計', N'콤프 총계',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'콤프 총계' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtTotalPoints' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtAccumulatedAmountOwed')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtAccumulatedAmountOwed',N'前累欠費', N'누적 미상환 소비',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'누적 미상환 소비' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtAccumulatedAmountOwed' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtPointBalance')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtPointBalance',N'積分結餘/(超額)', N'콤프 잔액 (초과액)',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'콤프 잔액 (초과액)' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtPointBalance' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtCurrentBalance')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtCurrentBalance',N'本期結餘/(超額)', N'이번 분기 잔액 (초과액)',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'이번 분기 잔액 (초과액)' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtCurrentBalance' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtRuleOne')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtRuleOne',N'1. 卡消費: 積分需以8折找卡消費。', N'1. 카드 소비 : 콤프는 20% 할인율로 카드 소비를 공제합니다.',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'1. 카드 소비 : 콤프는 20% 할인율로 카드 소비를 공제합니다.' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtRuleOne' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtRuleTwo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtRuleTwo',N'2. 調配佣金: 在消費額大於積分時，以佣金扣減餘下之消費。', N'2. 커미션 배당 : 소비액이 콤프보다 많은 경우, 커미션으로 남은 소비를 공제합니다.',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'2. 커미션 배당 : 소비액이 콤프보다 많은 경우, 커미션으로 남은 소비를 공제합니다.' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtRuleTwo' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtRuleThree')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','txtRuleThree',N'3. 調配積分: 在消費額大於積分時，以其他通用幣值積分扣減餘下之消費。', N'3. 포인트 배당 : 소비액이 콤프보다 많은 경우, 기타 일반 통화 가치 콤프로 남은 소비를 공제합니다.',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'3. 포인트 배당 : 소비액이 콤프보다 많은 경우, 기타 일반 통화 가치 콤프로 남은 소비를 공제합니다.' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = 'txtRuleThree' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','',N'調配佣金', N'マージン配分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'マージン配分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','',N'調配佣金', N'커미션 배당',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'커미션 배당' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','',N'調配佣金', N'การจัดสรรคอมมิชชั่น',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'การจัดสรรคอมมิชชั่น' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','',N'調配佣金', N'調配佣金',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'調配佣金' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','',N'調配積分', N'ポイント配分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ポイント配分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','',N'調配積分', N'콤프 배당',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'콤프 배당' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','',N'調配積分', N'การจัดสรรคะแนนพ้อย',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'การจัดสรรคะแนนพ้อย' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','',N'調配積分', N'調配積分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'調配積分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','',N'積分折現', N'ポイント現金化',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ポイント現金化' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','',N'積分折現', N'포인트 현금 할인',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'포인트 현금 할인' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','',N'積分折現', N'การเปลี่ยนคะแนนพ้อยเป็นเงินสด',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'การเปลี่ยนคะแนนพ้อยเป็นเงินสด' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','',N'積分折現', N'積分折現',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'積分折現' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','',N'已過期月息積分', N'期限切れの月利ポイント',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'期限切れの月利ポイント' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','',N'已過期月息積分', N'만료된 월 이자 콤프',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'만료된 월 이자 콤프' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','',N'已過期月息積分', N'คะแนนพ้อยที่เกิดจากดอกเบี้ยรายเดือนหมดอายุแล้ว',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'คะแนนพ้อยที่เกิดจากดอกเบี้ยรายเดือนหมดอายุแล้ว' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','',N'已過期月息積分', N'已過期月息積分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'已過期月息積分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ja-JP' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ja-JP','',N'已過期電投積分', N'期限切れのテレフォンベットポイント',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'期限切れのテレフォンベットポイント' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'ko-KR' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','ko-KR','',N'已過期電投積分', N'만료된 전화게임 콤프',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'만료된 전화게임 콤프' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'th-TH' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','th-TH','',N'已過期電投積分', N'คะแนนพ้อยที่เกิดจากเทเลเบทหมดอายุแล้ว',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'คะแนนพ้อยที่เกิดจากเทเลเบทหมดอายุแล้ว' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_PointExp' AND rl.wLang = 'zh-CN' AND rl.wFieldName = '')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_PointExp','zh-CN','',N'已過期電投積分', N'已過期電投積分',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'已過期電投積分' WHERE wType = 'AtRptSalaryStatement_PointExp' AND wFieldName = '' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtMthIntRolling')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','ja-JP','txtMthIntRolling',N'月息轉碼', N'月利ローリングチップ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月利ローリングチップ' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntRolling' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtMthIntRolling')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','ko-KR','txtMthIntRolling',N'月息轉碼', N'월이자 롤링',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'월이자 롤링' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntRolling' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtMthIntRolling')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','th-TH','txtMthIntRolling',N'月息轉碼', N'โรลิ่งโดยใช้เงินฝากรายเดือน',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'โรลิ่งโดยใช้เงินฝากรายเดือน' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntRolling' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtMthIntRolling')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','zh-CN','txtMthIntRolling',N'月息轉碼', N'月息轉碼',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月息轉碼' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntRolling' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtMthIntCommission')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','ja-JP','txtMthIntCommission',N'月息佣金', N'月利マージン',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月利マージン' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntCommission' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtMthIntCommission')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','ko-KR','txtMthIntCommission',N'月息佣金', N'월이자 커미션',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'월이자 커미션' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntCommission' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtMthIntCommission')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','th-TH','txtMthIntCommission',N'月息佣金', N'ค่าคอมมิชั่นเงินฝากรายเดือน',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ค่าคอมมิชั่นเงินฝากรายเดือน' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntCommission' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_CommForeign' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtMthIntCommission')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_CommForeign','zh-CN','txtMthIntCommission',N'月息佣金', N'月息佣金',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'月息佣金' WHERE wType = 'AtRptSalaryStatement_CommForeign' AND wFieldName = 'txtMthIntCommission' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','zh-TW','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','en-GB','txtFreezeAmt',N'凍結', N'Frozen',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Frozen' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','zh-CN','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','th-TH','txtFreezeAmt',N'凍結', N'อายัด',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'อายัด' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','ja-JP','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerLstReport' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerLstReport','ko-KR','txtFreezeAmt',N'凍結', N'동결',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'동결' WHERE wType = 'rMarkerLstReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','zh-TW','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','en-GB','txtFreezeAmt',N'凍結', N'Frozen',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Frozen' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','zh-CN','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','th-TH','txtFreezeAmt',N'凍結', N'อายัด',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'อายัด' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ja-JP','txtFreezeAmt',N'凍結', N'凍結',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'凍結' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtFreezeAmt')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ko-KR','txtFreezeAmt',N'凍結', N'동결',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'동결' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeAmt' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','zh-TW','txtUse10KBased',N'銀碼以(萬)為單位', N'銀碼以(萬)為單位',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'銀碼以(萬)為單位' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','en-GB','txtUse10KBased',N'銀碼以(萬)為單位', N'Denomination in 10,000',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Denomination in 10,000' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtUse10KBased',N'銀碼以(萬)為單位', N'銀碼以(萬)為單位',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'銀碼以(萬)為單位' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','th-TH','txtUse10KBased',N'銀碼以(萬)為單位', N'ชิปเงินมีหน่วยเป็น (หมื่น)',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ชิปเงินมีหน่วยเป็น (หมื่น)' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ja-JP','txtUse10KBased',N'銀碼以(萬)為單位', N'金額単位は（万）',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'金額単位は（万）' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtUse10KBased')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ko-KR','txtUse10KBased',N'銀碼以(萬)為單位', N'실버칩의 단위는 (만)입니다.',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'실버칩의 단위는 (만)입니다.' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtUse10KBased' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','zh-TW','txtFreezeOutstanding',N'扣後尚欠', N'扣後尚欠',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'扣後尚欠' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','en-GB','txtFreezeOutstanding',N'扣後尚欠', N'Amount outstanding after deduction',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Amount outstanding after deduction' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','zh-CN','txtFreezeOutstanding',N'扣後尚欠', N'扣後尚欠',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'扣後尚欠' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','th-TH','txtFreezeOutstanding',N'扣後尚欠', N'หักแล้วยังคงค้าง',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'หักแล้วยังคงค้าง' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ja-JP','txtFreezeOutstanding',N'扣後尚欠', N'控除後も不足',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'控除後も不足' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rMarkerReport' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtFreezeOutstanding')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rMarkerReport','ko-KR','txtFreezeOutstanding',N'扣後尚欠', N'공제후 남은 대출액',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'공제후 남은 대출액' WHERE wType = 'rMarkerReport' AND wFieldName = 'txtFreezeOutstanding' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtIOUSource',N'借貸來源', N'IOU Source',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'IOU Source' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtIOUSource',N'借貸來源', N'借貸來源',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸來源' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtIOUSource',N'借貸來源', N'借貸來源',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸來源' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtIOUSource',N'借貸來源', N'แหล่งเงินเครดิต',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'แหล่งเงินเครดิต' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtIOUSource',N'借貸來源', N'貸借元',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'貸借元' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtIOUSource')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtIOUSource',N'借貸來源', N'자금출처',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'자금출처' WHERE wType = 'GLOBAL' AND wFieldName = 'txtIOUSource' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtSubLevelBal',N'下線累計數', N'下線累計數',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'下線累計數' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtSubLevelBal',N'下線累計數', N'Agents Accumulated Amount',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Agents Accumulated Amount' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtSubLevelBal',N'下線累計數', N'下線累計數',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'下線累計數' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtSubLevelBal',N'下線累計數', N'แต้มสะสมหลังออฟไลน์',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'แต้มสะสมหลังออฟไลน์' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtSubLevelBal',N'下線累計數', N'下位累計数',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'下位累計数' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtSubLevelBal')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtSubLevelBal',N'下線累計數', N'하위 누적 금액',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'하위 누적 금액' WHERE wType = 'GLOBAL' AND wFieldName = 'txtSubLevelBal' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','GrpChipB',N'存卡', N'Cash deposit',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Cash deposit' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','GrpChipB',N'存卡', N'預金カード',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'預金カード' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','GrpChipB',N'存卡', N'입금  ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'입금  ' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','GrpChipB',N'存卡', N'การ์ดเงินสด',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'การ์ดเงินสด' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','GrpChipB',N'存卡', N'存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'GrpChipB')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','GrpChipB',N'存卡', N'存卡',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存卡' WHERE wType = 'GLOBAL' AND wFieldName = 'GrpChipB' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtFrom',N'由', N'From',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'From' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtFrom',N'由', N'より',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'より' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtFrom',N'由', N'부터',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'부터' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtFrom',N'由', N'จาก',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'จาก' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtFrom',N'由', N'由',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'由' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtFrom')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtFrom',N'由', N'由',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'由' WHERE wType = 'GLOBAL' AND wFieldName = 'txtFrom' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtTo',N'至', N'To',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'To' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtTo',N'至', N'へ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'へ' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtTo',N'至', N'에서',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'에서' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtTo',N'至', N'ถึง',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ถึง' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtTo',N'至', N'至',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'至' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtTo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtTo',N'至', N'至',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'至' WHERE wType = 'GLOBAL' AND wFieldName = 'txtTo' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtAgent',N'代理', N'代理',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'代理' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtAgent',N'代理', N'代理',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'代理' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtAgent',N'代理', N'에이전트',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'에이전트' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtAgent',N'代理', N'ตัวแทน',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ตัวแทน' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtAgent',N'代理', N'代理',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'代理' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtAgent')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtAgent',N'代理', N'代理',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'代理' WHERE wType = 'GLOBAL' AND wFieldName = 'txtAgent' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtPlace',N'場館', N'venues',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'venues' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtPlace',N'場館', N'ホール',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ホール' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtPlace',N'場館', N'카지노 객장',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'카지노 객장' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtPlace',N'場館', N'คลับ',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'คลับ' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-CN','txtPlace',N'場館', N'場館',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'場館' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtPlace')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtPlace',N'場館', N'場館',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'場館' WHERE wType = 'GLOBAL' AND wFieldName = 'txtPlace' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtIOUNo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ja-JP','txtIOUNo',N'借貸單No', N'貸借書No',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'貸借書No' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUNo' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtIOUNo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ko-KR','txtIOUNo',N'借貸單No', N'대출증 No',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'대출증 No' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUNo' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtIOUNo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','th-TH','txtIOUNo',N'借貸單No', N'เลขที่ใบเงินเครดิต',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'เลขที่ใบเงินเครดิต' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUNo' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtIOUNo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-CN','txtIOUNo',N'借貸單No', N'借貸單No',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單No' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUNo' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtIOUNo')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-TW','txtIOUNo',N'借貸單No', N'借貸單No',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單No' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUNo' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtIOUAgentCode')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ja-JP','txtIOUAgentCode',N'借貸單代理號碼', N'貸借書代理番号',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'貸借書代理番号' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentCode' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtIOUAgentCode')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ko-KR','txtIOUAgentCode',N'借貸單代理號碼', N'대출증 에이전트 번호',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'대출증 에이전트 번호' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentCode' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtIOUAgentCode')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','th-TH','txtIOUAgentCode',N'借貸單代理號碼', N'เลขที่ตัวแทนใบเงินเครดิต',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'เลขที่ตัวแทนใบเงินเครดิต' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentCode' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtIOUAgentCode')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-CN','txtIOUAgentCode',N'借貸單代理號碼', N'借貸單代理號碼',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單代理號碼' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentCode' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtIOUAgentCode')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-TW','txtIOUAgentCode',N'借貸單代理號碼', N'借貸單代理號碼',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單代理號碼' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentCode' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtIOUAgentName')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ja-JP','txtIOUAgentName',N'借貸單代理名稱', N'貸借書代理名称',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'貸借書代理名称' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentName' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtIOUAgentName')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ko-KR','txtIOUAgentName',N'借貸單代理名稱', N'대출증 에이전트 명칭',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'대출증 에이전트 명칭' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentName' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtIOUAgentName')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','th-TH','txtIOUAgentName',N'借貸單代理名稱', N'ชื่อตัวแทนใบเงินเครดิต',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ชื่อตัวแทนใบเงินเครดิต' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentName' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtIOUAgentName')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-CN','txtIOUAgentName',N'借貸單代理名稱', N'借貸單代理名稱',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單代理名稱' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentName' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtIOUAgentName')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-TW','txtIOUAgentName',N'借貸單代理名稱', N'借貸單代理名稱',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'借貸單代理名稱' WHERE wType = 'rChipStore2' AND wFieldName = 'txtIOUAgentName' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','en-GB','txtTitle',N'存碼現況總數表', N'Total Account Balance Form',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Total Account Balance Form' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ja-JP','txtTitle',N'存碼現況總數表', N'残高現況総数表',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'残高現況総数表' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','ko-KR','txtTitle',N'存碼現況總數表', N'입금 현황 총 금액표',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'입금 현황 총 금액표' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','th-TH','txtTitle',N'存碼現況總數表', N'ตารางรวมยอดชิปฝาก',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ตารางรวมยอดชิปฝาก' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-CN','txtTitle',N'存碼現況總數表', N'存碼現況總數表',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存碼現況總數表' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'rChipStore2' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtTitle')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('rChipStore2','zh-TW','txtTitle',N'存碼現況總數表', N'存碼現況總數表',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'存碼現況總數表' WHERE wType = 'rChipStore2' AND wFieldName = 'txtTitle' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','en-GB','txtNormalExpense',N'普通', N'Normal',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'Normal' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','ja-JP','txtNormalExpense',N'普通', N'普通',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'普通' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','ko-KR','txtNormalExpense',N'普通', N'일반',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'일반' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','th-TH','txtNormalExpense',N'普通', N'ทั่วไป',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'ทั่วไป' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'zh-CN' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','zh-CN','txtNormalExpense',N'普通', N'普通',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'普通' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'zh-CN'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'AtRptSalaryStatement_ExpSum' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtNormalExpense')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('AtRptSalaryStatement_ExpSum','zh-TW','txtNormalExpense',N'普通', N'普通',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'普通' WHERE wType = 'AtRptSalaryStatement_ExpSum' AND wFieldName = 'txtNormalExpense' AND wLang = 'zh-TW'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'en-GB' AND rl.wFieldName = 'txtKRW')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','en-GB','txtKRW',N'韓幣', N'WON',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'WON' WHERE wType = 'GLOBAL' AND wFieldName = 'txtKRW' AND wLang = 'en-GB'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ja-JP' AND rl.wFieldName = 'txtKRW')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ja-JP','txtKRW',N'韓幣', N'韓国ワォン',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'韓国ワォン' WHERE wType = 'GLOBAL' AND wFieldName = 'txtKRW' AND wLang = 'ja-JP'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'ko-KR' AND rl.wFieldName = 'txtKRW')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','ko-KR','txtKRW',N'韓幣', N'대한민국 원',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'대한민국 원' WHERE wType = 'GLOBAL' AND wFieldName = 'txtKRW' AND wLang = 'ko-KR'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'th-TH' AND rl.wFieldName = 'txtKRW')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','th-TH','txtKRW',N'韓幣', N'KRW',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'KRW' WHERE wType = 'GLOBAL' AND wFieldName = 'txtKRW' AND wLang = 'th-TH'
END


IF NOT EXISTS( SELECT * FROM dbo.mRptLang rl WHERE rl.wType = 'GLOBAL' AND rl.wLang = 'zh-TW' AND rl.wFieldName = 'txtKRW')
BEGIN
INSERT INTO dbo.mRptLang (wType, wLang, wFieldName, wItemDesc, wValue, wFontName, wFontSize) Values ('GLOBAL','zh-TW','txtKRW',N'韓幣', N'韓幣',N'新細明體', 11)
END
ELSE BEGIN
UPDATE mRptLang Set wValue = N'韓幣' WHERE wType = 'GLOBAL' AND wFieldName = 'txtKRW' AND wLang = 'zh-TW'
END




