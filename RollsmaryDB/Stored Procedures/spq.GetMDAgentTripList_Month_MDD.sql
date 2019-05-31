SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAgentTripList_Month_MDD] (
	/*
		EXEC [spq].[GetMDAgentTripList_Month_MDD] '201710','2017-10-06',10,'',1000000124,'201709',N'<DataSet xmlns=""><Record wFieldName="wGroupType" wType="COMBOBOX" wCondition="EQUAL" wValue="PRODUCT_ROLLING_A"/></DataSet>'
		版面：市場部-->客戶跟進及追蹤-->客戶旅途追蹤-->右邊ListView
	*/
	@pYearMth			VARCHAR(6),
	@pCurrDate			DATE,	
	@pCompNo			INT,
	@pLineGrp			VARCHAR(50) = '',
	@pUsrRid			BIGINT,
	@pConditionYearMth  VARCHAR(6),
	@pConditionXML		XML,
	@pRole			VARCHAR(10),
	@pTeamRID		     BIGINT
)
AS
BEGIN
	SET NOCOUNT ON

	--DBML
	--DECLARE @rtn TABLE (
	--   RowID bigint, 
	--   wAgentCodeIn varchar(14), 
	--   wAgentCode_Display nvarchar(30), 
	--   wCName nvarchar(30), 
	--   wNickName nvarchar(30), 
	--   wTripTitle nvarchar(30), 
	--   wTripDateStr nvarchar(50), 
	--   wTripType varchar(10), 
	--   wReason varchar(5), 
	--   wReasonStr nvarchar(3000), 
	--   wTripDateStrForDtl nvarchar(30), 
	--   wMDAgentCodeIn nvarchar(14), 
	--   wMDBossCName nvarchar(30), 
	--   wMDBossNickName nvarchar(40)
	--)
	--SELECT * FROM @rtn r RETURN
	--

	DECLARE @sLocationGrp		VARCHAR(15),
			@sMDAgentListCount	INT,
			@pSpGroupCode		VARCHAR(50),

			@cAgentCodeIn		VARCHAR(14),
			@cTripType			VARCHAR(10), --ROLLING/TRAVEL   即是 轉碼/旅遊
			
			@cAgentCodeInCon	VARCHAR(20),
			@cTripTypeCon       VARCHAR(20)

	DECLARE @sAgentTripList TABLE(
		RowID				BIGINT,
		wAgentCodeIn		VARCHAR(14),
		wAgentCode_Display	NVARCHAR(30),
		wCName	            NVARCHAR(30),
		wNickName			NVARCHAR(30),
		wTripTitle	        NVARCHAR(30),
		wTripDateStr        NVARCHAR(50),
		wTripType           VARCHAR(10),
		wReason             VARCHAR(5), 
		wReasonStr          NVARCHAR(3000),
		wTripDateStrForDtl  NVARCHAR(30),
		wMDAgentCodeIn				NVARCHAR(14),
		wMDBossCName				NVARCHAR(30),
		wMDBossNickName				NVARCHAR(40)
	)

	DECLARE @sTmpAgentList TABLE(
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
	INSERT INTO @sTmpAgentList(wUsrRiD,wRole,wAgentCodeIn)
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

	INSERT INTO @sAgentTripList(RowID,wAgentCodeIn,wAgentCode_Display,wCName,wNickName,wTripTitle,wTripDateStr,wTripType,wReason,wReasonStr,wTripDateStrForDtl,wMDAgentCodeIn,wMDBossCName,wMDBossNickName)
	SELECT 0 AS RowID,aa.wAgentCodeIn,ma.wAgentCode_Display,ma.wCName,ma.wNickName,'-' AS wTripTitle,'-' AS wTripDateStr,'-' AS wTripType,
			IIF(SUM(IIF(aa.wReminder = 'Y',1,0)) > 0,'H,L','H') AS wReason, -- 原因
			'' AS wReasonStr, -- 原因
			N'行程內容(尚未有旅程)' AS wTripDateStrForDtl,
			md.wAgentCodeIn, md.wCName, md.wNickName AS wMDBossNickName
	FROM dbo.eAgentActivities aa WITH(NOLOCK)
	LEFT JOIN dbo.eTripDtl td WITH(NOLOCK) ON td.wAgentActivitiesRid = aa.RowID AND td.wStatus = 'A'
	INNER JOIN @sTmpAgentList tal ON tal.wAgentCodeIn = aa.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON aa.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent md WITH(NOLOCK) ON md.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND md.wAuthIdentity ='MDBOSS' AND md.wType = 'AUTH' AND md.wStatus='A'
	WHERE((ISNULL(@pYearMth,'')  <> '' AND ((CONVERT(VARCHAR(6), aa.wStartDateTime, 112) = @pYearMth) OR 
				                            (CONVERT(VARCHAR(6), aa.wEndDateTime, 112) = @pYearMth) OR
				                            (CONVERT(VARCHAR(6), aa.wStartDateTime, 112) <= @pYearMth AND CONVERT(VARCHAR(6), aa.wEndDateTime, 112) >= @pYearMth))) OR
			(ISNULL(@pCurrDate,'')  <> '' AND ((CONVERT(DATE, aa.wStartDateTime) = @pCurrDate) OR 
				                                (CONVERT(DATE, aa.wEndDateTime) = @pCurrDate) OR
				                                (CONVERT(DATE, aa.wStartDateTime) <= @pCurrDate AND CONVERT(DATE, aa.wEndDateTime) >= @pCurrDate)))) AND
			(@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
			(ISNULL(@cAgentCodeIn,'') = '' OR (aa.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
			aa.wLocationGrp = @sLocationGrp AND
			aa.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
			aa.wStatus = 'A' AND
			td.RowID IS NULL --在eTripDtl裡面沒有的顯示為“紅色！”
	GROUP BY aa.wAgentCodeIn,ma.wAgentCode_Display,ma.wCName,ma.wNickName, md.wAgentCodeIn, md.wCName, md.wNickName

	INSERT INTO @sAgentTripList(RowID,wAgentCodeIn,wAgentCode_Display,wCName,wNickName,wTripTitle,wTripDateStr,wTripType,wReason,wReasonStr,wTripDateStrForDtl,wMDAgentCodeIn,wMDBossCName,wMDBossNickName)
	SELECT t.RowID,t.wAgentCodeIn,ma.wAgentCode_Display,ma.wCName,ma.wNickName,t.wTripTitle,CONCAT(CAST(t.wStartDateTime AS DATE),N' 至 ',CAST(t.wEndDateTime AS DATE),'(',ISNULL(wTripDtlCnt,0),')') AS wTripDateStr,t.wTripType,
			IIF(ntd.wReminderCnt > 0,'L,N','N') AS wReason,-- 原因
			'' AS wReasonStr, -- 原因
			CONCAT(DATEPART(YEAR,t.wStartDateTime),N'年',DATEPART(MONTH,t.wStartDateTime),N'月',DATEPART(DAY,t.wStartDateTime),N'日',N'-',
			IIF(DATEPART(YEAR,t.wStartDateTime) <> DATEPART(YEAR,t.wEndDateTime),CONCAT(DATEPART(YEAR,t.wEndDateTime),N'年'),''),
			IIF(DATEPART(MONTH,t.wStartDateTime) <> DATEPART(MONTH,t.wEndDateTime),CONCAT(DATEPART(MONTH,t.wEndDateTime),N'月'),''),
			DATEPART(DAY,t.wEndDateTime),N'日') AS wTripDateStrForDtl,
			md.wAgentCodeIn, md.wCName, md.wNickName AS wMDBossNickName
	FROM dbo.eTrip t WITH(NOLOCK) 
	INNER JOIN @sTmpAgentList tal ON tal.wAgentCodeIn = t.wAgentCodeIn
	INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON t.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN dbo.mAgent md WITH(NOLOCK) ON md.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND md.wAuthIdentity ='MDBOSS' AND md.wType = 'AUTH' AND md.wStatus='A'
	INNER JOIN(
			  SELECT td.wTripRid,
					SUM(IIF(((ISNULL(@pYearMth,'')  <> '' AND (CONVERT(VARCHAR(6), room.wStartDate, 112) = @pYearMth)) OR
							(ISNULL(@pCurrDate,'')  <> '' AND (CONVERT(DATE, room.wStartDate) = @pCurrDate))) AND
							((ISNULL(@pYearMth,'')  <> '' AND (CONVERT(VARCHAR(6), room.wEndtDate, 112) = @pYearMth)) OR
							 (ISNULL(@pCurrDate,'')  <> '' AND (CONVERT(DATE, room.wEndtDate) = @pCurrDate))),2,1)) AS wTripDtlCnt,
					SUM(IIF(aa.wReminder = 'Y',1,0)) AS wReminderCnt
			  FROM dbo.eTripDtl td WITH(NOLOCK)
			  INNER JOIN dbo.eAgentActivities aa WITH(NOLOCK) ON aa.RowID = td.wAgentActivitiesRid
			  LEFT JOIN CRM.dbo.eBooking AS b WITH(NOLOCK) ON td.wTableName = 'eBooking' AND b.RowID = td.wTableRid AND b.wBookingType = 'ROOM' --因為酒店 要分成 酒店入住 和 酒店退房
			  LEFT JOIN CRM.dbo.eBookingRoom AS room WITH(NOLOCK) ON room.wBookingRid = b.RowID	
			  WHERE ((ISNULL(@pYearMth,'') <> '' AND ((CONVERT(VARCHAR(6), aa.wStartDateTime, 112) = @pYearMth) OR 
													   (CONVERT(VARCHAR(6), aa.wEndDateTime, 112) = @pYearMth))) OR
					 (ISNULL(@pCurrDate,'') <> '' AND ((CONVERT(DATE, aa.wStartDateTime) = @pCurrDate) OR 
													   (CONVERT(DATE, aa.wEndDateTime) = @pCurrDate)))) AND
					td.wTableName IN ('eBooking','eLimoOrder','eCustWinLossTran') AND
				    td.wStatus = 'A' AND
					aa.wStatus = 'A'
			  GROUP BY td.wTripRid) AS ntd  ON ntd.wTripRid = t.RowID
	WHERE ((ISNULL(@pYearMth,'')  <> '' AND ((CONVERT(VARCHAR(6), t.wStartDateTime, 112) = @pYearMth) OR 
				                             (CONVERT(VARCHAR(6), t.wEndDateTime, 112) = @pYearMth) OR
				                             (CONVERT(VARCHAR(6), t.wStartDateTime, 112) <= @pYearMth AND CONVERT(VARCHAR(6), t.wEndDateTime, 112) >= @pYearMth))) OR
		   (ISNULL(@pCurrDate,'')  <> '' AND ((CONVERT(DATE, t.wStartDateTime) = @pCurrDate) OR 
				                              (CONVERT(DATE, t.wEndDateTime) = @pCurrDate) OR
				                              (CONVERT(DATE, t.wStartDateTime) <= @pCurrDate AND CONVERT(DATE, t.wEndDateTime) >= @pCurrDate)))) AND
		  (@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) AND
		  (ISNULL(@cAgentCodeIn,'') = '' OR (t.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL')) AND
		  (ISNULL(@cTripType,'') = '' OR (t.wTripType = @cTripType AND @cTripTypeCon = 'EQUAL')) AND
		  t.wLocationGrp = @sLocationGrp AND
		  t.wStatus IN ('O','A','C')


	SELECT RowID,wAgentCodeIn,wAgentCode_Display,wCName, wNickName, wTripTitle,
		  wTripDateStr,wTripType,wReason,wReasonStr,wTripDateStrForDtl, 
		  wMDAgentCodeIn, wMDBossCName, wMDBossNickName
	FROM @sAgentTripList

	IF OBJECT_ID('tempdb..#sCon') IS NOT NULL
		DROP TABLE #sCon
	IF OBJECT_ID('tempdb..#sMDAgentList') IS NOT NULL
		DROP TABLE #sMDAgentList
END





GO
