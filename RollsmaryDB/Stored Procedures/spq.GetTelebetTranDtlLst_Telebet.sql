SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranDtlLst_Telebet] (
	@pCustCName AS NVARCHAR(30),
	@pTelbCustomerID AS VARCHAR(30),
	@pLocation varchar(50),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pSessionID bigint,
	@pFmDate datetime2(7),
	@pToDate datetime2(7),
	@pAgentCodeIn varchar(14),
	@pStatus varchar(1) = ''
	/*
	exec [spq].[GetTelebetTranLst] 41000000010002, null, null, null
	*/
	)
AS
BEGIN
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
		wHoldRefNo varchar(30),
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
		wSessionID bigint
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
		wSessionID bigint
	)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTelebetTran VARCHAR(1);

		SET @sTable = 'eTelebetTran';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchTelebetTran OUTPUT;	--varchar(1)

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid,wCustCurTableBal
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
		wHoldRefNo, wBPlayRefNo, wIOUGuid, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
		wRefRid ,wCustCurTableBal
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock) WHERE @sUseArchTelebetTran = 'Y'
	), cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus 
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus  
		FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArchTelebetTran = 'Y'
	), cteAllTransferCentre AS (
		SELECT wGuid, wRollBackGuid FROM dbo.eTransferCentre AS etc WITH (nolock)
		-- UNION ALL
		-- SELECT wGuid, wRollBackGuid FROM arch.vwTransferCentre AS vtc WITH (nolock)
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
		--(CASE WHEN ettd.wType = 'ROLLING' THEN (ISNULL(cttr.wRolling,0) + ISNULL(cttir.wRolling,0)) ELSE ettd.wAmount END) AS wAmount,
		ettd.wAmount,
		ettd.wCustCurTableBal,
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
	--LEFT JOIN cteTelebetTranRolling cttr ON cttr.wTelebetTranRid = ett.RowID
	--LEFT JOIN cteTelebetTranInfoRolling cttir ON cttir.wTelebetTranRid = ett.RowID
	WHERE 	(
			@pCustCName = ''
			OR c.wCustCName LIKE '%' + @pCustCName + '%'
			)
		AND (
			@pTelbCustomerID = ''
			OR c.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
			OR c.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
			)
		AND (
			ett.wCompNo = @pCompNo
			OR ISNULL(@pCompNo,0) = 0
			)
		AND (
			ett.wCageCodeIn = @pCageCodeIn
			OR ISNULL(@pCageCodeIn,'') = ''
			)
		AND (ett.wSessionID = @pSessionID
			OR ISNULL(@pSessionID,0) = 0)
		AND ((@pFmDate IS NULL
				AND @pToDate IS NULL)
			OR ett.wCurDateTime BETWEEN @pFmDate AND @pToDate)
		AND (@pAgentCodeIn = ett.wAgentCodeIn
			OR ISNULL(@pAgentCodeIn,'') = '')
		AND (@pStatus = ett.wStatus OR ISNULL(@pStatus,'') = '')
		AND ( mc.wLocation = @pLocation
            OR ISNULL(@pLocation, '') = '')
		AND ettd.wType <> 'ROLLING'

	--;WITH cteAllTelebetTranInfo_EasyBet AS (
	--	SELECT RowID,wCompNo, wCageCodeIn, wRolling, wSessionID, wType FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
	--	UNION ALL
	--	SELECT RowID,wCompNo, wCageCodeIn, wRolling, wSessionID, wType FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock)
	--), cteAllTelebetTranCheckOut AS (
	--	SELECT RowID,wCompNo,wCageCodeIn, wRolling, wSessionID FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
	--	UNION ALL
	--	SELECT RowID,wCompNo,wCageCodeIn, wRolling, wSessionID FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
	--), cteAllTelebetTran AS (
	--	SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus 
	--	FROM dbo.eTelebetTran AS ett WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wSessionID, wUpdBy, wCustomerRid, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wStatus  
	--	FROM arch.vwTelebetTran AS vtt WITH (nolock)
	--),cteAllTelebetTranDtl AS (
	--	SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
	--	wHoldRefNo, wBPlayRefNo, wIOURefNo, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
	--	wRefRid
	--	FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
	--	UNION ALL
	--	SELECT RowID, wCompNo, wCageCodeIn, wTelebetTranRid, wCurDateTime, wType, wAmount, wSysStatus, wResponseStatus,
	--	wHoldRefNo, wBPlayRefNo, wIOURefNo, wGuid, wUpdBy, wUpdDt, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,
	--	wRefRid 
	--	FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	--), cteTelebetTranRolling AS (
	--	SELECT ett.RowID AS wTelebetTranRid,ettco.wCompNo, ettco.wCageCodeIn, SUM(ISNULL(ettco.wRolling,0)) AS wRolling  
	--	FROM 
	--		cteAllTelebetTran ett
	--	LEFT JOIN cteAllTelebetTranCheckOut ettco ON ettco.wSessionID = ett.wSessionID
	--	GROUP BY ett.RowID,ettco.wCageCodeIn
	--), cteTelebetTranInfoRolling AS (
	--	SELECT ett.RowID AS wTelebetTranRid, SUM(ISNULL(ettieb.wRolling,0)) AS wRolling, ettieb.wCageCodeIn, ettieb.wCompNo
	--	FROM
	--		cteAllTelebetTran ett
	--	LEFT JOIN 
	--		cteAllTelebetTranInfo_EasyBet ettieb ON ett.wSessionID = ettieb.wSessionID
	--	AND ettieb.wType = 'MTH_END_SETTLE'
	--	GROUP BY ett.RowID, ettieb.wCageCodeIn
	--)
	--INSERT INTO #tmpResult
	--(
	--    RowID,
	--    wCompNo,
	--    wCageCodeIn,
	--    wTelebetTranRid,
	--    wCurDateTime,
	--    wType,
	--    wAmount,
	--    wSysStatus,
	--    wResponseStatus,
	--    wHoldRefNo,
	--    wBPlayRefNo,
	--    wIOURefNo,
	--    wGuid,
	--    wUpdBy,
	--    wUpdDt,
	--    wAmount_C,
	--    wAmount_S,
	--    wAmount_I,
	--    wAmount_CI,
	--    wAmount_MI,
	--    wCompCName,
	--    wCageCName,
	--    wUpdByCName,
	--    wIsVoid,
	--    wRefRid,
	--    wSessionID
	--)
	--SELECT ettd.RowID, ISNULL(cttir.wCompNo,cttr.wCompNo),
	--FROM cteAllTelebetTran ett
	--INNER JOIN cteAllTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
	--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ettd.wCompNo
	--INNER JOIN dbo.mCustomer c ON ett.wCustomerRid = c.RowID
	--LEFT JOIN cteTelebetTranRolling cttr ON cttr.wTelebetTranRid = ett.RowID
	--LEFT JOIN cteTelebetTranInfoRolling cttir ON cttir.wTelebetTranRid = ett.RowID-- AND cttir.wCompNo = cttr.wCompNo AND cttir.wCageCodeIn = cttr.wCageCodeIn
	--WHERE 	(
	--		@pCustCName = ''
	--		OR c.wCustCName LIKE '%' + @pCustCName + '%'
	--		)
	--	AND (
	--		@pTelbCustomerID = ''
	--		OR c.wTelbCustomerID LIKE '%' + @pTelbCustomerID + '%'
	--		OR c.wTelbCustomerNumID LIKE '%' + @pTelbCustomerID + '%'
	--		)
	--	AND (
	--		ett.wCompNo = @pCompNo
	--		OR ISNULL(@pCompNo,0) = 0
	--		)
	--	AND (
	--		ett.wCageCodeIn = @pCageCodeIn
	--		OR ISNULL(@pCageCodeIn,'') = ''
	--		)
	--	AND (ett.wSessionID = @pSessionID
	--		OR ISNULL(@pSessionID,0) = 0)
	--	AND ((@pFmDate IS NULL
	--			AND @pToDate IS NULL)
	--		OR ett.wCurDateTime BETWEEN @pFmDate AND @pToDate)
	--	AND (@pAgentCodeIn = ett.wAgentCodeIn
	--		OR ISNULL(@pAgentCodeIn,'') = '')
	--	AND (@pStatus = ett.wStatus OR ISNULL(@pStatus,'') = '')
	--	AND ( mc.wLocation = @pLocation
 --           OR ISNULL(@pLocation, '') = '')
	--	AND ettd.wType = 'ROLLING'
	--	AND ISNULL(cttir.wCompNo,cttr.wCompNo) = ISNULL(cttr.wCompNo,cttir.wCompNo)
	--	AND ISNULL(cttir.wCageCodeIn,cttr.wCageCodeIn) = ISNULL(cttr.wCageCodeIn,cttir.wCageCodeIn)

	SELECT RowID,
	    wCompNo,
	    wCageCodeIn,
	    wTelebetTranRid,
	    wCurDateTime,
	    wType,
	    wAmount,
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
	    wSessionID FROM #tmpResult tr

END
GO
