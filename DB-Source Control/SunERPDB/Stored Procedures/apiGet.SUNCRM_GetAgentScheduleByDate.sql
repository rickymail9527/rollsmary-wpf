SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentScheduleByDate] (
    /*
		EXEC [apiGet].[SUNCRM_GetAgentScheduleByDate] '1000031235', '2017-03-30', '2017-04-01', 0, ''
		EXEC [apiGet].[SUNCRM_GetAgentScheduleByDate] '1000014029', '2017-12-08', '2017-12-08', 0, ''
		EXEC [apiGet].[SUNCRM_GetAgentScheduleByDate] '5000029704', '2012-12-13', '2012-12-16', 0, ''
		EXEC [apiGet].[SUNCRM_GetAgentScheduleByDate] '1000010180', '2016-12-13', '2018-12-16', 0, ''

		EXEC [apiGet].[SUNCRM_GetAgentScheduleByDate] '1000010180', '2018-07-01', '2018-08-01', 0, ''

		--2019-12-06 fixed查數易右手邊行程客人還在場的bug
	*/
    @pAgentCodeIn		VARCHAR(14),
	@pFmDate			DATETIME2(7),
	@pToDate			DATETIME2(7),
    @pErrCode			INT= 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) ='' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	 --DBML
	
	--DECLARE @sTmpRtn AS TABLE (
	--	wAgentCodeIn			VARCHAR(14),
	--	wIsOnFloor				CHAR(1),
	--	wCategoryType			VARCHAR(20),
	--	wCategoryDetailType		VARCHAR(20),
	--	wDate					Date,
	--	wStartDateTime			DATETIME2(2),
 --       wEndDateTime			DATETIME2(2),
	--	wCategoryName			NVARCHAR(20),
	--	wLocationName			NVARCHAR(50),
	--	wRemark					NVARCHAR(4000),
	--	wStatus					NVARCHAR(20),
	--	wRegionCDLstStr			VARCHAR(50),
	--	wRegionLstStr			NVARCHAR(50),
	--	wTripTitle				NVARCHAR(50)
	--)

	--SELECT * FROM @sTmpRtn RETURN;
	
	--
	--------------------------------------------------------------------------
		


	CREATE TABLE #sRtnTable (
		wCategoryType			VARCHAR(20),
		wCategoryDetailType		VARCHAR(20),
		wDate					Date,
		wStartDateTime			DATETIME2(2),
        wEndDateTime			DATETIME2(2),
		wCategoryName			NVARCHAR(20),
		wLocationName			NVARCHAR(50),
		wRemark					NVARCHAR(4000),
		wStatus					NVARCHAR(20),
		wRegionLstStr			NVARCHAR(50),
		wTripTitle				NVARCHAR(50)
	)
	DECLARE @sTmpDateList AS TABLE (wDate DATE)

	INSERT INTO @sTmpDateList (wDate)
	SELECT DATEADD(DAY, nbr - 1, @pFmDate)
	FROM (
		SELECT ROW_NUMBER() OVER (
				ORDER BY c.object_id
				) AS Nbr
		FROM sys.columns c
		) nbrs
	WHERE nbr - 1 <= DATEDIFF(DAY, @pFmDate, @pToDate)
	
	--------------------------------------------------------------------------
	IF (
		SELECT COUNT(1) 
		FROM RollsMary.dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'
	) = 0
	BEGIN
		SET @pErrCode = '999'
		SET @pErrMsg = 'Agent not exist.'

		RETURN;
	END

	--------------------------------------------------------------------------
	-- Set Variable
	DECLARE @pLangCd VARCHAR(10) = 'zh-TW';
	DECLARE @sIsFloor CHAR(1) = 'N';
	DECLARE @count INT = 0

	SET @pFmDate = FORMAT(@pFmDate, 'yyyy-MM-dd 00:00:00');
	SET @pToDate = FORMAT(@pToDate, 'yyyy-MM-dd 23:59:59')
	SET @pLangCd = ISNULL(@pLangCd, 'zh-TW');

	IF (
		SELECT COUNT(1)
		FROM dbo.PitTran pt
		INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = pt.RollTranNo
		WHERE ert.wAgentCodeIn = @pAgentCodeIn
			AND ert.wStatus = 'O'
			AND pt.CheckOutDT IS NULL
	) > 0
	BEGIN
		SET @sIsFloor = 'Y'
	END 

	--------------------------------------------------------------------------
	-- GAMING
	CREATE TABLE #tempRollTran (
		wRollTranNo				VARCHAR(14),
		wCategoryType			VARCHAR(20),
		wCategoryDetailType		VARCHAR(20),
		wDate					Date,
		wStartDateTime			DATETIME2(2),
        wEndDateTime			DATETIME2(2),
		wCategoryName			NVARCHAR(20),
		wLocationName			NVARCHAR(20),
		wRemark					NVARCHAR(4000),
		wStatus					NVARCHAR(20),
		wRegionLstStr			NVARCHAR(50),
		wBookingRid				BIGINT
	)

	;WITH cteCustWinLossData AS (
		SELECT 
			pt.RowID AS wRelateCustWLTranRID,
			MAX( (CASE WHEN ptc.CustType IN ('OWNER','AUTH','BOSS') THEN ma.wCName WHEN ptc.CustType = 'CUST' THEN ct.CustName WHEN ptc.CustType  ='TELBCUST' THEN mcust.wTelbCustomerID ELSE ptc.CustName END)) AS wCustName,
			MAX(pt.AgentType) AS wAgentType,
			MIN(pt.CheckInDT) AS wRealStartTime,
			MAX(pt.CheckOutDT) AS wRealEndTime,
			MAX(pt.CurrCode) AS wCurrCode,
			MAX(pt.RollTranNo) AS wRollTranNo,
			MAX(pt.CompNo) AS wCompNo
		FROM dbo.PitTran pt
		--LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON (ptc.CustType IN ('CUST','WALKIN','TELBCUST') AND ptc.PitTranRID=pt.RowID AND pt.AgentType='AGENT') OR (ptc.PitTranRID=pt.RowID AND pt.AgentType='GAMBLERS')
		LEFT JOIN dbo.PitTranCust AS ptc WITH (nolock) ON ptc.PitTranRID=pt.RowID AND ptc.IsCust = 'Y'
		INNER JOIN RollsMary.dbo.eRollTran ert ON ert.wTranNo = pt.RollTranNo
		LEFT JOIN dbo.Customer ct ON ptc.ReferRID=ct.RowID AND ptc.CustType = 'CUST'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ptc.ReferRID = ma.RowID AND ptc.CustType IN ('OWNER','AUTH','BOSS')
		LEFT JOIN RollsMary.dbo.mCustomer mcust ON ptc.ReferRID = mcust.RowID AND ptc.CustType = 'TELBCUST'
		where ert.wAgentCodeIn = @pAgentCodeIn AND 
			  pt.RecStatus <> 'D' --2019-12-06 fixed查數易右手邊行程客人還在場的bug
		GROUP BY  pt.RowID  
	)
	SELECT 
		ecwlt.wRelateCustWLTranRID AS wRelateCustWLTranRID,
		MAX(ecwlt.wCustName) AS wCustName,
		t.wDate AS wDate,
		MAX(wAgentType) AS wAgentType,
		MIN(ecwlt.wRealStartTime) AS wRealStartTime,
		MAX(ecwlt.wRealEndTime) AS wRealEndTime,
		MAX(ecwlt.wCurrCode) AS wCurrCode,
		MAX(ecwlt.wRollTranNo) AS wRollTranNo,
		MAX(ecwlt.wCompNo) AS wCompNo
	INTO #sTempCustWinLossList
	FROM @sTmpDateList t
	INNER JOIN cteCustWinLossData ecwlt
		ON t.wDate BETWEEN CAST(ecwlt.wRealStartTime AS DATE) AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE)
	WHERE DATEDIFF(DAY, ecwlt.wRealStartTime, @pFmDate) < 100
	GROUP BY ecwlt.wRelateCustWLTranRID ,
		t.wDate
	/*
	SELECT 
		(CASE WHEN (ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0) THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END) AS wRelateCustWLTranRID,
		MAX(ecwlt.wCustName) AS wCustName,
		t.wDate AS wDate,
		MAX(wAgentType) AS wAgentType,
		MIN(ecwlt.wRealStartTime) AS wRealStartTime,
		MAX(ecwlt.wRealEndTime) AS wRealEndTime,
		MAX(ecwlt.wCurrCode) AS wCurrCode,
		MAX(ecwlt.wRollTranNo) AS wRollTranNo,
		MAX(ecwlt.wCompNo) AS wCompNo
	INTO #sTempCustWinLossList
	FROM @sTmpDateList t
	INNER JOIN dbo.eCustWinLossTran ecwlt
		ON t.wDate BETWEEN CAST(ecwlt.wRealStartTime AS DATE) AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE)
	INNER JOIN dbo.eRollTran ert ON ert.wTranNo = ecwlt.wRollTranNo
	where ert.wAgentCodeIn = @pAgentCodeIn
	AND CAST(ecwlt.wRealStartTime AS DATE) >= @pFmDate AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE) <= @pToDate
	GROUP BY (CASE WHEN (ISNULL(ecwlt.wRelateCustWLTranRID,0) = 0)  THEN ecwlt.RowID ELSE ecwlt.wRelateCustWLTranRID END),
		t.wDate
	*/
	;WITH cteCustWinLossTotalSum
	AS (
		SELECT ecwlt.wRelateCustWLTranRID,
			MAX(ecwlt.wDate) AS wLastDate
		FROM #sTempCustWinLossList ecwlt
		GROUP BY ecwlt.wRelateCustWLTranRID
	), cteCustList
	AS (
		SELECT ccwlds.wRelateCustWLTranRID
		FROM #sTempCustWinLossList ccwlds
		GROUP BY ccwlds.wRelateCustWLTranRID
	), cteCustWinLossTran AS (
		SELECT pt.RowID, pt.PitDate AS wDate, 0 AS wRelateCustWLTranRID
		FROM dbo.PitTran pt
		--WHERE cwlt.wDate BETWEEN @pFmDate AND @pToDate --這種get法有問題，可以看例子OP#20576
		WHERE ((pt.CheckInDT BETWEEN @pFmDate AND @pToDate) OR (ISNULL(pt.CheckOutDT ,GETDATE()) BETWEEN @pFmDate AND @pToDate)) --OP#20576 fixed data
	), cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID, MAX(CASE WHEN cwlt.wDate = ccwlts.wLastDate THEN cwlt.RowID ELSE ccl.wRelateCustWLTranRID END) AS 
			wLastRowID
		FROM cteCustWinLossTran cwlt
		INNER JOIN cteCustList ccl
			ON (CASE WHEN (ISNULL(cwlt.wRelateCustWLTranRID, 0) = 0) THEN cwlt.RowID ELSE cwlt.wRelateCustWLTranRID END) = ccl.wRelateCustWLTranRID
		INNER JOIN cteCustWinLossTotalSum ccwlts
			ON ccwlts.wRelateCustWLTranRID = ccl.wRelateCustWLTranRID
		GROUP BY ccl.wRelateCustWLTranRID
	)
	SELECT ccwl.wRelateCustWLTranRID,
		ptc.SeqNo AS wSeqNo,
		ptc.RecType AS wRemarkType,
		ISNULL(ptc.LeaveAction, '') AS wAction,
		ISNULL(ptc.AmtType, '') AS wAmtType,
		SUM(ptc.Amt) AS wAmt
	INTO #sCustWinLossRemark
	FROM  dbo.PitTranCapital ptc 
	--RollsMary.dbo.eCustWinLossRemark ecwlr 
	INNER JOIN cteCustWinLoss ccwl
		ON ccwl.wLastRowID = ptc.PitTranRID
	WHERE (
			(
				ptc.RecType = 'CAPITAL'
				AND ptc.IsAddCapital = 'Y'
				)
			OR (ptc.RecType = 'LEAVE')
			)
		--AND ecwlr.wInputType = ''
	GROUP BY ccwl.wRelateCustWLTranRID,
		ptc.SeqNo,
		ptc.RecType,
		ptc.AmtType,
		ptc.LeaveAction

	SELECT cte.wRelateCustWLTranRID, 
		wCapitalStr = STUFF((SELECT ' + ' + CAST(CAST(ccwlr.wAmt / 10000 as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
			FROM #sCustWinLossRemark ccwlr
			LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_CAP_TYPE' AND mlu.wCode = ccwlr.wAmtType
			WHERE ccwlr.wRemarkType = 'CAPITAL' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
			ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
			--GROUP BY ccwlr.wRelateCustWLTranRID
			FOR XML PATH('')), 1, 2, ''
 						   )
	INTO #sCustWinLossRemarkCapital
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	SELECT cte.wRelateCustWLTranRID, 
	wLeaveStr = STUFF((SELECT ' + ' + ISNULL(mlua.wTitle,'') + CAST(CAST(ccwlr.wAmt / 10000 as decimal(18,2)) AS varchar(30)) + ISNULL(mlu.wTitle,'')
		FROM #sCustWinLossRemark ccwlr
		LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wType = 'STAGE_LEV_TYPE' AND mlu.wCode = ccwlr.wAmtType
		LEFT JOIN RollsMary.dbo.mLookUp mlua ON mlua.wType = 'STAGE_ACT_TYPE' AND mlua.wCode = ccwlr.wAction
		WHERE ccwlr.wRemarkType = 'LEAVE' AND ccwlr.wRelateCustWLTranRID = cte.wRelateCustWLTranRID
		--GROUP BY ccwlr.wRelateCustWLTranRID
		ORDER BY ccwlr.wSeqNo,ccwlr.wAmtType
		FOR XML PATH('')), 1, 2, ''
 					   )
	INTO #sCustWinLossRemarkLeave
	FROM #sCustWinLossRemark cte
	GROUP BY cte.wRelateCustWLTranRID

	;WITH cteCustWinLossTotalSum AS (
		SELECT 
			ecwlt.wRelateCustWLTranRID,
			MAX(ecwlt.wDate) AS wLastDate
		FROM #sTempCustWinLossList ecwlt
		GROUP BY ecwlt.wRelateCustWLTranRID
	), cteCustList AS (
		SELECT ccwlds.wRelateCustWLTranRID 
		FROM #sTempCustWinLossList ccwlds
		GROUP BY ccwlds.wRelateCustWLTranRID
	), ctePitTranCapitalAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital' AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),ctePitTranLevelAmt AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave' AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	),cteCustWinLossTran AS (
		SELECT pt.RowID, pt.PitDate AS wDate, 0 AS wRelateCustWLTranRID, (ISNULL(ptl.LeaveAmt,0)- ISNULL(ptc.CapitalAmt,0)) AS wWinLoss, ptr.Rolling AS wRollingAmt
		FROM dbo.PitTran pt
		LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN  ctePitTranCapitalAmt ptc  ON ptc.PitTranRID = pt.RowID
	    LEFT JOIN  ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID		
		--WHERE cwlt.wDate BETWEEN @pFmDate AND @pToDate --這種get法有問題，可以看例子OP#20576
		WHERE ((pt.CheckInDT BETWEEN @pFmDate AND @pToDate) OR (ISNULL(pt.CheckOutDT,GETDATE()) BETWEEN @pFmDate AND @pToDate)) --OP#20576 fixed data
	), cteCustWinLoss AS (
		SELECT ccl.wRelateCustWLTranRID, SUM(cwlt.wWinLoss) AS wWinLoss, SUM(CASE WHEN cwlt.wDate = ccwlts.wLastDate THEN cwlt.wRollingAmt ELSE 0 END) AS wRollingAmt
		FROM cteCustList ccl
		INNER JOIN cteCustWinLossTotalSum ccwlts ON ccwlts.wRelateCustWLTranRID = ccl.wRelateCustWLTranRID
		INNER JOIN cteCustWinLossTran cwlt
			ON (CASE WHEN (ISNULL(cwlt.wRelateCustWLTranRID,0) = 0)  THEN cwlt.RowID ELSE cwlt.wRelateCustWLTranRID END) = ccl.wRelateCustWLTranRID
		GROUP BY ccl.wRelateCustWLTranRID
	)
	INSERT INTO #tempRollTran
	        ( wRollTranNo ,
	          wCategoryType ,
	          wCategoryDetailType ,
	          wDate ,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wBookingRid
	        )
	SELECT ert.wTranNo,
		'GAMING',
		CASE WHEN (CAST(ecwlt.wRealStartTime AS DATE) = (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN 'IN_OUT'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN 'IN'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) = CAST(ecwlt.wDate AS DATE)) THEN 'OUT'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) <> CAST(ecwlt.wDate AS DATE) AND (CASE WHEN (ecwlt.wRealEndTime IS NULL AND ert.wStatus = 'C') THEN CAST(ecwlt.wRealStartTime AS DATE) ELSE CAST(ecwlt.wRealEndTime AS DATE) END) <> CAST(ecwlt.wDate AS DATE)) THEN 'ON'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) < CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN 'ON_FLOOR'
			 WHEN (CAST(ecwlt.wRealStartTime AS DATE) = CAST(ecwlt.wDate AS DATE) AND ecwlt.wRealEndTime IS NULL) THEN 'IN_FLOOR'
			 ELSE ''
		END,
		ecwlt.wDate,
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
		CONCAT(N'客人：', ecwlt.wCustName, CHAR(10),
			   N'本場身份：', CASE WHEN (ecwlt.wAgentType = 'AGENT') THEN N'代理' WHEN (ecwlt.wAgentType = 'GAMBLERS') THEN N'玩家' ELSE N'' END, CHAR(10),
			   --N'本金備註 : ', ISNULL(lcwlt.wCapitalRemark, ''), CHAR(10),
			   N'本金：', ISNULL(ccwlcrs.wCapitalStr, ''), CHAR(10),
			   N'離檯：', ISNULL(ccwllrs.wLeaveStr, ''), CHAR(10),
			   --N'上下數：', CAST(CAST(ISNULL(ccwl.wWinLoss * (-1) / 10000, 0) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10), --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1) 
			   --CASE WHEN ISNULL(ccwl.wWinLoss,0) >0 THEN N'客人贏錢：' WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客人輸錢：' ELSE N'' END, CHAR(10),
			   N'上下數：',CASE WHEN ISNULL(ccwl.wWinLoss,0) >0 THEN N'客上' WHEN ISNULL(ccwl.wWinLoss,0) < 0 THEN N'客下'  ELSE N'' END,CAST(CAST(ABS(ISNULL(ccwl.wWinLoss / 10000.0, 0)) as DECIMAL(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode,CHAR(10), --2018-09-14 OP#21893,  上下數部份顯示修正
			   N'轉碼：', CAST(CAST((CASE WHEN ISNULL(ccwl.wRollingAmt / 10000, 0) <> 0 THEN ISNULL(ccwl.wRollingAmt / 10000, 0) ELSE (ISNULL(ert.wRolling,0) / 10000) * ISNULL(ccp.wFxRate,1) END) as decimal(18,2)) AS NVARCHAR(20)), ecwlt.wCurrCode, CHAR(10)
			  ),
		CASE WHEN (ert.wStatus = 'O') THEN N'在場' ELSE N'離場' END,
		CASE WHEN (mc.wLocationGrp = 'mac01') THEN N'MFM' 
			 WHEN (mc.wLocationGrp IN ('philip01', 'philip02')) THEN N'MNL' 
			 WHEN (mc.wLocationGrp = 'aust01') THEN N'AU' 
			 WHEN (mc.wLocationGrp = 'kor01') THEN N'KR' 
			 WHEN (mc.wLocationGrp = 'viet01') THEN N'VN'
			 WHEN (mc.wLocationGrp = 'camb01') THEN N'CBD' 
			 ELSE N'' END,
		ecwlt.wRelateCustWLTranRID
	FROM #sTempCustWinLossList ecwlt
	LEFT JOIN cteCustWinLoss ccwl
		ON ccwl.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	INNER JOIN RollsMary.dbo.eRollTran ert 
		ON ert.wTranNo = ecwlt.wRollTranNo
	INNER JOIN RollsMary.dbo.mCompany mc
		--ON mc.wCompNo = ert.wCompNo
		ON mc.wCompNo = ecwlt.wCompNo
	INNER JOIN cteCustWinLossTotalSum cwlts ON ecwlt.wRelateCustWLTranRID = cwlts.wRelateCustWLTranRID
	LEFT JOIN #sCustWinLossRemarkCapital ccwlcrs ON ccwlcrs.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	LEFT JOIN #sCustWinLossRemarkLeave ccwllrs ON ccwllrs.wRelateCustWLTranRID = ecwlt.wRelateCustWLTranRID
	LEFT JOIN RollsMary.dbo.mChipCurrencyPeriod ccp
	ON ert.wCurrCode = ccp.wToCurrCode AND ert.wChipCode = ccp.wChipCode
	WHERE ert.wAgentCodeIn = @pAgentCodeIn
	AND ISNULL(ert.wTelbSessionID, 0) = 0
	--AND CAST(ecwlt.wRealStartTime AS DATE) >= @pFmDate AND CAST(ISNULL(ecwlt.wRealEndTime, GETDATE()) AS DATE) <= @pToDate

	INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
	        )
	SELECT trt.wCategoryType ,
	       trt.wCategoryDetailType ,
		   trt.wDate,
	       trt.wStartDateTime ,
	       trt.wEndDateTime ,
	       trt.wCategoryName ,
	       trt.wLocationName ,
	       trt.wRemark ,
		   trt.wStatus,
		   trt.wRegionLstStr,
		   ISNULL(et.wTripTitle, N'')
	FROM #tempRollTran trt
	LEFT JOIN RollsMary.dbo.eTripDtl etd
		ON etd.wTableName = 'PitTran'
			AND trt.wBookingRid = etd.wTableRid
			AND etd.wStatus = 'A'
	LEFT JOIN RollsMary.dbo.eTrip et
		ON et.RowID = etd.wTripRid
	
	--------------------------------------------------------------------------
	-- CONTACT
	INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
	        )
	SELECT 'CONTACT',
		'CALL',
		eac.wContactDateTime,
		eac.wContactDateTime,
		NULL,
		mlu.wTitle,
		eac.wContactLocation,
		N'類型：' + cat.wTitle + CHAR(10) + N'負責人：' + uUpd.wCName,
		NULL,
		'',
		''
	FROM RollsMary.dbo.eAgentContact AS eac
	LEFT JOIN RollsMary.dbo.mLookUp AS cat
		ON cat.wCode = eac.wContactCategory
			AND cat.wType = 'AG_CON_CAT'
	LEFT JOIN RollsMary.dbo.mLookUp mlu
		ON mlu.wCode = eac.wContactMethod
			AND mlu.wType = 'AG_CON_METH'
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON eac.wUpdBy = uUpd.RowID
	WHERE eac.wAgentCodeIn = @pAgentCodeIn
		AND eac.wContactDateTime BETWEEN @pFmDate AND @pToDate

	-- 送禮
	;WITH cteDepartment AS (
		SELECT DISTINCT 
			wDeptCode = wCode,
			wDeptName = CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END
		FROM RollsMary.dbo.mDepartment
		WHERE wIsRealDept = 'Y' AND NULLIF(wUserLineGrp, '') IS NULL AND wActive = 'A'
	), cteGift AS (
		SELECT
			g.RowID,
			g.wDate,
			wCounter = sc.wName,
			wDepartment = dep.wDeptName,
			g.wRecipient,
            wRegion = region.wCode,
			g.wRemark,
			g.wIsReceived
		FROM CRM.dbo.eGift AS g
		INNER JOIN CRM.dbo.mServiceCounter AS sc ON sc.RowID = g.wReqCounterRid
        LEFT JOIN RollsMary.dbo.mCompany AS c ON c.wCompNo = g.wCompNo
        LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = c.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
		LEFT JOIN cteDepartment AS dep ON dep.wDeptCode = g.wReqDeptCd
		WHERE g.wStatus = 'A' AND g.wReqAgentCodeIn = @pAgentCodeIn AND g.wDate BETWEEN @pFmDate AND @pToDate
	)

		INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
			)
		SELECT 'CONTACT',
			'GIFT',
			tg.wDate,
			tg.wDate,
			NULL,
			N'送禮',
			tg.wCounter,
			CONCAT(N'部門：', tg.wDepartment, CHAR(10), N'收禮人：', tg.wRecipient, CHAR(10), tg.wRemark),
			CASE WHEN wIsReceived = 'Y' THEN N'已領取' ELSE N'未領取' END,
			tg.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteGift tg
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eGift'
				AND tg.RowID = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(@pFmDate)

	;WITH cteAllRollTran
	AS (
		SELECT RowID,
			wCompNo,
			wTranNo,
			wAgentCodeIn
		FROM RollsMary.arch.vwRollTran WITH (NOLOCK) WHERE @sUseArch = 'Y'
	
		UNION ALL
	
		SELECT RowID,
			wCompNo,
			wTranNo,
			wAgentCodeIn
		FROM RollsMary.dbo.eRollTran WITH (NOLOCK)
		)
	INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
	        )
	SELECT 'CONTACT',
		'CONTACT',
		mdcn.wUpdDt,
		mdcn.wUpdDt,
		NULL,
		CASE WHEN (mdcn.wOnSiteContactBy <> 0 AND mdcn.wFollowBy <> 0) THEN N'MD註場&原跟進接觸'
			 WHEN (mdcn.wOnSiteContactBy <> 0 AND mdcn.wFollowBy = 0)THEN N'MD註場接觸'
			 WHEN (mdcn.wOnSiteContactBy = 0 AND mdcn.wFollowBy <> 0)THEN N'MD原跟進接觸'
			 ELSE N''
		END,
		mc.wCName,
		CASE WHEN (uUpd.wCName IS NULL) THEN N'' ELSE N'註場：' + uUpd.wCName END 
		+ CHAR(10) +
		CASE WHEN (uFlw.wCName IS NULL) THEN N'' ELSE N'原跟進：' + uFlw.wCName END ,
		NULL,
		CASE WHEN (mc.wLocationGrp = 'mac01') THEN N'MFM' 
			 WHEN (mc.wLocationGrp IN ('philip01', 'philip02')) THEN N'MNL' 
			 WHEN (mc.wLocationGrp = 'aust01') THEN N'AU' 
			 WHEN (mc.wLocationGrp = 'kor01') THEN N'KR' 
			 WHEN (mc.wLocationGrp = 'viet01') THEN N'VN' 
			 WHEN (mc.wLocationGrp = 'camb01') THEN N'CBD'
			 ELSE N'' END,
		''
	FROM cteAllRollTran AS rt
	INNER JOIN RollsMary.dbo.mCompany mc
		on mc.wCompNo = rt.wCompNo
	INNER JOIN RollsMary.dbo.eMDContactNotes AS mdcn
		ON rt.wTranNo = mdcn.wRollTranNo
	LEFT JOIN RollsMary.dbo.mUsr AS uUpd
		ON uUpd.RowID = mdcn.wOnSiteContactBy
	LEFT JOIN RollsMary.dbo.mUsr AS uFlw
		ON uFlw.RowID = mdcn.wFollowBy
	WHERE rt.wAgentCodeIn = @pAgentCodeIn
		AND mdcn.wUpdDt BETWEEN @pFmDate AND @pToDate

	--------------------------------------------------------------------------
	-- COMPLAIN
	BEGIN
		SELECT
			wRefNo,
			wDateTime = wTranDt,
			wComplainantName, -- 投訴人
			wComplainLocation, -- 投訴地點
			wComplaintStatus, -- 投訴狀態
            wRegion = region.wCode
		INTO #tComplaint
		FROM CRM.dbo.eComplaint AS ec
        LEFT JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = ec.wComplainCompNo
        LEFT JOIN RollsMary.dbo.mLookUp AS region ON region.wTitle = mc.wLocationGrp AND region.wType = 'CRM_REGION_MAP'
		WHERE wComplaintStatus != 'CANCEL' AND wAgentCodeIn = @pAgentCodeIn AND wTranDt BETWEEN @pFmDate AND @pToDate

		INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
	        )
		SELECT 'COMPLAIN',
			'COMPLAIN',
			CAST(wDateTime AS DATE),
			wDateTime,
			NULL,
			N'投訴',
			wComplainLocation,
			CONCAT(N'投訴單號：', wRefNo, CHAR(10), N'投訴人：', wComplainantName),
			CASE WHEN (wComplaintStatus = 'RESOLVED') THEN N'已處理' 
				 WHEN (wComplaintStatus = 'PROGRESS') THEN N'處理中' 
				 WHEN (wComplaintStatus = 'UNTREATED') THEN N'待處理' 
			     ELSE N'' END,
			ISNULL(wRegion, ''),
			''
		FROM #tComplaint

		IF OBJECT_ID('tempdb..#tComplaint') IS NOT NULL
			DROP TABLE #tComplaint;
	END;

	--------------------------------------------------------------------------
	-- Booking
	-- 酒店
	BEGIN
		SELECT
			RowId = br.RowID,
            wBookingRid = br.wBookingRid,
			wHotelName = h.wName, -- 酒店名稱
			wDate = CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END, -- 日程
			wStartDateTime = br.wStartDate, -- 開始日期
			wEndDateTime = br.wEndtDate, -- 結束日期
			wCustomer = p.wCName,
			wBookingStatus = br.wBookingStatus,
            wRegion = h.wRegion,
			wReqDeptCodeCRM=ISNULL(dep.wDeptCode_CRM,''),
			wReqUserName=ISNULL(usr.wCName,'')
		INTO #tHotelResult
		FROM CRM.dbo.eBookingRoom AS br
		INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
		INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
		INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
		LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wRoomBookingRid = br.RowID AND pd.wStatus = 'A'
		LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
		LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
		LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
		LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
		WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND br.wEndtDate != '0001-01-01'
			AND eb.wReqAgentCodeIn = @pAgentCodeIn
			AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END) BETWEEN @pFmDate AND @pToDate

		;WITH cteHotelRtnLst AS (
			SELECT 'BOOKING' AS wCategoryType,
				'HOTEL' AS wCategoryDetailType,
				MIN(wBookingRid) AS wBookingRid,
				wDate AS wDate,
				FORMAT(wStartDateTime, 'yyyy-MM-dd 16:00:00') AS wStartDateTime, -- 每條record都包含【開始入住日期】,
				FORMAT(wEndDateTime, 'yyyy-MM-dd 12:00:00') AS wEndDateTime, -- 最後一天記錄【退房】才包含【退房日期】，其他都是NULL
				N'酒店' AS wCategoryName,
				wHotelName AS wLocationName,
				wRegion = MIN(wRegion),
				(CONCAT(N'入住日期：', FORMAT(wStartDateTime, 'M/d'), ' - ', FORMAT(wEndDateTime, 'M/d'), '(', (
									SELECT COUNT(1) FROM (SELECT DISTINCT RowId FROM #tHotelResult
														WHERE wBookingStatus = rhr.wBookingStatus
															AND wHotelName = rhr.wHotelName
															AND wDate = rhr.wDate
															AND wStartDateTime = rhr.wStartDateTime
															AND wEndDateTime = rhr.wEndDateTime
															AND wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
															AND wReqUserName = rhr.wReqUserName
															) AS hr
								), N'間', ', ', DATEDIFF(DAY, wStartDateTime, wEndDateTime), N'晚', ')',
								CHAR(10),
								N'客人:', STUFF((SELECT CASE WHEN ISNULL(hr.wCustomer, '') = '' THEN NULL ELSE CONCAT(', ', hr.wCustomer) END
												   FROM (
														SELECT DISTINCT shr.wCustomer -- 篩選重複客戶
														FROM #tHotelResult AS shr
														WHERE shr.wBookingStatus = rhr.wBookingStatus
															AND shr.wHotelName = rhr.wHotelName
															AND shr.wDate = rhr.wDate
															AND shr.wStartDateTime = rhr.wStartDateTime
															AND shr.wEndDateTime = rhr.wEndDateTime
															AND shr.wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
															AND shr.wReqUserName = rhr.wReqUserName
												   ) AS hr 
												   FOR XML PATH('')), 1, 2, N'')
											,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)      --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”	   
												   )) AS wRemark,
				(CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END) AS wStatus
			FROM #tHotelResult AS rhr
			GROUP BY wBookingStatus, wHotelName, wDate, wStartDateTime, wEndDateTime,wReqDeptCodeCRM,wReqUserName
		)
		INSERT INTO #sRtnTable
	        ( wCategoryType ,
	          wCategoryDetailType ,
			  wDate,
	          wStartDateTime ,
	          wEndDateTime ,
	          wCategoryName ,
	          wLocationName ,
	          wRemark,
			  wStatus,
			  wRegionLstStr,
			  wTripTitle
	        )
		SELECT 
			 chrl.wCategoryType ,
	         chrl.wCategoryDetailType ,
			 chrl.wDate,
	         chrl.wStartDateTime ,
	         chrl.wEndDateTime ,
	         chrl.wCategoryName ,
	         chrl.wLocationName ,
	         chrl.wRemark,
			 chrl.wStatus, 
			 chrl.wRegion,
		     ISNULL(et.wTripTitle, N'')
		FROM cteHotelRtnLst chrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND chrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

		IF OBJECT_ID('tempdb..#tHotelResult') IS NOT NULL
			DROP TABLE #tHotelResult;
	END;

	-- 機票
	BEGIN
		SELECT
			wBookingRid = air.wBookingRid,
            wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
			wDate = CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE), -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
			wStartDateTime = CAST(rout.wTakeOffDt AS DATETIME2(0)), -- 起飛時間
			wEndDateTime = CAST(rout.wArrivalDt AS DATETIME2(0)), -- 抵達時間
			wBookingStatus = pd.wPassengerBookingStatus,
			wCustomer = p.wCName,
            wRegion = CONCAT(da.wCity, ',', aa.wCity),
			wReqDeptCodeCRM = dep.wDeptCode_CRM,
			wReqUserName = usr.wCName
		INTO #tAirTicket
		FROM CRM.dbo.eBookingAirTicket AS air
		INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A' AND air.wStatus = 'A'
		INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON  rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
		INNER JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
		LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
		LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
		LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
		LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
		LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON b.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
		LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = b.wReqUserRid
		WHERE pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
			AND pd.RowID IS NOT NULL
			AND b.wReqAgentCodeIn = @pAgentCodeIn
			AND CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) BETWEEN @pFmDate AND @pToDate;

		;WITH cteAirTicketRtnLst AS (
			SELECT 
				MIN(wBookingRid) AS wBookingRid,
				'BOOKING' AS wCategoryType,
				'FLIGHT' AS wCategoryDetailType,
				wDate AS wDate,
				wStartDateTime AS wStartDateTime,
				CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END AS wEndDateTime,
				N'飛機' AS wCategoryName,
				wRouteTitle AS wLocationName,
				CONCAT(N'航班時間：', FORMAT(wStartDateTime, 'M/d HH:mm'), CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN ' - ' ELSE NULL END, FORMAT(CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END, 'M/d HH:mm'),
							   CHAR(10),
							   N'客人:', STUFF((SELECT CONCAT(', ', sat.wCustomer)
											   FROM #tAirTicket AS sat
											   WHERE sat.wBookingStatus = rat.wBookingStatus
												   AND sat.wRouteTitle = rat.wRouteTitle
												   AND sat.wDate = rat.wDate
												   AND sat.wStartDateTime = rat.wStartDateTime
												   AND sat.wEndDateTime = rat.wEndDateTime
												   AND sat.wReqDeptCodeCRM = rat.wReqDeptCodeCRM
												   AND sat.wReqUserName = rat.wReqUserName
											   GROUP BY sat.wCustomer
											   FOR XML PATH('')), 1, 2, N'')
											    ,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
											   ) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
				MIN(wRegion) AS wRegion
			FROM #tAirTicket AS rat
			GROUP BY wBookingStatus, wRouteTitle, wDate, wStartDateTime, wEndDateTime,wReqDeptCodeCRM,wReqUserName
		)
        
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			catr.wCategoryType,
			catr.wCategoryDetailType,
			catr.wDate,
			catr.wStartDateTime,
			catr.wEndDateTime,
			catr.wCategoryName,
			catr.wLocationName,
			catr.wRemark,
			catr.wStatus,
			catr.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteAirTicketRtnLst catr
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND catr.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

		IF OBJECT_ID('tempdb..#tAirTicket') IS NOT NULL
			DROP TABLE #tAirTicket;
	END;

	--私人飛機
	BEGIN
		SELECT
			wBookingRid = air.wBookingRid,
            wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
			wDate = CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE), -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
			wStartDateTime = CAST(rout.wTakeOffDt AS DATETIME2(0)), -- 起飛時間
			wEndDateTime = CAST(rout.wArrivalDt AS DATETIME2(0)), -- 抵達時間
			wBookingStatus = pd.wPassengerBookingStatus,
			wCustomer = p.wCName,
            wRegion = CONCAT(da.wCity, ',', aa.wCity),
			wReqDeptCodeCRM = dep.wDeptCode_CRM,
			wReqUserName = usr.wCName
		INTO #tPrivatePlane
		FROM CRM.dbo.eBookingPrivatePlane AS air
		INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A' AND air.wStatus = 'A'
		INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS rout ON  rout.wBookingPrivatePlaneRid = air.RowID AND rout.wStatus = 'A'
		INNER JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
		LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
		LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
		LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
		LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
		LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON b.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
		LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = b.wReqUserRid
		WHERE pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
			AND pd.RowID IS NOT NULL
			AND b.wReqAgentCodeIn = @pAgentCodeIn
			AND CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) BETWEEN @pFmDate AND @pToDate;

		;WITH cteAirTicketRtnLst AS (
			SELECT 
				MIN(wBookingRid) AS wBookingRid,
				'BOOKING' AS wCategoryType,
				'PP' AS wCategoryDetailType,
				wDate AS wDate,
				wStartDateTime AS wStartDateTime,
				CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END AS wEndDateTime,
				N'私人飛機' AS wCategoryName,
				wRouteTitle AS wLocationName,
				CONCAT(N'航班時間：', FORMAT(wStartDateTime, 'M/d HH:mm'), CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN ' - ' ELSE NULL END, FORMAT(CASE WHEN wDate = CAST(wEndDateTime AS DATE) THEN wEndDateTime ELSE NULL END, 'M/d HH:mm'),
							   CHAR(10),
							   N'客人:', STUFF((SELECT CONCAT(', ', sat.wCustomer)
											   FROM #tPrivatePlane AS sat
											   WHERE sat.wBookingStatus = rat.wBookingStatus
												   AND sat.wRouteTitle = rat.wRouteTitle
												   AND sat.wDate = rat.wDate
												   AND sat.wStartDateTime = rat.wStartDateTime
												   AND sat.wEndDateTime = rat.wEndDateTime
												   AND sat.wReqDeptCodeCRM = rat.wReqDeptCodeCRM
												   AND sat.wReqUserName = rat.wReqUserName
											   GROUP BY sat.wCustomer
											   FOR XML PATH('')), 1, 2, N'')
											    ,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
											   ) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
				MIN(wRegion) AS wRegion
			FROM #tPrivatePlane AS rat
			GROUP BY wBookingStatus, wRouteTitle, wDate, wStartDateTime, wEndDateTime,wReqDeptCodeCRM,wReqUserName
		)
        
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			catr.wCategoryType,
			catr.wCategoryDetailType,
			catr.wDate,
			catr.wStartDateTime,
			catr.wEndDateTime,
			catr.wCategoryName,
			catr.wLocationName,
			catr.wRemark,
			catr.wStatus,
			catr.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteAirTicketRtnLst catr
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND catr.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

		IF OBJECT_ID('tempdb..#tPrivatePlane') IS NOT NULL
			DROP TABLE #tPrivatePlane;
	END;

	


	
	-- 直升機
	BEGIN
		SELECT 
			mr.RowID,
			wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
		INTO #tHeliRoute
		FROM CRM.dbo.mRoute AS mr
		INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = @pLangCd AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
		INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = @pLangCd AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION';

		SELECT
            heli.wBookingRid,
			wIsCharteredFlight = heli.wIsCharteredFlight,
			wDateTime = CAST(heli.wDepartDt AS DATETIME2(0)),
			wRouteTitle = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END,
			wCustomer = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN
				STUFF((SELECT CONCAT(', ', p.wCName)
						FROM CRM.dbo.ePassengerDetails AS spd
						INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = spd.wPersonRid AND spd.wBookingRid = heli.wBookingRid AND spd.wStatus = 'A'
						FOR XML PATH('')), 1, 2, N'') ELSE rp.wCName END,
			wBookingStatus = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END,
			wReqDeptCodeCRM = dep.wDeptCode_CRM,
			wReqUserName = usr.wCName
		INTO #tHeliResult
		FROM CRM.dbo.eBookingHeli AS heli
		INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
		LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y' AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
		LEFT JOIN CRM.dbo.mPerson AS rp ON rp.RowID = rpd.wPersonRid
		LEFT JOIN #tHeliRoute AS hr ON hr.RowID = heli.wRouteRid	-- 大單航線
		LEFT JOIN #tHeliRoute AS pr ON pr.RowID = rpd.wRouteRid	-- 小單航線
		LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
		LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
		WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND heli.wDepartDt BETWEEN @pFmDate AND @pToDate

		;WITH cteHeliRtnLst AS (
			SELECT 
				'BOOKING' AS wCategoryType,
				'FLIGHT' AS wCategoryDetailType,
				MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'直昇機' AS wCategoryName,
				wRouteTitle AS wLocationName,
				'MFM' AS wRegion,
				CONCAT(N'客人：', STUFF((SELECT CONCAT(', ', shr.wCustomer)
											   FROM #tHeliResult AS shr
											   WHERE shr.wBookingStatus = rhr.wBookingStatus
												   AND shr.wDateTime = rhr.wDateTime
												   AND shr.wRouteTitle = rhr.wRouteTitle
												   AND shr.wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
													AND shr.wReqUserName = rhr.wReqUserName
											   GROUP BY shr.wCustomer
											   FOR XML PATH('')), 1, 2, N'')
											    ,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
											   ) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM #tHeliResult AS rhr
			GROUP BY wIsCharteredFlight, wBookingStatus, wDateTime, wRouteTitle,wReqDeptCodeCRM,wReqUserName
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			chrl.wCategoryType,
			chrl.wCategoryDetailType,
			chrl.wDate,
			chrl.wStartDateTime,
			chrl.wEndDateTime,
			chrl.wCategoryName,
			chrl.wLocationName,
			chrl.wRemark,
			chrl.wStatus,
			chrl.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteHeliRtnLst chrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND chrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

		IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
			DROP TABLE #tHeliRoute;

		IF OBJECT_ID('tempdb..#tHeliResult') IS NOT NULL
			DROP TABLE #tHeliResult;
	END;
	
	-- LIMO
	BEGIN
		
		-- Get LimoOrder
		SELECT 
			elo.RowID, elo.wAgentCodeIn, elo.wEndDate, elo.wServiceTime, elo.wNumPassengers, elo.wPassengerLst, elo.wDomainCd, elo.wStatus
		INTO #sLimoOrder
		FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK) 
		WHERE elo.wServiceTime BETWEEN @pFmDate AND @pToDate
			AND elo.wStatus NOT IN ('CANCELLED','FAILED')
			AND elo.wAgentCodeIn = @pAgentCodeIn
			
		-- Get LimoRoute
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
		FROM #sLimoOrder AS elo
		INNER JOIN RollsMary.dbo.eLimoOrderDtl AS elods ON elods.wLimoOrderRid = elo.RowID
		Order by RowID, wArrivedSeqNo
	
		SELECT @count = count(1) FROM #tempLIMORoute trt

		IF (@count > 0)
		BEGIN 

			;WITH cteLimoRoute
			AS
			(
				-- Anchor member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(500), e.wCheckpointTitle) AS wRoute
				FROM #tempLIMORoute AS e
				WHERE e.wArrivedSeqNo=1
				UNION ALL
				---- Recursive member definition
				SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(500), CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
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

		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 'BOOKING',
			'LIMO',
			elo.wServiceTime,
			elo.wServiceTime,
			elo.wEndDate,
			N'車務',
			elod.wCheckpointTitle,
			CONCAT(N'行程：', elod.wRoute, CHAR(10) , N'預約時間：', FORMAT(elo.wServiceTime, 'yyyy-MM-dd HH:mm'), CHAR(10), N'人數：', elo.wNumPassengers, N'位'
			, CHAR(10), N'客人：', elo.wPassengerLst),
			N'已確認',
			CASE WHEN (elo.wDomainCd = 'BDMACAU') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'CSDEPT') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'MACAU') THEN N'MFM' 
				 WHEN (elo.wDomainCd = 'MANILA') THEN N'MNL' 
				 WHEN (elo.wDomainCd = 'MDMACAU') THEN N'MFM' 
				 ELSE N'OTHER' END,
		   ISNULL(et.wTripTitle, N'')
		FROM #sLimoOrder AS elo
		INNER JOIN #tempLIMORoute AS elod ON elod.RowID = elo.RowID AND elod.wArrivedSeqNo = 1
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eLimoOrder'
				AND elo.RowID = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid
	END

	-- 船務
	BEGIN
		SELECT 
			RowId = r.RowID,
			wTitle = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
		INTO #tFerryRoute
		FROM CRM.dbo.mRoute AS r
		INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = r.wRouteFrom AND luFrom.wLangCd = @pLangCd AND r.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
		INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = r.wRouteTo AND luTo.wLangCd = @pLangCd AND r.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'

		;WITH tFerryResult AS (
			SELECT
                bf.wBookingRid,
				wDateTime = CAST(bf.wDepartDt AS DATETIME2(0)), -- 航班時間
				wRouteTitle = fr.wTitle, -- 航線
				wQuantity = bf.wQuantity, -- 票數（人數）,
				wBookingStatus = bf.wBookingStatus,
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
			    wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingFerry AS bf
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
			LEFT JOIN #tFerryRoute AS fr ON fr.RowID = bf.wRouteRid
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
		    LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND bf.wDepartDt BETWEEN @pFmDate AND @pToDate
		), cteFerryRtnLst AS (
			SELECT 'BOOKING' AS wCategoryType,
				'FERRY' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'船務' AS wCategoryName,
				wRouteTitle AS wLocationName,
				CONCAT(N'航班時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), ' ', N'人數：', SUM(wQuantity), N'位'
				 ,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
				) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
				'MFM' AS wRegion
			FROM tFerryResult 
			GROUP BY wBookingStatus, wDateTime, wRouteTitle,wReqDeptCodeCRM,wReqUserName
		)       

		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			cfrl.wCategoryType,
			cfrl.wCategoryDetailType,
			cfrl.wDate,
			cfrl.wStartDateTime,
			cfrl.wEndDateTime,
			cfrl.wCategoryName,
			cfrl.wLocationName,
			cfrl.wRemark,
			cfrl.wStatus, 
			cfrl.wRegion,			
		    ISNULL(et.wTripTitle, N'')
		FROM cteFerryRtnLst cfrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND cfrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

		IF OBJECT_ID('tempdb..#tFerryRoute') IS NOT NULL
			DROP TABLE #tFerryRoute;
	END;

	--餐廳
	BEGIN
		;WITH tRestaurantResult AS (
			SELECT
                br.wBookingRid,
				wRestaurantName = r.wName, -- 餐廳名字
				wDateTime = CAST(br.wBookingDt AS DATETIME2(0)), -- 預約時間
				wQuantity = br.wNoOfPpl,   -- 客人數量
				wBooker = br.wReserveName, -- 預約人
				wBookingStatus = br.wBookingStatus,
                r.wRegion,
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
				wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingRestaurant AS br
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
			LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
            LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND br.wBookingDt BETWEEN @pFmDate AND @pToDate
		), cteRestaurantRtnlst AS (
			SELECT 
				'BOOKING' AS wCategoryType,
				'OTHERS' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'餐廳' AS wCategoryName,
				wRestaurantName AS wLocationName,
				CONCAT(N'預約時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), ' ', N'預約人：', wBooker, ' ', N'人數：', SUM(wQuantity), N'位'
				,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
				) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
				wRegion = MIN(wRegion)
			FROM tRestaurantResult
			GROUP BY wBookingStatus, wDateTime, wBooker, wRestaurantName,wReqDeptCodeCRM,wReqUserName
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			crrl.wCategoryType,
			crrl.wCategoryDetailType,
			crrl.wDate,
			crrl.wStartDateTime,
			crrl.wEndDateTime,
			crrl.wCategoryName,
			crrl.wLocationName,
			crrl.wRemark,
			crrl.wStatus,
			crrl.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteRestaurantRtnlst crrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND crrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END;

	-- 流動登機
	BEGIN
		;WITH tCheckInResult AS (
			SELECT
                ci.wBookingRid,
				wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
				wDateTime = CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0)),
				wCustomer = p.wCName,
				ci.wBookingStatus,
                wRegion = CONCAT(da.wCity, ',', aa.wCity),
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
				wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingCheckInService AS ci
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid AND ci.wStatus = 'A'
			LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = ci.wBookingRid AND pd.wStatus = 'A'
			LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
			LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID =ci.wDepartAirport
			LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = ci.wDestination
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
            LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND ci.wArrivalTimeToG15nG16 BETWEEN @pFmDate AND @pToDate
		), cteCheckInRtn AS (
			SELECT 
				'BOOKING' AS wCategoryType,
				'OTHERS' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'流動登機' AS wCategoryName,
				wRouteTitle AS wLocationName,
				wRegion = MIN(wRegion),
				CONCAT(N'到達G15/16時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm'), 
								CHAR(10),
								N'客人：', STUFF((SELECT CONCAT(', ', sci.wCustomer)
												 FROM tCheckInResult AS sci
												 WHERE sci.wBookingStatus = rci.wBookingStatus
												 	  AND sci.wDateTime = rci.wDateTime
												 	  AND sci.wRouteTitle = sci.wRouteTitle
													  AND sci.wReqDeptCodeCRM = sci.wReqDeptCodeCRM
													  AND sci.wReqUserName = sci.wReqUserName
												 GROUP BY sci.wCustomer
												 FOR XML PATH('')), 1, 2, N'')
												   ,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”	 
												 ) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM tCheckInResult AS rci
			GROUP BY wBookingStatus, wDateTime, wRouteTitle,wReqDeptCodeCRM,wReqUserName
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			ccir.wCategoryType,
			ccir.wCategoryDetailType,
			ccir.wDate,
			ccir.wStartDateTime,
			ccir.wEndDateTime,
			ccir.wCategoryName,
			ccir.wLocationName,
			ccir.wRemark,
			ccir.wStatus,
			ccir.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteCheckInRtn ccir
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND ccir.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END;

	--機場貴賓服務
	BEGIN
		;WITH tPickupResult AS (
			SELECT
                pu.wBookingRid,
				wRouteTitle = CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE '->' END, aa.wCName),
				wDateTime = CAST(pu.wApplyDt AS DATETIME2(0)),
				wServiceType = pu.wServiceType,
				wCustomer = p.wCName,
				pu.wBookingStatus,
                wRegion = CONCAT(da.wCity, ',', aa.wCity),
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
				wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingPickUpService AS pu
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pu.wBookingRid
			LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = pu.wBookingRid
			LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
			LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
			LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDestination
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
            LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE pu.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND pu.wApplyDt BETWEEN @pFmDate AND @pToDate
		), ctePickupRtnLst AS (
			SELECT 'BOOKING' AS wCategoryType,
				'OTHERS' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(rpu.wDateTime AS DATE) AS wDate,
				rpu.wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'機場貴賓服務' AS wCategoryName,
				rpu.wRouteTitle AS wLocationName,
                MIN(rpu.wRegion) AS wRegion,
				CONCAT(N'使用時間：', FORMAT(rpu.wDateTime, 'yyyy-MM-dd HH-mm'),
								CHAR(10),
								N'服務：', CASE rpu.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' THEN N'送機' WHEN 'EC' THEN N'快速通關' ELSE NULL END,
								N'客人：', STUFF((SELECT CONCAT(', ', spu.wCustomer)
												FROM tPickupResult AS spu
												WHERE spu.wBookingStatus = rpu.wBookingStatus
													AND spu.wDateTime = rpu.wDateTime
													AND spu.wRouteTitle = rpu.wRouteTitle
													AND spu.wServiceType = rpu.wServiceType
													AND spu.wReqDeptCodeCRM = rpu.wReqDeptCodeCRM
													AND spu.wReqUserName = rpu.wReqUserName
												GROUP BY spu.wCustomer
												FOR XML PATH('')), 1, 2, N'')
												,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
												) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM tPickupResult AS rpu
			GROUP BY wBookingStatus, wDateTime, wRouteTitle, wServiceType,wReqDeptCodeCRM,wReqUserName
		
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			cprl.wCategoryType,
			cprl.wCategoryDetailType,
			cprl.wDate,
			cprl.wStartDateTime,
			cprl.wEndDateTime,
			cprl.wCategoryName,
			cprl.wLocationName,
			cprl.wRemark,
			cprl.wStatus,
			cprl.wRegion,
		     ISNULL(et.wTripTitle, N'')
		FROM ctePickupRtnLst cprl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND cprl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END;

	--警察開路
	BEGIN
		;WITH tLeadResult AS (
			SELECT
                lead.wBookingRid,
				wDateTime = CAST(lead.wStartDt AS DATETIME2(0)),
				wRegion = region.wTitle,
				wQuantity = lead.wNoofPolice,
				wBookingStatus = lead.wBookingStatus,
                wRegionCd = lead.wRegion,
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
				wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingLeading AS lead
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid AND lead.wStatus = 'A' AND lead.wStartDt != '0001-01-01' 
			LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = lead.wRegion
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
            LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND lead.wStartDt BETWEEN @pFmDate AND @pToDate
		), cteLeadRtnLst AS (
			SELECT 'BOOKING' AS wCategoryType,
				'OTHERS' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'警察開路' AS wCategoryName,
				wRegion AS wLocationName,
				MIN(wRegionCd) AS wRegion,
				CONCAT(N'使用時間：', FORMAT(wDateTime, 'yyyy-MM-dd HH:mm')
				,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
				) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM tLeadResult
			GROUP BY wBookingStatus, wDateTime, wRegion,wReqDeptCodeCRM,wReqUserName
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			clrl.wCategoryType,
			clrl.wCategoryDetailType,
			clrl.wDate,
			clrl.wStartDateTime,
			clrl.wEndDateTime,
			clrl.wCategoryName,
			clrl.wLocationName,
			clrl.wRemark,
			clrl.wStatus,
			clrl.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteLeadRtnLst clrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND clrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END;


	--門票內容
	BEGIN
		;WITH tShowResult AS (
			SELECT
                show.wBookingRid,
				wDateTime = CAST(show.wShowDt AS DATETIME2(0)),
				wRegion = s.wVenue,
				wBookingStatus = show.wBookingStatus,
				wPerformanceArea = s.wPerformanceArea,
               -- wRegionCd = show.wRegion,
			    wShowName = s.wName, --remark
				wQuantity = SUM(ebst.wQuantity) --remark
			FROM CRM.dbo.eBookingShow AS show
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = show.wBookingRid AND show.wStatus = 'A' --AND show.wStartDt != '0001-01-01' 
			INNER JOIN CRM.dbo.eBookingShowTicket AS ebst ON show.RowID = ebst.wBookingShowRid
			INNER JOIN CRM.dbo.mShow AS s ON show.wShowRid = s.RowId
			WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND show.wShowDt BETWEEN @pFmDate AND @pToDate
			GROUP BY CAST(show.wShowDt AS DATETIME2(0)),
                     show.wBookingRid,
                     s.wVenue,
                     show.wBookingStatus,
                     s.wPerformanceArea,
                     s.wName
		), cteShowRtnLst AS (
			SELECT 'BOOKING' AS wCategoryType,
				'SHOWTICKET' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid,
				CAST(wDateTime AS DATE) AS wDate,
				wDateTime AS wStartDateTime,
				NULL AS wEndDateTime,
				N'門票' AS wCategoryName,
				wPerformanceArea AS wLocationName,
				wRegion,
				CONCAT(
					N'表演：', wShowName, CHAR(10),
					N'預約時間: ',wDateTime, CHAR(10),
					N'數量: ',wQuantity,N'張'
				) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM tShowResult
			GROUP BY wBookingStatus, wDateTime, wRegion,wPerformanceArea,wShowName,wQuantity
		)
		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			clrl.wCategoryType,
			clrl.wCategoryDetailType,
			clrl.wDate,
			clrl.wStartDateTime,
			clrl.wEndDateTime,
			clrl.wCategoryName,
			clrl.wLocationName,
			clrl.wRemark,
			clrl.wStatus,
			clrl.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteShowRtnLst clrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND clrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid

	END;


	--導遊
	BEGIN
		;WITH tTourResult AS (
			SELECT
                tg.wBookingRid,
				wStartDateTime = CAST(tg.wStartDt AS DATETIME2(0)),
				wEndDateTime = CAST(tg.wEndtDt AS DATETIME2(0)),
				wRegion = region.wTitle,
				wCustomer = p.wCName,
				tg.wBookingStatus,
                wRegionCd = tg.wRegion,
				wReqDeptCodeCRM = dep.wDeptCode_CRM,
				wReqUserName = usr.wCName
			FROM CRM.dbo.eBookingTourGuide AS tg
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tg.wBookingRid AND tg.wStartDt != '0001-01-01' AND tg.wEndtDt != '0001-01-01'
			LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = tg.wRegion
			LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = tg.wBookingRid
			LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
			LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wCode AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
            LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
			WHERE tg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND tg.wStartDt BETWEEN @pFmDate AND @pToDate
		), cteTourRtnLst AS (
			SELECT 
				'BOOKING' AS wCategoryType,
				'OTHERS' AS wCategoryDetailType,
                MIN(wBookingRid) AS wBookingRid, 
				CAST(wStartDateTime AS DATE) AS wDate,
				wStartDateTime AS wStartDateTime,
				wEndDateTime AS wEndDateTime,
				N'導遊' AS wCategoryName,
				wRegion AS wLocationName,
                MIN(wRegionCd) AS wRegion,
				CONCAT(N'日期/時間:', FORMAT(wStartDateTime, 'yyyy-MM-dd HH:mm'), ' - ', FORMAT(wEndDateTime, 'yyyy-MM-dd HH:mm'),
								CHAR(10),
								N'客人：', STUFF((SELECT CONCAT(', ', st.wCustomer)
												FROM tTourResult AS st
												WHERE st.wBookingStatus = rt.wBookingStatus
													AND st.wRegion = rt.wRegion
													AND st.wStartDateTime = rt.wStartDateTime
													AND st.wEndDateTime = rt.wEndDateTime
													AND st.wReqDeptCodeCRM = rt.wReqDeptCodeCRM
													AND st.wReqUserName = rt.wReqUserName
												GROUP BY st.wCustomer
												FOR XML PATH('')), 1, 2, N'')
												,CHAR(10),N'要求同事:',IIF(wReqUserName='','',wReqDeptCodeCRM+'-'+wReqUserName)     --#17904 Feature: API:aipsuncrm/V1/GetAgentScheduleByDate  所有Booking的remark加入“要求同事”
												) AS wRemark,
				CASE WHEN wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus
			FROM tTourResult AS rt
			GROUP BY wBookingStatus, wRegion, wStartDateTime, wEndDateTime,wReqDeptCodeCRM,wReqUserName
		)

		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 
			ctrl.wCategoryType,
			ctrl.wCategoryDetailType,
			ctrl.wDate,
			ctrl.wStartDateTime,
			ctrl.wEndDateTime,
			ctrl.wCategoryName,
			ctrl.wLocationName,
			ctrl.wRemark,
			ctrl.wStatus,
			ctrl.wRegion,
		    ISNULL(et.wTripTitle, N'')
		FROM cteTourRtnLst ctrl
		LEFT JOIN RollsMary.dbo.eTripDtl etd
			ON etd.wTableName = 'eBooking'
				AND ctrl.wBookingRid = etd.wTableRid
				AND etd.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.eTrip et
			ON et.RowID = etd.wTripRid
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
				wCategoryType = lu.wTitle,
				wDeptName = dep.wDeptName,
				wContactTitle = ct.wContactTypeName,
				wLocation = ct.wLocation,
				wDateTime = DATEADD(DAY, b.number, ct.wDateFrom),
				wStartDateTime = CAST(ct.wDateFrom AS DATETIME2(0)),
				wEndDateTime = CAST(ct.wDateTo AS DATETIME2(0)),
				wQuantity = (SELECT COUNT(1) FROM CRM.dbo.eContactTranUsr WHERE wContactTranRid  = ct.RowID),
				wTranUsr = STUFF((SELECT CONCAT(', ', ctu.wCName)
										   FROM (
												SELECT DISTINCT u.wCName
												FROM CRM.dbo.eContactTranUsr AS ctu
												LEFT JOIN RollsMary.dbo.mUsr AS u ON u.RowID = ctu.wUsrRid
												WHERE ctu.wContactTranRid  = ct.RowID
										   ) AS ctu
										   FOR XML PATH('')), 1, 2, N''),
				wBookingStatus = ct.wContactStatus
			FROM CRM.dbo.eContactTran AS ct
			INNER JOIN (SELECT number FROM master.dbo.spt_values WHERE type = 'P' AND number >= 0) AS b ON CAST(DATEADD(DAY, b.number, ct.wDateFrom) AS DATE) <= ct.wDateTo
			LEFT JOIN tDepartment AS dep ON dep.wDeptCode = ct.wDeptCd
			LEFT JOIN CRM.dbo.mLookUp AS lu ON lu.wCode = ct.wCategoryCd AND lu.wType = 'CONTACT_CATEGORY' AND lu.wLangCd = 'zh-TW'
			WHERE ct.wContactStatus IN ('FINISHED', 'INPROGRESS', 'PENDING')
				AND DATEADD(DAY, b.number, ct.wDateFrom) BETWEEN @pFmDate AND @pToDate
				AND EXISTS (SELECT 1 FROM CRM.dbo.eContactTranParticipant WHERE wAgentCodeIn = @pAgentCodeIn AND wContactTranRid = ct.RowID)
		)

		INSERT INTO #sRtnTable (
			wCategoryType,
			wCategoryDetailType,
			wDate,
			wStartDateTime,
			wEndDateTime,
			wCategoryName,
			wLocationName,
			wRemark,
			wStatus,
			wRegionLstStr,
			wTripTitle
			)
		SELECT 'CONTACT',
			'CONTACT',
			CAST(wDateTime AS DATE),
			wStartDateTime,
			wEndDateTime,
			wCategoryType,
			wLocation,
			CONCAT(N'主題：', wContactTitle,
							CHAR(10),
							N'部門：', wDeptName, CHAR(10),
							N'日期/時間：', FORMAT(wStartDateTime, 'yyyy-MM-dd HH:mm'), ' - ', FORMAT(wEndDateTime, 'yyyy-MM-dd HH:mm'),
							CHAR(10),
							N'參與人員：', wTranUsr),
			CASE wBookingStatus WHEN 'FINISHED' THEN N'已完成' WHEN 'INPROGRESS' THEN N'進行中' ELSE N'未開始' END,
			'',
			''
		FROM tContactResult;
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
                a.RowID,
                a.wDate,
                wCategoryType = tat.wTitle,
                a.wContent,
                wAdviceStatus = CASE a.wAdviceStatus WHEN 'CLOSE'       THEN N'已完成'
                                                     WHEN 'INPROGRESS'  THEN N'處理中'
                                                     WHEN 'OPEN'        THEN N'待處理'
                                END,
                wRemark = a.wAim
            FROM CRM.dbo.eAdvice AS a
            LEFT JOIN tAdviceStatus AS tas ON tas.wCode = a.wAdviceStatus
            LEFT JOIN tAdviceType AS tat ON tat.wCode = a.wType
            WHERE a.wAdviceStatus NOT IN ('CANCEL', 'REJECT')
                AND a.wType = '02' -- 需求部份only
                AND a.wAgentCodeIn = @pAgentCodeIn
                AND a.wDate BETWEEN @pFmDate AND @pToDate
        )

        INSERT INTO #sRtnTable
        (
            wCategoryType,
            wCategoryDetailType,
            wDate,
            wStartDateTime,
            wEndDateTime,
            wCategoryName,
            wLocationName,
            wRemark,
            wStatus,
            wRegionLstStr,
			wTripTitle
        )
        SELECT
            'REQUEST',
            'REQUEST',
            wDate,
            wStartDateTime = wDate,
            wEndDateTime = NULL,
            wCategoryType,
            wLocationName = NULL,
            wRemark,
            wAdviceStatus,
            wRegion = 'MFM',
			N''
        FROM tAdviceResult
    END;
	
	/*For Testing UI Only */
	--UPDATE srt
	--SET srt.wRegionLstStr = CASE WHEN (wCategoryType = 'BOOKING') THEN N'澳門,馬尼拉,越南' 
	--							WHEN (wCategoryType = 'CONTACT') THEN N'澳門,馬尼拉' 
	--							ELSE N'澳門' END ,
	--	srt.wTripTitle = N'ACS OT 旅行團'
	--FROM #sRtnTable srt
	/*For Testing UI Only */

	SELECT @pAgentCodeIn AS wAgentCodeIn,
		@sIsFloor AS wIsOnFloor,
		srt.wCategoryType,
		srt.wCategoryDetailType,
		srt.wDate,
		srt.wStartDateTime,
		srt.wEndDateTime,
		srt.wCategoryName,
		srt.wLocationName,
		srt.wRemark,
		srt.wStatus,
		wRegionCDLstStr = CASE WHEN NULLIF(srt.wRegionLstStr, '') IS NULL THEN N''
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
                            FROM CRM.dbo.fnSplit(srt.wRegionLstStr, ',')) AS region
                            GROUP BY region.wRegionCd
                            FOR XML PATH('')), 1, 1, N'')
                       )
                  END,
		wRegionLstStr = CASE WHEN NULLIF(srt.wRegionLstStr, '') IS NULL THEN N''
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
                            FROM CRM.dbo.fnSplit(srt.wRegionLstStr, ',')) AS region
                            GROUP BY region.wRegionCd
                            FOR XML PATH('')), 1, 1, N'')
                       )
                  END,
		srt.wTripTitle
	FROM #sRtnTable srt
	ORDER BY wStartDateTime DESC

	--------------------------------------------------------------------------
	IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL BEGIN
		DROP TABLE #tHeliRoute;
	END
	IF OBJECT_ID('tempdb..#tempRollTran') IS NOT NULL BEGIN
		DROP TABLE #tempRollTran;
	END
	IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL BEGIN
		DROP TABLE #tmpResult;
	END
	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL BEGIN
		DROP TABLE #sRtnTable;
	END
	IF OBJECT_ID('tempdb..#sTempCustWinLossList') IS NOT NULL BEGIN
		DROP TABLE #sTempCustWinLossList;
	END
    IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
        DROP TABLE #tempLIMORoute;

	IF OBJECT_ID('tempdb..#sCustWinLossRemark') IS NOT NULL
        DROP TABLE #sCustWinLossRemark;

	IF OBJECT_ID('tempdb..#sCustWinLossRemarkCapital') IS NOT NULL
        DROP TABLE #sCustWinLossRemarkCapital;

	IF OBJECT_ID('tempdb..#sCustWinLossRemarkLeave') IS NOT NULL
        DROP TABLE #sCustWinLossRemarkLeave;
		

END












GO
