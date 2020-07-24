SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetRptEasyBet]
(
	/*
	EXEC [spq].[GetRptEasyBet] '','2017-08-01','2017-11-30','C'
	EXEC [spq].[GetRptEasyBet] '','2017-08-01','2017-11-30','O'
	*/
	@pAgentCodeIn 	AS 		varchar(14),
	@pFDate			AS		DATETIME2,
	@pTDate			AS		DATETIME2,
	@pAlreadyExit	AS		varchar(1),		-- O - 未離場, C - 已離場
	@pIsSysTran		AS		VARCHAR(5)----'Y'/'N', N＝顯示非系統操作　Y＝顯示全部
)
AS
BEGIN

	--/* FOR edmx */
/*
	Declare @rtnList table
    (
		wSessionID				bigint,
		wInDateTime				datetime2,
		wOutDateTime			datetime,
		wCurrCode				varchar(3),
		wBPlayTranRefNo 		varchar(15),
		wBplayRaito				numeric(18, 4) default 0,
		wTelbCustomerID			varchar(30),
		wCustCName				nvarchar(30),
        wOpenCageCName			nvarchar(30),
		wSavingCageCodeIn		varchar(14),
		wSavingCageCName		nvarchar(30),
		wCapital				numeric(18, 4) default 0,
		wBetCageCodeIn			varchar(14),
		wBetCageCName			nvarchar(30),
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wWithdrawCageCodeIn		varchar(14),
		wWithdrawCageCName		nvarchar(30),
		wPartialWithdraw		numeric(18, 4) default 0,
		wOutWithdraw			numeric(18, 4) default 0,
		wStatus					nvarchar(3),
		wExchangeStatus			nvarchar(5),
		wIsSysTran				VARCHAR(5)
	);
	Select * from @rtnList

	return
--*/
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBPlayTran VARCHAR(1);

		SET @pIsSysTran = ISNULL(@pIsSysTran, 'N')
		SET @sTable = 'eBPlayTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)

	Create table #rtnList
	(
		wSessionID				bigint,
		wInDateTime				datetime2,
		wOutDateTime			datetime,
		wCurrCode				varchar(3),
		wBPlayTranRefNo 		varchar(15),
		wBplayRaito				numeric(18, 4) default 0,
		wTelbCustomerID			varchar(30),
		wCustCName				nvarchar(30),
        wOpenCageCName			nvarchar(30),
		wSavingCageCodeIn		varchar(14),
		wSavingCageCName		nvarchar(30),
		wCapital				numeric(18, 4) default 0,
		wBetCageCodeIn			varchar(14),
		wBetCageCName			nvarchar(30),
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wWithdrawCageCodeIn		varchar(14),
		wWithdrawCageCName		nvarchar(30),
		wPartialWithdraw		numeric(18, 4) default 0,
		wOutWithdraw			numeric(18, 4) default 0,
		wStatus					nvarchar(3),
		wExchangeStatus			nvarchar(5),
		wIsSysTran				VARCHAR(5)
	);
	----
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = DATEADD(MS, -1, DATEADD(D, 1, CONVERT(DATETIME2, @pTDate)))
	--------------------------------------------------------------------------------------------------------
	IF @pAlreadyExit = 'C'
	BEGIN

		;With cteAllBPlayTran AS
		(
			 SELECT wRefNo, RowID FROM dbo.eBPlayTran AS ebpt
			 UNION ALL
			 SELECT wRefNo, RowID FROM arch.vwBPlayTran AS vbpt WHERE @sUseArchBPlayTran = 'Y'
		), 
		cteAllBPlayTranAgent AS (
		  SELECT wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
		  UNION ALL
		  SELECT wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta WHERE @sUseArchBPlayTran = 'Y'
		),
		cteAllTelebetTranCheckOut AS (
			SELECT RowID, wSessionID, wCageCodeIn, wRolling, wWinLoss, wWithdrawal_Capital, wWithdrawal_Win, wIsExit
			FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCageCodeIn, wRolling, wWinLoss, wWithdrawal_Capital, wWithdrawal_Win, wIsExit
			FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
		),
		cteAllTelebetTranDtl AS (
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wCurDateTime, wType, wIsSysTran = CASE WHEN (CHARINDEX('STC', ettd.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ettd.wGuid) > 0) THEN 'N' ELSE 'Y' END 
			FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wCurDateTime, wType, wIsSysTran = CASE WHEN (CHARINDEX('STC', vttd.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vttd.wGuid) > 0) THEN 'N' ELSE 'Y' END  
			FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
		),
		cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM arch.vwTelebetTran AS vtt WITH (nolock)
		),
		cteCapitalSum AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo, SUM(ttd.wAmount) AS wCapital
			FROM cteAllTelebetTranDtl ttd
			WHERE ttd.wType = 'FUND_IN'
			GROUP BY ttd.wTelebetTranRid, wCageCodeIn, ttd.wBPlayRefNo
		), cteCheckOutSum AS
		(
			SELECT tc.wSessionID, tc.wCageCodeIn, SUM(tc.wRolling) AS wRolling, SUM(tc.wWinLoss) AS wWinLoss
			FROM cteAllTelebetTranCheckOut tc
			GROUP BY tc.wSessionID, tc.wCageCodeIn
		), cteWithdrawSum AS
		(
			SELECT tc.wSessionID, tc.wCageCodeIn,
			SUM (CASE WHEN tc.wIsExit = 'N' THEN (wWithdrawal_Capital + wWithdrawal_Win) ELSE 0 END) AS wPartialWithdraw,
			SUM (CASE WHEN tc.wIsExit = 'Y' THEN (wWithdrawal_Capital + wWithdrawal_Win) ELSE 0 END) AS wOutWithdraw
			FROM cteAllTelebetTranCheckOut tc
			GROUP BY tc.wSessionID, tc.wCageCodeIn
			HAVING SUM(wWithdrawal_Capital + wWithdrawal_Win) > 0
		), cteBPlayRatio AS
		(
			SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
			cteAllBPlayTranAgent bpta
			GROUP BY bpta.wBPlayTranRID
		)
		INSERT INTO #rtnList
		SELECT tt.wSessionID,
			   tt.wCurDateTime AS wInDateTime,
			   lttd.wCurDateTime AS wOutDateTime,
			   tt.wCurrCode,
			   ISNULL(cs.wBPlayRefNo,'-') AS wBPlayRefNo,
			   ISNULL(bpta.wRatio, tt.wRatio) AS wBplayRaito,
			   wTelbCustomerID,
			   c.wCustCName,
			   oc.wCName AS wOpenCageCName,
			   sc.wCageCodeIn AS wSavingCageCodeIn,
			   sc.wCName AS wSavingCageCName,
			   cs.wCapital,
			   bc.wCageCodeIn AS wBetCageCodeIn,
			   bc.wCName AS wBetCageCName,
			   tc.wRolling,
			   tc.wWinLoss,
			   ws.wCageCodeIn AS wWithdrawCageCodeIn,
			   wc.wCName AS wWithdrawCageCName,
			   ws.wPartialWithdraw,
			   ws.wOutWithdraw,
			   N'已離場' AS wStatus,
			   CASE WHEN tt.wSysStage = '209' THEN N'交易成功' ELSE '' END AS wSysStage,
			   lttd.wIsSysTran
		FROM cteAllTelebetTran tt
		INNER JOIN cteAllTelebetTranDtl lttd ON lttd.wTelebetTranRid = tt.RowID AND wType = 'PLAYEXIT'
		INNER JOIN cteCapitalSum cs ON cs.wTelebetTranRid = tt.RowID
		INNER JOIN cteCheckOutSum tc ON tc.wSessionID = tt.wSessionID
		INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'
		LEFT JOIN cteWithdrawSum ws ON ws.wSessionID = tt.wSessionID
		LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = cs.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
		INNER JOIN dbo.mCage oc ON oc.wCageCodeIn = tt.wCageCodeIn
		INNER JOIN dbo.mCage sc ON sc.wCageCodeIn = cs.wCageCodeIn
		INNER JOIN dbo.mCage bc On bc.wCageCodeIn = tc.wCageCodeIn
		LEFT JOIN dbo.mCage wc ON wc.wCageCodeIn = ws.wCageCodeIn
		Where (@pAgentCodeIn = '' OR tt.wAgentCodeIn = @pAgentCodeIn) AND
		lttd.wCurDateTime BETWEEN @pFDate AND @pTDate AND
		tt.wStatus = 'C'
		AND (@pIsSysTran = 'Y' OR @pIsSysTran = lttd.wIsSysTran)
	END
	ELSE IF @pAlreadyExit = 'O'
	BEGIN
		;With cteAllTelebetTranDtl AS (
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wType, wWithdrawal_Capital, wWithdrawal_Win, wIsSysTran = CASE WHEN (CHARINDEX('STC', ettd.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', ettd.wGuid) > 0) THEN 'N' ELSE 'Y' END 
			FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wType, wWithdrawal_Capital, wWithdrawal_Win, wIsSysTran = CASE WHEN (CHARINDEX('STC', vttd.wGuid) > 0) THEN 'N' WHEN (CHARINDEX('CTC', vttd.wGuid) > 0) THEN 'N' ELSE 'Y' END 
			FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
		), cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCurDateTime, wCurrCode, wSysStage, wCustomerRid, wCageCodeIn, wAgentCodeIn, wStatus, wRatio
			FROM arch.vwTelebetTran AS vtt WITH (nolock)
		), cteCapitalSum AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo, SUM(ttd.wAmount) AS wCapital
			FROM cteAllTelebetTranDtl ttd
			WHERE ttd.wType = 'FUND_IN'
			GROUP BY ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo
		), cteWithdrawSum AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo, SUM(ttd.wWithdrawal_Capital + ttd.wWithdrawal_Win) AS wPartialWithdraw
			FROM cteAllTelebetTranDtl ttd
			WHERE ttd.wType = 'FUND_OUT'
			GROUP BY ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo
		), cteAllBPlayTranAgent AS 
		(
			 SELECT wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta
			 UNION ALL
			 SELECT wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta
		), cteBPlayRatio AS
		(
			SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
			cteAllBPlayTranAgent bpta
			GROUP BY bpta.wBPlayTranRID
		)
		INSERT INTO #rtnList
		SELECT tt.wSessionID,
			   tt.wCurDateTime AS wInDateTime,
			   '' AS wOutDateTime,
			   tt.wCurrCode,
			   ISNULL(cs.wBPlayRefNo,'-') AS wBPlayRefNo,
			   ISNULL(bpta.wRatio, tt.wRatio) AS wBplayRaito,
			   wTelbCustomerID,
			   c.wCustCName,
			   oc.wCName AS wOpenCageCName,
			   sc.wCageCodeIn AS wSavingCageCodeIn,
			   sc.wCName AS wSavingCageCName,
			   cs.wCapital,
			   '' AS wBetCageCodeIn,
			   '' AS wBetCageCName,
			   0 AS wRolling,
			   0 AS wWinLoss,
			   ISNULL(ws.wCageCodeIn, '') AS wWithdrawCageCodeIn,
			   ISNULL(wc.wCName,'') AS wWithdrawCageCName,
			   ISNULL(ws.wPartialWithdraw,0),
			   0 AS wOutWithdraw,
			   N'已入場' AS wStatus,
			   CASE WHEN tt.wSysStage = '209' THEN N'交易成功' ELSE '' END AS wSysStage,
			   lttd.wIsSysTran
		FROM cteAllTelebetTran tt
		INNER JOIN cteAllTelebetTranDtl lttd ON lttd.wTelebetTranRid = tt.RowID
		INNER JOIN cteCapitalSum cs ON cs.wTelebetTranRid = tt.RowID
		INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'
		LEFT JOIN cteWithdrawSum ws ON ws.wTelebetTranRid = tt.RowID
		LEFT JOIN dbo.eBPlayTran bpt ON bpt.wRefNo = cs.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
		INNER JOIN dbo.mCage oc ON oc.wCageCodeIn = tt.wCageCodeIn
		INNER JOIN dbo.mCage sc ON sc.wCageCodeIn = cs.wCageCodeIn
		LEFT JOIN dbo.mCage wc ON wc.wCageCodeIn = ws.wCageCodeIn
		Where tt.wStatus = 'O'
		AND (@pAgentCodeIn = '' OR tt.wAgentCodeIn = @pAgentCodeIn)
		AND (@pIsSysTran = 'Y' OR @pIsSysTran = lttd.wIsSysTran)
	END
	--------------------------------------------------------------------------------------------------------  
	Select  *  From #rtnList
	Order by wTelbCustomerID, wSessionID, wInDateTime


	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList

END
GO
