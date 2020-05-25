SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNMD_GetAgentActivityByDate] (
    /*
		EXEC [apiGet].[SUNMD_GetAgentActivityByDate] '<DataSet><Record wAgentCodeIn="1000010592" /></DataSet>', '2018-08-01', '2018-08-30'

		EXEC [apiGet].[SUNMD_GetAgentActivityByDate] '<DataSet><Record wAgentCodeIn="1000010180" /></DataSet>', '2018-9-1', '2018-10-1'

	*/
	@pAgentListXML		XML,
	@pFmDate			DATETIME2(7),
	@pToDate			DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;

	/* --DBML
	
	DECLARE @sTmpRtn AS TABLE (
		wAgentCodeIn				VARCHAR(14),
		wDataType					VARCHAR(30),
		wActivityRid				BIGINT,
		wIsFullControlBySunpeople	VARCHAR(1),
		wReminder					VARCHAR(1),
		wReminderDatetime			DATETIME2(7),
		wWholeDay					VARCHAR(1),
		wCategoryType				VARCHAR(20),
		wCategoryDetailType			VARCHAR(20),
		wDate						Date,
		wStartDateTime				DATETIME2(2),
        wEndDateTime				DATETIME2(2),
		wCategoryName				NVARCHAR(20),
		wLocationName				NVARCHAR(50),
		wShortRemark				NVARCHAR(4000),
		wRemark						NVARCHAR(4000),
		wStatus						NVARCHAR(20),
		wRegionCDLstStr				VARCHAR(30),
		wRegionLstStr				NVARCHAR(50),
		wTripRid					BIGINT,
		wTripTitle					NVARCHAR(50)
	)

	SELECT * FROM @sTmpRtn RETURN;
	
	--*/
	--------------------------------------------------------------------------

	CREATE TABLE #sRtnTable (
        wTableRid                   BIGINT,
        wTableName                  VARCHAR(100),
        wAgentCodeIn				VARCHAR(14),
        wIsFullControlBySunpeople	VARCHAR(1),
        wWholeDay					VARCHAR(1),
        wCategoryType				VARCHAR(20),
        wCategoryDetailType			VARCHAR(20),
        wDate						Date,
        wStartDateTime				DATETIME2(2),
        wEndDateTime				DATETIME2(2),
        wCategoryName				NVARCHAR(100),
        wLocationName				NVARCHAR(200),
        wShortRemark				NVARCHAR(4000),
        wRemark						NVARCHAR(4000),
        wStatus						NVARCHAR(20),
        wRegionCdLstStr				VARCHAR(30),
    );
	
	CREATE TABLE #sTmpAgentList (
        wAgentCodeIn VARCHAR(14) NOT NULL
    );

    --------------------------------------------------------------------------
    DECLARE @sTmpDateList AS TABLE (wDate DATE);
    INSERT INTO @sTmpDateList (wDate)
    SELECT DATEADD(DAY, nbr - 1, @pFmDate)
    FROM ( SELECT ROW_NUMBER() OVER ( ORDER BY c.object_id ) AS Nbr FROM sys.columns c ) nbrs
    WHERE nbr - 1 <= DATEDIFF(DAY, @pFmDate, @pToDate);
	
    --------------------------------------------------------------------------
    --DECLARE @sTmpAgentList TABLE (wAgentCodeIn VARCHAR(14));
    DECLARE @sDocHandle INT;
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pAgentListXML;

	INSERT INTO #sTmpAgentList (wAgentCodeIn)
    SELECT DISTINCT * FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH ( wAgentCodeIn VARCHAR(14) ); -- 戶口去重

	IF (SELECT COUNT(*) FROM #sTmpAgentList) = 0 BEGIN
		GOTO spExit;
	END
    --------------------------------------------------------------------------
    DECLARE @sIsFloor CHAR(1) = 'N';
    DECLARE @count INT = 0

    SET @pFmDate = FORMAT(@pFmDate, 'yyyy-MM-dd 00:00:00');
    SET @pToDate = FORMAT(@pToDate, 'yyyy-MM-dd 23:59:59');

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    ---------------------------------------------------------------------------
		-- GAMING
	CREATE TABLE #tempRollTran (
		wAgentCodeIn			VARCHAR(14),
		wRollTranNo				VARCHAR(14),
		wCategoryType			VARCHAR(20),
		wCategoryDetailType		VARCHAR(20),
		wDate					Date,
		wStartDateTime			DATETIME2(2),
        wEndDateTime			DATETIME2(2),
		wCategoryName			NVARCHAR(20),
		wLocationName			NVARCHAR(20),
		wShortRemark			NVARCHAR(4000),
		wRemark					NVARCHAR(4000),
		wStatus					NVARCHAR(20),
		wRegionLstStr			NVARCHAR(50),
		wBookingRid				BIGINT
	)

	-- Filter duplicate record
	SELECT pt.RowID AS wRelateCustWLTranRID
	INTO #sRelateCustWLTranRidList
	FROM #sTmpAgentList cal
	INNER JOIN RollsMary.dbo.eRollTran ert
		ON ert.wAgentCodeIn	= cal.wAgentCodeIn
	INNER JOIN PitTran pt
		ON ert.wTranNo = pt.RollTranNo	
	WHERE --2018-02-02修改日期范圍, 條數同當天有關都要show(需求from Terry)
		(
			(
				(
					pt.CheckInDT >= @pFmDate
					AND pt.CheckInDT <= @pToDate
					)
				OR (
					pt.RecStatus = 'O'
					AND ISNULL(pt.CheckOutDT, @sNow) >= @pFmDate
					--AND ISNULL(ecwlt.wRealEndTime, dbo.fnUTC8Now()) <= @pToDate
					AND ISNULL(pt.CheckOutDT, @pToDate) <= @pToDate --2018-11-01 Fix 跟[apiGet].[SUNMD_GetAgentActivityByDate]不一致
					)
				OR (
					pt.CheckOutDT >= @pFmDate
					AND pt.CheckOutDT <= @pToDate
					)
				)
			)
		AND pt.CheckInDT > '2016-12-31 00:00:00'
		AND pt.RecStatus <> 'D'
	GROUP BY pt.RowID 

	-------
	SELECT cal.wAgentCodeIn,
		pt.RowID,
		CAST(pt.CheckInDT AS DATE) AS wStartDate,
		CAST(ISNULL(pt.CheckOutDT, GETDATE()) AS DATE) AS wEndDate
	INTO #sCustWinLossTranDate
	FROM #sTmpAgentList cal
	INNER JOIN RollsMary.dbo.eRollTran ert
		ON ert.wAgentCodeIn	= cal.wAgentCodeIn
	INNER JOIN PitTran pt
		ON ert.wTranNo = pt.RollTranNo
	LEFT JOIN #sRelateCustWLTranRidList rcwltrl
		ON pt.RowID = rcwltrl.wRelateCustWLTranRID
	WHERE --2018-02-02修改日期范圍, 條數同當天有關都要show(需求from Terry)
		(
			(
				(
					pt.CheckInDT >= @pFmDate
					AND pt.CheckInDT <= @pToDate
					)
				OR (
					pt.RecStatus = 'O'
					AND ISNULL(pt.CheckOutDT, @sNow) >= @pFmDate
					--AND ISNULL(ecwlt.wRealEndTime, dbo.fnUTC8Now()) <= @pToDate
					AND ISNULL(pt.CheckOutDT, @pToDate) <= @pToDate --2018-11-01 Fix 跟[apiGet].[SUNMD_GetAgentActivityByDate]不一致
					)
				OR (
					pt.CheckOutDT >= @pFmDate
					AND pt.CheckOutDT <= @pToDate
					)
				)
			)
		-- CAST(ecwlt.wRealStartTime AS DATE) >= @pFmDate AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE) <= @pToDate
		AND rcwltrl.wRelateCustWLTranRID IS NULL
		AND ISNULL(ert.wTelbSessionID, 0) = 0
		AND pt.CheckInDT > '2016-12-31 00:00:00'
		AND pt.RecStatus <> 'D'

	-------
	SELECT 
		cwltd.wAgentCodeIn,
		pt.RowID AS wRelateCustWLTranRID,
		MAX(pt.CompNo) AS wCompNo,
		stdl.wDate AS wDate,
		MIN(pt.CheckInDT) AS wRealStartTime,
		MAX(pt.CheckOutDT) AS wRealEndTime,
		MAX(pt.RollTranNo) AS wRollTranNo,
		MAX(pt.CurrCode) AS wCurrCode,
		MAX((CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)) AS wCustName,
		MAX(pt.AgentType) AS wAgentType
	INTO #sTempCustWinLossList
	FROM dbo.PitTran pt WITH (NOLOCK)
	LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
	--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
	INNER JOIN #sCustWinLossTranDate cwltd
		ON cwltd.RowID = pt.RowID
	INNER JOIN @sTmpDateList stdl
		ON stdl.wDate BETWEEN cwltd.wStartDate AND cwltd.wEndDate
	LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
	LEFT JOIN RollsMary.dbo.mCustomer mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
	WHERE pt.RecStatus <> 'D'
	GROUP BY cwltd.wAgentCodeIn,
		 pt.RowID,
		stdl.wDate

	-------
	SELECT 
		ecwlt.wRelateCustWLTranRID,
		MAX(ecwlt.wDate) AS wLastDate
	INTO #sCustWinLossTotalSum
	FROM #sTempCustWinLossList ecwlt
	INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN dbo.PitTran pt ON pt.RollTranNo = ert.wTranNo
	WHERE pt.RecStatus <> 'D'
	GROUP BY ecwlt.wRelateCustWLTranRID	

	;With cteCustList
	AS (
		SELECT ccwlds.wRelateCustWLTranRID, ccwlts.wLastDate
		FROM #sTempCustWinLossList ccwlds
		INNER JOIN #sCustWinLossTotalSum ccwlts ON ccwlts.wRelateCustWLTranRID = ccwlds.wRelateCustWLTranRID
		GROUP BY ccwlds.wRelateCustWLTranRID, ccwlts.wLastDate
	)
	, cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID, MAX(CASE WHEN pt.PitDate = ccl.wLastDate THEN pt.RowID ELSE ccl.wRelateCustWLTranRID END) AS 
			wLastRowID
		FROM cteCustList ccl
		INNER JOIN dbo.PitTran pt
			ON ccl.wRelateCustWLTranRID =  pt.RowID 
		WHERE pt.RecStatus <> 'D'
		GROUP BY ccl.wRelateCustWLTranRID
	)
	SELECT ccwl.wRelateCustWLTranRID,
		ptc.SeqNo AS wSeqNo,
		ptc.RecType AS wRemarkType,
		ISNULL(ptc.LeaveAction, '') AS wAction,
		ISNULL(ptc.AmtType, '') AS wAmtType,
		SUM(ptc.Amt) AS wAmt
	INTO #sCustWinLossRemark
	FROM cteCustWinLoss ccwl
	--INNER JOIN RollsMary.dbo.eCustWinLossRemark ecwlr
	INNER JOIN dbo.PitTranCapital ptc ON ccwl.wLastRowID = ptc.PitTranRID
	WHERE (
			(
				ptc.RecType = 'CAPITAL'
				AND ptc.IsAddCapital = 'Y'
				AND ptc.RecStatus = 'A'
				)
			OR (ptc.RecType = 'LEAVE' AND ptc.RecStatus = 'A')
			)
	GROUP BY ccwl.wRelateCustWLTranRID,
		ptc.SeqNo,
		ptc.RecType,
		ptc.AmtType,
		ptc.LeaveAction

	-------
	SELECT cte.wRelateCustWLTranRID, 
		wCapitalStr = STUFF((SELECT ' + ' + CAST(CAST(ccwlr.wAmt as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
			FROM #sCustWinLossRemark ccwlr
			LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_CAP_TYPE' AND mlu.wCode = ccwlr.wAmtType
			WHERE ccwlr.wRemarkType = 'CAPITAL' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
			ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
			--GROUP BY ccwlr.wRelateCustWLTranRID
			FOR XML PATH('')), 1, 2, '')
	INTO #sCustWinLossRemarkCapital
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	-------
	SELECT cte.wRelateCustWLTranRID, 
	wLeaveStr = STUFF((SELECT ' + ' + ISNULL(mlua.wTitle,'') + CAST(CAST(ccwlr.wAmt as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
		FROM #sCustWinLossRemark ccwlr
		LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_LEV_TYPE' AND mlu.wCode = ccwlr.wAmtType
		LEFT JOIN RollsMary.dbo.mLookUp mlua ON mlua.wType = 'STAGE_ACT_TYPE' AND mlua.wCode = ccwlr.wAction
		WHERE ccwlr.wRemarkType = 'LEAVE' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
		--GROUP BY ccwlr.wRelateCustWLTranRID
		ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
		FOR XML PATH('')), 1, 2, '')
	INTO #sCustWinLossRemarkLeave
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	-------
	SELECT 
		ecwlt.wRelateCustWLTranRID,
		MAX(ecwlt.wDate) AS wLastDate
	INTO #sCustWinLossTotalSum2
	FROM #sTempCustWinLossList ecwlt
	INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN dbo.PitTran pt ON pt.RollTranNo = ert.wTranNo
	GROUP BY ecwlt.wRelateCustWLTranRID	
	
	;WITH cteCustList AS (
		SELECT ccwlds.wRelateCustWLTranRID, ccwlts.wLastDate
		FROM #sTempCustWinLossList ccwlds
		INNER JOIN #sCustWinLossTotalSum ccwlts ON ccwlts.wRelateCustWLTranRID = ccwlds.wRelateCustWLTranRID
		GROUP BY ccwlds.wRelateCustWLTranRID, ccwlts.wLastDate
	),
	 ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),
	ctePitTranSummary AS (
		SELECT pt.RowID, (ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) AS WinLoss, ptr.Rolling
		FROM dbo.PitTran pt WITH (NOLOCK)
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <> 'D'
	),
	 cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID,
			SUM(ptsy.WinLoss * (-1)) AS wWinLoss, --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
			SUM(CASE WHEN pt.PitDate = ccl.wLastDate THEN ptsy.Rolling ELSE  0 END) AS wRollingAmt
		FROM cteCustList ccl
		INNER JOIN dbo.PitTran pt ON ccl.wRelateCustWLTranRID =pt.RowID 
		INNER JOIN ctePitTranSummary ptsy ON ptsy.RowID=pt.RowID 		
		WHERE pt.RecStatus <> 'D'			
		GROUP BY ccl.wRelateCustWLTranRID
	), cteCustCapital AS (
		SELECT scwlr.wRelateCustWLTranRID, SUM(scwlr.wAmt) AS wCapital
		FROM #sCustWinLossRemark scwlr
		WHERE scwlr.wRemarkType = 'CAPITAL'
		GROUP BY scwlr.wRelateCustWLTranRID
	)
	INSERT INTO #tempRollTran
	        ( wAgentCodeIn,
			  wRollTranNo ,
	          wCategoryType ,
	          wCategoryDetailType ,
	          wDate ,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
			  wShortRemark,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wBookingRid
	        )
	SELECT 
		ert.wAgentCodeIn,
		ert.wTranNo,
		'GAMING',
		CASE WHEN (CAST(ecwlt.wRealStartTime AS DATE) = (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN 'IN_OUT'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN 'IN'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN 'OUT'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN 'ON'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) < CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN 'ON_FLOOR'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN 'IN_FLOOR'
			 ELSE ''
		END,
		ecwlt.wDate AS wDate,
		ecwlt.wRealStartTime,
		ecwlt.wRealEndTime,
		CASE WHEN (CAST(ecwlt.wRealStartTime AS DATE) = (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN N'當日離場'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN N'進場'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN N'離場'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN N'在場'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) < CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN N'在場'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN N'進場'
			 ELSE ''
		END,
		mc.wCName,
		 --改Format 200.0000-> 200.00HKD  2018-01-30 --CONCAT(N'[rollsmary_capital] : ', CAST(ISNULL(ccc.wCapital, 0) AS NVARCHAR(20)), CHAR(10),
		CONCAT(N'[rollsmary_capital]：', CAST(CAST(ISNULL(ccc.wCapital, 0) as decimal(18,2)) AS NVARCHAR(20)),ecwlt.wCurrCode, CHAR(10),
			   --CASE WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客人贏錢：' WHEN ISNULL(ccwl.wWinLoss,0) > 0 THEN N'客人輸錢：' ELSE N'' END, CHAR(10),    
			   CASE WHEN (ccwl.wWinLoss < 0) THEN  N'[rollsmary_win]：'
				    WHEN (ccwl.wWinLoss > 0) THEN  N'[rollsmary_loss]：'
				    WHEN (ccwl.wWinLoss = 0) THEN  N'[rollsmary_noWinLoss]：'
			   END,CASE WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客上' WHEN ISNULL(ccwl.wWinLoss,0) > 0 THEN N'客下'  ELSE N'' END,  CAST(CAST(ABS(ISNULL(ccwl.wWinLoss / 10000, 0)) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10),  --2018-09-14 OP#21894,  上下數部份顯示修正
			   N'[rollsmary_rolling]：', CAST(CAST((CASE WHEN ISNULL(ccwl.wRollingAmt / 10000, 0) <> 0 THEN ISNULL(ccwl.wRollingAmt / 10000, 0) ELSE (ISNULL(ert.wRolling,0) / 10000) * ISNULL(ccp.wFxRate,1) END) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10)
			  ),
		CONCAT(N'客人：', ecwlt.wCustName, CHAR(10),
			   N'本場身份：', CASE WHEN (ecwlt.wAgentType = 'AGENT') THEN N'代理' WHEN (ecwlt.wAgentType = 'GAMBLERS') THEN N'玩家' ELSE N'' END, CHAR(10),
			   N'本金：', ISNULL(ccwlcrs.wCapitalStr, ''), CHAR(10),
			   N'離檯：', ISNULL(ccwllrs.wLeaveStr, ''), CHAR(10),
			   --N'上下數：', CAST(CAST(ISNULL(ccwl.wWinLoss / 10000, 0) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10),
			   --CASE WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客人贏錢：' WHEN ISNULL(ccwl.wWinLoss,0) > 0 THEN N'客人輸錢：' ELSE N'' END, CHAR(10),
			   N'上下數：',CASE WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客上' WHEN ISNULL(ccwl.wWinLoss,0) > 0 THEN N'客下'  ELSE N'' END,CAST(CAST(ABS(ISNULL(ccwl.wWinLoss / 10000.0, 0)) as DECIMAL(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode,CHAR(10), --2018-09-14 OP#21894,  上下數部份顯示修正
			   N'轉碼：', CAST(CAST((CASE WHEN ISNULL(ccwl.wRollingAmt / 10000, 0) <> 0 THEN ISNULL(ccwl.wRollingAmt / 10000, 0) ELSE (ISNULL(ert.wRolling,0) / 10000) * ISNULL(ccp.wFxRate,1) END) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10)
			  ),
		CASE WHEN (ecwlt.wRealEndTime IS NULL) THEN N'在場' ELSE N'離場' END,
		CASE WHEN (mc.wLocationGrp = 'mac01') THEN N'MFM' 
			 WHEN (mc.wLocationGrp IN ('philip01', 'philip02')) THEN N'MNL' 
			 WHEN (mc.wLocationGrp = 'aust01') THEN N'AU' 
			 WHEN (mc.wLocationGrp = 'kor01') THEN N'KR' 
			 WHEN (mc.wLocationGrp = 'viet01') THEN N'VN'
			 WHEN (mc.wLocationGrp = 'camb01') THEN N'CBD'
			 ELSE N'' END,
		ecwlt.wRelateCustWLTranRID
	FROM #sTempCustWinLossList ecwlt
	INNER JOIN cteCustWinLoss ccwl
		ON ccwl.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	INNER JOIN RollsMary.dbo.eRollTran ert 
		ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN RollsMary.dbo.mCompany mc
		--ON mc.wCompNo = ert.wCompNo
		ON mc.wCompNo = ecwlt.wCompNo
	INNER JOIN #sCustWinLossTotalSum2 cwlts ON ecwlt.wRelateCustWLTranRID = cwlts.wRelateCustWLTranRID
	LEFT JOIN #sCustWinLossRemarkCapital ccwlcrs ON ccwlcrs.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	LEFT JOIN #sCustWinLossRemarkLeave ccwllrs ON ccwllrs.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod ccp
		ON ert.wCurrCode = ccp.wToCurrCode AND ert.wChipCode = ccp.wChipCode
			AND ISNULL(ert.wTelbSessionID, 0) = 0
	LEFT JOIN cteCustCapital ccc
		ON ccc.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID

	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wIsFullControlBySunpeople,
		wWholeDay,
		wCategoryType,
		wCategoryDetailType,
		wDate,
		wStartDateTime,
		wEndDateTime,
		wCategoryName,
		wLocationName,
		wShortRemark,
		wRemark,
		wStatus,
		wRegionCdLstStr
		)
	SELECT 
		trt.wBookingRid,
		'eCustWinLossTran',
		trt.wAgentCodeIn,
		'N',
		'N',
		trt.wCategoryType ,
	    trt.wCategoryDetailType ,
		trt.wDate,
	    trt.wStartDateTime ,
	    trt.wEndDateTime ,
	    trt.wCategoryName ,
	    trt.wLocationName ,
		trt.wShortRemark,
	    trt.wRemark ,
		trt.wStatus,
		trt.wRegionLstStr
	FROM #tempRollTran trt

    ---------------------------------------------------------------------------
	-- CONTACT
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wIsFullControlBySunpeople,
		wWholeDay,
		wCategoryType,
		wCategoryDetailType,
		wDate,
		wStartDateTime,
		wEndDateTime,
		wCategoryName,
		wLocationName,
		wShortRemark,
		wRemark,
		wStatus,
		wRegionCdLstStr
		)
	SELECT 
		eac.RowID,
		'eAgentContact',
		cal.wAgentCodeIn,
		'N',
		'N',
		'CONTACT',
		'CALL',
		eac.wContactDateTime,
		eac.wContactDateTime,
		NULL,
		mlu.wTitle,
		eac.wContactLocation,
		N'接觸類型：' + mlu.wTitle,
		N'類型：' + cat.wTitle + CHAR(10) + N'負責人：' + uUpd.wCName,
		N'已確認',
		''
	FROM #sTmpAgentList cal
	INNER JOIN RollsMary.dbo.eAgentContact AS eac
		ON cal.wAgentCodeIn = eac.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp AS cat
		ON cat.wCode = eac.wContactCategory
			AND cat.wType = 'AG_CON_CAT'
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wCode = eac.wContactMethod
			AND mlu.wType = 'AG_CON_METH'
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON eac.wUpdBy = uUpd.RowID
	WHERE eac.wContactDateTime BETWEEN @pFmDate AND @pToDate

    ---------------------------------------------------------------------------
	-- MD接觸
	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pFmDate)

	;WITH cteAllRollTran
	AS (
		SELECT art.RowID,
			art.wCompNo,
			art.wTranNo,
			art.wAgentCodeIn,
			mdcn.RowID as wMDContactNoteRID,
			mdcn.wUpdDt as wMDContactNoteUpdDt,
			mdcn.wOnSiteContactBy,
			mdcn.wFollowBy
		FROM RollsMary.dbo.eMDContactNotes mdcn WITH (NOLOCK)
		INNER JOIN RollsMary.arch.vwRollTran art WITH (NOLOCK)
			ON mdcn.wRollTranNo = art.wTranNo
		INNER JOIN #sTmpAgentList cal
			ON art.wAgentCodeIn = cal.wAgentCodeIn
		WHERE mdcn.wUpdDt BETWEEN @pFmDate AND @pToDate
			AND @sUseArch = 'Y'
	
		UNION ALL
	
		SELECT rt.RowID,
			rt.wCompNo,
			rt.wTranNo,
			rt.wAgentCodeIn,
			mdcn.RowID as wMDContactNoteRID,
			mdcn.wUpdDt as wMDContactNoteUpdDt,
			mdcn.wOnSiteContactBy,
			mdcn.wFollowBy
		FROM RollsMary.dbo.eMDContactNotes mdcn WITH (NOLOCK)
		INNER JOIN RollsMary.dbo.eRollTran rt WITH (NOLOCK)
			ON mdcn.wRollTranNo = rt.wTranNo
		INNER JOIN #sTmpAgentList cal
			ON rt.wAgentCodeIn = cal.wAgentCodeIn
		WHERE mdcn.wUpdDt BETWEEN @pFmDate AND @pToDate
	)
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wIsFullControlBySunpeople,
		wWholeDay,
		wCategoryType,
		wCategoryDetailType,
		wDate,
		wStartDateTime,
		wEndDateTime,
		wCategoryName,
		wLocationName,
		wShortRemark,
		wRemark,
		wStatus,
		wRegionCdLstStr
		)
	SELECT 
		rt.wMDContactNoteRID as wTableRid,
		'eMDContactNotes',
		rt.wAgentCodeIn,
		'N',
		'N',
		'CONTACT',
		'CONTACT',
		rt.wMDContactNoteUpdDt as wUpdDt,
		rt.wMDContactNoteUpdDt as wStartDateTime,
		rt.wMDContactNoteUpdDt as wEndDateTime,
		CASE WHEN (rt.wOnSiteContactBy <> 0 AND rt.wFollowBy <> 0) THEN N'MD註場&原跟進接觸'
			 WHEN (rt.wOnSiteContactBy <> 0 AND rt.wFollowBy = 0)THEN N'MD註場接觸'
			 WHEN (rt.wOnSiteContactBy = 0 AND rt.wFollowBy <> 0)THEN N'MD原跟進接觸'
			 ELSE N''
		END,
		mc.wCName,
		CASE WHEN (rt.wOnSiteContactBy <> 0 AND rt.wFollowBy <> 0) THEN N'MD註場&原跟進接觸'
			 WHEN (rt.wOnSiteContactBy <> 0 AND rt.wFollowBy = 0)THEN N'MD註場接觸'
			 WHEN (rt.wOnSiteContactBy = 0 AND rt.wFollowBy <> 0)THEN N'MD原跟進接觸'
			 ELSE N''
		END,
		CASE WHEN (uUpd.wCName IS NULL) THEN N'' ELSE N'註場：' + uUpd.wCName END 
		+ CHAR(10) +
		CASE WHEN (uFlw.wCName IS NULL) THEN N'' ELSE N'原跟進：' + uFlw.wCName END ,
		N'已確認',
		CASE WHEN (mc.wLocationGrp = 'mac01') THEN N'MFM' 
			 WHEN (mc.wLocationGrp IN ('philip01', 'philip02')) THEN N'MNL' 
			 WHEN (mc.wLocationGrp = 'aust01') THEN N'AU' 
			 WHEN (mc.wLocationGrp = 'kor01') THEN N'KR' 
			 WHEN (mc.wLocationGrp = 'viet01') THEN N'VN' 
			 WHEN (mc.wLocationGrp = 'camb01') THEN N'CBD'
			 ELSE N'' END
	FROM cteAllRollTran AS rt
	INNER JOIN RollsMary.dbo.mCompany mc
		on mc.wCompNo = rt.wCompNo
	--INNER JOIN dbo.eMDContactNotes AS mdcn
	--	ON rt.wTranNo = mdcn.wRollTranNo
	--INNER JOIN #sTmpAgentList cal
	--	ON cal.wAgentCodeIn = rt.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON uUpd.RowID = rt.wOnSiteContactBy
	LEFT JOIN RollsMary.dbo.mUsr AS uFlw
		ON uFlw.RowID = rt.wFollowBy
	--WHERE mdcn.wUpdDt BETWEEN @pFmDate AND @pToDate

    ---------------------------------------------------------------------------
    -- 送禮
    BEGIN
        SELECT
            wDeptCode = wCode,
            wDeptName = wCName
        INTO #tDepartment
        FROM RollsMary.dbo.mDepartment
        WHERE wIsRealDept = 'Y' AND NULLIF(wUserLineGrp, '') IS NULL AND wActive = 'A';

        WITH tGift AS (
            SELECT
                wTableRid = g.RowID,
                wTableName = 'eGift',
                wAgentCodeIn = g.wReqAgentCodeIn,
                g.wDate,
                wCounter = sc.wName,
                wDepartment = dep.wDeptName,
                g.wRecipient,
                wRegionCd = region.wCode,
                g.wRemark,
                g.wIsReceived,
                wGiftType = CONCAT(gType.wTitle, CASE WHEN NULLIF(gSType.wTitle, '') IS NULL THEN NULL ELSE (' - ' + gSType.wTitle) END)
            FROM #sTmpAgentList AS a
            INNER JOIN CRM.dbo.eGift AS g ON a.wAgentCodeIn = g.wReqAgentCodeIn
            INNER JOIN CRM.dbo.mServiceCounter AS sc ON sc.RowID = g.wReqCounterRid
            LEFT JOIN RollsMary.dbo.mCompany AS c ON c.wCompNo = g.wCompNo
            LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = c.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
            LEFT JOIN CRM.dbo.mLookUp AS gType ON gType.wCode = g.wType AND gType.wLangCd = 'zh-TW' AND gType.wType = 'GIFT_TYPE'
            LEFT JOIN CRM.dbo.mLookUp AS gSType ON gSType.wCode = g.wSubType AND gSType.wParentCode = g.wType AND gSType.wLangCd = 'zh-TW' AND gSType.wType = 'GIFT_SUB_TYPE'
            LEFT JOIN #tDepartment AS dep ON dep.wDeptCode = g.wReqDeptCd
            WHERE g.wStatus = 'A' AND g.wDate BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'CONTACT',
            wCategoryDetailType = 'GIFT',
            wData = wDate,
            wStartDateTime = wDate,
            wEndDateTime = wDate,
            wCategoryName = N'送禮',
            wLocationName = wCounter,
            wShortRemark = wGiftType, -- "送禮"  <-- 用送禮/特批的 "類別"
            wRemark = CONCAT(N'部門：', wDepartment, CHAR(10), N'收禮人：', wRecipient, CHAR(10), wRemark),
            wStatus = CASE WHEN wIsReceived = 'Y' THEN N'已領取' ELSE N'未領取' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tGift
        
        IF OBJECT_ID('tempdb..#tDepartment') IS NOT NULL
            DROP TABLE #tDepartment;
    END;

    -- COMPLAIN
    BEGIN
        WITH tComplaint AS (
            SELECT
                wTableRid = ec.RowID,
                wTableName = 'eComplaint',
                wAgentCodeIn = ec.wAgentCodeIn,
                ec.wRefNo,
                wDateTime = ec.wTranDt,
                ec.wComplainantName, -- 投訴人
                ec.wComplainLocation, -- 投訴地點
                ec.wComplaintStatus, -- 投訴狀態
                wRegionCd = region.wCode
            FROM #sTmpAgentList AS a 
            INNER JOIN CRM.dbo.eComplaint AS ec ON a.wAgentCodeIn = ec.wAgentCodeIn
            LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ec.wComplainCompNo
            LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = mc.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
            WHERE wComplaintStatus != 'CANCEL' AND wTranDt BETWEEN @pFmDate AND @pToDate
        )
        
		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'COMPLAIN',
            wCategoryDetailType = 'COMPLAIN',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL,
            wCategoryName = N'投訴',
            wLocationName = wComplainLocation,
            wShortRemark = FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'投訴單號：', wRefNo, CHAR(10), N'投訴人：', wComplainantName),
            wStatus = CASE WHEN (wComplaintStatus = 'RESOLVED') THEN N'已處理' 
                           WHEN (wComplaintStatus = 'PROGRESS') THEN N'處理中' 
                           WHEN (wComplaintStatus = 'UNTREATED') THEN N'待處理' 
                           ELSE N'' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tComplaint
        
        IF OBJECT_ID('tempdb..#tComplaint') IS NOT NULL
            DROP TABLE #tComplaint;
    END;

    --------------------------------------------------------------------------
    -- Booking
    -- 酒店
    BEGIN
        WITH tHotelResult AS (
            SELECT
                wTableRid = br.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wHotelName = h.wName, -- 酒店名稱
                wDate = CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END, -- 日程
                wStartDateTime = br.wStartDate, -- 開始日期
                wEndDateTime = br.wEndtDate, -- 結束日期
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
                                   INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                   WHERE pd.wRoomBookingRid = br.RowID AND pd.wStatus = 'A'
                                   GROUP BY p.wCName -- 去重名
                                   FOR XML PATH('')), 1, 1, N''),
                wBookingStatus = br.wBookingStatus,
                wRegionCd = h.wRegion
            FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingRoom AS br ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'            
            INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
            INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
            LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
            WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND br.wEndtDate != '0001-01-01'
	            AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END) BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid =  wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'HOTEL',
            wDate = wDate,
            wStartDateTime = FORMAT(wStartDateTime, 'yyyy-MM-dd 16:00:00'), -- 每條record都包含【開始入住日期】,
            wEndDateTime = FORMAT(wEndDateTime, 'yyyy-MM-dd 12:00:00'), -- 最後一天記錄【退房】才包含【退房日期】，其他都是NULL
            wCategoryName = N'酒店',
            wLocationName = wHotelName,
            wShortRemark = CONCAT(wHotelName,CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END), --FORMAT(wDate, 'yyyy-MM-dd'), --OP#16618:API:/ApiSUNMD/v1/GetAgentActivityByDate修改shortRemark內容:增加客人
            wRemark = CONCAT(N'入住日期：', FORMAT(wStartDateTime, 'M/d'), ' - ', FORMAT(wEndDateTime, 'M/d'), 
                            '(', N'1間', ', ', DATEDIFF(DAY, wStartDateTime, wEndDateTime), N'晚', ')',
                            CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
		FROM tHotelResult

        IF OBJECT_ID('tempdb..#tHotelResult') IS NOT NULL
            DROP TABLE #tHotelResult;
    END;

    -- 機票
    BEGIN
        WITH tAirTicket AS (
            SELECT
                wTableRid = air.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = b.wReqAgentCodeIn,
                wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
                wDate = CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE), -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
                wStartDateTime = CAST(rout.wTakeOffDt AS DATETIME2(0)), -- 起飛時間
                wEndDateTime = CAST(rout.wArrivalDt AS DATETIME2(0)), -- 抵達時間
                wBookingStatus = pd.wPassengerBookingStatus,
                wCustomer = p.wCName,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS b ON a.wAgentCodeIn = b.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingAirTicket AS air ON b.RowID = air.wBookingRid
            INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A'
            INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON  rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
            LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
            LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
            WHERE air.wStatus = 'A'
                AND pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
                AND pd.RowID IS NOT NULL
                AND (CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) BETWEEN @pFmDate AND @pToDate
        )
        
        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'FLIGHT',
            wDate = wDate,
            wStartDateTime = wStartDateTime,
			wEndDateTime = wEndDateTime, --2018-02-01即是就算誇日, 都係show 返原來結束時間...(更新需求From Terry)
           -- wEndDateTime = CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END,
            wCategoryName = N'飛機',
            wLocationName = wRouteTitle,
            wShortRemark = CONCAT(wRouteTitle,CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END), --FORMAT(wDate, 'yyyy-MM-dd'),OP#16618:API:/ApiSUNMD/v1/GetAgentActivityByDate修改shortRemark內容:增加客人
            wRemark = CONCAT(N'航班時間：', FORMAT(wStartDateTime, 'M/d HH:mm'),  ' - ' , FORMAT(wEndDateTime, 'M/d HH:mm'),
				            CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END),
            CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tAirTicket
    END;

    -- 直升機
    BEGIN
        SELECT 
            mr.RowID,
            wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
        INTO #tHeliRoute
        FROM CRM.dbo.mRoute AS mr
        INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
        INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION';

        WITH tHeliResult AS (
            SELECT
                wTableRid = heli.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wIsCharteredFlight = heli.wIsCharteredFlight,
                wDateTime = CAST(heli.wDepartDt AS DATETIME2(0)),
                wRouteTitle = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END,
                wCustomer = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN
	                                STUFF((SELECT CONCAT(',', p.wCName)
			                               FROM CRM.dbo.ePassengerDetails AS spd
			                               INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = spd.wPersonRid AND spd.wStatus = 'A'
                                           WHERE spd.wBookingRid = heli.wBookingRid
                                           GROUP BY p.wCName
			                               FOR XML PATH('')), 1, 1, N'')
                                 ELSE rp.wCName
                            END,
                wBookingStatus = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END
            FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingHeli AS heli ON eb.RowID = heli.wBookingRid
            LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y' AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
            LEFT JOIN CRM.dbo.mPerson AS rp ON rp.RowID = rpd.wPersonRid
            LEFT JOIN #tHeliRoute AS hr ON hr.RowID = heli.wRouteRid	-- 大單航線
            LEFT JOIN #tHeliRoute AS pr ON pr.RowID = rpd.wRouteRid	-- 小單航線
            WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) NOT IN ('CL', 'UQ', 'RF')AND heli.wDepartDt BETWEEN @pFmDate AND @pToDate
        )

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
		SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'FLIGHT',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime,
            wCategoryName = N'直昇機',
            wLocationName = wRouteTitle,
            wShortRemark = CONCAT(wRouteTitle,CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END), --FORMAT(wDateTime, 'HH:mm'),OP#16618:API:/ApiSUNMD/v1/GetAgentActivityByDate修改shortRemark內容:增加客人
            wRemark = CONCAT(N'客人：', wCustomer),
            CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
            wRegionCdLst = 'MFM'
		FROM tHeliResult

        IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
            DROP TABLE #tHeliRoute;
	END;

	-- 船務
	BEGIN
        WITH tFerryRoute AS (
            SELECT 
                RowId = r.RowID,
                wTitle = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
            FROM CRM.dbo.mRoute AS r
            INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = r.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
            INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = r.wRouteTo AND luTo.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'
        ),
        tFerryResult AS (
            SELECT
                wTableRid = bf.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wDateTime = CAST(bf.wDepartDt AS DATETIME2(0)), -- 航班時間
                wRouteTitle = fr.wTitle, -- 航線
                wQuantity = bf.wQuantity, -- 票數（人數）,
                wBookingStatus = bf.wBookingStatus
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingFerry AS bf ON eb.RowID = bf.wBookingRid
		    LEFT JOIN tFerryRoute AS fr ON fr.RowID = bf.wRouteRid
		    WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND bf.wDepartDt BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'FERRY',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime,
            wCategoryName = N'船務',
            wLocationName = wRouteTitle,
            wShortRemark = wRouteTitle, --FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'航班時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), ' ', N'人數：', wQuantity, N'位'),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = 'MFM'
		FROM tFerryResult
	END;

	-- LIMO
	BEGIN

		-- Get eLimoOrder
		SELECT 
			elo.RowID, elo.wAgentCodeIn, elo.wEndDate, elo.wServiceTime, elo.wNumPassengers, elo.wPassengerLst, elo.wDomainCd, elo.wStatus
		INTO #sLimoOrder
		FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK) 
		WHERE elo.wServiceTime BETWEEN @pFmDate AND @pToDate
			AND elo.wStatus NOT IN ('CANCELLED','FAILED')

		-- Get eLimoOrderDtl
		CREATE TABLE #tempLIMORoute (
			RowID					BIGINT,
			wCheckpointTitle		NVARCHAR(100),
			wArrivedSeqNo			int,
			wRoute					NVARCHAR(4000)
		)

		INSERT INTO #tempLIMORoute
		(
			RowID,
			wCheckpointTitle,
			wArrivedSeqNo,
			wRoute
		)
		SELECT elo.RowID,
			elods.wCheckpointTitle,
			elods.wArrivedSeqNo,
			'' AS wRoute
		FROM #sTmpAgentList AS a 
		INNER JOIN #sLimoOrder AS elo ON a.wAgentCodeIn = elo.wAgentCodeIn
		INNER JOIN RollsMary.dbo.eLimoOrderDtl AS elods ON elods.wLimoOrderRid = elo.RowID
		Order by RowID, wArrivedSeqNo
	
	
		SELECT @count = count(1) FROM #tempLIMORoute trt

		IF (@count > 0)
		BEGIN 
			;WITH cteLimoRoute
			AS
			(
				-- Anchor member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(4000), e.wCheckpointTitle) AS wRoute
				FROM #tempLIMORoute AS e
				WHERE e.wArrivedSeqNo=1
				UNION ALL
				---- Recursive member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(4000), CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
				FROM #tempLIMORoute AS e
				INNER JOIN cteLimoRoute AS lr ON e.RowID=lr.RowID AND e.wArrivedSeqNo=lr.wArrivedSeqNo + 1
			)
			,cteLimoRouteUpdate AS (
				SELECT rn.wRowID, 1 AS wArrivedSeqNo, rn.wRoute 
				FROM
					(SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum, e.ROWID AS wRowID, e.wRoute
					 FROM cteLimoRoute e) AS rn
				WHERE rn.wRowNum=1
			)
			UPDATE tlr
				SET tlr.wRoute = rupd.wRoute
				FROM cteLimoRouteUpdate rupd
				INNER JOIN #tempLIMORoute tlr ON tlr.RowID = rupd.wRowID AND tlr.wArrivedSeqNo = 1	
	
			/*	
				DECLARE @merge_cursor_limo CURSOR
				DECLARE @curRowID BIGINT
				DECLARE @curRoute NVARCHAR(4000) = ''

				SET @merge_cursor_limo = CURSOR FAST_FORWARD FOR SELECT tr.RowID FROM #tempLIMORoute tr
				
				OPEN @merge_cursor_limo
				
				FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SELECT @curRoute = CASE WHEN r.wArrivedSeqNo = 1 THEN r.wCheckpointTitle ELSE CONCAT(@curRoute,' > ',r.wCheckpointTitle) END
					FROM #tempLIMORoute r
					WHERE r.RowID = @curRowID

					UPDATE tlr
					SET tlr.wRoute = @curRoute
					FROM #tempLIMORoute tlr
					WHERE tlr.RowID = @curRowID
						AND tlr.wArrivedSeqNo = 1
			
					FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				END
				
				CLOSE @merge_cursor_limo 
				DEALLOCATE @merge_cursor_limo 
			*/
		END 

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
		SELECT elo.RowID,
			'eLimoOrder',
			a.wAgentCodeIn,
			'N',
			'N',
			'BOOKING',
			'LIMO',
			elo.wServiceTime,
			elo.wServiceTime,
			elo.wEndDate,
			N'車務',
			elod.wCheckpointTitle,
			elod.wCheckpointTitle,
			CONCAT(N'行程：', elod.wRoute, CHAR(10) , N'預約時間：', FORMAT(elo.wServiceTime, 'yyyy-MM-dd HH:mm'), CHAR(10), N'人數：', elo.wNumPassengers, N'位'
			, CHAR(10), N'客人：', elo.wPassengerLst),
			N'已確認',
			CASE WHEN (elo.wDomainCd = 'BDMACAU') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'CSDEPT') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'MACAU') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'MANILA') THEN N'MNL' 
				 WHEN (elo.wDomainCd = 'MDMACAU') THEN N'MFM' 
				 ELSE N'OTHER' END
		FROM #sTmpAgentList AS a
		INNER JOIN #sLimoOrder AS elo ON a.wAgentCodeIn = elo.wAgentCodeIn
		INNER JOIN #tempLIMORoute AS elod ON elod.RowID = elo.RowID AND elod.wArrivedSeqNo = 1
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eLimoOrder'
				AND elo.RowID = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid		
	END
    
	--餐廳
	BEGIN
        WITH tRestaurantResult AS (
            SELECT
                wTableRid = br.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRestaurantName = r.wName, -- 餐廳名字
                wDateTime = CAST(br.wBookingDt AS DATETIME2(0)), -- 預約時間
                wQuantity = br.wNoOfPpl,   -- 客人數量
                wBooker = br.wReserveName, -- 預約人
                wBookingStatus = br.wBookingStatus,
                wRegionCd = r.wRegion
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingRestaurant AS br ON eb.RowID = br.wBookingRid
            LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
            WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND br.wBookingDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
		SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'OTHERS',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = wDateTime,
            wCategoryName = N'餐廳',
            wLocationName = wRestaurantName,
            wShortRemark = wRestaurantName, --FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'預約時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), ' ', N'預約人：', wBooker, ' ', N'人數：', wQuantity, N'位'),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
		FROM tRestaurantResult
	END;

    -- 流動登機
    BEGIN
        WITH tCheckInResult AS (
            SELECT
                wTableRid = ci.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRouteTitle = NULLIF(CONCAT(da.wCName, '->', aa.wCName), '->'),
                wDateTime = CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0)),
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
			                       LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = ci.wBookingRid
                                   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''),
                ci.wBookingStatus,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingCheckInService AS ci ON eb.RowID = ci.wBookingRid AND ci.wStatus = 'A'
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = ci.wDepartAirport
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = ci.wDestination
            WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND ci.wArrivalTimeToG15nG16 BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
		SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'OTHERS',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL,
            wCategoryName = N'流動登機',
            wLocationName = wRouteTitle,
            wShortRemark = FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'到達G15/16時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), 
				            CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tCheckInResult
	END;

    --機場貴賓服務
    BEGIN
        WITH tPickupResult AS (
            SELECT
                wTableRid = pu.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wRouteTitle = NULLIF(CONCAT(da.wCName, '->', aa.wCName), '->'),
                wDateTime = CAST(pu.wApplyDt AS DATETIME2(0)),
                wServiceType = pu.wServiceType,
                wCustomer = STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd 
                                   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = pu.wBookingRid
                                   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''),
                pu.wBookingStatus,
                wRegionCd = CONCAT(da.wCity, ',', aa.wCity)
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingPickUpService AS pu ON eb.RowID = pu.wBookingRid
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDestination
            WHERE pu.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND pu.wApplyDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'OTHERS',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL,
            wCategoryName = N'機場貴賓服務' ,
            wLocationName = wRouteTitle,
            wShortRemark = FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'使用時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH-mm'),
				            CHAR(10),
				            N'服務：', CASE wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE NULL END,
				            CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END),
            CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tPickupResult
	END;
    
	--警察開路
	BEGIN
		WITH tLeadResult AS (
            SELECT
                wTableRid = lead.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wDateTime = CAST(lead.wStartDt AS DATETIME2(0)),
                wRegion = region.wTitle,
                wQuantity = lead.wNoofPolice,
                wBookingStatus = lead.wBookingStatus,
                wRegionCd = lead.wRegion
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingLeading AS lead ON eb.RowID = lead.wBookingRid AND lead.wStatus = 'A' AND lead.wStartDt != '0001-01-01'
            LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = lead.wRegion
            WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND lead.wStartDt BETWEEN @pFmDate AND @pToDate
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'OTHERS',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wDateTime,
            wEndDateTime = NULL,
            wCategoryName = N'警察開路',
            wLocationName = wRegion,
            wShortRemark = FORMAT(wDateTime, 'HH:mm'),
            wRemark = CONCAT(N'使用時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm')),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tLeadResult
	END;
    
	--導遊
	BEGIN
		WITH tTourResult AS (
            SELECT
                wTableRid = tg.wBookingRid,
                wTableName = 'eBooking',
                wAgentCodeIn = eb.wReqAgentCodeIn,
                wStartDateTime = CAST(tg.wStartDt AS DATETIME2(0)),
                wEndDateTime = CAST(tg.wEndtDt AS DATETIME2(0)),
                wRegion = region.wTitle,
                wCustomer = STUFF(( SELECT CONCAT(',', p.wCName)
                                    FROM CRM.dbo.ePassengerDetails AS pd
			                        INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                    WHERE pd.wBookingRid = tg.wBookingRid
                                    GROUP BY p.wCName
                                    FOR XML PATH('')), 1, 1, N''),
                tg.wBookingStatus,
                wRegionCd = tg.wRegion
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingTourGuide AS tg ON eb.RowID = tg.wBookingRid AND tg.wStartDt != '0001-01-01' AND tg.wEndtDt != '0001-01-01'
            LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = tg.wRegion
            WHERE tg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND tg.wStartDt BETWEEN @pFmDate AND @pToDate
		)

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'OTHERS',
            wDate = CAST(wStartDateTime AS DATE),
            wStartDateTime = wStartDateTime,
            wEndDateTime = wEndDateTime,
            wCategoryName = N'導遊',
            wLocationName = wRegion,
            wShortRemark = FORMAT(wStartDateTime, 'HH:mm'),
            wRemark = CONCAT(N'日期/時間:', FORMAT(wStartDateTime, 'yyyy-MM-dd HH:mm'), ' - ', FORMAT(wEndDateTime, 'yyyy-MM-dd HH:mm'),
				            CASE WHEN NULLIF(wCustomer, '') IS NULL THEN NULL ELSE (CHAR(10) + N'客人:' + wCustomer) END),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = ISNULL(wRegionCd, '')
        FROM tTourResult
	END;

	--約會
    BEGIN
        WITH tDepartment AS (
            SELECT DISTINCT
                wDeptCode = wCode,
                wDeptName = wCName
            FROM RollsMary.dbo.mDepartment
            WHERE wIsRealDept = 'Y' AND NULLIF(wUserLineGrp, '') IS NULL AND wActive = 'A'
		),
        tContactResult AS (
            SELECT
				wTableRid = ctp.RowID, --OP#16291 wAgentCodeIn關聯的是eContactTranParticipant,所以將eContactTran改為eContactTranParticipant  2018-02-01 
				wTableName = 'eContactTranParticipant',
               -- wTableRid = ct.RowID,
              --  wTableName = 'eContactTran',
                wAgentCodeIn = ctp.wAgentCodeIn,
                --wCategoryType = lu.wTitle,
				wCategoryType = (SELECT (SELECT t.wCategoryType + ','  FROM (SELECT lu.wTitle AS wCategoryType
									FROM RollsMary.dbo.fnSplit(ct.wCategoryCd,',') AS CgCdLst 
									LEFT JOIN CRM.dbo.mLookUp AS lu ON CgCdLst.item  = lu.wCode AND lu.wType = 'CONTACT_CATEGORY' AND lu.wLangCd = 'zh-TW'
									WHERE ISNULL(CgCdLst.item,'') <> '')  AS t FOR XML PATH ('')) AS wCategoryType),
                wDeptName = dep.wDeptName,
                wContactTitle = ct.wContactTypeName,
                wLocation = ct.wLocation,
                wDateTime = DATEADD(DAY, b.number, ct.wDateFrom),
                wStartDateTime = CAST(ct.wDateFrom AS DATETIME2(0)),
                wEndDateTime = CAST(ct.wDateTo AS DATETIME2(0)),
                wQuantity = (SELECT COUNT(1) FROM CRM.dbo.eContactTranUsr WHERE wContactTranRid  = ct.RowID),
                wTranUsr = STUFF((SELECT CONCAT(',', ctu.wCName)
							                FROM (
								                SELECT DISTINCT u.wCName
								                FROM CRM.dbo.eContactTranUsr AS ctu
								                LEFT JOIN RollsMary.dbo.mUsr AS u ON u.RowID = ctu.wUsrRid
								                WHERE ctu.wContactTranRid  = ct.RowID AND ctu.wStatus = 'A'
							                ) AS ctu
							                FOR XML PATH('')), 1, 1, N''),
                wBookingStatus = ct.wContactStatus
			FROM #sTmpAgentList AS a 
			INNER JOIN CRM.dbo.eContactTranParticipant AS ctp ON a.wAgentCodeIn = ctp.wAgentCodeIn
            INNER JOIN CRM.dbo.eContactTran AS ct ON ctp.wContactTranRid = ct.RowID
            INNER JOIN (SELECT number FROM master.dbo.spt_values WHERE type = 'P' AND number >= 0) AS b 
				ON b.number <= DATEDIFF(DAY, ct.wDateFrom, ct.wDateTo) --CAST(DATEADD(DAY, b.number, ct.wDateFrom) AS DATE) <= ct.wDateTo
            LEFT JOIN tDepartment AS dep ON dep.wDeptCode = ct.wDeptCd
            --LEFT JOIN CRM.dbo.mLookUp AS lu ON lu.wCode = ct.wCategoryCd AND lu.wType = 'CONTACT_CATEGORY' AND lu.wLangCd = 'zh-TW'
            WHERE ct.wContactStatus IN ('FINISHED', 'INPROGRESS', 'PENDING')
                AND DATEADD(DAY, b.number, ct.wDateFrom) BETWEEN @pFmDate AND @pToDate
                AND a.wAgentCodeIn IS NOT NULL
		)

		INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
		SELECT 
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'CONTACT',
            wCategoryDetailType = 'CONTACT',
            wDate = CAST(wDateTime AS DATE),
            wStartDateTime = wStartDateTime,
            wEndDateTime = wEndDateTime,
            wCategoryName = wCategoryType,
            wLocationName = wLocation,
            wShortRemark = wContactTitle,
            wRemark = CONCAT(N'主題：', wContactTitle,
				            CHAR(10),
				            N'部門：', wDeptName, CHAR(10),
				            N'日期/時間：', FORMAT(wStartDateTime, 'yyyy-MM-dd HH:mm'), ' - ', FORMAT(wEndDateTime, 'yyyy-MM-dd HH:mm'),
				            CHAR(10),
				            N'參與人員：', wTranUsr),
            wStatus = CASE wBookingStatus WHEN 'FINISHED' THEN N'已完成' WHEN 'INPROGRESS' THEN N'進行中' ELSE N'未開始' END,
            wRegionCdLst = ''
        FROM tContactResult
	END;
    
	-- 需求
    BEGIN
        WITH tAdviceStatus AS (
            SELECT
                wCode,
                wTitle
            FROM CRM.dbo.mLookUp
            WHERE wLangCd = 'zh-TW' AND wType = 'ADVICE_STATUS'
        ),
        tAdviceType AS (
            SELECT
                wCode,
                wTitle
            FROM CRM.dbo.mLookUp
            WHERE wLangCd = 'zh-TW' AND wType = 'ADVICE_TYPE'
        ),
        tAdviceResult AS (
            SELECT
                wTableRid = ea.RowID,
                wTableName = 'eAdvice',
                wAgentCodeIn = ea.wAgentCodeIn,
                ea.wDate,
                wCategoryType = tat.wTitle,
                ea.wContent,
                wAdviceStatus,
                wRemark = ea.wAim
			FROM #sTmpAgentList AS a
			INNER JOIN CRM.dbo.eAdvice AS ea ON a.wAgentCodeIn = ea.wAgentCodeIn
            LEFT JOIN tAdviceStatus AS tas ON tas.wCode = ea.wAdviceStatus
            LEFT JOIN tAdviceType AS tat ON tat.wCode = ea.wType
            WHERE ea.wAdviceStatus NOT IN ('CANCEL', 'REJECT')
                AND ea.wType = '02' -- 需求部份only
                AND ea.wDate BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'REQUEST',
            wCategoryDetailType = 'REQUEST',
            wData = wDate,
            wStartDateTime = wDate,
            wEndDateTime = NULL,
            wCategoryName = wCategoryType,
            wLocationName = NULL,
            wShortRemark = FORMAT(wDate, 'yyyy-MM-dd'),
            wRemark = wRemark,
            wStatus =CASE wAdviceStatus WHEN 'CLOSE'       THEN N'已完成'
                                        WHEN 'INPROGRESS'  THEN N'處理中'
                                        WHEN 'OPEN'        THEN N'待處理'
                                END,
            wRegionCdLst = 'MFM'
        FROM tAdviceResult
    END;

	-- 門票
    BEGIN
        WITH tShowResult AS (
			SELECT
				wTableRid = eb.RowID,
                wTableName = 'eBooking',
                show.wBookingRid,
				wDateTime = CAST(show.wShowDt AS DATETIME2(0)),
				wRegion = s.wVenue,
				wBookingStatus = show.wBookingStatus,
				wPerformanceArea = s.wPerformanceArea,
               -- wRegionCd = show.wRegion,
			    wAgentCodeIn = eb.wReqAgentCodeIn,
			    wShowName = s.wName,
				wQuantity = SUM(ebst.wQuantity)
			FROM #sTmpAgentList AS a
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.wReqAgentCodeIn = a.wAgentCodeIn
			INNER JOIN CRM.dbo.eBookingShow AS show ON eb.RowID = show.wBookingRid AND show.wStatus = 'A' --AND show.wStartDt != '0001-01-01' 
			INNER JOIN CRM.dbo.eBookingShowTicket AS ebst ON show.RowID = ebst.wBookingShowRid
			INNER JOIN CRM.dbo.mShow AS s ON show.wShowRid = s.RowId
			WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND show.wShowDt BETWEEN @pFmDate AND @pToDate
			GROUP BY CAST(show.wShowDt AS DATETIME2(0)),
                     eb.RowID,
                     show.wBookingRid,
                     s.wVenue,
                     show.wBookingStatus,
                     s.wPerformanceArea,
                     eb.wReqAgentCodeIn,
                     s.wName
        )
        INSERT INTO #sRtnTable
        (
            wTableRid,
            wTableName, 
            wAgentCodeIn,
            wIsFullControlBySunpeople,
            wWholeDay,
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wShortRemark,
            wRemark,
            wStatus,
            wRegionCdLstStr
        )
        SELECT
            wTableRid = wTableRid,
            wTableName = wTableName,
            wAgentCodeIn = wAgentCodeIn,
            wIsFullControlBySunpeople = 'N',
            wWholeDay = 'N',
            wCategoryType = 'BOOKING',
            wCategoryDetailType = 'SHOWTICKET',
            wData = wDateTime,
            wStartDateTime = wDateTime,
            wEndDateTime = NULL,
            wCategoryName = N'門票',
            wLocationName = wPerformanceArea,
            wShortRemark = CONCAT(N'表演：',wShowName,CHAR(10),N'數量: ',wQuantity,N'張'),
            wRemark = CONCAT(N'表演：',wShowName,CHAR(10),N'數量: ',wQuantity,N'張'),
            wStatus = CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END,
            wRegionCdLst = wRegion
        FROM tShowResult
    END;

	
	--------------------------------------------------------------------------
spExit:
	-- CUSTOM_ACTIVITY 
	INSERT INTO #sRtnTable (
		wTableRid,
		wTableName,
		wAgentCodeIn,
		wIsFullControlBySunpeople,
		wWholeDay,
		wCategoryType,
		wCategoryDetailType,
		wDate,
		wStartDateTime,
		wEndDateTime,
		wCategoryName,
		wLocationName,
		wShortRemark,
		wRemark,
		wStatus,
		wRegionCdLstStr
		)
	SELECT 
		etca.RowID,
		'eTripCustomActivity',
		cal.wAgentCodeIn,
		'Y',
		eaa.wWholeDay,
		'CUSTOM_ACTIVITY',
		eaa.wExpCategory,
		eaa.wStartDateTime,
		eaa.wStartDateTime,
		eaa.wEndDateTime,
		ISNULL(mlu.wTitle ,''),
		etca.wActivityLocation,
		etca.wActivityTitle,
		etca.wRemark,
		N'已確認',
		etca.wRegionCD
	FROM RollsMary.dbo.eTripCustomActivity etca
	INNER JOIN RollsMary.dbo.eAgentActivities eaa
		ON eaa.wTableName = 'eTripCustomActivity'
			AND eaa.wTableRid = etca.RowID
	INNER JOIN #sTmpAgentList cal
		ON cal.wAgentCodeIn = eaa.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wType = 'EXP_CATE_TYPE'
			AND mlu.wCode = eaa.wExpCategory
	WHERE eaa.wStartDateTime BETWEEN @pFmDate AND @pToDate
		AND eaa.wStatus = 'A'

	SELECT 
        srt.wAgentCodeIn,
		wDataType = 'ACTIVITY',
        wActivityRid = aa.RowID,
        srt.wIsFullControlBySunpeople,
        aa.wReminder,
        wReminderDatetime = aa.wReminderDt,
        srt.wWholeDay,
        srt.wCategoryType,
        srt.wCategoryDetailType,
        srt.wDate,
        srt.wStartDateTime,
        srt.wEndDateTime,
        srt.wCategoryName,
        srt.wLocationName,
        srt.wShortRemark,
        srt.wRemark,
        srt.wStatus,
        wRegionCdLstStr = CASE WHEN NULLIF(srt.wRegionCdLstStr, '') IS NULL THEN N''
                ELSE (STUFF((SELECT CONCAT(',', wRegionCd)
                             FROM (SELECT wRegionCd = CASE item WHEN 'AU'  THEN 'AU'
                                                                WHEN 'MEB' THEN 'AU'
                                                                WHEN 'MFM' THEN 'MFM'
                                                                WHEN 'MNL' THEN 'MNL'
                                                                WHEN 'VN'  THEN 'VN'
                                                                WHEN 'KR'  THEN 'KR'
                                                                WHEN 'MEL' THEN 'AU'
                                                                WHEN 'SYD' THEN 'AU'
                                                                WHEN 'BNE' THEN 'AU'
                                                                WHEN 'DAD' THEN 'VN'
                                                                WHEN 'SGN' THEN 'VN'
                                                                WHEN 'ICN' THEN 'KR'
                                                                WHEN 'PUS' THEN 'KR'
                                                                WHEN 'GMP' THEN 'KR'
                                                                WHEN 'CJU' THEN 'KR'
																WHEN 'CBD' THEN 'CBD'
                                                                ELSE 'OTHER' END
                            FROM CRM.dbo.fnSplit(srt.wRegionCdLstStr, ',')) AS region
                            GROUP BY region.wRegionCd
                            FOR XML PATH('')), 1, 1, N''))
                END,
		wRegionLstStr = CASE WHEN NULLIF(srt.wRegionCdLstStr, '') IS NULL THEN N''
                ELSE (STUFF((SELECT CONCAT(',', CASE wRegionCd WHEN 'MFM' THEN N'澳門'
                                                               WHEN 'MNL' THEN N'馬尼拉'
                                                               WHEN 'AU'  THEN N'澳洲'
                                                               WHEN 'KR'  THEN N'韓國'
                                                               WHEN 'VN'  THEN N'越南'
															   WHEN 'CBD' THEN N'柬埔寨'
                                                               ELSE N'其他' END)
                            FROM (SELECT wRegionCd = CASE item WHEN 'AU'  THEN 'AU'
                                                               WHEN 'MEB' THEN 'AU'
                                                               WHEN 'MFM' THEN 'MFM'
                                                               WHEN 'MNL' THEN 'MNL'
                                                               WHEN 'VN'  THEN 'VN'
                                                               WHEN 'KR'  THEN 'KR'
                                                               WHEN 'MEL' THEN 'AU'
                                                               WHEN 'SYD' THEN 'AU'
                                                               WHEN 'BNE' THEN 'AU'
                                                               WHEN 'DAD' THEN 'VN'
                                                               WHEN 'SGN' THEN 'VN'
                                                               WHEN 'ICN' THEN 'KR'
                                                               WHEN 'PUS' THEN 'KR'
                                                               WHEN 'GMP' THEN 'KR'
                                                               WHEN 'CJU' THEN 'KR'
															   WHEN 'CBD' THEN 'CBD'
                                                               ELSE 'OTHER' END
                            FROM CRM.dbo.fnSplit(srt.wRegionCdLstStr, ',')) AS region
                            GROUP BY region.wRegionCd
                            FOR XML PATH('')), 1, 1, N''))
                END,
        wTripRid = td.wTripRid,
        wTripTitle = ISNULL(t.wTripTitle, N'')
    FROM #sRtnTable AS srt
    LEFT JOIN RollsMary.dbo.eAgentActivities AS aa ON aa.wTableRid = srt.wTableRid AND aa.wTableName = srt.wTableName AND aa.wStatus = 'A'
    LEFT JOIN RollsMary.dbo.eTripDtl AS td ON td.wTableRid = srt.wTableRid AND td.wTableName = srt.wTableName AND td.wStatus = 'A'
    LEFT JOIN RollsMary.dbo.eTrip AS t ON t.RowID = td.wTripRid
	
	UNION ALL

	SELECT stal.wAgentCodeIn,
		wDataType = 'TRIP',
        wActivityRid = NULL,
        wIsFullControlBySunpeople = 'N',
        wReminder = NULL,
        wReminderDatetime = NULL,
        wWholeDay = 'N',
        wCategoryType = '',
        wCategoryDetailType = '',
        wDate = NULL,
        wStartDateTime = NULL,
        wEndDateTime = NULL,
        wCategoryName = '',
        wLocationName = '',
        wShortRemark = '',
        wRemark = '',
        wStatus = '',
        wRegionCdLstStr = '',
		wRegionLstStr = N'',
        wTripRid = et.RowID,
        wTripTitle = et.wTripTitle
	FROM #sTmpAgentList stal
	INNER JOIN RollsMary.dbo.eTrip et	ON stal.wAgentCodeIn = et.wAgentCodeIn
	INNER JOIN @sTmpDateList stdl
			ON stdl.wDate BETWEEN CAST(et.wStartDateTime AS DATE) AND CAST(ISNULL(et.wEndDateTime, et.wStartDateTime) AS DATE)
	GROUP BY stal.wAgentCodeIn, et.RowID, et.wTripTitle
	--------------------------------------------------------------------------
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#tempRollTran') IS NOT NULL
        DROP TABLE #tempRollTran;
    IF OBJECT_ID('tempdb..#sRelateCustWLTranRidList') IS NOT NULL
        DROP TABLE #sRelateCustWLTranRidList;
    IF OBJECT_ID('tempdb..#sCustWinLossTranDate') IS NOT NULL
        DROP TABLE #sCustWinLossTranDate;
    IF OBJECT_ID('tempdb..#sTempCustWinLossList') IS NOT NULL
        DROP TABLE #sTempCustWinLossList;
    IF OBJECT_ID('tempdb..#sCustWinLossRemark') IS NOT NULL
        DROP TABLE #sCustWinLossRemark;
    IF OBJECT_ID('tempdb..#sCustWinLossRemarkCapital') IS NOT NULL
        DROP TABLE #sCustWinLossRemarkCapital;
    IF OBJECT_ID('tempdb..#sCustWinLossRemarkLeave') IS NOT NULL
        DROP TABLE #sCustWinLossRemarkLeave;
    IF OBJECT_ID('tempdb..#sCustWinLossRemarkLeave') IS NOT NULL
        DROP TABLE #sCustWinLossRemarkLeave;
    IF OBJECT_ID('tempdb..#sCustWinLossTotalSum') IS NOT NULL
        DROP TABLE #sCustWinLossTotalSum;
    IF OBJECT_ID('tempdb..#sCustWinLossTotalSum2') IS NOT NULL
        DROP TABLE #sCustWinLossTotalSum2;
    IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
        DROP TABLE #tempLIMORoute;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
        DROP TABLE #sTmpAgentList;	
END



GO
