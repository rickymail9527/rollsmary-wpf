SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptPitContact]
	/*
		exec [spq].[GetRptPitContact] 80 ,'8000000001', '2019-02-01 10:00:00.0000000', '2019-08-27 10:00:00.0000000'
	*/
	@pCompNo			INT = 0,
	@pCageCodeIn		varchar(14) = '',
	@pStartDT			DATETIME2(7) = NULL,
	@pEndDT				DATETIME2(7) = NULL
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;



	DECLARE
	@sCompNo			INT = @pCompNo,
	@sCageCodeIn		VARCHAR(14) = @pCageCodeIn,
	@sStartDT			DATETIME2(7) = @pStartDT,
	@sEndDT				DATETIME2(7) = ISNULL(@pEndDT, dbo.fnUTC8Now())


--DECLARE @sRtn TABLE
--(	
--		RowID				BIGINT,
--		PitTranRID			BIGINT,
--		PitDate				DATE,
--		CheckInDT			DATETIME2(7),
--		CheckOutDT			DATETIME2(7),
--		CrtTimestamp		DATETIME2(7),
--		AgentCodeIn			VARCHAR(14),
--		AgentCodeDisplay	NVARCHAR(30),
--		CustName			nvarchar(1000),
--		CapitalDisplay      NVARCHAR(2000),
--		ContactCodeDisplay	NVARCHAR(1000),
--		ContactDetail		NVARCHAR(1000),
--		UpdByCName			nvarchar(50),
--		AgentType			varchar(15),
--		LabelName			NVARCHAR(1000)
--)
--SELECT *
--FROM @sRtn;
--RETURN;

	CREATE TABLE #sTmpPitTran (
		RowID BIGINT,
		PitDate DATE,
		CheckInDT DATETIME2(7),
		CheckOutDT DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		AgentType VARCHAR(15),
		RecStatus CHAR(1)
	)
	
	CREATE TABLE #sTmpResult (
		RowID				BIGINT,
		PitTranRID			BIGINT,
		PitDate				DATE,
		CheckInDT			DATETIME2(7),
		CheckOutDT			DATETIME2(7),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		AgentCodeDisplay	NVARCHAR(30),
		CustName			nvarchar(200),
		CapitalDisplay      NVARCHAR(2000),
		ContactCodeDisplay	NVARCHAR(1000),
		ContactDetail		NVARCHAR(1000),
		UpdByCName			nvarchar(50),
		AgentType			varchar(15)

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
	PitTranRID		BIGINT, 
	RowID			BIGINT,
	CrtTimestamp	DATETIME2(7),
	ContactDetail	NVARCHAR(1000),
	UpdBy			BIGINT
	)
	CREATE TABLE #sPitCapital (
		PitTranRID				BIGINT,
		CapitalDisplay			NVARCHAR(1000)
	)

	CREATE TABLE #sPitCustTmpList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		ReferRID			BIGINT,
		CustName_Display	NVARCHAR(110)
	)

	CREATE TABLE #sPitCustList (
		PitTranRID			BIGINT,
		CustType			VARCHAR(10),
		CustName_Display	NVARCHAR(500)
	)

	CREATE TABLE #sTmpContactCode
	(
	PitContactRID BIGINT,
	ContactCode   NVARCHAR(1000)
	)
	CREATE TABLE #sPitShift(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		PitDate	 DATE,
		StartDT	DATETIME2(7),
		EndDT	DATETIME2(7)
	)

	CREATE TABLE #sStartPitDate(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		StartPitDate	 DATE
	)

	CREATE TABLE #sEndPitDate(
		CompNo  INT,
		CageCodeIn VARCHAR(14),
		EndPitDate	 DATE
	)

	-- find @sStartPitDate , @sEndPitDate
	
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

	


	INSERT INTO #sTmpPitTran
	(
	    RowID,
	    PitDate,
	    CheckInDT,
	    CheckOutDT,
	    AgentCodeIn,
	    AgentType,
		RecStatus
	)
	SELECT
		pt.RowID,
	    pt.PitDate,
	    pt.CheckInDT,
	    pt.CheckOutDT,
	    pt.AgentCodeIn,
	    pt.AgentType,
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
		
	;WITH cteTmpPitContact AS (
	   SELECT 
	   ROW_NUMBER() OVER(PARTITION BY pc.PitTranRID ORDER BY pc.CrtTimestamp DESC) AS RowNum, 
	   pc.PitTranRID,
	   pc.RowID,
	   pc.CrtTimestamp, 
	   pc.ContactDetail,
	   pc.UpdBy
	   FROM dbo.PitContact pc
	   INNER JOIN #sTmpPitTran
	   ON #sTmpPitTran.RowID = pc.PitTranRID
	   --WHERE (pc.CompNo = @sCompNo OR @sCompNo = 0 ) --集團=0
	   --AND (pc.CageCodeIn = @sCageCodeIn OR @sCageCodeIn = 0) 
	   --AND pc.CrtTimestamp >= @sStartDT 
	   --AND pc.CrtTimestamp <= @sEndDT  -- removed on 28/11/2019 -- 目前在場面報表功能中,匯出之接觸報表數據是以"接觸時間"為準,改為以"入場更期"為準.|

	)

	INSERT INTO #sTmpPitContact
	(
	    PitTranRID,
	    RowID,
	    CrtTimestamp,
	    ContactDetail,
	    UpdBy
	)
	SELECT 
           ctpc.PitTranRID,
           ctpc.RowID,
           ctpc.CrtTimestamp,
           ctpc.ContactDetail,
           ctpc.UpdBy 
		   FROM cteTmpPitContact ctpc
		   WHERE ctpc.RowNum = 1

	
	INSERT INTO #sTmpContactCode
	(
	    PitContactRID,
	    ContactCode
	)
	SELECT pcd.PitContactRID, STRING_AGG(lui.Title, ',')  FROM #sTmpPitContact stpc 
	INNER JOIN dbo.PitContactDtl pcd ON stpc.RowID = pcd.PitContactRID
	LEFT JOIN dbo.LookUpItem lui ON lui.RecCode = pcd.ContactCode 
	WHERE pcd.ContactValue = 'Y' AND lui.RecType='PIT_CONTACT_TYPE'
	GROUP BY pcd.PitContactRID
	


	INSERT INTO #sTmpResult
	(
	    RowID,
	    PitTranRID,
	    PitDate,
	    CheckInDT,
	    CheckOutDT,
	    CrtTimestamp,
	    AgentCodeIn,
	    AgentCodeDisplay,
	    CustName,
	    CapitalDisplay,
	    ContactCodeDisplay,
	    ContactDetail,
	    UpdByCName,
	    AgentType
	)
	SELECT stpc.RowID,
		   stpc.PitTranRID,
		   pt.PitDate,
		   pt.CheckInDT,
		   pt.CheckOutDT,
           stpc.CrtTimestamp,
		   pt.AgentCodeIn,
		   ma.wAgentCode_Display,
		   '',
		   '' AS CapitalRemark,
		   stcc.ContactCode,
           stpc.ContactDetail, 
		   mu.wCName,
		   pt.AgentType
		   FROM #sTmpPitContact stpc 
		   INNER JOIN #sTmpPitTran pt ON pt.RowID = stpc.PitTranRID 
		   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pt.AgentCodeIn
		   INNER JOIN #sTmpContactCode stcc ON stcc.PitContactRID = stpc.RowID
		   LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID = stpc.UpdBy


	INSERT INTO #sPitCustTmpList
	(
		PitTranRID,
		CustType,
		ReferRID,
		CustName_Display
	)
	SELECT 
		ptc.PitTranRID,
		ptc.CustType,
		ptc.ReferRID,
		ptc.CustName + CASE WHEN ptc.NickName <> '' THEN	' (' + ptc.NickName + ')'	ELSE ''	END AS CustName_Display
	FROM dbo.PitTranCust ptc
	INNER JOIN #sTmpResult st
	ON st.PitTranRID = ptc.PitTranRID;




	-- 拎戶主, 幕老, 伙記名
	UPDATE spctl
	SET CustName_Display = ma.wCName + CASE WHEN ma.wNickName <> '' THEN ' (' + ma.wNickName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType IN ( 'OWNER', 'BOSS', 'AUTH' );

	-- 電投
	UPDATE spctl
	SET CustName_Display = mc.wTelbCustomerID + CASE WHEN mc.wCustCName <> '' THEN ' (' + mc.wCustCName + ')' ELSE '' END
	FROM #sPitCustTmpList spctl
	INNER JOIN RollsMary.dbo.mCustomer mc
		ON mc.RowID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'TELBCUST'

	-- 拎實名客人
	UPDATE spctl
	SET CustName_Display = c.CustName + CASE WHEN c.NickName <> '' THEN ' (' + c.NickName + ')'	ELSE ''	END
	FROM #sPitCustTmpList spctl
	INNER JOIN dbo.Customer c
		ON spctl.ReferRID = c.RowID
	LEFT JOIN dbo.CustomerMemberClub cmc ON cmc.CustomerRID = spctl.ReferRID
	WHERE 
		spctl.CustType = 'CUST';
	

	INSERT INTO #sPitCustList
	(
		PitTranRID,
		CustType,
		CustName_Display
	)
	SELECT 
		DISTINCT
		spctl.PitTranRID,
		spctl.CustType,
		STRING_AGG(spctl.CustName_Display, N'、 ')
	FROM #sPitCustTmpList spctl
	GROUP BY spctl.PitTranRID, spctl.CustType;



	
	;WITH cteCapitalRemark AS (		
		SELECT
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


	--做返update custname
	UPDATE st 
	SET st.CustName = ISNULL(spclc.CustName_Display, '') ,
	st.CapitalDisplay = ISNULL(spc.CapitalDisplay, '') FROM #sTmpResult st
	LEFT JOIN #sPitCustList spclc
		ON st.PitTranRID = spclc.PitTranRID 
		AND ((st.AgentType = 'AGENT' AND spclc.CustType IN ('CUST', 'WALKIN', 'TELBCUST'))
			OR st.AgentType = 'GAMBLERS' AND spclc.CustType IN ('OWNER', 'BOSS', 'TELBCUST')) 
	LEFT JOIN #sPitCapital spc
		ON spc.PitTranRID = st.PitTranRID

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



	SELECT st.RowID,
           st.PitTranRID,
           st.PitDate,
           st.CheckInDT,
		   st.CheckOutDT,
           st.CrtTimestamp,
           st.AgentCodeIn,
           st.AgentCodeDisplay,
           st.CustName,
           st.CapitalDisplay,
           st.ContactCodeDisplay,
           st.ContactDetail,
           st.UpdByCName,
           st.AgentType,
		   saal.LabelName
FROM #sTmpResult st
	INNER JOIN #sAggAgentLabel saal
	ON st.AgentCodeIn = saal.AgentCodeIn

IF OBJECT_ID('tempdb..#sTmpPitTran') IS NOT NULL 
	DROP TABLE #sTmpPitTran

IF OBJECT_ID('tempdb..#sPitCustList') IS NOT NULL 
	DROP TABLE #sPitCustList

IF OBJECT_ID('tempdb..#sPitCustTmpList') IS NOT NULL 
	DROP TABLE #sPitCustTmpList	

IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL 
DROP TABLE #sTmpResult	

IF OBJECT_ID('tempdb..#sPitCapital') IS NOT NULL 
DROP TABLE #sPitCapital	

IF OBJECT_ID('tempdb..#sTmpPitContact') IS NOT NULL 
DROP TABLE #sTmpPitContact	

IF OBJECT_ID('tempdb..#sTmpContactCode') IS NOT NULL 
DROP TABLE #sTmpContactCode	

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




END










GO
