SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustWinLossTranList_MDD_Offline] (
    /*
		版面:查數易-->最近輸贏數
		exec [spq].[GetCustWinLossTranList] '1000010180','','20120101','20171001','','','',20,1,''
	  */
    @pAgentCodeIn	  VARCHAR(14),
    @pLineGrp AS	  VARCHAR(2),
    @pStartDate AS	  DATETIME,
    @pEndDate AS	  DATETIME,
    @pPlayType AS	  VARCHAR(10),
    @pChipType AS	  VARCHAR(1),
    @pSort AS		  VARCHAR(200),
    @pConditionXML AS XML,
    @pPageSize		  INT		 = 20,
    @pPageNum		  INT		 = 1,
    @pMsg AS		  NVARCHAR(100) OUTPUT
)
AS
BEGIN TRY
    SET NOCOUNT ON;

    /* For dbml */
    --DECLARE @sRtn TABLE (
	   --[RowID]			BIGINT,
	   --[wCompLocation]		VARCHAR(50),
	   --[wCompLocationGrp]	VARCHAR(15),
	   --[wCompNo]			INT,
	   --[wCageCodeIn]		VARCHAR(14),
	   --[wRollTranNo]		VARCHAR(14),
	   --[wDate]			DATE,
	   --[wCustName]		NVARCHAR(30),
	   --[wCapitalAmt]		NUMERIC(18, 4),
	   --[wCapitalRemark]	NVARCHAR(1000),
	   --[wLeaveRemark]		NVARCHAR(200),
	   --[wCustRemark]		NVARCHAR(200),
	   --[wLikeRemark]		NVARCHAR(200),
	   --[wStartTime]		DATETIME2(7),
	   --[wEndTime]			DATETIME2(7),
	   --[wWinLoss]			NUMERIC(18, 4),
	   --[wWinLossHKD]		NUMERIC(18, 4),
	   --[wTableCodeIn]		VARCHAR(14),
	   --[wRealStartTime]	DATETIME2(7),
	   --[wCurrCode]		VARCHAR(3),
	   --[wFxRate]			NUMERIC(12, 6),
	   --[wOperateType]		VARCHAR(5),
	   --[wPlayType]		VARCHAR(10),
	   --[wRealEndTime]		DATETIME2(7),
	   --[wStatus]			CHAR(1),
	   --[wRemark]			NVARCHAR(200),
	   --[wUpdBy]			BIGINT,
	   --[wUpdDt]			DATETIME2(7),
	   --[wAgentCodeIn]		VARCHAR(14),
	   --[wAgentCode]		NVARCHAR(20),
	   --[wCardCode]		NVARCHAR(5),
	   --[wLineGrp]			NVARCHAR(10),
	   --[wViewGrp]			NVARCHAR(10),
	   --[wAgentCName]		NVARCHAR(30),
	   --[wAgentEName]		NVARCHAR(40),
	   --[wCreateDate]		DATETIME2(7),
	   --[wAccountType]		VARCHAR(10),
	   --[wSort1]			NVARCHAR(20),
	   --[wSort2]			NVARCHAR(20),
	   --[wSort3]			NVARCHAR(20),
	   --[wMthInterestAmt]	NUMERIC(38, 6),
	   --[wStoreCashChip]	NUMERIC(38, 6),
	   --[wCustomerRid]		BIGINT,
	   --[wAgentStaffName]	NVARCHAR(50),
	   --[wUpdByCName]		NVARCHAR(30),
	   --[wCompCName]		NVARCHAR(30),
	   --[wRollingAmt]		NUMERIC(18, 4),
	   --[wBatchNo]			VARCHAR(14),
	   --[wAgentCode_Display] NVARCHAR(30),
	   --[wTableName]		NVARCHAR(30),
	   --[wRoomCName]		NVARCHAR(50),
	   --[wEliteCodeIn]		VARCHAR(14),
	   --[wIsOperateTran]	CHAR(1),
	   --[wOperateTranDtlRID] BIGINT,
	   --[wOpStatusOperate]	VARCHAR(5),
	   --[wOpStatusPlace]	VARCHAR(5),
	   --[wOpAmount]		NUMERIC(18, 4),
	   --[wOpRolling]		NUMERIC(18, 4),
	   --[wOpWinLoss]		NUMERIC(18, 4),
	   --[wRouteUsrID]		VARCHAR(50),
	   --[wRouteSessionID]	VARCHAR(50),
	   --[wRefNoBPlay]		VARCHAR(200),
	   --[wBPlaySeqNo]		INT,
	   --[wAgentType]		VARCHAR(15),
	   --[wCnt]			INT
    --);

    --SELECT * FROM @sRtn; RETURN;


    DECLARE
	   @cCompNo	    INT,
	   @cCustName	    NVARCHAR(30),
	   @cCapitalRemark NVARCHAR(1000),
	   @cLeaveRemark   NVARCHAR(200),
	   @cStartTime	    DATETIME2(7),
	   @cEndTime	    DATETIME2(7),
	   @cWinLoss	    NUMERIC(18, 4),
	   @cWinLossHKD    NUMERIC(18, 4),
	   @cCurrCode	    VARCHAR(3),
	   @cRemark	    NVARCHAR(200),
	   @cPlayType	    VARCHAR(10),
	   @cRefNoBPlay    VARCHAR(200);

    DECLARE
	   @cCompNoCon	  VARCHAR(20),
	   @cCustNameCon	  VARCHAR(20),
	   @cCapitalRemarkCon VARCHAR(20),
	   @cLeaveRemarkCon	  VARCHAR(20),
	   @cStartTimeCon	  VARCHAR(20),
	   @cEndTimeCon	  VARCHAR(20),
	   @cWinLossCon	  VARCHAR(20),
	   @cWinLossHKDCon	  VARCHAR(20),
	   @cCurrCodeCon	  VARCHAR(20),
	   @cRemarkCon		  VARCHAR(20),
	   @cPlayTypeCon	  VARCHAR(20),
	   @cRefNoBPlayCon	  VARCHAR(20);

    /***********************************Search Condition***********************************/
    SELECT * INTO #sCon FROM RollsMary.dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

    SELECT @cCompNo = CAST(sc.wValue AS NVARCHAR(30)), @cCompNoCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCompNo';
    SELECT @cCustName = CAST(sc.wValue AS NVARCHAR(30)), @cCustNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCustName';
    SELECT @cCapitalRemark = CAST(sc.wValue AS NVARCHAR(1000)), @cCapitalRemarkCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCapitalRemark';
    SELECT @cLeaveRemark = CAST(sc.wValue AS NVARCHAR(200)), @cLeaveRemarkCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLeaveRemark';
    SELECT @cStartTime = CAST(sc.wValue AS DATETIME2(7)), @cStartTimeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wStartTime';
    SELECT @cEndTime = CAST(sc.wValue AS DATETIME2(7)), @cEndTimeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wEndTime';
    SELECT @cWinLoss = CAST(sc.wValue AS NUMERIC(18, 4)), @cWinLossCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wWinLoss';
    SELECT @cWinLossHKD = CAST(sc.wValue AS NUMERIC(18, 4)), @cWinLossHKDCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wWinLossHKD';
    SELECT @cCurrCode = CAST(sc.wValue AS VARCHAR(3)), @cCurrCodeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCurrCode';
    SELECT @cRemark = CAST(sc.wValue AS NVARCHAR(200)), @cRemarkCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRemark';
    SELECT @cPlayType = CAST(sc.wValue AS VARCHAR(10)), @cPlayTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wPlayType';
    SELECT @cRefNoBPlay = CAST(sc.wValue AS NVARCHAR(200)), @cRefNoBPlayCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRefNoBPlay';

    --------------------------------------------------------------------------------------------------------------------------------------------------------------

    DECLARE @sOpNewDbFlow VARCHAR(1);
    SET @sOpNewDbFlow = RollsMary.dbo.fnGetIsOpNewDbFlow();

    SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wStartTime_DESC|' ELSE @pSort END;
    SET @pPlayType = ISNULL(@pPlayType, '');

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(ISNULL(@pStartDate, '1900-01-01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBPlayTran VARCHAR(1),
			@sUseArcheCustWinLossTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eBPlayTran';
	SET @sDateTime = ISNULL(@pStartDate, '1900-01-01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheBPlayTran OUTPUT;

	SET @sTable = 'eCustWinLossTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheCustWinLossTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheRollTran OUTPUT;

    ;WITH cteAgentBal AS
    (
	   SELECT
		  mab.wAgentCodeIn,
		  mab.wCurrCode,
		  SUM(mab.wStoreCashChip) AS wStoreCashChip,
		  SUM(mab.wMthInterestAmt) AS wMthInterestAmt
	   FROM RollsMary.dbo.mAgentBal AS mab
	   INNER JOIN RollsMary.dbo.mCompany AS mc ON mab.wCompNo = mc.wCompNo
	   GROUP BY mab.wAgentCodeIn,
			  mab.wCurrCode
    ),
	    cteAllWriteRollTran AS
    (
	   SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRefNoBPlay, wShowType, wIsOperateTran, wCardCode, wAgentStaffName 
	   FROM RollsMary_Offline.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRefNoBPlay, wShowType, wIsOperateTran, wCardCode, wAgentStaffName 
	   FROM RollsMary_Offline.dbo.eRollTran WITH (NOLOCK)
    ),
	    cteAllReadRollTran AS
    (
	   SELECT ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wCurrCode, ert.wRefNoBPlay, ert.wShowType, ert.wIsOperateTran, ert.wCardCode, ert.wAgentStaffName 
	   FROM RollsMary.arch.vwRollTran ert WITH (NOLOCK) 
	   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
	   WHERE wrt.wTranNo IS NULL
	   AND @sUseArcheRollTran = 'Y'
	   UNION ALL
	   SELECT vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wCurrCode, vrt.wRefNoBPlay, vrt.wShowType, vrt.wIsOperateTran, vrt.wCardCode, vrt.wAgentStaffName 
	   FROM RollsMary.dbo.eRollTran vrt WITH (NOLOCK)
	   LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
	   WHERE wrt.wTranNo IS NULL
    ),
	    cteAllRollTran AS
    (
	   SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRefNoBPlay, wShowType, wIsOperateTran, wCardCode, wAgentStaffName 
	   FROM cteAllWriteRollTran
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wTranNo, wCurrCode, wRefNoBPlay, wShowType, wIsOperateTran, wCardCode, wAgentStaffName 
	   FROM cteAllReadRollTran
    ),
	    cteAllBplayTranDtl AS
    (
	   SELECT RowID, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (NOLOCK) WHERE @sUseArcheBPlayTran = 'Y'
    ),
		cteAllWriteCustWinLossTran AS 
	(
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
		wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID
		FROM RollsMary_Offline.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
		wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID 
		FROM RollsMary_Offline.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK) WHERE @sUseArcheCustWinLossTran = 'Y'
	),
		cteAllReadCustWinLossTran AS 
	(
		SELECT ecwlt.RowID, ecwlt.wCompNo, ecwlt.wCageCodeIn, ecwlt.wRollTranNo, ecwlt.wDate, ecwlt.wCapitalAmt, ecwlt.wCapitalRemark, ecwlt.wLeaveRemark, ecwlt.wCustRemark,
		ecwlt.wLikeRemark, ecwlt.wStartTime, ecwlt.wEndTime, ecwlt.wWinLoss, ecwlt.wFxRate, ecwlt.wTableCodeIn, ecwlt.wRealStartTime, ecwlt.wRealEndTime, ecwlt.wCurrCode, ecwlt.wAgentType,
		ecwlt.wOperateType, ecwlt.wPlayType, ecwlt.wStatus, ecwlt.wRemark, ecwlt.wUpdBy, ecwlt.wUpdDt, ecwlt.wCustomerRid, ecwlt.wRollingAmt, ecwlt.wBatchNo, ecwlt.wRouteUsrID, ecwlt.wRouteSessionID
		FROM RollsMary.dbo.eCustWinLossTran AS ecwlt WITH (NOLOCK)
		LEFT JOIN cteAllWriteCustWinLossTran AS wcwlt ON wcwlt.RowID = ecwlt.RowID
		WHERE wcwlt.RowID IS NULL
		UNION ALL
		SELECT vcwlt.RowID, vcwlt.wCompNo, vcwlt.wCageCodeIn, vcwlt.wRollTranNo, vcwlt.wDate, vcwlt.wCapitalAmt, vcwlt.wCapitalRemark, vcwlt.wLeaveRemark, vcwlt.wCustRemark,
		vcwlt.wLikeRemark, vcwlt.wStartTime, vcwlt.wEndTime, vcwlt.wWinLoss, vcwlt.wFxRate, vcwlt.wTableCodeIn, vcwlt.wRealStartTime, vcwlt.wRealEndTime, vcwlt.wCurrCode, vcwlt.wAgentType,
		vcwlt.wOperateType, vcwlt.wPlayType, vcwlt.wStatus, vcwlt.wRemark, vcwlt.wUpdBy, vcwlt.wUpdDt, vcwlt.wCustomerRid, vcwlt.wRollingAmt, vcwlt.wBatchNo, vcwlt.wRouteUsrID, vcwlt.wRouteSessionID
		FROM RollsMary.arch.vwCustWinLossTran AS vcwlt WITH (NOLOCK) 
		LEFT JOIN cteAllWriteCustWinLossTran AS wcwlt ON wcwlt.RowID = vcwlt.RowID
		WHERE wcwlt.RowID IS NULL
		AND @sUseArcheCustWinLossTran = 'Y'
	),
		cteAllCustWinLossTran AS 
	(
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
		wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID
		FROM cteAllWriteCustWinLossTran
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wRollTranNo, wDate, wCapitalAmt, wCapitalRemark, wLeaveRemark, wCustRemark,
		wLikeRemark, wStartTime, wEndTime, wWinLoss, wFxRate, wTableCodeIn, wRealStartTime, wRealEndTime, wCurrCode, wAgentType,
		wOperateType, wPlayType, wStatus, wRemark, wUpdBy, wUpdDt, wCustomerRid, wRollingAmt, wBatchNo, wRouteUsrID, wRouteSessionID 
		FROM cteAllReadCustWinLossTran
	),
	cteAllOperateTranDtl AS (
		  SELECT eotd.RowID, eotd.wStatusOperate, eotd.wStatusPlace, eotd.wAmount, eotd.wRolling, eotd.wWinLoss, eotd.wRollTranNo FROM dbo.eOperateTranDtl AS eotd
		--   UNION ALL
		--   SELECT votd.RowID, votd.wStatusOperate, votd.wStatusPlace, votd.wAmount, votd.wRolling, votd.wWinLoss, votd.wRollTranNo FROM arch.vwOperateTranDtl AS votd
	),
	cteAllRollTranDtlBPlay AS (
		  SELECT ertdbp.wTranNo, ertdbp.wBPlayTranDtlRID FROM dbo.eRollTranDtlBPlay AS ertdbp
		  UNION ALL
		  SELECT vrtdbp.wTranNo, vrtdbp.wBPlayTranDtlRID FROM arch.vwRollTranDtlBPlay AS vrtdbp WHERE @sUseArcheBPlayTran = 'Y'
	),
	    cteData AS
    (
	   SELECT
		  cwt.RowID,
		  c.wLocation AS wCompLocation,
		  c.wLocationGrp AS wCompLocationGrp,
		  cwt.wCompNo,
		  cwt.wCageCodeIn,
		  cwt.wRollTranNo,
		  cwt.wDate,
		  ISNULL(mc.wCustCName, N'') AS wCustName,
		  cwt.wCapitalAmt,
		  cwt.wCapitalRemark,
		  cwt.wLeaveRemark,
		  cwt.wCustRemark,
		  cwt.wLikeRemark,
		  cwt.wStartTime,
		  cwt.wEndTime,
		  cwt.wWinLoss,
		  cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD,
		  cwt.wTableCodeIn,
		  cwt.wRealStartTime,
		  cwt.wCurrCode,
		  cwt.wFxRate,
		  cwt.wOperateType,
		  cwt.wPlayType,
		  cwt.wRealEndTime,
		  cwt.wStatus,
		  cwt.wRemark,
		  cwt.wUpdBy,
		  cwt.wUpdDt,
		  a.wAgentCodeIn,
		  a.wAgentCode,
		  rt.wCardCode,
		  a.wLineGrp,
		  a.wViewGrp,
		  a.wCName AS wAgentCName,
		  a.wEName AS wAgentEName,
		  a.wCreateDate,
		  a.wAccountType,
		  a.wSort1,
		  a.wSort2,
		  a.wSort3,
		  ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
		  --,ISNULL(ct.wCapitalAmt, 0) AS wShareAmt		
		  ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
		  cwt.wCustomerRid,
		  rt.wAgentStaffName,
		  u.wCName AS wUpdByCName,
		  c.wCName AS wCompCName,
		  cwt.wRollingAmt,
		  cwt.wBatchNo,
		  a.wAgentCode_Display,
		  d.wTableCName AS wTableName,
		  d.wRoomCName,
		  mc.wEliteCodeIn,
		  rt.wIsOperateTran,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS BIGINT)ELSE otd.RowID END) AS wOperateTranDtlRID,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5))ELSE otd.wStatusOperate END) AS wOpStatusOperate,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS VARCHAR(5))ELSE otd.wStatusPlace END) AS wOpStatusPlace,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18, 4))ELSE otd.wAmount END) AS wOpAmount,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18, 4))ELSE otd.wRolling END) AS wOpRolling,
		  (CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NUMERIC(18, 4))ELSE otd.wWinLoss END) AS wOpWinLoss,
		  cwt.wRouteUsrID,
		  cwt.wRouteSessionID,
		  rt.wRefNoBPlay,
		  bpd.wSeqNo AS wBPlaySeqNo,
		  cwt.wAgentType
	   FROM cteAllCustWinLossTran AS cwt
	   LEFT OUTER JOIN cteAllRollTran AS rt WITH (NOLOCK) ON cwt.wRollTranNo = rt.wTranNo
	   LEFT OUTER JOIN cteAllRollTranDtlBPlay AS rbp ON rbp.wTranNo = rt.wTranNo
	   LEFT OUTER JOIN RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
	   --LEFT OUTER JOIN dbo.eCreditTran AS ct
	   --	ON rt.wAgentCodeIn = ct.wAgentCodeIn
	   --		AND ct.wStatus = 'O'
	   LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = cwt.wUpdBy
	   LEFT OUTER JOIN RollsMary.dbo.mCompany AS c WITH (NOLOCK) ON c.wCompNo = cwt.wCompNo
	   LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc ON cwt.wCustomerRid = mc.RowID
	   LEFT OUTER JOIN RollsMary.dbo.mTable AS d WITH (NOLOCK) ON d.wTableCodeIn = cwt.wTableCodeIn
	   LEFT OUTER JOIN cteAgentBal AS ab ON rt.wAgentCodeIn = ab.wAgentCodeIn
									AND rt.wCurrCode = ab.wCurrCode
	   LEFT OUTER JOIN cteAllOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo
	   LEFT OUTER JOIN cteAllBplayTranDtl AS bpd ON bpd.RowID = rbp.wBPlayTranDtlRID
	   WHERE a.wAgentCodeIn = @pAgentCodeIn
		    AND (   @pLineGrp = ''
				  OR a.wLineGrp = @pLineGrp
				  OR a.wViewGrp = @pLineGrp
			   )
		    AND (cwt.wDate >= ISNULL(@pStartDate, '1900-01-01'))
		    AND (cwt.wDate <= ISNULL(@pEndDate, '2099-12-31'))
		    AND (   ISNULL(@pPlayType,'') = ''
				  OR cwt.wPlayType = @pPlayType
			   )
		    AND (   @pChipType = ''
				  OR (	@pChipType = 'A'
					    AND ISNULL(rt.wShowType, '') IN ('', 'BX', 'E')
					)
				  OR (	@pChipType = 'B'
					    AND ISNULL(rt.wShowType, '') IN ('B', 'BG', 'BE')
			    )
			   )
		    AND (   @cCompNo IS NULL
				  OR ((	 cwt.wCompNo = @cCompNo
						AND @cCompNoCon = 'EQUAL'
					 )/* OR (cwt.wCompNo LIKE '%' + @cCompNo + '%' AND @cCompNoCon = 'LIKE')*/
			    )
			   )
		    AND (   @cCustName IS NULL
				  OR ((	 ISNULL(mc.wCustCName, N'') = @cCustName
						AND @cCustNameCon = 'EQUAL'
					 )
					 OR (   ISNULL(mc.wCustCName, N'') LIKE '%' + @cCustName + '%'
						   AND @cCustNameCon = 'LIKE'
					 )
			    )
			   )
		    AND (   @cCapitalRemark IS NULL
				  OR ((	 cwt.wCapitalRemark = @cCapitalRemark
						AND @cCapitalRemarkCon = 'EQUAL'
					 )
					 OR (   cwt.wCapitalRemark LIKE '%' + @cCapitalRemark + '%'
						   AND @cCapitalRemarkCon = 'LIKE'
					 )
			    )
			   )
		    AND (   @cLeaveRemark IS NULL
				  OR ((	 cwt.wLeaveRemark = @cLeaveRemark
						AND @cLeaveRemarkCon = 'EQUAL'
					 )
					 OR (   cwt.wLeaveRemark LIKE '%' + @cLeaveRemark + '%'
						   AND @cLeaveRemarkCon = 'LIKE'
					 )
			    )
			   )
		    AND (   @cStartTime IS NULL
				  OR ((	 cwt.wStartTime = @cStartTime
						AND @cStartTimeCon = 'EQUAL'
					 )
					 OR (   cwt.wStartTime > @cStartTime
						   AND @cStartTimeCon = 'MORETHAN'
					    )
					 OR (   cwt.wStartTime < @cStartTime
						   AND @cStartTimeCon = 'LESSTHAN'
					 )
			    )
			   )
		    AND (   @cEndTime IS NULL
				  OR ((	 ISNULL(cwt.wEndTime,'2099-12-31') = @cEndTime
						AND @cEndTimeCon = 'EQUAL'
					 )
					 OR (   ISNULL(cwt.wEndTime,'2099-12-31') > @cEndTime
						   AND @cEndTimeCon = 'MORETHAN'
					    )
					 OR (   ISNULL(cwt.wEndTime,'2099-12-31') < @cEndTime
						   AND @cEndTimeCon = 'LESSTHAN'
					 )
			    )
			   )
		    AND (   @cWinLoss IS NULL
				  OR ((	 cwt.wWinLoss = @cWinLoss
						AND @cWinLossCon = 'EQUAL'
					 )
					 OR (   cwt.wWinLoss > @cWinLoss
						   AND @cWinLossCon = 'MORETHAN'
					    )
					 OR (   cwt.wWinLoss < @cWinLoss
						   AND @cWinLossCon = 'LESSTHAN'
					 )
			    )
			   )
		    AND (   @cWinLossHKD IS NULL
				  OR ((	 cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) = @cWinLossHKD
						AND @cWinLossHKDCon = 'EQUAL'
					 )
					 OR (   cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) > @cWinLossHKD
						   AND @cWinLossHKDCon = 'MORETHAN'
					    )
					 OR (   cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) < @cWinLossHKD
						   AND @cWinLossHKDCon = 'LESSTHAN'
					 )
			    )
			   )
		    AND (   @cCurrCode IS NULL
				  OR cwt.wCurrCode = @cCurrCode
					AND @cCurrCodeCon = 'EQUAL'
			   )
		    AND (   @cRemark IS NULL
				  OR ((	 cwt.wRemark = @cRemark
						AND @cRemarkCon = 'EQUAL'
					 )
					 OR (   cwt.wRemark LIKE '%' + @cRemark + '%'
						   AND @cRemarkCon = 'LIKE'
					 )
			    )
			   )
		    AND (   ISNULL(@cPlayType,'') = ''
				  OR ((	 cwt.wPlayType = @cPlayType
						AND @cPlayTypeCon = 'EQUAL'
					 )
					 OR (   cwt.wPlayType LIKE '%' + @cPlayType + '%'
						   AND @cPlayTypeCon = 'LIKE'
					 )
			    )
			   )
		    AND (   @cRefNoBPlay IS NULL
				  OR ((	 rt.wRefNoBPlay = @cRefNoBPlay
						AND @cRefNoBPlayCon = 'EQUAL'
					 )
					 OR (   rt.wRefNoBPlay LIKE '%' + @cRefNoBPlay + '%'
						   AND @cRefNoBPlayCon = 'LIKE'
					 )
			    )
			   )
    ),
	    cteCnt AS
    (
	   SELECT COUNT(cd.RowID) AS wCnt FROM cteData cd
    )
    SELECT *
    FROM cteData cd,
	    cteCnt cc
    ORDER BY CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) = 1 THEN wRealStartTime END DESC,
		   CASE WHEN CHARINDEX('|wStartTime|', @pSort) = 1 THEN wRealStartTime END,
		   CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) = 1 THEN cd.wCompCName END DESC,
		   CASE WHEN CHARINDEX('|wCompCName|', @pSort) = 1 THEN cd.wCompCName END,
		   CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) = 1 THEN cd.wCustName END DESC,
		   CASE WHEN CHARINDEX('|wCustName|', @pSort) = 1 THEN cd.wCustName END,
		   CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) = 1 THEN cd.wRealEndTime END DESC,
		   CASE WHEN CHARINDEX('|wEndTime|', @pSort) = 1 THEN cd.wRealEndTime END,
		   CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) = 1 THEN cd.wWinLossHKD END DESC,
		   CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) = 1 THEN cd.wWinLossHKD END,
		   CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) = 1 THEN cd.wPlayType END DESC,
		   CASE WHEN CHARINDEX('|wPlayType|', @pSort) = 1 THEN cd.wPlayType END,
		   CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) = 1 THEN cd.wRefNoBPlay END DESC,
		   CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) = 1 THEN cd.wRefNoBPlay END,
		   CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) = 1 THEN cd.wCurrCode END DESC,
		   CASE WHEN CHARINDEX('|wCurrCode|', @pSort) = 1 THEN cd.wCurrCode END,
		   CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) = 1 THEN cd.wWinLoss END DESC,
		   CASE WHEN CHARINDEX('|wWinLoss|', @pSort) = 1 THEN cd.wWinLoss END,
		   CASE WHEN CHARINDEX('|wStartTime_DESC|', @pSort) > 1 THEN wRealStartTime END DESC,
		   CASE WHEN CHARINDEX('|wStartTime|', @pSort) > 1 THEN wRealStartTime END,
		   CASE WHEN CHARINDEX('|wCompCName_DESC|', @pSort) > 1 THEN cd.wCompCName END DESC,
		   CASE WHEN CHARINDEX('|wCompCName|', @pSort) > 1 THEN cd.wCompCName END,
		   CASE WHEN CHARINDEX('|wCustName_DESC|', @pSort) > 1 THEN cd.wCustName END DESC,
		   CASE WHEN CHARINDEX('|wCustName|', @pSort) > 1 THEN cd.wCustName END,
		   CASE WHEN CHARINDEX('|wEndTime_DESC|', @pSort) > 1 THEN cd.wRealEndTime END DESC,
		   CASE WHEN CHARINDEX('|wEndTime|', @pSort) > 1 THEN cd.wRealEndTime END,
		   CASE WHEN CHARINDEX('|wWinLossHKD_DESC|', @pSort) > 1 THEN cd.wWinLossHKD END DESC,
		   CASE WHEN CHARINDEX('|wWinLossHKD|', @pSort) > 1 THEN cd.wWinLossHKD END,
		   CASE WHEN CHARINDEX('|wPlayType_DESC|', @pSort) > 1 THEN cd.wPlayType END DESC,
		   CASE WHEN CHARINDEX('|wPlayType|', @pSort) > 1 THEN cd.wPlayType END,
		   CASE WHEN CHARINDEX('|wRefNoBPlay_DESC|', @pSort) > 1 THEN cd.wRefNoBPlay END DESC,
		   CASE WHEN CHARINDEX('|wRefNoBPlay|', @pSort) > 1 THEN cd.wRefNoBPlay END,
		   CASE WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) > 1 THEN cd.wCurrCode END DESC,
		   CASE WHEN CHARINDEX('|wCurrCode|', @pSort) > 1 THEN cd.wCurrCode END,
		   CASE WHEN CHARINDEX('|wWinLoss_DESC|', @pSort) > 1 THEN cd.wWinLoss END DESC,
		   CASE WHEN CHARINDEX('|wWinLoss|', @pSort) > 1 THEN cd.wWinLoss END
    --cd.wStartTime DESC
    OFFSET @pPageSize * (@pPageNum - 1) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE);

    SET @pMsg = '';
END TRY
BEGIN CATCH
    SET @pMsg = 'SYSTEM_ERROR';

    -- Raise an error with the details of the exception
    DECLARE
	   @ErrMsg AS	    NVARCHAR(4000),
	   @ErrSeverity AS INT,
	   @dRtnCode AS    INT;

    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();

    EXEC spa.WriteErrorLog
	   --(
	   @pMainCompNo = NULL,
	   @pCompNo = NULL,
	   @pLogCode = '[spq].[GetCustWinLossTranList]', -- Name of stored procedure or predined event code
	   @pLogInfo = @ErrMsg,					    -- User define log message
	   @pRtnCode = @dRtnCode OUTPUT,
	   @pErrMsg = @ErrMsg OUTPUT;

    --)
    RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH;

IF OBJECT_ID('tempdb..#sCon') IS NOT NULL
		DROP TABLE #sCon

GO
