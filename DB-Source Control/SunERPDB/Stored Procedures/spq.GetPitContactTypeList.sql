SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitContactTypeList]
/*
	Description:
	************
	接觸類別 + 個性化接觸 MAPPING List

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC [spq].[GetPitContactTypeList]

	2021-04-19: OP#43572, 場面開工本金接觸條件更改
	*/
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		ContactType VARCHAR(30),
		PersonalizedContactType  VARCHAR(30)
	)
	*/
	
	CREATE TABLE #sResult (
		ContactType VARCHAR(30),
		PersonalizedContactType  VARCHAR(30),
		SeqNo				INT,
		PersonalizedContactSeqNo INT, 
	)
	
	CREATE TABLE #sLookUpItem (
		RecType			VARCHAR(30),
		RecCode			VARCHAR(30),
		RecStatus		CHAR(1),
		SeqNo			INT
	)

	INSERT INTO #sLookUpItem
	(
	    RecType,
	    RecCode,
	    RecStatus,
	    SeqNo
	)
	SELECT
	RecType,
	RecCode,
	RecStatus,
	SeqNo
	FROM dbo.LookUpItem lui
	WHERE 
	lui.RecType IN ('PIT_CONTACT_TYPE', 'PIT_PERSONALIZED_CONTACT_TYPE')
	AND
    lui.RecStatus = 'A'

	-- COMPLAINCUSTOMER 最近旅程有投訴之客人 -> 跟進上次投訴進度／詢問客人是次體驗/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'COMPLAINCUSTOMER'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('FOLLOWLASTCOMPLAINT', 'EXPERIENCEENQUIRY', 'PRIMARYCONTACT', 'PER_OTHERS')


	-- SHAREBLACKORPLAT 股東身份/黑卡身份/鉑金咭 -> 推廣公司活動／安排專屬飲品和果盤/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'SHAREBLACKORPLAT'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('COMPPROMOTIONEVENT', 'DRINKANDFRUIT', 'PRIMARYCONTACT', 'PER_OTHERS')

	-- BIRTHDAY 當天生日 -> 提供生日禮遇 (餐飲/蛋糕/禮物) / 基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'BIRTHDAY'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('BIRTHDAYGIFT', 'PRIMARYCONTACT', 'PER_OTHERS')


	-- 60DAYSNOCHECKIN 60天或以上未進場 -> 了解貴賓沒開工之原因／推介近期公司所推廣活動及資訊/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = '60DAYSNOCHECKIN'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('FORNOCHECKINREASON', 'PROMOTERECENTEVENT', 'PRIMARYCONTACT', 'PER_OTHERS')

	-- 200CAPITALCHECKIN 200萬本金開工 -> 了解貴賓沒開工之原因／推介近期公司所推廣活動及資訊/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = '200CAPITALCHECKIN'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('GROUPPROMOTIONEVENT', 'CURRENTEVENT', 'PRIMARYCONTACT', 'PER_OTHERS')


	-- FIRSTCREDITCHECKIN 批額戶口首次本廳 -> 安排廳面介紹／介紹海外娛樂資訊/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'FIRSTCREDITCHECKIN'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('LOBBYINTRO', 'OVERSEASENTERTAINMENTINTRO', 'PRIMARYCONTACT', 'PER_OTHERS')


	-- NEWAGENT 新開戶 -> 安排廳面介紹／介紹集團產品及服務／下載集團開發的應用程式/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'NEWAGENT'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('LOBBYINTRO', 'GROUPPRODUCTSERVICEINTRO', 'DOWNLOADAPP', 'PRIMARYCONTACT', 'PER_OTHERS')


	-- FIRSTCHECKIN 首次集團 -> 安排廳面介紹／介紹集團產品及服務／下載集團開發的應用程式/基本接觸
	INSERT INTO #sResult
	(
	    ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'FIRSTCHECKIN'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode IN('LOBBYINTRO', 'GROUPPRODUCTSERVICEINTRO', 'DOWNLOADAPP', 'PRIMARYCONTACT', 'PER_OTHERS')

	-- OTHERS 其他  -> PER_OTHERS 

	INSERT INTO #sResult
	(
		ContactType,
	    PersonalizedContactType,
		SeqNo,
		PersonalizedContactSeqNo
		
	)
	SELECT 
	lui.RecCode AS ContactType,
	luipct.RecCode AS PersonalizedContactType,
	lui.SeqNo,
	luipct.SeqNo AS PersonalizedContactSeqNo
	FROM #sLookUpItem lui, #sLookUpItem luipct
	WHERE 
	lui.RecType = 'PIT_CONTACT_TYPE'
	AND 
	lui.RecCode = 'OTHERS'
	AND
    luipct.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' 
	AND 
	luipct.RecCode = 'PER_OTHERS'



	SELECT 
	sr.ContactType,
    sr.PersonalizedContactType,
    sr.SeqNo,
    sr.PersonalizedContactSeqNo 
	FROM #sResult sr 
	ORDER BY SeqNo, PersonalizedContactSeqNo

	

	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL 
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sLoopUpItem') IS NOT NULL 
		DROP TABLE #sLoopUpItem

END

GO
