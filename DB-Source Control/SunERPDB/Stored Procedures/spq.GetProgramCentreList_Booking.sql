SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetProgramCentreList_Booking]
/*
	Description:
	************
	單場單次 ／ 客人編輯 -> 訂務 list

	Remarks: 
	********

	Example Execution:
	******************
	exec [spq].[GetProgramCentreList_Booking] 1
	*/
    @pProgramCentreRID BIGINT
AS
BEGIN
     SET NOCOUNT ON;

	
	DECLARE 
		@sProgramCentreRID			BIGINT = @pProgramCentreRID; 

	--DECLARE @sResult TABLE
	--(
	--	RecType VARCHAR(50),
	--	RecContent  NVARCHAR(500),
	--	CurrCode	VARCHAR(3),
	--	Amount		NUMERIC(18,4),
	--	CreateDateTime DATETIME2(7),
	--	RecStatus   VARCHAR(10)
	--)
	--SELECT * FROM @sResult; RETURN;
	
	
	CREATE TABLE #sLimoCheckPointTitle (
		LimoOrderRid		BIGINT,
		CheckPointTitle		NVARCHAR(500)
	)

	CREATE TABLE #sBooking (
		RecType			NVARCHAR(50),
		RecContent		NVARCHAR(500),
		CurrCode		VARCHAR(3),
		Amount			NUMERIC(18,4),
		CreateDateTime	DATETIME2(7),
		RecStatus		NVARCHAR(10)
	)

	CREATE TABLE #sBookingRefTable (
		RowID		BIGINT,
		RefTable	VARCHAR(50),
		RefRID		BIGINT,
		Amount		NUMERIC(18,4),
		CurrCode	VARCHAR(3)
	)

	INSERT INTO #sBookingRefTable
	(
	    RowID,
	    RefTable,
		RefRID,
		Amount,
		CurrCode
	)
	SELECT 
		pcd.RowID,
		RefTable,
		RefRID,
		pcd.Amount,
		pcd.CurrCode
	FROM dbo.ProgramCentreDtl pcd
	WHERE 
		pcd.ProgramCentreRID = @sProgramCentreRID 
		AND pcd.RecType = 'BOOKING' 
		AND pcd.RecStatus = 'A'

	-- 酒店, eBookingRoom
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingRoom tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingRoom'

	-- 門票, eBookingShow
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingShow tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingShow'

	-- 餐聽, eBookingRestaurant
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingRestaurant tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingRestaurant'

	-- 直升機, eBookingHeli
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingHeli tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingHeli'

	-- 機票, eBookingAirTicket
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingAirTicket tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingAirTicket'

	-- 船票, eBookingFerry
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingFerry tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingFerry'

	-- 私人飛機, eBookingPrivatePlane
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingPrivatePlane tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingPrivatePlane'


	-- 警察開路, eBookingLeading
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingLeading tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingLeading'

	-- 流動登機, eBookingCheckInService
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingCheckInService tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingCheckInService'

	-- 機場貴賓服務 eBookingPickUpService
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingPickUpService tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingPickUpService'

	-- 導遊, eBookingTourGuide
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT
		ISNULL(aa.SubType, '') AS RecType,
		ISNULL(aa.Title + CHAR(10) + aa.SubTitle, N'') AS RecContent,
		sbrt.CurrCode,
		sbrt.Amount,
		tmp.wCrtDt AS CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingTourGuide tmp
		ON sbrt.RefRID = tmp.RowID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa 
		ON sbrt.RefTable = aa.RefTable 
		AND sbrt.RefRID = aa.RefRID 
		AND ActivityType = 'BOOKING' 
		AND RecSource = 'CRM'
	WHERE 
		sbrt.RefTable = 'eBookingTourGuide'

	-- 簽證 eBookingVisa
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT 
		N'簽證' AS RecType,
		N'預訂編號: ' +  eb.wRefNo + CHAR(10) + N'類型：簽證' AS RecContent,
		ebv.wCurrCode,
		ebv.wExpAmt,
		eb.wCrtDt,
		mlu.wTitle
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingVisa ebv
		ON sbrt.RefRID = ebv.RowID
	INNER JOIN crm.dbo.eBooking eb
		ON eb.RowID = ebv.wBookingRid
	INNER JOIN crm.dbo.mLookUp mlu
		ON mlu.wCode = ebv.wBookingStatus
		AND mlu.wType = 'VISA_APPLICATION_STATUS'
		AND mlu.wLangCd = 'zh-tw'
		AND mlu.wStatus = 'A'
	WHERE
		sbrt.RefTable = 'eBookingVisa'

	-- 旅遊套票 eBookingTravelPackage
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT 
		N'旅遊套票' AS RecType,
		N'預訂編號: ' +  eb.wRefNo + CHAR(10) + N'類型：旅遊套票' AS RecContent,
		ebtp.wCurrCode,
		ebtp.wExpAmt,
		eb.wCrtDt,
		mlu.wTitle
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eBookingTravelPackage ebtp
		ON sbrt.RefRID = ebtp.RowID
	INNER JOIN crm.dbo.eBooking eb
		ON eb.RowID = ebtp.wBookingRid
	INNER JOIN crm.dbo.mLookUp mlu
		ON mlu.wCode = ebtp.wBookingStatus
		AND mlu.wType = 'TRAVEL_PACKAGE_STATUS'
		AND mlu.wLangCd = 'zh-tw'
		AND mlu.wStatus = 'A'
	WHERE
		sbrt.RefTable = 'eBookingTravelPackage'

	-- 其它消費 eAdditionalExpense
	INSERT INTO #sBooking
	(
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	)
	SELECT 
		N'其他消費' AS RecType,
		N'預訂編號: ' +  eb.wRefNo + CHAR(10) + N'類型：其他消費' AS RecContent,
		eae.wCurrCode,
		eae.wExpAmt,
		eb.wCrtDt,
		mlu.wTitle
	FROM #sBookingRefTable sbrt
	INNER JOIN CRM.dbo.eAdditionalExpense eae
		ON sbrt.RefRID = eae.RowID
	INNER JOIN crm.dbo.eBooking eb
		ON eb.RowID = eae.wBookingRid
	INNER JOIN crm.dbo.mLookUp mlu
		ON mlu.wCode = eae.wBookingStatus
		AND mlu.wType = 'ADDITIONAL_EXPENSES_STATUS'
		AND mlu.wLangCd = 'zh-tw'
		AND mlu.wStatus = 'A'
	WHERE
		sbrt.RefTable = 'eAdditionalExpense'

	-- insert from eLimoOrderDtl
	INSERT INTO #sLimoCheckPointTitle
	(
	    LimoOrderRid,
	    CheckPointTitle
	)
	SELECT
		elod.wLimoOrderRid AS LimoOrderRid, 
		STRING_AGG(elod.wCheckpointTitle, N'>') AS CheckPointTitle
	FROM dbo.ProgramCentreDtl pcd
	INNER JOIN RollsMary.dbo.eLimoOrderDtl elod
		ON elod.wLimoOrderRid = pcd.RefRID
	WHERE 
		pcd.ProgramCentreRID = @sProgramCentreRID 
		AND pcd.RecType = 'LIMO'
	GROUP BY elod.wLimoOrderRid

	;WITH cteLimoOrder AS (
		SELECT 
			slcpt.LimoOrderRid,
			slcpt.CheckPointTitle + N' | '  + elo.wPlateNo AS LimoContent,
			elo.wCreateDateTime AS CreateDateTime
		FROM #sLimoCheckPointTitle slcpt
		INNER JOIN RollsMary.dbo.eLimoOrder elo
			ON slcpt.LimoOrderRid = elo.RowID
	)
	SELECT 
		N'LIMO' AS RecType,
		clo.LimoContent AS RecContent,
		pcd.CurrCode,
		pcd.Amount,
		clo.CreateDateTime,
		ISNULL(aa.ShowStatus, '') AS RecStatus
	FROM cteLimoOrder clo 
	INNER JOIN dbo.ProgramCentreDtl pcd
	ON clo.LimoOrderRid = pcd.RefRID
	LEFT JOIN SUNERP_Warehouse.dbo.AgentActivity aa -- added on 22/01/2020
	ON aa.RefRID = clo.LimoOrderRid AND aa.SubType = 'LIMO' AND aa.ActivityType = 'BOOKING'
	WHERE pcd.ProgramCentreRID = @sProgramCentreRID
	AND pcd.RecStatus = 'A'
	UNION ALL
	SELECT 
		RecType,
		RecContent,
		CurrCode,
		Amount,
		CreateDateTime,
		RecStatus
	FROM #sBooking


	IF OBJECT_ID('tempdb..#sLimoCheckPointTitle') IS NOT NULL
		DROP TABLE #sLimoCheckPointTitle
	IF OBJECT_ID('tempdb..#sBooking') IS NOT NULL
		DROP TABLE #sBooking
	IF OBJECT_ID('tempdb..#sBookingRefTable') IS NOT NULL
		DROP TABLE #sBookingRefTable
END
GO
