SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentTripList_MonthSchedule_MDD] (
	/*
		EXEC [spq].[GetMDAgentTripList_MonthSchedule_MDD] '2017-06-28','2017-08-01',10,'',1000000124,'201709',N'<DataSet xmlns=""><Record wFieldName="wGroupType" wType="COMBOBOX" wCondition="EQUAL" wValue="PRODUCT_ROLLING_A"/></DataSet>'
		版面：市場部-->客戶跟進及追蹤-->客戶旅途追蹤
	*/
	@pFromDate			DATE,	
	@pToDate			DATE,
	@pCompNo			INT,
	@pLineGrp			VARCHAR(50) = '',
	@pUsrRid			BIGINT,
	@pConditionYearMth  VARCHAR(6),
	@pConditionXML		XML,
	@pRole		     VARCHAR(10),
	@pTeamRID		     BIGINT
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sCurrDate			DATE,
			@sLocationGrp		VARCHAR(15),
			@sMDAgentListCount	INT,
			@pSpGroupCode		VARCHAR(50),

			@cAgentCodeIn		VARCHAR(14),
			@cTripType			VARCHAR(10), --ROLLING/TRAVEL   即是 轉碼/旅遊
			
			@cAgentCodeInCon	VARCHAR(20),
			@cTripTypeCon       VARCHAR(20)

	--DBML
	--DECLARE @rtn TABLE (
	--	wDate		DATE,
	--	wReason		VARCHAR(5),
	--	wReasonStr	NVARCHAR(3000),
	--	wAgentCnt	INT
	--)
	--SELECT * FROM @rtn r RETURN
	 

	CREATE TABLE #sDateFrame(
	    wDate	DATE
	)

	CREATE TABLE #sAgentTripList(
		wAgentCodeIn VARCHAR(14),
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wReason VARCHAR(5),
		wReasonStr NVARCHAR(3000)
	)

	CREATE TABLE #sTmpAgentList(
		wUsrRiD BIGINT,
		wRole VARCHAR(10),
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sMDAgentList (
		wAgentCodeIn VARCHAR(14)
	);

	/***********************************Search Condition***********************************/
	SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;
	--SELECT * FROM #sCon;

	SELECT @cAgentCodeIn = CAST(sc.wValue AS VARCHAR(14)), @cAgentCodeInCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'UC_AGENT';
	SELECT @cTripType = CAST(sc.wValue AS VARCHAR(15)), @cTripTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wTripType';

	SELECT @pSpGroupCode = CAST(sc.wValue AS VARCHAR(50)) FROM #sCon AS sc WHERE sc.wFieldName = 'wGroupType';
	INSERT INTO #sMDAgentList(wAgentCodeIn) EXEC spq.GetMD_AgentList_DataAnalysisDtl @pUsrRid,@pConditionYearMth,@pLineGrp,@pSpGroupCode,@pRole,@pTeamRID;
	SET @sMDAgentListCount = (SELECT COUNT(smal.wAgentCodeIn) FROM #sMDAgentList smal)

	--獲取User跟進的戶口   (如果是Leader的話，要同時獲取Member的跟進戶口)
	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wRole, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
		UNION ALL
		SELECT RowID, wUsrRID, wRole, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
	)
	INSERT INTO #sTmpAgentList(wUsrRiD,wRole,wAgentCodeIn)
	SELECT etm.wUsrRID,etm.wRole,maf.wAgentCodeIn
	FROM cteAllTeamMembers etm WITH(NOLOCK)
	INNER JOIN dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wUsrRid = etm.wUsrRID
	INNER JOIN dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wOrgRID = mafd.wAgentFollowRid
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = maf.wAgentCodeIn
	LEFT JOIN #sMDAgentList mda ON ma.wAgentCodeIn = mda.wAgentCodeIn
	WHERE etm.wTeamRID = @pTeamRID AND
		  ((@pRole = 'MEMBER' AND etm.wUsrRID = @pUsrRid) OR (@pRole = 'VP' OR @pRole = 'DIRECTOR' OR @pRole = 'MANAGER' OR @pRole = 'LEADER')) AND
		  etm.wStatus = 'A' AND
		  etm.wYearMth = '' AND
		  maf.wStatus = 'A' AND
		  maf.wYearMth = '' AND
		  mafd.wUsrRid = etm.wUsrRID AND
		  mafd.wStatus = 'A' AND
		  mafd.wYearMth = '' AND
		  (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp) AND
		  ((@sMDAgentListCount > 0 AND mda.wAgentCodeIn IS NOT NULL) OR (ISNULL(@sMDAgentListCount, 0) = 0 AND ISNULL(@pSpGroupCode, '') = ''))
	GROUP BY etm.wUsrRID,etm.wRole,maf.wAgentCodeIn

	SELECT @sLocationGrp = wLocationGrp
	FROM dbo.mCompany
	WHERE wCompNo = @pCompNo AND 
		  wStatus = 'A'


	--獲取時間段內的所有時間
	SET @sCurrDate = @pFromDate
	WHILE @sCurrDate BETWEEN @pFromDate AND @pToDate
	BEGIN
	   INSERT INTO #sDateFrame(wDate)
	   VALUES  (@sCurrDate)

	   SET @sCurrDate = DATEADD(DAY,1,@sCurrDate)
	END

	INSERT INTO #sAgentTripList
	SELECT aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime,'H' AS wReason, -- 原因
			'' AS wReasonStr -- 原因備註
	FROM dbo.eAgentActivities aa WITH(NOLOCK)
	LEFT JOIN dbo.eTripDtl td WITH(NOLOCK) ON td.wAgentActivitiesRid = aa.RowID AND td.wStatus = 'A'
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = aa.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON aa.wAgentCodeIn = ma.wAgentCodeIn
	WHERE(@pFromDate <= CAST(aa.wStartDateTime AS DATE) AND @pToDate >= CAST(aa.wStartDateTime AS DATE) OR
			(@pFromDate <= CAST(aa.wEndDateTime AS DATE) AND @pToDate >= CAST(aa.wEndDateTime AS DATE)) OR
			(@pFromDate >=  CAST(aa.wStartDateTime AS DATE) AND @pToDate <=  CAST(aa.wEndDateTime AS DATE)) ) AND 
			(@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
			(ISNULL(@cAgentCodeIn,'') = '' OR (aa.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
			aa.wLocationGrp = @sLocationGrp AND
			aa.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
			aa.wStatus = 'A' AND
			td.RowID IS NULL --在eTripDtl裡面沒有的顯示為“紅色！”
	GROUP BY aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime

	--黃色的鈴，即是有多少戶口有設定了reminder（eAgentActiveities的wReminder = 'Y'）
	INSERT INTO #sAgentTripList
	SELECT aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime,'L' AS wReason, -- 原因
			'' AS wReasonStr -- 原因備註
	FROM dbo.eAgentActivities aa WITH(NOLOCK)
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = aa.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON aa.wAgentCodeIn = ma.wAgentCodeIn
	WHERE(@pFromDate <= CAST(aa.wStartDateTime AS DATE) AND @pToDate >= CAST(aa.wStartDateTime AS DATE) OR
		 (@pFromDate <= CAST(aa.wEndDateTime AS DATE) AND @pToDate >= CAST(aa.wEndDateTime AS DATE)) OR
		 (@pFromDate >=  CAST(aa.wStartDateTime AS DATE) AND @pToDate <=  CAST(aa.wEndDateTime AS DATE)) ) AND 
		 (@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
		 (ISNULL(@cAgentCodeIn,'') = '' OR (aa.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
		 aa.wLocationGrp = @sLocationGrp AND
		 aa.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
		 aa.wStatus = 'A' AND
		 aa.wReminder = 'Y'
	GROUP BY aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime

	--當日有行程而且行程已有Trip包裹人數
	INSERT INTO #sAgentTripList(wAgentCodeIn,wStartDateTime,wEndDateTime,wReason,wReasonStr)
	SELECT aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime,'N' AS wReason,	-- 原因
			'' AS wReasonStr -- 原因備註
	FROM dbo.eTrip t WITH(NOLOCK) 
	INNER JOIN dbo.eTripDtl td WITH(NOLOCK) ON td.wTripRid = t.RowID 
	INNER JOIN dbo.eAgentActivities aa WITH(NOLOCK) ON aa.RowID = td.wAgentActivitiesRid
	INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = aa.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON t.wAgentCodeIn = ma.wAgentCodeIn
	WHERE(@pFromDate <= CAST(aa.wStartDateTime AS DATE) AND @pToDate >= CAST(aa.wStartDateTime AS DATE) OR
		 (@pFromDate <= CAST(aa.wEndDateTime AS DATE) AND @pToDate >= CAST(aa.wEndDateTime AS DATE)) OR
		 (@pFromDate >=  CAST(aa.wStartDateTime AS DATE) AND @pToDate <=  CAST(aa.wEndDateTime AS DATE)) ) AND 
		 (@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
		 (ISNULL(@cAgentCodeIn,'') = '' OR (t.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
		 (ISNULL(@cTripType,'') = '' OR (t.wTripType = @cTripType AND @cTripTypeCon = 'EQUAL')) AND
		 t.wLocationGrp = @sLocationGrp AND
		 t.wStatus IN('O','A','C')  AND
		 td.wStatus = 'A' AND
		 td.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
		 aa.wStatus = 'A'
	GROUP BY aa.wAgentCodeIn,aa.wStartDateTime,aa.wEndDateTime

	SELECT df.wDate,atl.wReason,atl.wReasonStr,COUNT(DISTINCT atl.wAgentCodeIn) AS wAgentCnt
	FROM #sDateFrame df
	INNER JOIN #sAgentTripList atl ON 1 = 1
	WHERE df.wDate = CONVERT(DATE,atl.wStartDateTime) OR  --2017-11-13 當天發生的事，不看中間的時間
		  df.wDate = CONVERT(DATE,atl.wEndDateTime)
	GROUP BY df.wDate,atl.wReason,atl.wReasonStr

	IF OBJECT_ID('tempdb..#sDateFrame') IS NOT NULL
		DROP TABLE #sDateFrame
	IF OBJECT_ID('tempdb..#sAgentTripList') IS NOT NULL
		DROP TABLE #sAgentTripList
	IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
		DROP TABLE #sTmpAgentList
	IF OBJECT_ID('tempdb..#sCon') IS NOT NULL
		DROP TABLE #sCon
	IF OBJECT_ID('tempdb..#sMDAgentList') IS NOT NULL
		DROP TABLE #sMDAgentList
END



GO
