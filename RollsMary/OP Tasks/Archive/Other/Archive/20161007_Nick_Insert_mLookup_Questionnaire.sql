IF(Select count(1) from mlookup where wtype = 'ACCT_EXP')>0
BEGIN
	SELECT * FROM dbo.mLookUp mlu
	WHERE mlu.wType = 'ACCT_EXP'
END
ELSE
BEGIN
	INSERT INTO dbo.mLookUp
	( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
	VALUES  
	('ACCT_EXP', 'ROOM_RES',		1, N'訂房' + CHAR(13) + 'Room Reservation',					N'訂房',			'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'BOOK_AIRTICKET',	2, N'訂機票' + CHAR(13) + 'Airticket Booking',				N'訂機票',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'BOOK_FERRY',		3, N'訂船票' + CHAR(13) + 'Ferry Ticket Booking',			N'訂船票',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'BOOK_HELICOPTER', 4, N'訂直升機' + CHAR(13) + 'Helicopter Booking',			N'訂直升機',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'BOOK_CONCERT',	5, N'訂演唱會門票' + CHAR(13) + 'Concert Ticket Booking',	N'訂演唱會門票', 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'MEAL_RES',		6, N'訂餐' + CHAR(13) + 'Meal Reservation',					N'訂餐',			'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_EXP', 'OTHER',			7, N'其他' + CHAR(13) + 'Other',								N'其他',			'Y', 1, GETDATE(), N'', null, 'N', 'Y')
END


IF(Select count(1) from mlookup where wtype = 'ACCT_RECOMTYPE')>0
BEGIN
	SELECT * FROM dbo.mLookUp mlu
	WHERE mlu.wType = 'ACCT_RECOMTYPE'
END
ELSE
BEGIN
	INSERT INTO dbo.mLookUp
	( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
	VALUES  
	('ACCT_RECOMTYPE', 'FRIEND',		1, N'朋友' + CHAR(13) + 'Friend',				N'朋友',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_RECOMTYPE', 'DVERTISEMENT',	2, N'廣告' + CHAR(13) + 'Dvertisement',			N'廣告',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_RECOMTYPE', 'TRAVELGUIDE',	3, N'旅遊指南' + CHAR(13) + 'Travel Guideline',	N'旅遊指南',	'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_RECOMTYPE', 'OTHER',			4, N'其他' + CHAR(13) + 'Other',					N'其他',		'Y', 1, GETDATE(), N'', null, 'N', 'Y')
END



IF(Select count(1) from mlookup where wtype = 'ACCT_SATIS')>0
BEGIN
	SELECT * FROM dbo.mLookUp mlu
	WHERE mlu.wType = 'ACCT_SATIS'
END
ELSE
BEGIN
	INSERT INTO dbo.mLookUp
	( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
	VALUES  
	('ACCT_SATIS', 'UNSATISFIED', 1, N'不滿意' + CHAR(13) + 'Unsatisfied',	N'不滿意',	'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_SATIS', 'NORMAL',	  2, N'一般' + CHAR(13) + 'Normal',			N'一般',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_SATIS', 'SATISFIED',	  3, N'滿意' + CHAR(13) + 'Satisfied',		N'滿意',		'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_SATIS', 'EXCELLENT',	  4, N'非常滿意' + CHAR(13) + 'Excellent',	N'非常滿意',	'Y', 1, GETDATE(), N'', null, 'N', 'Y')
END



IF(Select count(1) from mlookup where wtype = 'ACCT_QUEST' AND wCode LIKE 'QUEST_V1_%')>0
BEGIN
	SELECT * FROM dbo.mLookUp mlu
	WHERE mlu.wType = 'ACCT_QUEST'
	AND mlu.wCode LIKE 'QUEST_V1_%'
END
ELSE
BEGIN
	INSERT INTO dbo.mLookUp
	( wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
	VALUES  
	('ACCT_QUEST', 'QUEST_V1_Q1',   1, N'如何得知太陽城貴賓廳',	N'您是如何得知太陽城貴賓廳 ?',												 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q1E',  2, N'如何得知太陽城貴賓廳',	N'How did you know about Sun City VIP Club?',								 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q2',   3, N'環境舒適程度的評價',		N'您對貴賓廳的環境舒適程度的評價 ?',											 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q2E',  4, N'環境舒適程度的評價',		N'Please evaluation the environment satisfactory of the Sun City VIP club?', 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q3',   5, N'服務感覺',				N'您對太陽城員工的服務感覺如何 ?',											 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q3E',  6, N'服務感覺',				N'How did you feel about the service provided by Sun City staff?',			 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q4',   7, N'使用的服務項目',		N'在太陽城您較多使用的服務項目為 ?',											 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q4E',  8, N'使用的服務項目',		N'Which service(s) you would like Sun City provide to you?',				 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q5',   9, N'整體感覺的評價',		N'您對太陽城整體感覺的評價 ?',												 'Y', 1, GETDATE(), N'', null, 'N', 'Y'),
	('ACCT_QUEST', 'QUEST_V1_Q5E', 10, N'整體感覺的評價',		N'How did you feel about Sun City?',										 'Y', 1, GETDATE(), N'', null, 'N', 'Y')
END

