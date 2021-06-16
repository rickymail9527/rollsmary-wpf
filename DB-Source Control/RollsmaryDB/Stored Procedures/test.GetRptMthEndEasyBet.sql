SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

----------------------------------------------------------------------------------------
CREATE PROCEDURE [test].[GetRptMthEndEasyBet]
(
	/*
	好E投月結未離場報表
	EXEC [spq].[GetRptMthEndEasyBet] '201708'
	*/
	@pYearMth AS varchar(6)
)
AS
BEGIN
	SET NOCOUNT ON
	Create table #rtnList
	(
		wSessionID				bigint,
		wInDateTime				datetime2,
		wOutDateTime			datetime,
		wCurrCode				varchar(3),
		wBPlayTranRefNo 		varchar(15),
		wBplayRaito				numeric(18, 4) default 0,
		wCommRate				numeric(18, 4) default 0,
		wTelbCustomerID			varchar(30),
		wCustCName				nvarchar(30),
        wOpenCageCName			nvarchar(30),
		wSavingCageCodeIn		varchar(14),
		wSavingCageCName		nvarchar(30),
		wCapital				numeric(18, 4) default 0,
		wBetCageCodeIn			varchar(14),
		wBetCageCName			nvarchar(30),
		wWithdrawCageCodeIn		varchar(14),
		wWithdrawCageCName		nvarchar(30),
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wPartialWithdraw		numeric(18, 4) default 0,
		wOutWithdraw			numeric(18, 4) default 0,
		wStatus					nvarchar(3),
		wExchangeStatus			nvarchar(5)
	);
	----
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
			wCommRate				numeric(18, 4) default 0,
			wTelbCustomerID			varchar(30),
			wCustCName				nvarchar(30),
			wOpenCageCName			nvarchar(30),
			wSavingCageCodeIn		varchar(14),
			wSavingCageCName		nvarchar(30),
			wCapital				numeric(18, 4) default 0,
			wBetCageCodeIn			varchar(14),
			wBetCageCName			nvarchar(30),
			wWithdrawCageCodeIn		varchar(14),
			wWithdrawCageCName		nvarchar(30),
			wRolling				numeric(18, 4) default 0,
			wWinLoss				numeric(18, 4) default 0,
			wPartialWithdraw		numeric(18, 4) default 0,
			wOutWithdraw			numeric(18, 4) default 0,
			wStatus					nvarchar(3),
			wExchangeStatus			nvarchar(5)
		);
		Select * from @rtnList
	*/

		;With cteAllBPlayTran AS
		  (
			 SELECT RowID, wRefNo FROM dbo.eBPlayTran AS ebpt
			 UNION ALL
			 SELECT RowID, wRefNo FROM arch.vwBPlayTran AS vbpt
		 ),
		  cteAllBPlayTranDtl AS
		 (
			 SELECT wBPlayTranRID, wSeqNo, wCommRate FROM dbo.eBPlayTranDtl AS ebptd
			 UNION ALL
			 SELECT wBPlayTranRID, wSeqNo, wCommRate FROM arch.vwBPlayTranDtl AS vbptd
		 ),
		  cteAllTelebetTranDtl AS (
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wType, wWithdrawal_Capital, wWithdrawal_Win 
			FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wTelebetTranRid, wCageCodeIn, wBPlayRefNo, wAmount, wType, wWithdrawal_Capital, wWithdrawal_Win 
			FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
		),
		 cteAllTelebetTranCheckOut AS (
			SELECT RowID, wSessionID, wCageCodeIn, wWithdrawal_Capital, wWithdrawal_Win, wIsExit
			FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wCageCodeIn, wWithdrawal_Capital, wWithdrawal_Win, wIsExit
			FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
		),
		  cteCapitalSum AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo, SUM(ttd.wAmount) AS wCapital
			FROM cteAllTelebetTranDtl ttd
			WHERE ttd.wType = 'FUND_IN'
			GROUP BY ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo
		), cteCheckOutSum AS
		(
			SELECT ettieb.wSessionID, ettieb.wCageCodeIn, SUM(ettieb.wRolling) AS wRolling, SUM(ettieb.wWinLoss) AS wWinLoss
			FROM dbo.eTelebetTranInfo_EasyBet ettieb
			WHERE ettieb.wType = 'MTH_END_SETTLE' AND ettieb.wYearMth = @pYearMth
			GROUP BY ettieb.wSessionID, ettieb.wCageCodeIn
		), cteOutWithdraw AS
		(
			SELECT tc.wSessionID, tc.wCageCodeIn,
			SUM (CASE WHEN tc.wIsExit = 'N' THEN (wWithdrawal_Capital + wWithdrawal_Win) ELSE 0 END) AS wPartialWithdraw,
			SUM (CASE WHEN tc.wIsExit = 'Y' THEN (wWithdrawal_Capital + wWithdrawal_Win) ELSE 0 END) AS wOutWithdraw
			FROM cteAllTelebetTranCheckOut tc
			GROUP BY tc.wSessionID, tc.wCageCodeIn
			HAVING SUM(wWithdrawal_Capital + wWithdrawal_Win) > 0
		), cteLastCommRate AS
		(
			SELECT bptd.wBPlayTranRID, MAX(bptd.wSeqNo) AS wLstSeq
			FROM cteAllBPlayTranDtl bptd
			GROUP BY bptd.wBPlayTranRID
		), cteAllBPlayTranAgent AS 
		(
			 SELECT wBPlayTranRID, wRatio FROM dbo.eBPlayTranAgent AS ebpta
			 UNION ALL
			 SELECT wBPlayTranRID, wRatio FROM arch.vwBPlayTranAgent AS vbpta
		), cteBPlayRatio AS
		(
			SELECT SUM(bpta.wRatio) AS wRatio, bpta.wBPlayTranRID FROM
			cteAllBPlayTranAgent bpta
			GROUP BY bpta.wBPlayTranRID
		), cteActiveWithdrawSum AS
		(
			SELECT ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo, SUM(ttd.wWithdrawal_Capital + ttd.wWithdrawal_Win) AS wPartialWithdraw
			FROM cteAllTelebetTranDtl ttd
			WHERE ttd.wType = 'FUND_OUT'
			GROUP BY ttd.wTelebetTranRid, ttd.wCageCodeIn, ttd.wBPlayRefNo
		)
		INSERT INTO #rtnList
		SELECT tt.wSessionID,
			   tt.wCurDateTime AS wInDateTime,
			   '' AS wOutDateTime,
			   tt.wCurrCode,
			   ISNULL(cs.wBPlayRefNo,'-') AS wBPlayRefNo,
			   ISNULL(bpta.wRatio, tt.wRatio) AS wBplayRaito,
			   ISNULL(bptd.wCommRate, 0) AS wCommRate,
			   wTelbCustomerID,
			   c.wCustCName,
			   oc.wCName AS wOpenCageCName,
			   sc.wCageCodeIn AS wSavingCageCodeIn,
			   sc.wCName AS wSavingCageCName,
			   cs.wCapital,
			   tc.wCageCodeIn AS wBetCageCodeIn,
			   bc.wCName AS wBetCageCName,
			   ISNULL(owd.wCageCodeIn,'') AS wWithdrawCageCodeIn,
			   ISNULL(owc.wCName,'') AS wWithdrawCageName,
			   tc.wRolling AS wRolling,
			   tc.wWinLoss AS wWinLoss,
			   ISNULL(owd.wPartialWithdraw,0) AS wPartialWithdraw,
			   ISNULL(owd.wOutWithdraw,0) AS wOutWithdraw,
			   N'已離場' AS wStatus,
			   CASE WHEN tt.wSysStage = '209' THEN N'交易成功' ELSE '' END AS wSysStage
		FROM cteCheckOutSum tc
		INNER JOIN dbo.eTelebetTran tt ON tc.wSessionID = tt.wSessionID
		INNER JOIN cteCapitalSum cs ON cs.wTelebetTranRid = tt.RowID
		INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'	
		LEFT JOIN cteOutWithdraw owd ON owd.wSessionID = tc.wSessionID	
		LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = cs.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
		LEFT JOIN cteLastCommRate lcr ON lcr.wBPlayTranRID = bpt.RowID
		LEFT JOIN cteAllBPlayTranDtl bptd ON bptd.wSeqNo = lcr.wLstSeq AND bptd.wBPlayTranRID = bpt.RowID
		INNER JOIN dbo.mCage oc ON oc.wCageCodeIn = tt.wCageCodeIn
		INNER JOIN dbo.mCage sc ON sc.wCageCodeIn = cs.wCageCodeIn
		INNER JOIN dbo.mCage bc ON bc.wCageCodeIn = tc.wCageCodeIn
		LEFT JOIN dbo.mCage owc ON owc.wCageCodeIn = owd.wCageCodeIn
		WHERE tt.wStatus = 'C'
		UNION
		SELECT tt.wSessionID,
			   tt.wCurDateTime AS wInDateTime,
			   '' AS wOutDateTime,
			   tt.wCurrCode,
			   ISNULL(cs.wBPlayRefNo,'-') AS wBPlayRefNo,
			   ISNULL(bpta.wRatio, tt.wRatio) AS wBplayRaito,
			   ISNULL(bptd.wCommRate, 0) AS wCommRate,
			   wTelbCustomerID,
			   c.wCustCName,
			   oc.wCName AS wOpenCageCName,
			   sc.wCageCodeIn AS wSavingCageCodeIn,
			   sc.wCName AS wSavingCageCName,
			   cs.wCapital,
			   tc.wCageCodeIn AS wBetCageCodeIn,
			   bc.wCName AS wBetCageCName,
			   ISNULL(owd.wCageCodeIn,'') AS wWithdrawCageCodeIn,
			   ISNULL(owc.wCName,'') AS wWithdrawCageName,
			   tc.wRolling AS wRolling,
			   tc.wWinLoss AS wWinLoss,
			   ISNULL(owd.wPartialWithdraw,0) AS wPartialWithdraw,
			   0 AS wOutWithdraw,
			   N'已離場' AS wStatus,
			   CASE WHEN tt.wSysStage = '209' THEN N'交易成功' ELSE '' END AS wSysStage
		FROM cteCheckOutSum tc
		INNER JOIN dbo.eTelebetTran tt ON tc.wSessionID = tt.wSessionID
		INNER JOIN cteCapitalSum cs ON cs.wTelebetTranRid = tt.RowID
		INNER JOIN dbo.mCustomer c ON c.RowID = tt.wCustomerRid AND c.wIsTelbet = 'Y'	
		LEFT JOIN cteActiveWithdrawSum owd ON owd.wTelebetTranRid = tt.RowID	
		LEFT JOIN cteAllBPlayTran bpt ON bpt.wRefNo = cs.wBPlayRefNo
		LEFT JOIN cteBPlayRatio bpta ON bpta.wBPlayTranRID = bpt.RowID
		LEFT JOIN cteLastCommRate lcr ON lcr.wBPlayTranRID = bpt.RowID
		LEFT JOIN cteAllBPlayTranDtl bptd ON bptd.wSeqNo = lcr.wLstSeq AND bptd.wBPlayTranRID = bpt.RowID
		INNER JOIN dbo.mCage oc ON oc.wCageCodeIn = tt.wCageCodeIn
		INNER JOIN dbo.mCage sc ON sc.wCageCodeIn = cs.wCageCodeIn
		INNER JOIN dbo.mCage bc ON bc.wCageCodeIn = tc.wCageCodeIn
		LEFT JOIN dbo.mCage owc ON owc.wCageCodeIn = owd.wCageCodeIn
		WHERE tt.wStatus = 'O'
	END
	--------------------------------------------------------------------------------------------------------  
	Select  *  From #rtnList
	WHERE wSessionID = 673847
	Order by wTelbCustomerID, wSessionID, wInDateTime

	IF OBJECT_ID('tempdb..#rtnList') IS NOT NULL
		DROP TABLE #rtnList

END
GO
