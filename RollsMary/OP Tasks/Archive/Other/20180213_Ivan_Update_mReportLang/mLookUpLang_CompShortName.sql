IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '0' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '0','グループ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'グループ' Where wType ='TT_COMP' AND wCode ='0' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '0' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '0','그룹','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'그룹' Where wType ='TT_COMP' AND wCode ='0' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '0' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '0','กรุ๊ป','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'กรุ๊ป' Where wType ='TT_COMP' AND wCode ='0' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '10' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '10','スターワールド','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'スターワールド' Where wType ='TT_COMP' AND wCode ='10' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '10' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '10','스타 월드','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'스타 월드' Where wType ='TT_COMP' AND wCode ='10' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '10' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '10','Star World','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Star World' Where wType ='TT_COMP' AND wCode ='10' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '15' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '15','ランカイフォン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ランカイフォン' Where wType ='TT_COMP' AND wCode ='15' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '15' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '15','란콰이퐁','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'란콰이퐁' Where wType ='TT_COMP' AND wCode ='15' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '15' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '15','Lan Kwai Fong','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Lan Kwai Fong' Where wType ='TT_COMP' AND wCode ='15' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '16' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '16','MGM1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM1' Where wType ='TT_COMP' AND wCode ='16' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '16' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '16','MGM','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM' Where wType ='TT_COMP' AND wCode ='16' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '16' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '16','MGM1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM1' Where wType ='TT_COMP' AND wCode ='16' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '17' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '17','スターワールド  3/F','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'スターワールド  3/F' Where wType ='TT_COMP' AND wCode ='17' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '17' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '17','스타 월드 3/F','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'스타 월드 3/F' Where wType ='TT_COMP' AND wCode ='17' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '17' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '17','StarWorld 3/F','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'StarWorld 3/F' Where wType ='TT_COMP' AND wCode ='17' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '18' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '18','ウィン 2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ウィン 2' Where wType ='TT_COMP' AND wCode ='18' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '18' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '18','윈 마카오 2','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'윈 마카오 2' Where wType ='TT_COMP' AND wCode ='18' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '18' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '18','永2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'永2' Where wType ='TT_COMP' AND wCode ='18' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '19' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '19','M33','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'M33' Where wType ='TT_COMP' AND wCode ='19' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '19' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '19','MGM33','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM33' Where wType ='TT_COMP' AND wCode ='19' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '19' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '19','M33','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'M33' Where wType ='TT_COMP' AND wCode ='19' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '20' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '20','スターワールド (運営)','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'スターワールド (運営)' Where wType ='TT_COMP' AND wCode ='20' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '20' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '20','스타 월드 (더블게임)','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'스타 월드 (더블게임)' Where wType ='TT_COMP' AND wCode ='20' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '20' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '20','StarWorld (ใต้โต๊ะแชร์โดว)','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'StarWorld (ใต้โต๊ะแชร์โดว)' Where wType ='TT_COMP' AND wCode ='20' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '21' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '21','ギャラクシー 1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ギャラクシー 1' Where wType ='TT_COMP' AND wCode ='21' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '21' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '21','갤럭시 마카오 1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'갤럭시 마카오 1' Where wType ='TT_COMP' AND wCode ='21' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '21' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '21','Galaxy 1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Galaxy 1' Where wType ='TT_COMP' AND wCode ='21' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '22' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '22','メグスター（ウィン）','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'メグスター（ウィン）' Where wType ='TT_COMP' AND wCode ='22' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '22' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '22','윈 멕스타','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'윈 멕스타' Where wType ='TT_COMP' AND wCode ='22' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '22' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '22','Wynn MegStar','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Wynn MegStar' Where wType ='TT_COMP' AND wCode ='22' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '23' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '23','季','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'季' Where wType ='TT_COMP' AND wCode ='23' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '23' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '23','포 시즌스','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'포 시즌스' Where wType ='TT_COMP' AND wCode ='23' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '23' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '23','季','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'季' Where wType ='TT_COMP' AND wCode ='23' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '24' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '24','ギャラクシーカリ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ギャラクシーカリ' Where wType ='TT_COMP' AND wCode ='24' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '24' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '24','갤럭시 칼리 ','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'갤럭시 칼리 ' Where wType ='TT_COMP' AND wCode ='24' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '24' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '24','Galaxy Cali','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Galaxy Cali' Where wType ='TT_COMP' AND wCode ='24' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '25' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '25','ラルク 2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ラルク 2' Where wType ='TT_COMP' AND wCode ='25' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '25' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '25','개선문 2','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'개선문 2' Where wType ='TT_COMP' AND wCode ='25' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '25' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '25','L''Arc 2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'L''Arc 2' Where wType ='TT_COMP' AND wCode ='25' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '26' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '26','ラルク 1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ラルク 1' Where wType ='TT_COMP' AND wCode ='26' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '26' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '26','개선문 1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'개선문 1' Where wType ='TT_COMP' AND wCode ='26' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '26' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '26','L''Arc 1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'L''Arc 1' Where wType ='TT_COMP' AND wCode ='26' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '27' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '27','スタジオ シティ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'スタジオ シティ' Where wType ='TT_COMP' AND wCode ='27' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '27' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '27','시티 오브 드림스30','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'시티 오브 드림스30' Where wType ='TT_COMP' AND wCode ='27' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '27' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '27','Studio City','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Studio City' Where wType ='TT_COMP' AND wCode ='27' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '28' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '28','サンズ コタイ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'サンズ コタイ' Where wType ='TT_COMP' AND wCode ='28' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '28' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '28','샌즈 코타이 센트럴','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'샌즈 코타이 센트럴' Where wType ='TT_COMP' AND wCode ='28' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '28' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '28','Sands Cotai Central','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Sands Cotai Central' Where wType ='TT_COMP' AND wCode ='28' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '29' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '29','ギャラクシー 2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ギャラクシー 2' Where wType ='TT_COMP' AND wCode ='29' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '29' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '29','갤럭시 마카오 2','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'갤럭시 마카오 2' Where wType ='TT_COMP' AND wCode ='29' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '29' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '29','Galaxy 2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Galaxy 2' Where wType ='TT_COMP' AND wCode ='29' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '30' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '30','カガヤン ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'カガヤン ' Where wType ='TT_COMP' AND wCode ='30' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '30' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '30','카가얀','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'카가얀' Where wType ='TT_COMP' AND wCode ='30' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '30' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '30','Cagayan','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Cagayan' Where wType ='TT_COMP' AND wCode ='30' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '31' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '31','クラウン メルボルン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'クラウン メルボルン' Where wType ='TT_COMP' AND wCode ='31' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '31' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '31','멜버른 크라운','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'멜버른 크라운' Where wType ='TT_COMP' AND wCode ='31' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '31' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '31','Crown Melbourne','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Crown Melbourne' Where wType ='TT_COMP' AND wCode ='31' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '32' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '32','クラウン メルボルン HKD','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'クラウン メルボルン HKD' Where wType ='TT_COMP' AND wCode ='32' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '32' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '32','멜버른 크라운HKD','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'멜버른 크라운HKD' Where wType ='TT_COMP' AND wCode ='32' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '32' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '32','Crown Melbourne HKD','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Crown Melbourne HKD' Where wType ='TT_COMP' AND wCode ='32' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '33' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '33','ソレイユ1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ソレイユ1' Where wType ='TT_COMP' AND wCode ='33' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '33' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '33','솔레어 1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'솔레어 1' Where wType ='TT_COMP' AND wCode ='33' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '33' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '33','Solaire1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Solaire1' Where wType ='TT_COMP' AND wCode ='33' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '34' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '34','ソレイユ2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ソレイユ2' Where wType ='TT_COMP' AND wCode ='34' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '34' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '34','솔레어 2','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'솔레어 2' Where wType ='TT_COMP' AND wCode ='34' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '34' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '34','晨麗2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'晨麗2' Where wType ='TT_COMP' AND wCode ='34' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '35' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '35','韓国ウォーカーヒル','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'韓国ウォーカーヒル' Where wType ='TT_COMP' AND wCode ='35' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '35' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '35','한국 워커힐','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'한국 워커힐' Where wType ='TT_COMP' AND wCode ='35' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '35' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '35','W Seoul Walkerhill ','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'W Seoul Walkerhill ' Where wType ='TT_COMP' AND wCode ='35' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD1' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD2' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD1' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD1' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD1' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '36' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '36','COD2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'COD2' Where wType ='TT_COMP' AND wCode ='36' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '38' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '38','ソレイユポーカーキング','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ソレイユポーカーキング' Where wType ='TT_COMP' AND wCode ='38' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '38' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '38','솔레어 포커킹','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'솔레어 포커킹' Where wType ='TT_COMP' AND wCode ='38' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '38' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '38','Solaire Poker King','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Solaire Poker King' Where wType ='TT_COMP' AND wCode ='38' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '39' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '39','ソレイユ3','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ソレイユ3' Where wType ='TT_COMP' AND wCode ='39' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '39' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '39','솔레어 3','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'솔레어 3' Where wType ='TT_COMP' AND wCode ='39' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '39' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '39','Sofite3','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Sofite3' Where wType ='TT_COMP' AND wCode ='39' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '40' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '40','グランドリスボア','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'グランドリスボア' Where wType ='TT_COMP' AND wCode ='40' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '40' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '40','그랜드 리스보아','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'그랜드 리스보아' Where wType ='TT_COMP' AND wCode ='40' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '40' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '40','Grand Lisboa','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Grand Lisboa' Where wType ='TT_COMP' AND wCode ='40' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '41' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '41','ソフィテル','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ソフィテル' Where wType ='TT_COMP' AND wCode ='41' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '41' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '41','소피텔','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'소피텔' Where wType ='TT_COMP' AND wCode ='41' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '41' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '41','Sofitel','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Sofitel' Where wType ='TT_COMP' AND wCode ='41' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '42' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '42','仁川','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'仁川' Where wType ='TT_COMP' AND wCode ='42' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '42' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '42','인천','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'인천' Where wType ='TT_COMP' AND wCode ='42' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '42' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '42','อินช็อน','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'อินช็อน' Where wType ='TT_COMP' AND wCode ='42' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '50' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '50','ザ・ベネチアン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ザ・ベネチアン' Where wType ='TT_COMP' AND wCode ='50' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '50' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '50','베네시안','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'베네시안' Where wType ='TT_COMP' AND wCode ='50' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '50' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '50','The Venetian','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'The Venetian' Where wType ='TT_COMP' AND wCode ='50' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '51' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '51','ベトナム・クラウン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ベトナム・クラウン' Where wType ='TT_COMP' AND wCode ='51' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '51' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '51','베트남 크라운','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'베트남 크라운' Where wType ='TT_COMP' AND wCode ='51' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '51' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '51','Vietnam Crowne','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Vietnam Crowne' Where wType ='TT_COMP' AND wCode ='51' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '60' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '60','マカオ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'マカオ' Where wType ='TT_COMP' AND wCode ='60' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '60' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '60','마카오 윈1','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'마카오 윈1' Where wType ='TT_COMP' AND wCode ='60' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '60' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '60','Wynn 1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Wynn 1' Where wType ='TT_COMP' AND wCode ='60' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '61' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '61','ウィン 1','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ウィン 1' Where wType ='TT_COMP' AND wCode ='61' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '61' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '61','윈 마카오','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'윈 마카오' Where wType ='TT_COMP' AND wCode ='61' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '61' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '61','Wynn 1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Wynn 1' Where wType ='TT_COMP' AND wCode ='61' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '62' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '62','ポーカーキング','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ポーカーキング' Where wType ='TT_COMP' AND wCode ='62' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '62' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '62','포커킹','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'포커킹' Where wType ='TT_COMP' AND wCode ='62' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '62' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '62','Poker King','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Poker King' Where wType ='TT_COMP' AND wCode ='62' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '70' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '70','ウィン・パレス','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ウィン・パレス' Where wType ='TT_COMP' AND wCode ='70' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '70' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '70','윈 팰리스 ','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'윈 팰리스 ' Where wType ='TT_COMP' AND wCode ='70' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '70' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '70','Wynn Palace','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Wynn Palace' Where wType ='TT_COMP' AND wCode ='70' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '80' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '80','パリジャン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'パリジャン' Where wType ='TT_COMP' AND wCode ='80' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '80' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '80','샌즈','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'샌즈' Where wType ='TT_COMP' AND wCode ='80' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '80' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '80','Parisian ','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Parisian ' Where wType ='TT_COMP' AND wCode ='80' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '85' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '85','アルティラ','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'アルティラ' Where wType ='TT_COMP' AND wCode ='85' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '85' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '85','알티라','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'알티라' Where wType ='TT_COMP' AND wCode ='85' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '85' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '85','Altira Macau','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Altira Macau' Where wType ='TT_COMP' AND wCode ='85' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '86' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '86','MGM2','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM2' Where wType ='TT_COMP' AND wCode ='86' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '86' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '86','MGM2','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM2' Where wType ='TT_COMP' AND wCode ='86' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '86' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '86','MGM2','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'MGM2' Where wType ='TT_COMP' AND wCode ='86' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '90' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '90','クラウン','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'クラウン' Where wType ='TT_COMP' AND wCode ='90' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '90' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '90','크라운','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'크라운' Where wType ='TT_COMP' AND wCode ='90' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '90' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '90','皇1','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'皇1' Where wType ='TT_COMP' AND wCode ='90' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '95' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '95','中央帳場','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'中央帳場' Where wType ='TT_COMP' AND wCode ='95' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '95' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '95','중앙 캐셔','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'중앙 캐셔' Where wType ='TT_COMP' AND wCode ='95' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '95' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '95','แคชเชียร์ศูนย์กลาง','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'แคชเชียร์ศูนย์กลาง' Where wType ='TT_COMP' AND wCode ='95' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '96' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '96','マニラ・ファイナンス','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'マニラ・ファイナンス' Where wType ='TT_COMP' AND wCode ='96' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '96' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '96','마닐라 재무부','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'마닐라 재무부' Where wType ='TT_COMP' AND wCode ='96' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '96' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '96','Manila Finance','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'Manila Finance' Where wType ='TT_COMP' AND wCode ='96' AND wLang = 'th-TH'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '97' AND mlu.wLang = 'ja-JP' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '97','フィリピン中央帳場','ja-JP')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'フィリピン中央帳場' Where wType ='TT_COMP' AND wCode ='97' AND wLang = 'ja-JP'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '97' AND mlu.wLang = 'ko-KR' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '97','필리핀 중앙 케이지 ','ko-KR')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'필리핀 중앙 케이지 ' Where wType ='TT_COMP' AND wCode ='97' AND wLang = 'ko-KR'
END

IF NOT EXISTS( SELECT * FROM dbo.mLookUpLang  mlu WHERE mlu.wCode = '97' AND mlu.wLang = 'th-TH' AND mlu.wType = 'TT_COMP')
BEGIN
INSERT INTO dbo.mLookUpLang(wType, wCode, wTitle, wLang) Values ('TT_COMP', '97','ศูนย์บัญชีกลางฟิลิปปินส์','th-TH')
END

ELSE BEGIN 
UPDATE mLookUpLang SET wTitle = N'ศูนย์บัญชีกลางฟิลิปปินส์' Where wType ='TT_COMP' AND wCode ='97' AND wLang = 'th-TH'
END

