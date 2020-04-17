SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranDtlLst_ByRowID] (
	@pTelebetTranRid bigint
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE(
		RowID bigint,
		wCompNo int,
		wCageCodeIn varchar(14),
		wTelebetTranRid bigint,
		wCurDateTime datetime2(7),
		wType varchar(20),
		wAmount numeric(18,4),
		wCustCurTableBal numeric(18,4),
		wSysStatus char(1),
		wResponseStatus char(1),
		wHoldRefNo varchar(15),
		wBPlayRefNo varchar(15),
		wIOUGuid varchar(30),
		wGuid varchar(30),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wAmount_C numeric(18,4),
		wAmount_S numeric(18,4),
		wAmount_I numeric(18,4),
		wAmount_CI numeric(18,4),
		wAmount_MI numeric(18,4),
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wUpdByCName nvarchar(30),
		wIsVoid varchar(1),
		wRefRid bigint,
		wSessionID bigint,
		wIOURefNo VARCHAR(200)
	)

	SELECT * FROM @sResult RETURN;
	--*/

	CREATE TABLE #tmpResult(
		RowID bigint,
		wCompNo int,
		wCageCodeIn varchar(14),
		wTelebetTranRid bigint,
		wCurDateTime datetime2(7),
		wType varchar(20),
		wAmount numeric(18,4),
		wCustCurTableBal numeric(18,4),
		wSysStatus char(1),
		wResponseStatus char(1),
		wHoldRefNo varchar(15),
		wBPlayRefNo varchar(15),
		wIOUGuid varchar(30),
		wGuid varchar(30),
		wUpdBy bigint,
		wUpdDt datetime2(7),
		wAmount_C numeric(18,4),
		wAmount_S numeric(18,4),
		wAmount_I numeric(18,4),
		wAmount_CI numeric(18,4),
		wAmount_MI numeric(18,4),
		wCompCName nvarchar(30),
		wCageCName nvarchar(30),
		wUpdByCName nvarchar(30),
		wIsVoid varchar(1),
		wRefRid bigint,
		wSessionID BIGINT,
		wIOURefNo VARCHAR(200)
	)

	CREATE TABLE #tmpIOURefNoLst (
		wIOUGUID varchar(30),
		wIOURefNo VARCHAR(100)
	)
	
	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid,wCustCurTableBal
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid ,wCustCurTableBal
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus 
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus  
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteAllTransferCentre AS (
		SELECT wGuid, wRollBackGuid FROM dbo.eTransferCentre AS etc WITH (nolock)
		-- UNION ALL
		-- SELECT wGuid, wRollBackGuid FROM arch.vwTransferCentre AS vtc WITH (nolock)
	),cteAllTelebetTranCheckOut AS (
		SELECT RowID,wCompNo,wCageCodeIn, wTableCheckOutAmt, wSessionID FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
		WHERE wIsExit = 'Y'
		UNION ALL
		SELECT RowID,wCompNo,wCageCodeIn, wTableCheckOutAmt, wSessionID FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
		WHERE wIsExit = 'Y'
	), cteTelebetTranTableCheckOut AS (
		SELECT ett.RowID AS wTelebetTranRid, SUM(ISNULL(ettco.wTableCheckOutAmt,0)) AS wTableCheckOutAmt  
		FROM 
			cteAllTelebetTran ett
		LEFT JOIN cteAllTelebetTranCheckOut ettco ON ettco.wSessionID = ett.wSessionID
		GROUP BY ett.RowID
	)
	INSERT INTO #tmpResult
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wTelebetTranRid,
	    wCurDateTime,
	    wType,
	    wAmount,
		wCustCurTableBal,
	    wSysStatus,
	    wResponseStatus,
	    wHoldRefNo,
	    wBPlayRefNo,
	    wIOUGuid,
	    wGuid,
	    wUpdBy,
	    wUpdDt,
	    wAmount_C,
	    wAmount_S,
	    wAmount_I,
	    wAmount_CI,
	    wAmount_MI,
	    wCompCName,
	    wCageCName,
	    wUpdByCName,
	    wIsVoid,
	    wRefRid,
	    wSessionID
	)
	SELECT ettd.RowID,
		ettd.wCompNo, 
		ettd.wCageCodeIn, 
		ettd.wTelebetTranRid, 
		ettd.wCurDateTime, 
		ettd.wType, 
		(CASE WHEN ettd.wType = 'PLAYEXIT' THEN (ISNULL(ctttco.wTableCheckOutAmt,ettd.wAmount)) ELSE ettd.wAmount END) AS wAmount,
		--ettd.wAmount,
		(CASE WHEN ettd.wType = 'PLAYEXIT' THEN (ISNULL(ctttco.wTableCheckOutAmt,ettd.wAmount)) ELSE ettd.wCustCurTableBal END) AS wCustCurTableBal,
		ettd.wSysStatus, 
		ettd.wResponseStatus, 
		ettd.wHoldRefNo, 
		ettd.wBPlayRefNo, 
		ettd.wIOUGuid, 
		ettd.wGuid, 
		ettd.wUpdBy, 
		ettd.wUpdDt,
		ettd.wAmount_C,
		ettd.wAmount_S,
		ettd.wAmount_I,
		ettd.wAmount_CI,
		ettd.wAmount_MI,
		mc.wCName AS wCompCName,
		CASE WHEN (ettd.wType IN ('ROLLING', 'EXCHANGE', 'ROLLBACK', 'PLAYEXIT')) THEN '' ELSE mca.wCName END AS wCageCName,
		mu.wCName AS wUpdByCName,
		(CASE WHEN ISNULL(etc.wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END) AS wIsVoid,
		ettd.wRefRid,
		ett.wSessionID
	FROM cteAllTelebetTran ett
	INNER JOIN cteAllTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN dbo.mCompany mc ON mc.wCompNo = ettd.wCompNo
	INNER JOIN dbo.mCage mca ON ettd.wCageCodeIn = mca.wCageCodeIn AND mca.wCompNo = mc.wCompNo
	LEFT JOIN dbo.mUsr mu ON ett.wUpdBy = mu.RowID
	INNER JOIN dbo.mCustomer c ON ett.wCustomerRid = c.RowID
	LEFT JOIN cteAllTransferCentre etc ON ettd.wGuid = etc.wGuid
	LEFT JOIN cteTelebetTranTableCheckOut ctttco ON ctttco.wTelebetTranRid = ett.RowID
	--LEFT JOIN cteTelebetTranRolling cttr ON cttr.wTelebetTranRid = ett.RowID
	--LEFT JOIN cteTelebetTranInfoRolling cttir ON cttir.wTelebetTranRid = ett.RowID
	WHERE ett.RowID = @pTelebetTranRid
		AND ettd.wType <> 'ROLLING'

	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID,wCompNo, wCageCodeIn, wRolling, wSessionID, wType FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo, wCageCodeIn, wRolling, wSessionID, wType FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	), cteAllTelebetTranCheckOut AS (
		SELECT RowID,wCompNo,wCageCodeIn, wRolling, wSessionID FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wCageCodeIn, wRolling, wSessionID FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus 
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus  
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	),cteAllTelebetTranDtl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid 
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteTelebetTranRollingCheckOut AS (
		SELECT ett.RowID AS wTelebetTranRid,ettco.wCompNo, ettco.wCageCodeIn, SUM(ISNULL(ettco.wRolling,0)) AS wRolling  
		FROM 
			cteAllTelebetTran ett
		LEFT JOIN cteAllTelebetTranCheckOut ettco ON ettco.wSessionID = ett.wSessionID
		GROUP BY ett.RowID,ettco.wCageCodeIn,ettco.wCompNo
	), cteTelebetTranInfoRolling AS (
		SELECT ett.RowID AS wTelebetTranRid, SUM(ISNULL(ettieb.wRolling,0)) AS wRolling, ettieb.wCageCodeIn, ettieb.wCompNo
		FROM
			cteAllTelebetTran ett
		LEFT JOIN 
			cteAllTelebetTranInfo_EasyBet ettieb ON ett.wSessionID = ettieb.wSessionID
		AND ettieb.wType = 'MTH_END_SETTLE'
		GROUP BY ett.RowID, ettieb.wCageCodeIn, ettieb.wCompNo
	), cteTelebetTranRolling AS (
		SELECT wTelebetTranRid, wCageCodeIn, wCompNo, wRolling FROM cteTelebetTranRollingCheckOut cttrco
		UNION ALL
		SELECT wTelebetTranRid, wCageCodeIn, wCompNo, wRolling FROM cteTelebetTranInfoRolling cttir
	)
	INSERT INTO #tmpResult
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wTelebetTranRid,
	    wCurDateTime,
	    wType,
	    wAmount,
		wCustCurTableBal,
	    wSysStatus,
	    wResponseStatus,
	    wHoldRefNo,
	    wBPlayRefNo,
	    wIOUGuid,
	    wGuid,
	    wUpdBy,
	    wUpdDt,
	    wAmount_C,
	    wAmount_S,
	    wAmount_I,
	    wAmount_CI,
	    wAmount_MI,
	    wCompCName,
	    wCageCName,
	    wUpdByCName,
	    wIsVoid,
	    wRefRid,
	    wSessionID
	)
	SELECT ettd.RowID, cttr.wCompNo, cttr.wCageCodeIn, ettd.wTelebetTranRid, ettd.wCurDateTime, 'ROLLING', SUM(cttr.wRolling),0, ettd.wSysStatus, ettd.wResponseStatus, '',
	'','','',ettd.wUpdBy,ettd.wUpdDt,0,0,0,0,0,mc.wCName,mca.wCName,'','N',ettd.wRefRid,ett.wSessionID
	FROM cteAllTelebetTran ett
	INNER JOIN cteAllTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN cteTelebetTranRolling cttr ON cttr.wTelebetTranRid = ett.RowID
	INNER JOIN dbo.mCompany mc ON mc.wCompNo = cttr.wCompNo
	INNER JOIN dbo.mCage mca ON cttr.wCageCodeIn = mca.wCageCodeIn AND mca.wCompNo = mc.wCompNo
	INNER JOIN dbo.mCustomer c ON ett.wCustomerRid = c.RowID
	WHERE ett.RowID = @pTelebetTranRid
		AND ettd.wType = 'ROLLING'
	GROUP BY ettd.RowID, cttr.wCompNo, cttr.wCageCodeIn, ettd.wTelebetTranRid, ettd.wCurDateTime,ettd.wSysStatus, ettd.wResponseStatus,ettd.wUpdBy,ettd.wUpdDt,mc.wCName,mca.wCName,ettd.wRefRid,ett.wSessionID

	
	;WITH cteIOUTran AS (
		SELECT tr.wIOUGuid, eit.wRefNo FROM dbo.eIOUTran eit
		INNER JOIN #tmpResult tr
			ON tr.wIOUGuid = eit.wGuid

		UNION ALL

		SELECT tr.wIOUGuid, eit.wRefNo FROM arch.vwIOUTran eit
		INNER JOIN #tmpResult tr
			ON tr.wIOUGuid = eit.wGuid
	)
	INSERT INTO #tmpIOURefNoLst	( wIOUGUID, wIOURefNo )
	SELECT
		sa.wIOUGuid,
		STUFF(
			(SELECT 
				DISTINCT sl.wRefNo + ','
				FROM cteIOUTran sl				 
				WHERE sa.wIOUGuid = sl.wIOUGuid
				FOR XML PATH (''))
				, 1, 0, '')  AS wIOURefNo
	FROM cteIOUTran sa
	GROUP BY sa.wIOUGuid

	UPDATE tirnl SET tirnl.wIOURefNo = LEFT(tirnl.wIOURefNo, LEN(tirnl.wIOURefNo)-1)
		FROM #tmpIOURefNoLst tirnl

	UPDATE tr SET tr.wIOURefNo = tirnl.wIOURefNo
	FROM #tmpResult tr
	INNER JOIN #tmpIOURefNoLst tirnl
		ON tirnl.wIOUGUID = tr.wIOUGuid

	SELECT RowID,
	    wCompNo,
	    wCageCodeIn,
	    wTelebetTranRid,
	    wCurDateTime,
	    wType,
	    wAmount,
		wCustCurTableBal,
	    wSysStatus,
	    wResponseStatus,
	    wHoldRefNo,
	    wBPlayRefNo,
	    wIOUGuid,
	    wGuid,
	    wUpdBy,
	    wUpdDt,
	    wAmount_C,
	    wAmount_S,
	    wAmount_I,
	    wAmount_CI,
	    wAmount_MI,
	    wCompCName,
	    wCageCName,
	    wUpdByCName,
	    wIsVoid,
	    wRefRid,
	    wSessionID,
		ISNULL(wIOURefNo, '') AS wIOURefNo
	FROM #tmpResult tr

	IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL
		DROP TABLE #tmpResult

	IF OBJECT_ID('tempdb..#tmpIOURefNoLst') IS NOT NULL
		DROP TABLE #tmpIOURefNoLst

END
GO
