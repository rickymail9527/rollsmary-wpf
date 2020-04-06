SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEasyBetFundInOutSMSInfo] (
	@pTelebetTranDtlRid BIGINT
	/*
		exec [spq].[GetEasyBetFundInOutSMSInfo] 33000000010093
	*/
)
AS
BEGIN
	--/* FOR edmx */
/*
	Declare @rtnList table
    (
		RowID							bigint,
		wAgentCodeIn					varchar(14),
		wBPlayAgentPortionStr			nvarchar(50),
		wBPlayIsSecretPlay				char(1),
		wFundType 						varchar(15),
		wAgentCName						nvarchar(30),
		wAgentLine						nvarchar(10),
		wAgentCode_Display				nvarchar(30),
        wAgentEName						nvarchar(40),
		wAgentCode						nvarchar(20),
		wFundAmt						numeric(18, 4) default 0,
		wSettleAmt						numeric(18, 4) default 0,
		wAgentTotCustCurTableBal_HKD	numeric(18, 4) default 0,
		wAgentTotCustCurTableBal_CNY	numeric(18, 4) default 0,
        wAgentTotCustCurTableBal_PHP	numeric(18, 4) default 0,
        wCurrCode						varchar(3),
		wTelbCustomerID					nvarchar(30),
		wCustCName						nvarchar(30),
		wCustEName						nvarchar(40),
		wUsrId							varchar(15),
		wUpdByCName						nvarchar(30),
		wAuthByUsrId					varchar(15),
		wAuthByCName					nvarchar(30),
		wCurDateTime					DateTime2,
		wUpdDt							DateTime2,
		wCompNo							INT
	);
	Select * from @rtnList

	return
--*/

	SET NOCOUNT ON;

		DECLARE @sBPlayShareTelList TABLE (
		rowID BIGINT,
		wBPlayTranRID BIGINT,
		wAgentCName NVARCHAR(50),
		wType VARCHAR(5), -- A-Agent, U-Upper Agent, S is Share (佔成)
		wAgentCodeIn varchar(14),
		wShareCName NVARCHAR(50),
		wTelSMS NVARCHAR(1000),
		wIsSMSShowAllRatio VARCHAR(1),
		wIsSMSShowAgent VARCHAR(1),
		wIsManagement VARCHAR(1),
		wAgentPortionStr NVARCHAR(100),
		wBPlayAgent NVARCHAR(100),
		wCustomerCName NVARCHAR(30)
		)

	DECLARE @sBPlayRefNo VARCHAR(15),
		@sHoldRefNo VARCHAR(15),
		@sBPlayRowID BIGINT,
		@sBPlayDtlRowID BIGINT,
		@sBPlayIsSecretPlay CHAR(1),
		@sAgentPortionStr AS NVARCHAR(300) = '',
		@sAgentCodeIn VARCHAR(14),
		@sBPlayRatio NUMERIC(18, 4),
		@sUsrId VARCHAR(15),
		@sUpdByCName NVARCHAR(30),
		@sAuthUsrId VARCHAR(15),
		@sAuthByCName NVARCHAR(30),
		@sTelebetTranRid BIGINT,
		@sType VARCHAR(30),
		@sGuid VARCHAR(30)

	;WITH cteAllTelebetTranDtl AS (
		SELECT RowID, wType, wAmount, wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP, wCurDateTime, wUpdDt, wCompNo, wTelebetTranRid, wBPlayRefNo, 
		wHoldRefNo, wGuid
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wType, wAmount, wAgentTotCustCurTableBal_HKD, wAgentTotCustCurTableBal_CNY, wAgentTotCustCurTableBal_PHP, wCurDateTime, wUpdDt, wCompNo, wTelebetTranRid, wBPlayRefNo, 
		wHoldRefNo, wGuid 
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	)
	SELECT cattd.RowID,cattd.wType,cattd.wAmount,cattd.wAgentTotCustCurTableBal_HKD, cattd.wAgentTotCustCurTableBal_CNY, cattd.wAgentTotCustCurTableBal_PHP,cattd.wCurDateTime,cattd.wUpdDt,cattd.wCompNo,cattd.wTelebetTranRid,cattd.wBPlayRefNo,cattd.wHoldRefNo,cattd.wGuid 
	INTO #sAllTelebetTranDtl
	FROM cteAllTelebetTranDtl cattdr
	LEFT JOIN cteAllTelebetTranDtl cattd ON cattdr.wGuid = cattd.wGuid AND cattdr.wType = cattd.wType AND cattdr.wTelebetTranRid = cattd.wTelebetTranRid
	WHERE cattdr.RowID = @pTelebetTranDtlRid

	-- Get Record Type for generate sms info
	SELECT @sType = ettd.wType, @sGuid = ettd.wGuid
	FROM #sAllTelebetTranDtl ettd
	WHERE ettd.RowID = @pTelebetTranDtlRid

	-- Get BPlay and Hold RefNo
	;WITH cteTelebetTranDtl AS (
		SELECT ettd.wTelebetTranRid 
		FROM #sAllTelebetTranDtl ettd
		WHERE ettd.RowID = @pTelebetTranDtlRid
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn FROM arch.vwTelebetTran AS vtt WITH (nolock)
	)
	SELECT @sBPlayRefNo = ettd.wBPlayRefNo,
			@sHoldRefNo = ettd.wHoldRefNo,
			@sAgentCodeIn = ett.wAgentCodeIn
	FROM cteAllTelebetTran ett
	INNER JOIN #sAllTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN cteTelebetTranDtl cttd
		ON cttd.wTelebetTranRid = ettd.wTelebetTranRid
	WHERE ettd.wType = 'FUND_IN'
	ORDER BY ettd.wCurDateTime DESC 

	-- Generate BPlayInfo 
	IF (@sBPlayRefNo != '')
	BEGIN
	     WITH cteAllBplayTran AS
	     (
		   SELECT RowID, wIsSecretPlay, wRefNo FROM dbo.eBPlayTran AS ebpt WITH (nolock)
		   UNION ALL
		   SELECT RowID, wIsSecretPlay, wRefNo FROM arch.vwBPlayTran AS vbpt WITH (nolock)
	     )
		SELECT @sBPlayRowID = RowID,
			@sBPlayIsSecretPlay = ebt.wIsSecretPlay
		FROM cteAllBplayTran ebt
		WHERE ebt.wRefNo = @sBPlayRefNo;

		WITH cteAllBPlayTranAgent AS 
		(
		  SELECT RowID, wRatio, wBPlayTranRID FROM dbo.eBPlayTranAgent AS ebpta WITH (nolock)
		  UNION ALL
		  SELECT RowID, wRatio, wBPlayTranRID FROM arch.vwBPlayTranAgent AS vbpta WITH (nolock)
	     )
		SELECT @sBPlayRatio = SUM(ebpta.wRatio) 
		FROM cteAllBPlayTranAgent ebpta
		WHERE ebpta.wBPlayTranRID = @sBPlayRowID;

		WITH cteAllBplayTranDtl AS
	     (
		   SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
		   UNION ALL
		   SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
	     )
		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID, - 1)
		FROM cteAllBplayTranDtl ebtd
		WHERE ebtd.wBPlayTranRID = @sBPlayRowID
			AND (
				ebtd.wStatusPlace != '1'
				AND ebtd.wStatusPlace != '9'
				)
		ORDER BY ebtd.wSeqNo DESC;

		IF (@sBPlayDtlRowID != - 1)
		BEGIN
			INSERT INTO @sBPlayShareTelList
			EXEC spqGetSMSBPlayShareTelLst @sBPlayDtlRowID;

			IF (@sBPlayIsSecretPlay != 'Y')
			BEGIN
				SELECT @sAgentPortionStr = wAgentPortionStr
				FROM @sBPlayShareTelList
				WHERE wAgentCodeIn = @sAgentCodeIn
			END
		END

	END

	IF (@sType = 'FUND_IN')
	BEGIN 
		-- 買點
		IF (ISNULL(@sHoldRefNo,'') <> '')
		BEGIN
			;WITH cteAllCapitalTran AS (
				SELECT RowID, wUpdBy, wAuthBy, wType, wTranType, wRefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wUpdBy, wAuthBy, wType, wTranType, wRefNo FROM arch.vwCapitalTran AS vct WITH (nolock)
			)
			SELECT 
				@sUpdByCName = mu.wCName,
				@sUsrId = mu.wUsrId,
				@sAuthByCName = mu2.wCName,
				@sAuthUsrId = mu2.wUsrId
			FROM cteAllCapitalTran ect
			INNER JOIN dbo.mUsr mu
				ON mu.RowID = ect.wUpdBy
			LEFT JOIN dbo.mUsr mu2
				ON mu2.RowID = ect.wAuthBy
			WHERE ect.wType = 'H'
			AND ect.wTranType = 'CS'
			AND ect.wRefNo = @sHoldRefNo
		END 
		ELSE BEGIN
			;WITH cteAllTransferCentre AS (
				SELECT wGuid, wUpdBy, wAuthBy FROM dbo.eTransferCentre AS etc WITH (nolock)
				-- UNION ALL
				-- SELECT wGuid, wUpdBy, wAuthBy FROM arch.vwTransferCentre AS vtc WITH (nolock)
			)
			SELECT TOP 1 
				@sUpdByCName = mu.wCName,
				@sUsrId = mu.wUsrId,
				@sAuthByCName = mu2.wCName,
				@sAuthUsrId = mu2.wUsrId
			FROM #sAllTelebetTranDtl ettd
			INNER JOIN cteAllTransferCentre etc
				ON etc.wGuid = ettd.wGuid
			INNER JOIN dbo.mUsr mu
				ON mu.RowID = etc.wUpdBy
			LEFT JOIN dbo.mUsr mu2
				ON mu2.RowID = etc.wAuthBy
			WHERE
				ettd.RowID = @pTelebetTranDtlRid
				--AND (ettd.wType = 'FUND_IN')
			ORDER BY ettd.wCurDateTime DESC 
		END
	END 
	ELSE
	BEGIN 
		-- 賣點
		SELECT @sTelebetTranRid = ettd.wTelebetTranRid 
		FROM #sAllTelebetTranDtl ettd
		WHERE ettd.RowID = @pTelebetTranDtlRid

		;WITH cteAllTransferCentre AS (
			SELECT wGuid, wUpdBy, wAuthBy FROM dbo.eTransferCentre AS etc WITH (nolock)
			-- UNION ALL
			-- SELECT wGuid, wUpdBy, wAuthBy FROM arch.vwTransferCentre AS vtc WITH (nolock)
		)
		SELECT TOP 1 
			@sUpdByCName = mu.wCName,
			@sUsrId = mu.wUsrId,
			@sAuthByCName = mu2.wCName,
			@sAuthUsrId = mu2.wUsrId
		FROM dbo.eTelebetTranDtl ettd
		INNER JOIN cteAllTransferCentre etc
			ON etc.wGuid = ettd.wGuid
		INNER JOIN dbo.mUsr mu
			ON mu.RowID = etc.wUpdBy
		LEFT JOIN dbo.mUsr mu2
			ON mu2.RowID = etc.wAuthBy
		WHERE ettd.wTelebetTranRid = @sTelebetTranRid
			AND (ettd.wType = 'EXCHANGE' OR ettd.wType = 'FUND_OUT')
		ORDER BY ettd.wCurDateTime DESC 
	END 
	
	;WITH cteAllTelebetTranCheckOut AS (
		SELECT RowID, wTableCheckOutAmt, wSessionID FROM dbo.eTelebetTranCheckOut AS ettco WITH (nolock)
		UNION ALL
		SELECT RowID, wTableCheckOutAmt, wSessionID FROM arch.vwTelebetTranCheckOut AS vttco WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wAgentCodeIn, wSessionID, wCurrCode, wCustomerRid, wRatio FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSessionID, wCurrCode, wCustomerRid, wRatio FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteCheckOutAmt AS (
		SELECT ett.wSessionID, SUM(ettco.wTableCheckOutAmt) AS wTableCheckOutAmt
		FROM #sAllTelebetTranDtl ettd
		INNER JOIN cteAllTelebetTran ett
			ON ett.RowID = ettd.wTelebetTranRid
		INNER JOIN cteAllTelebetTranCheckOut ettco
			ON ettco.wSessionID = ett.wSessionID
		WHERE ettd.RowID = @pTelebetTranDtlRid 
		GROUP BY ett.wSessionID
	), cteTelebetTranSum AS (
		SELECT wTelebetTranRid, wType, SUM(wAmount) AS wAmount FROM #sAllTelebetTranDtl ettd
		WHERE ettd.RowID = @pTelebetTranDtlRid OR (@sType = 'FUND_OUT' AND ettd.wGuid = @sGuid)
		GROUP BY wTelebetTranRid, wType
	)
	SELECT TOP 1 ettd2.RowID,
		ett.wAgentCodeIn, 
		--@sAgentPortionStr AS wBPlayAgentPortionStr, --old flow
		--@sBPlayIsSecretPlay AS wBPlayIsSecretPlay, --old flow
		(CASE WHEN ISNULL(ett.wRatio,0) > 0 THEN (ma.wAgentCode_Display + '- ' + CAST(convert(FLOAT, ett.wRatio) as varchar(10)) + '%') else '' END) AS wBPlayAgentPortionStr, --new flow
		'N' AS wBPlayIsSecretPlay, --new flow
		(CASE WHEN (ettd.wType = 'FUND_IN') THEN 'FUND_IN' ELSE 'FUND_OUT' END) AS wFundType,
		ma.wCName AS wAgentCName,
		ma.wLineGrp AS wAgentLine,
		ma.wAgentCode_Display,
		ma.wEName AS wAgentEName,
		ma.wAgentCode,
		(CASE WHEN (ettd.wType = 'FUND_IN' OR ettd.wType = 'FUND_OUT') THEN ettd.wAmount ELSE ccoa.wTableCheckOutAmt END) AS wFundAmt,
		--(CASE WHEN (ettd.wType = 'FUND_IN' OR ettd.wType = 'FUND_OUT') THEN ettd.wAmount ELSE ccoa.wTableCheckOutAmt END) * (100 - ISNULL(@sBPlayRatio,0)) / 100 AS wSettleAmt, --old flow
		ROUND(((CASE WHEN (ettd.wType = 'FUND_IN' OR ettd.wType = 'FUND_OUT') THEN ettd.wAmount ELSE ccoa.wTableCheckOutAmt END) * (100 - ISNULL(ett.wRatio,0)) / 100),0,1) AS wSettleAmt, -- new flow
		ettd2.wAgentTotCustCurTableBal_HKD,
		ettd2.wAgentTotCustCurTableBal_CNY,
		ettd2.wAgentTotCustCurTableBal_PHP,
		ett.wCurrCode,
		REPLACE(mc.wTelbCustomerID, ma.wAgentCode_Old, ma.wAgentCode_Display) AS wTelbCustomerID,
		mc.wCustCName,
		mc.wCustEName,
		@sUsrId AS wUsrId,
		@sUpdByCName AS wUpdByCName,
		@sAuthUsrId AS wAuthByUsrId,
		@sAuthByCName AS wAuthByCName,
		ettd2.wCurDateTime,
		ettd2.wUpdDt,
		ettd2.wCompNo
	FROM cteAllTelebetTran ett
	INNER JOIN cteTelebetTranSum ettd 
		ON ettd.wTelebetTranRid = ett.RowID
	INNER JOIN #sAllTelebetTranDtl ettd2
		ON ettd2.wTelebetTranRid = ett.RowID
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ett.wAgentCodeIn
	INNER JOIN dbo.mCustomer mc
		ON mc.RowID = ett.wCustomerRid
	LEFT JOIN cteCheckOutAmt ccoa
		ON ccoa.wSessionID = ett.wSessionID
	WHERE (ettd2.RowID = @pTelebetTranDtlRid)

	IF OBJECT_ID('tempdb..#sAllTelebetTranDtl') IS NOT NULL
		DROP TABLE #sAllTelebetTranDtl;
END

GO
