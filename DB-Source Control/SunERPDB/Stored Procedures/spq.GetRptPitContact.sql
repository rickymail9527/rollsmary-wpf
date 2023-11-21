SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRptPitContact]
	/*
		exec [spq].[GetRptPitContact] 0 ,'', '2019-02-01 10:00:00.0000000', '2020-04-27 10:00:00.0000000'
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		varchar(14) = '',
	@pStartDT			DATETIME2(7) = NULL,
	@pEndDT				DATETIME2(7) = NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	
	/*
	0.1  declare variables
	0.2  declare tables

	1.1  find @sStartPitDate , @sEndPitDate
	1.2  拎PITTRAN
	1.3  拎 PitContactLog
	1.4  ContactContent 對番FLAG
	1.45 PersonalizedContactType handle
	1.5  Join 埋 #sTmpPitTran, #sTmpPitContact , #sTmpContactContent , INSERT 去 #sTmpResult
	1.6  拎本金DISPLAY
	1.7  拎AGENT LABEL
	1.8  出RESULT

	*/
	
	SET NOCOUNT ON;
	--SET FMTONLY OFF;

	-- 0.1  declare variables
	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sStartDT			DATETIME2(7) = @pStartDT,
	@sEndDT				DATETIME2(7) = ISNULL(@pEndDT, dbo.fnUTC8Now())


	--DECLARE @sRtn TABLE
	--(	
	--		RowID						BIGINT,
	--		PitTranRID					BIGINT,
	--		PitDate						DATE, -- 更期
	--		CheckInDT					DATETIME2(7), -- 開始時間
	--		CheckOutDT					DATETIME2(7), -- 離枱時間
	--		CrtTimestamp				DATETIME2(7), -- 接觸時間
	--		AgentCodeIn					VARCHAR(14),
	--		AgentCodeDisplay			NVARCHAR(30), -- 戶口號碼
	--		AgentCName					nvarchar(200), -- 戶口名稱
	--		AgentOwnerCName				nvarchar(1000), -- 戶主名稱 -- OP# 37442 "客人名稱" 改為 "戶主名稱" 內容也是
	--		CapitalDisplay				NVARCHAR(2000), -- 本金
	--		ContactPersonDisplay		NVARCHAR(100), -- 接觸對象 -- addded on 02/04/2020 april 
	--		ContactCodeDisplay			NVARCHAR(1000), -- 接觸類型
	--		PersonalizedContactDisplay NVARCHAR(1000), -- 個性化接觸 -- addded on 02/04/2020 april
	--      Step						INT, -- 接觸次序
	--		IsBooking					CHAR(1),  -- 訂務
	--      IsGift						CHAR(1), -- 禮遇
	--		IsSchedule					CHAR(1), -- 安排行程
	--		IsPromotionEvent			CHAR(1), -- 推廣內優惠活動
	--		IsOthers					CHAR(1), -- 其他
	--		ContactDetail				NVARCHAR(1000), -- 接觸內容
	--		UpdByCName					nvarchar(50), -- 經手人
	--		LabelName					NVARCHAR(1000), -- 身份/級別
	--		PrimaryContact				char(1) -- 基本接觸
	--)
	--SELECT *
	--FROM @sRtn;
	--RETURN;
	
	-- 0.2  declare tables
	CREATE TABLE #sTmpPitTran (
		RowID			BIGINT,
		CompNo			INT,
		PitDate			DATE,
		CheckInDT		DATETIME2(7),
		CheckOutDT		DATETIME2(7),
		AgentCodeIn		VARCHAR(14),
		RecStatus		CHAR(1)
	)
	
	CREATE TABLE #sTmpResult (
		RowID						BIGINT,
		PitTranRID					BIGINT,
		PitDate						DATE,
		CheckInDT					DATETIME2(7),
		CheckOutDT					DATETIME2(7),
		CrtTimestamp				DATETIME2(7),
		AgentCodeIn					VARCHAR(14),
		AgentCodeDisplay			NVARCHAR(30),
		AgentCName					NVARCHAR(200), -- updated on 03/04/2020 
		AgentOwnerCName				NVARCHAR(2000), -- updated on 03/04/2020 
		CapitalDisplay				NVARCHAR(2000),
		ContactPersonDisplay		NVARCHAR(100), -- 接觸對象 -- addded on 02/04/2020 april 
		ContactCodeDisplay			NVARCHAR(1000),
		PersonalizedContactDisplay	NVARCHAR(1000), -- addded on 02/04/2020 april
		IsBooking					CHAR(1), 
	    IsGift						CHAR(1),
		IsSchedule					CHAR(1),
		IsPromotionEvent			CHAR(1),
		IsOthers					CHAR(1),
		Step						INT,  -- added on 25/03/2020
		ContactDetail				NVARCHAR(1000),
		UpdByCName					NVARCHAR(50),
		PrimaryContact				CHAR(1),
		CompNo						INT,
		CompCName					NVARCHAR(30)

	)

	CREATE TABLE #sGetAgentLabel(
		AgentCodeIn			VARCHAR(14),
		LabelCode			VARCHAR(20),
		LabelName			NVARCHAR(50),
		TagColor			VARCHAR(15),
		FontColor			VARCHAR(15)
	)

	CREATE TABLE #sAggAgentLabel(
		AgentCodeIn			VARCHAR(14),		
		LabelName			NVARCHAR(50)
	)

	CREATE TABLE #sTmpPitContact (
	PitTranRID				BIGINT, 
	PitContactRID			BIGINT, -- added on 25/03/2020
	RowID					BIGINT,
	CrtTimestamp			DATETIME2(7),
	Step					INT,  -- added on 25/03/2020
	ContactCode				NVARCHAR(1000),
	PersonalizedContactType VARCHAR(1000), -- addded on 02/04/2020 april
	ContactContentCode		VARCHAR(1000), -- addded on 02/04/2020 april
	ContactDetail			NVARCHAR(1000),
	PitAuthType				VARCHAR(10),
	ContactCustName			NVARCHAR(50),
	UpdBy					BIGINT
	)

	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		CapitalDisplay			NVARCHAR(1000)
	)


	CREATE TABLE #sPitContactPersonalizedContact (
		PitContactRID				BIGINT,
		Step						INT,
		PersonalizedContactType     VARCHAR(30)
	)

	CREATE TABLE #sPitContactPersonalizedContactDisplay (
		PitContactRID				BIGINT,
		Step						INT,
		PersonalizedContactDisplay     NVARCHAR(1000)
	)



	CREATE TABLE #sTmpContactContent
	(
		PitContactRID			BIGINT,
		Step					INT,
		IsBooking				CHAR(1), 
	    IsGift					CHAR(1),
		IsSchedule				CHAR(1),
		IsPromotionEvent		CHAR(1),
		IsOthers				CHAR(1)
	)
	CREATE TABLE #sPitShift(
		CompNo		INT,
		CageCodeIn	VARCHAR(14),
		PitDate		DATE,
		StartDT		DATETIME2(7),
		EndDT		DATETIME2(7)
	)

	CREATE TABLE #sStartPitDate(
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		StartPitDate	DATE
	)

	CREATE TABLE #sEndPitDate(
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		EndPitDate		DATE
	)

	-- for dbml
	--SELECT 
	--	st.RowID,
 --       st.PitTranRID,
 --       st.PitDate,
 --       st.CheckInDT,
	--	st.CheckOutDT,
 --       st.CrtTimestamp,
 --       st.AgentCodeIn,
 --       st.AgentCodeDisplay,
	--	st.AgentCName,
 --       st.AgentOwnerCName,
 --       ISNULL(spt.CapitalDisplay, N'') AS CapitalDisplay,
	--	st.ContactPersonDisplay,
 --       st.ContactCodeDisplay,
	--	st.PersonalizedContactDisplay, 
 --       st.Step,
	--	st.IsBooking, 
	--	st.IsGift,
	--	st.IsSchedule,
	--	st.IsPromotionEvent,
	--	st.IsOthers,
	--	st.ContactDetail,
 --       st.UpdByCName,
	--	saal.LabelName,
	--	st.PrimaryContact,
	--	st.CompNo,
	--	st.CompCName
	--FROM #sTmpResult st
	--INNER JOIN #sAggAgentLabel saal
	--	ON st.AgentCodeIn = saal.AgentCodeIn
	--LEFT JOIN #sPitCapital spt
	--	ON spt.PitTranRID = st.PitTranRID
	--ORDER BY st.CompNo, st.PitDate, st.PitTranRID, st.Step


	-- 1.1 find @sStartPitDate , @sEndPitDate
	
	INSERT INTO #sPitShift
	(
	    CompNo,
		CageCodeIn,
		PitDate,
	    StartDT,
	    EndDT
	)
	SELECT
		ps.CompNo,
		ps.CageCodeIn,
		ps.PitDate,
		ps.StartDT,
		ps.EndDT
	FROM dbo.PitShift ps
	WHERE
		(@sCompNo = 0  OR ps.CompNo = @sCompNo)
		AND 
		(@sCageCodeIn = '' OR ps.CageCodeIn = @sCageCodeIn)
		AND
		((ps.StartDT <= @sEndDT AND ps.EndDT > @sEndDT)
		OR
		(@sStartDT IS NULL OR (ps.StartDT <= @sStartDT AND ps.EndDT > @sStartDT) ))

	IF @sStartDT IS NULL
	BEGIN
		-- 冇下限就用個個場最細PITDATE
		INSERT INTO #sStartPitDate
			(
				CompNo,
				CageCodeIn,
				StartPitDate
			)
			SELECT
			ps.CompNo,
			ps.CageCodeIn,
			MIN(ps.PitDate) AS StartPitDate
			FROM #sPitShift ps
			GROUP BY
			ps.CompNo, ps.CageCodeIn

	END
	ELSE
    BEGIN
		INSERT INTO #sStartPitDate
			(
				CompNo,
				CageCodeIn,
				StartPitDate
			)
			SELECT
			ps.CompNo,
			ps.CageCodeIn,
			ps.PitDate AS StartPitDate
			FROM #sPitShift ps
			WHERE
				ps.StartDT <= @sStartDT AND ps.EndDT > @sStartDT
	
	END

	INSERT INTO #sEndPitDate
	(
	    CompNo,
	    CageCodeIn,
	    EndPitDate
	)
	SELECT
	ps.CompNo,
	ps.CageCodeIn,
	ps.PitDate AS EndPitDate
	FROM #sPitShift ps
	WHERE
		StartDT <= @sEndDT AND EndDT > @sEndDT

	-- 1.2 拎PITTRAN
	INSERT INTO #sTmpPitTran
	(
	    RowID,
		CompNo,
	    PitDate,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
		RecStatus
	)
	SELECT
		pt.RowID,
		pt.CompNo,
	    pt.PitDate,
	    pt.CheckInDT,
	    pt.CheckOutDT,
	    pt.AgentCodeIn,
		pt.RecStatus
	FROM dbo.PitTran pt
	INNER JOIN #sStartPitDate sspd
	ON sspd.CompNo = pt.CompNo AND sspd.CageCodeIn = pt.CageCodeIn
	INNER JOIN #sEndPitDate sepd
	ON sepd.CompNo = pt.CompNo AND sepd.CageCodeIn = pt.CageCodeIn
	WHERE (pt.CompNo = @sCompNo OR @sCompNo = 0 ) --集團=0
	   AND (pt.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = '') 
	   AND 
	   (
			-- 本更入場 
			(pt.PitDate >= sspd.StartPitDate
			AND 
			pt.PitDate <= sepd.EndPitDate)
		OR 
			-- 不是 @sStartPitDate, @sEndPitDate 內入場, 但 @sStartPitDate, @sEndPitDate 內 仍然在場 (avoid D status, pitdate > sepd.EndPitDate)
			( pt.RecStatus = 'A' AND pt.PitDate <= sepd.EndPitDate) -- RecStatus = 'A' implies pt.CheckOutPitDate IS NULL
		OR 
			( pt.PitDate < sspd.StartPitDate AND pt.CheckOutPitDate > sepd.EndPitDate  AND pt.RecStatus = 'T' )
		OR
			-- 不是startDT, endDT 內入場/ 不是本更離場, 但 @sStartPitDate, @sEndPitDate 內 離場
			(pt.CheckOutPitDate >=  sspd.StartPitDate
			AND
			pt.CheckOutPitDate <= sepd.EndPitDate)
		)
		
	-- 1.3 拎 PitContactLog
	INSERT INTO #sTmpPitContact 
	( 
		PitTranRID,
		PitContactRID,
		RowID ,
		CrtTimestamp ,
		Step,
		ContactCode,
		PersonalizedContactType,  -- addded on 02/04/2020 april
		ContactContentCode,  -- addded on 02/04/2020 april
		ContactDetail ,
		PitAuthType ,
		ContactCustName ,
		UpdBy 
	)
	SELECT 
		pc.PitTranRID,
		pc.PitContactRID,
		pc.RowID,
		pc.CrtTimestamp, 
		pc.Step,
		pc.ContactCode,
		pc.PersonalizedContactType,  -- addded on 02/04/2020 april
		pc.ContactContentCode,  -- addded on 02/04/2020 april
		pc.ContactDetail,
		pc.PitAuthType,
		pc.CustName AS ContactCustName,
		pc.UpdBy
	FROM dbo.PitContactLog pc
	INNER JOIN #sTmpPitTran spt
	ON spt.RowID = pc.PitTranRID
		  

	-- 1.4  ContactContent 對番FLAG

	/*
	BOOKING			訂務
	GIFT			禮遇
	SCHEDULE		安排行程
	PROMOTIONEVENT	推廣內優惠活動
	OTHERS			其他
	*/
	INSERT INTO #sTmpContactContent
	(
	    PitContactRID,
		Step,
	    IsBooking, 
	    IsGift,
		IsSchedule,
		IsPromotionEvent,
		IsOthers
	)
	SELECT 
	PitContactRID, 
	Step,
	CASE WHEN PATINDEX('%BOOKING%', stpc.ContactContentCode) > 0 THEN 'Y' ELSE 'N' END AS IsBooking,
	CASE WHEN PATINDEX('%GIFT%', stpc.ContactContentCode) > 0 THEN 'Y' ELSE 'N' END AS IsGift,
	CASE WHEN PATINDEX('%SCHEDULE%', stpc.ContactContentCode) > 0 THEN 'Y' ELSE 'N' END AS IsSchedule,
	CASE WHEN PATINDEX('%PROMOTIONEVENT%', stpc.ContactContentCode) > 0 THEN 'Y' ELSE 'N' END AS IsPromotionEvent,
	CASE WHEN PATINDEX('%OTHERS%', stpc.ContactContentCode) > 0 THEN 'Y' ELSE 'N' END AS IsOthers
	FROM #sTmpPitContact stpc


	-- 1.45 PersonalizedContactType handle

	INSERT INTO #sPitContactPersonalizedContact
	(
	    PitContactRID,
	    Step,
	    PersonalizedContactType
	)
	SELECT
	stpc.PitContactRID,
	stpc.Step,
	value AS PersonalizedContactType
	FROM #sTmpPitContact AS stpc
	CROSS APPLY STRING_SPLIT(stpc.PersonalizedContactType, ',')

	INSERT INTO #sPitContactPersonalizedContactDisplay
	(
	    PitContactRID,
	    Step,
	    PersonalizedContactDisplay
	)
	SELECT
	PitContactRID,
	Step,
	STRING_AGG(lui.Title , N',') AS PersonalizedContactDisplay
	FROM #sPitContactPersonalizedContact AS spcpc
	INNER JOIN dbo.LookUpItem lui 
		ON spcpc.PersonalizedContactType = lui.RecCode
	WHERE
    lui.RecType = 'PIT_PERSONALIZED_CONTACT_TYPE' AND lui.RecStatus = 'A'
	GROUP BY spcpc.PitContactRID, spcpc.Step



	-- 1.5  Join 埋 #sTmpPitTran, #sTmpPitContact , #sTmpContactContent , INSERT 去 #sTmpResult
	
	;WITH  
	cteAgentList AS (
		SELECT DISTINCT
		AgentCodeIn
		FROM #sTmpPitTran AS stpt
	),
	cteOwnerNames AS (
		SELECT
		cal.AgentCodeIn,
		ISNULL(STRING_AGG( ma.wCName, ','), N'') AS AgentOwnerCName
		FROM cteAgentList cal 
        INNER JOIN RollsMary.dbo.mAgent ma ON ma.wUpLvlAgentCodeIn = cal .AgentCodeIn AND ma.wAuthIdentity = 'OWNER'
		GROUP BY
		cal.AgentCodeIn
	)
	INSERT INTO #sTmpResult ( 
		RowID ,
		PitTranRID ,
		PitDate ,
		CheckInDT ,
		CheckOutDT ,
		CrtTimestamp ,
		AgentCodeIn ,
		AgentCodeDisplay ,
		AgentCName,
		AgentOwnerCName ,
		CapitalDisplay ,
		ContactPersonDisplay, -- 接觸對象 -- addded on 02/04/2020 april 
		ContactCodeDisplay,
		PersonalizedContactDisplay,  -- addded on 02/04/2020 april
		IsBooking, 
	    IsGift,
		IsSchedule,
		IsPromotionEvent,
		IsOthers,
		Step,
		ContactDetail ,
		UpdByCName ,
		PrimaryContact,
		CompNo,
		CompCName
	)
	SELECT 
		stpc.RowID,
		stpc.PitTranRID,
		pt.PitDate,
		pt.CheckInDT,
		pt.CheckOutDT,
        stpc.CrtTimestamp,
		pt.AgentCodeIn,
		ma.wAgentCode_Display,
		ISNULL(ma.wCName, N'') AS AgentCName,
		ISNULL(ma2.AgentOwnerCName, N'') AS AgentOwnerCName,
		'' AS CapitalDisplay,
		CASE WHEN stpc.PitAuthType = 'CUST' THEN N'客人: ' 
			WHEN stpc.PitAuthType = 'OWNER' THEN N'戶主: '
			WHEN stpc.PitAuthType =  'BOSS' THEN N'幕老: '
			WHEN stpc.PitAuthType =  'AUTH' THEN N'授權人: '
			WHEN stpc.PitAuthType =  'OTHER' THEN N'其他身份: '
			ELSE N'' END + stpc.ContactCustName
		AS ContactPersonDisplay,
		ISNULL(lui.Title, N'') AS ContactCodeDisplay,
		ISNULL(spcpcd.PersonalizedContactDisplay, N'') AS PersonalizedContactDisplay, 
		stcc.IsBooking,
		stcc.IsGift,
		stcc.IsSchedule,
		stcc.IsPromotionEvent,
		stcc.IsOthers,
		stpc.Step,
        stpc.ContactDetail, 
		mu.wCName,
		CASE WHEN stpc.PersonalizedContactType = 'PRIMARYCONTACT' THEN 'Y' ELSE 'N' END AS PrimaryContact,
		pt.CompNo,
		mc.wCName
	FROM #sTmpPitContact stpc 
	INNER JOIN #sTmpPitTran pt ON pt.RowID = stpc.PitTranRID 
	INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn
	LEFT JOIN cteOwnerNames ma2 ON ma2.AgentCodeIn = pt.AgentCodeIn -- added on 03/04/2020 
	LEFT JOIN #sTmpContactContent stcc ON stcc.PitContactRID = stpc.PitContactRID AND stcc.Step = stpc.Step
	LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = stpc.UpdBy
	LEFT JOIN dbo.LookUpItem lui ON stpc.ContactCode = lui.RecCode AND lui.RecType = 'PIT_CONTACT_TYPE' AND lui.RecStatus = 'A'
	LEFT JOIN #sPitContactPersonalizedContactDisplay spcpcd ON spcpcd.PitContactRID = stpc.PitContactRID AND spcpcd.step = stpc.Step


	-- 1.6  拎本金DISPLAY
	;WITH cteCapitalRemark AS (		
		SELECT DISTINCT
			ptc.PitTranRID,
			ptc.Amt,
			CAST(FORMAT(ptc.Amt / 10000, '0.####') AS VARCHAR(10)) + ISNULL(lui.Title, '')  AS AmtDisplay
		FROM dbo.PitTranCapital ptc
		INNER JOIN #sTmpResult st
			ON st.PitTranRID = ptc.PitTranRID
		LEFT JOIN dbo.LookUpItem lui
			ON lui.RecCode = ptc.AmtType
			AND lui.RecType = 'PIT_CAPITAL_TYPE'
		WHERE 
			ptc.RecStatus = 'A'
			AND ptc.RecType = 'CAPITAL'
	)			
	INSERT INTO #sPitCapital
	(
		PitTranRID,
		CapitalDisplay
	)
	SELECT 
		clr.PitTranRID,
		STRING_AGG(clr.AmtDisplay, N' + ')
	FROM cteCapitalRemark clr
	GROUP BY clr.PitTranRID

	-- 1.7  拎AGENT LABEL
	DECLARE @sAgentLabelXML XML;
	SET @sAgentLabelXML = (
	SELECT 
		DISTINCT st.AgentCodeIn	 
	FROM #sTmpResult st
		for xml raw('Record'),root('DataSet'))  

	INSERT INTO #sGetAgentLabel
	(
	    AgentCodeIn,
	    LabelCode,
	    LabelName,
	    TagColor,
	    FontColor
	)
	EXEC spq.GetAgentLabel @pXML = @sAgentLabelXML -- xml

	INSERT INTO #sAggAgentLabel
	(
	    AgentCodeIn,
	    LabelName
	)
	SELECT AgentCodeIn,
           STRING_AGG(LabelName, ',') 
		   FROM #sGetAgentLabel
		   GROUP BY AgentCodeIn


	-- 1.8 出RESULT
	SELECT 
		st.RowID,
        st.PitTranRID,
        st.PitDate,
        st.CheckInDT,
		st.CheckOutDT,
        st.CrtTimestamp,
        st.AgentCodeIn,
        st.AgentCodeDisplay,
		st.AgentCName,
        st.AgentOwnerCName,
        ISNULL(spt.CapitalDisplay, N'') AS CapitalDisplay,
		st.ContactPersonDisplay,
        st.ContactCodeDisplay,
		st.PersonalizedContactDisplay, 
        st.Step,
		st.IsBooking, 
		st.IsGift,
		st.IsSchedule,
		st.IsPromotionEvent,
		st.IsOthers,
		st.ContactDetail,
        st.UpdByCName,
		saal.LabelName,
		st.PrimaryContact,
		st.CompNo,
		st.CompCName
	FROM #sTmpResult st
	INNER JOIN #sAggAgentLabel saal
		ON st.AgentCodeIn = saal.AgentCodeIn
	LEFT JOIN #sPitCapital spt
		ON spt.PitTranRID = st.PitTranRID
	ORDER BY st.CompNo, st.PitDate, st.PitTranRID, st.Step



	IF OBJECT_ID('tempdb..#sTmpPitTran') IS NOT NULL 
		DROP TABLE #sTmpPitTran

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
	DROP TABLE #sTmpResult	

	IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
	DROP TABLE #sPitCapital	

	IF OBJECT_ID('tempdb..#sTmpPitContact') IS NOT NULL 
	DROP TABLE #sTmpPitContact	

	IF OBJECT_ID('tempdb..#sTmpContactContent') IS NOT NULL 
	DROP TABLE #sTmpContactContent	

	IF OBJECT_ID('tempdb..#sGetAgentLabel') IS NOT NULL 
	DROP TABLE #sGetAgentLabel	

	IF OBJECT_ID('tempdb..#sAggAgentLabel') IS NOT NULL 
	DROP TABLE #sAggAgentLabel	

	IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL 
	DROP TABLE #sPitShift

	IF OBJECT_ID('tempdb..#sStartPitDate') IS NOT NULL 
	DROP TABLE #sStartPitDate

	IF OBJECT_ID('tempdb..#sEndPitDate') IS NOT NULL 
	DROP TABLE #sEndPitDate

	IF OBJECT_ID('tempdb..#sPitContactPersonalizedContact') IS NOT NULL 
	DROP TABLE #sPitContactPersonalizedContact

	IF OBJECT_ID('tempdb..#sPitContactPersonalizedContactDisplay') IS NOT NULL 
	DROP TABLE #sPitContactPersonalizedContactDisplay
	



END


GO
