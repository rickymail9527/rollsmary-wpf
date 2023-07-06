SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetEasyBetCommissionDtl] (
		--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field

		@pYearMth VARCHAR(6),
		@pAgentCodeIn VARCHAR(14) 
	)
AS
BEGIN

	/* DBML
	DECLARE @rtn TABLE (
		wCompNo				INT,
		wCompCName			NVARCHAR(40),
		wCageCodeIn			VARCHAR(14),
		wLocationGrp		VARCHAR(15),
		wLocationGrpCName	NVARCHAR(50),
		wDate				DATE,
		wSessionID			BIGINT,
		wYearMth			VARCHAR(6),
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		wRolling			NUMERIC(18, 4),
		wTelebetTranRid		BIGINT,
		wBPlayRefNo			VARCHAR(15),
		wCommRate_BPlay		NUMERIC(9, 6),
		wCommRatio_C		NUMERIC(9, 6),
		wCommRatio_S		NUMERIC(9, 6),
		wCommRatio_I		NUMERIC(9, 6),
		wCommRatio_CI		NUMERIC(9, 6),
		wCommRatio_MI		NUMERIC(9, 6),
		wCommRate_C			NUMERIC(9, 6),
		wCommRate_S			NUMERIC(9, 6),
		wCommRate_I			NUMERIC(9, 6),
		wCommRate_CI		NUMERIC(9, 6),
		wCommRate_MI		NUMERIC(9, 6),
		wRatio				NUMERIC(18, 6),
		wComm				NUMERIC(18, 6)
	)
	SELECT * FROM @rtn return
	--*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheTelebetTranInfo_EasyBet VARCHAR(1),
			@sUseArcheTelebetTran VARCHAR(1),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eTelebetTranInfo_EasyBet';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTranInfo_EasyBet OUTPUT;

	SET @sTable = 'eTelebetTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTran OUTPUT;

	SET @sTable = 'eRollTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;
													
	DECLARE @sChipCodeExchangeList TABLE (
		wCompNo int,
		wChipCode varchar(10),
		wFinalChipCode VARCHAR(10)
	)
	INSERT INTO @sChipCodeExchangeList ( wCompNo , wChipCode , wFinalChipCode )
	VALUES  ( 34, 'HKDCNYA', 'HKDCNYA' ),
			( 34, 'HKDCNYB', 'HKDCNYB' ),
			( 34, 'CNYA', 'HKDCNYA' ),
			( 34, 'CNYB', 'HKDCNYB' ),
			( 30, 'HKDCNYA', 'CNYA' ),
			( 30, 'HKDCNYB', 'CNYB' ),
			( 30, 'CNYA', 'CNYA' ),
			( 30, 'CNYB', 'CNYB' )

	CREATE TABLE #tmpCommRate (
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wRollTypeCode VARCHAR(10),
		--wPlayType VARCHAR(5),
		--wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wAgentCodeIn VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wCommRate NUMERIC(18, 6),
		wDrinkRate NUMERIC(18, 6)
	)

	CREATE TABLE #tmpTelebetTranLst (
		wCompNo				INT,
		wCompCName			NVARCHAR(40),
		wCageCodeIn			VARCHAR(14),
		wLocationGrp		VARCHAR(15),
		wDate				DATE,
		wSessionID			BIGINT,
		wYearMth			VARCHAR(6),
		wAgentCodeIn		VARCHAR(14),
		wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		wRolling			NUMERIC(18, 4),
		wTelebetTranRid		BIGINT,
		wBPlayRefNo			VARCHAR(15),
		wCommRate_BPlay		NUMERIC(9, 6),
		wCommRatio_C		NUMERIC(9, 6),
		wCommRatio_S		NUMERIC(9, 6),
		wCommRatio_I		NUMERIC(9, 6),
		wCommRatio_CI		NUMERIC(9, 6),
		wCommRatio_MI		NUMERIC(9, 6),
		wCommRate_C			NUMERIC(9, 6),
		wCommRate_S			NUMERIC(9, 6),
		wCommRate_I			NUMERIC(9, 6),
		wCommRate_CI		NUMERIC(9, 6),
		wCommRate_MI		NUMERIC(9, 6),
		wRatio				NUMERIC(18, 6),
		wComm				NUMERIC(18, 6)
	)

	DECLARE @sXMLStr NVARCHAR(MAX)

	-- 舊Flow 自己收 Start
	;WITH cteAllTelebetTranInfo_EasyBet AS (
		SELECT RowID, wCompNo, wCageCodeIn, wYearMth, wRolling, wCapital, wCapital_C, wCapital_CI, wCapital_I, wCapital_MI, 
		wCapital_S, wSessionID, wType
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wYearMth, wRolling, wCapital, wCapital_C, wCapital_CI, wCapital_I, wCapital_MI, 
		wCapital_S, wSessionID, wType 
		FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
	),  cteAllTelebetTranDtl AS (
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wTelebetTranRid, wBPlayRefNo, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	), cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wAgentCodeIn, wChipCode, wCurrCode, wDate FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wAgentCodeIn, wChipCode, wCurrCode, wDate FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
	), cteTelebetTranLst AS (
		SELECT 
			ettieb.wCompNo, 
			ettieb.wCageCodeIn,
			mc.wLocationGrp, 
			ett.wDate, 
			ett.wSessionID, 
			ettieb.wYearMth,
			ett.wAgentCodeIn,
			ett.wChipCode,
			ett.wCurrCode,
			ettieb.wRolling,
			ett.RowID AS wTelebetTranRid,
			ettieb.wCapital_C / case when ettieb.wCapital != 0 then ettieb.wCapital else 1000 end AS wCommRatio_C,
			ettieb.wCapital_S / case when ettieb.wCapital != 0 then ettieb.wCapital else 1000 end AS wCommRatio_S,
			ettieb.wCapital_I / case when ettieb.wCapital != 0 then ettieb.wCapital else 1000 end AS wCommRatio_I,
			ettieb.wCapital_CI / case when ettieb.wCapital != 0 then ettieb.wCapital else 1000 end AS wCommRatio_CI,
			ettieb.wCapital_MI / case when ettieb.wCapital != 0 then ettieb.wCapital else 1000 end AS wCommRatio_MI
		FROM cteAllTelebetTranInfo_EasyBet ettieb
		INNER JOIN cteAllTelebetTran ett
			ON ett.wSessionID = ettieb.wSessionID
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ettieb.wCompNo
		WHERE 
			ettieb.wYearMth = @pYearMth
			AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND ettieb.wType = 'MTH_END_SETTLE'
	),
	cteFundInLst AS (
		SELECT 
			DISTINCT
			ettd.wTelebetTranRid, 
			ettd.wBPlayRefNo
		FROM cteAllTelebetTranDtl ettd
		INNER JOIN cteTelebetTranLst ttl
			ON ttl.wTelebetTranRid = ettd.wTelebetTranRid
		WHERE ettd.wType = 'FUND_IN'
	),
	cteBPlayLst AS (
		SELECT 
			ebpt.wRefNo, 
			SUM(ebptd.wRolling) AS wRolling, 
			SUM(ebpta.wRatio) AS wRatio,
			MAX(ebpta.wCommRate) AS wCommRate
		FROM dbo.eBPlayTran ebpt
		INNER JOIN dbo.eBPlayTranDtl ebptd
			ON ebptd.wBPlayTranRID = ebpt.RowID
		INNER JOIN dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = ebpt.RowID
		INNER JOIN dbo.eBPlayTranSettle bps
			ON bps.wRefNo = ebpt.wRefNo
		INNER JOIN cteFundInLst
			ON cteFundInLst.wBPlayRefNo = ebpt.wRefNo
		WHERE 
			bps.wRollTranYearMth = @pYearMth
			AND bps.wType = 'MTHCOMM_EB'
			AND isnull(bps.wSettleInstantTranNo,'') = ''
		GROUP BY
			ebpt.wRefNo
	)
	INSERT INTO #tmpTelebetTranLst
			( wCompNo, wCageCodeIn, wLocationGrp, wDate, wSessionID, wYearMth, wAgentCodeIn, wChipCode, wCurrCode, wRolling,
				wTelebetTranRid, wBPlayRefNo, wCommRate_BPlay, wCommRatio_C, wCommRatio_S, wCommRatio_I, wCommRatio_CI,
				wCommRatio_MI, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wRatio, wComm )
		
	SELECT 
		c.wCompNo, 
		c.wCageCodeIn,
		c.wLocationGrp, 
		c.wDate, 
		c.wSessionID, 
		c.wYearMth, 
		c.wAgentCodeIn,
		ISNULL(sccel.wFinalChipCode, c.wChipCode) AS wChipCode, 
		c.wCurrCode,
		CASE WHEN f.wBPlayRefNo != '' THEN ISNULL(cbl.wRolling, 0) ELSE c.wRolling END AS wRolling, 
		c.wTelebetTranRid, 
		f.wBPlayRefNo,
		ISNULL(cbl.wCommRate, 0) AS wCommRate_BPlay,
		CAST(wCommRatio_C AS NUMERIC(9, 6)),
		CAST(wCommRatio_S AS NUMERIC(9, 6)),
		CAST(wCommRatio_I AS NUMERIC(9, 6)),
		CAST(wCommRatio_CI AS NUMERIC(9, 6)),
		CAST(wCommRatio_MI AS NUMERIC(9, 6)),
		0,
		0,
		0,
		0,
		0,
		ISNULL(cbl.wRatio, 0) AS wRatio,
		0
	FROM cteTelebetTranLst c
	left JOIN cteFundInLst f
		ON f.wTelebetTranRid = c.wTelebetTranRid
		LEFT JOIN @sChipCodeExchangeList sccel
			ON sccel.wChipCode = c.wChipCode
				AND sccel.wCompNo = c.wCompNo
	LEFT JOIN cteBPlayLst cbl
		ON cbl.wRefNo = f.wBPlayRefNo
	-- 舊Flow 自己收 End


	-- 新Flow 自己收 Start
	INSERT INTO #tmpTelebetTranLst
			( wCompNo, wCageCodeIn, wLocationGrp, wDate, wSessionID, wYearMth, wAgentCodeIn, wChipCode, wCurrCode, wRolling,
				wTelebetTranRid, wBPlayRefNo, wCommRate_BPlay, wCommRatio_C, wCommRatio_S, wCommRatio_I, wCommRatio_CI,
				wCommRatio_MI, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wRatio, wComm )
	SELECT 
		e.wCompNo, 
		e.wCageCodeIn, 
		e.wSessionID, 
		ett.wDate,
		e.wSessionID,
		e.wYearMth, 
		e.wAgentCodeIn, 
		ett.wChipCode,
		e.wSettleCurrCode, 
		e.wRollingAmt,
		ett.RowID,
		'',
		e.wCommRate * 10000,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		ett.wRatio,
		0
	FROM eTelebetTranSettle e
	INNER JOIN dbo.eTelebetTran ett
		ON ett.wSessionID = e.wSessionID
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = e.wCompNo
	WHERE 
		e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @pYearMth
		AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(e.wSettleInstantTranNo, '') = ''
	-- 新Flow 自己收 End

	-- 舊Flow即出自己俾的 Start
	;WITH cteeBPlayTranAgent AS (
		SELECT 
			ebpt.wRefNo,
			SUM(wRatio) AS wRatio
		FROM dbo.eBPlayTranAgent ebpta
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.RowID = ebpta.wBPlayTranRID
		GROUP BY
			ebpt.wRefNo
	)
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, ebptd.wAgentCodeIn, bps.wRefNo, ett.wSessionID, bps.wCommRate*100 AS wCommRate, 
		bps.wSettleCommission, bps.wSettleInstantTranNo, ett.RowID AS wTelebetTranRid, bps.wDate, ebpta.wRatio
	INTO #sBPlayLst
	FROM eBPlayTranSettle bps WITH (NOLOCK)
	INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN cteeBPlayTranAgent ebpta
		ON ebpta.wRefNo = bps.wRefNo
	INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)
		ON ettd.wBPlayRefNo = bps.wRefNo
	INNER JOIN dbo.eTelebetTran ett WITH (NOLOCK)
		ON ettd.wTelebetTranRid = ett.RowID
	Where bps.wRollTranYearMth = @pYearMth
		And isnull(bps.wSettleInstantTranNo,'') <> ''
		AND bps.wType = 'MTHCOMM_EB'		
		And isnull(ebptd.wCapitalType,'') In ('C','CM')	
		AND bps.wSettleCommission > 0

	;WITH cteIntNo AS (
		SELECT DISTINCT sbpl.wSettleInstantTranNo, sbpl.wCompNo FROM #sBPlayLst sbpl 	
	)	
	SELECT 
		ert.wTelbSessionID, ertd.wAgentCodeIn, ertd.wCompNo, ert.wCageCodeIn, ert.wChipCode, ert.wCurrCode, ertdr.wRollTypeCode, ertdr.wRollRatio AS wRolling, ertd.wSettleInstantTranNo, 
		ertd.wYear+ertd.wMonth AS wYearMth
	INTO #sRollLst
	FROM cteIntNo cb
	INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
		ON cb.wSettleInstantTranNo = ertd.wSettleInstantTranNo
		AND ertd.wCompNo = cb.wCompNo
	INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertdr WITH (NOLOCK)
		ON ertdr.wReferRID = ertd.RowID
	WHERE 
		ertd.wYear + ertd.wMonth = @pYearMth
		AND ertdr.wRollRatio <> 0
		AND ertd.wRemark LIKE N'%好E投%'

	;WITH cteRolling AS (
		SELECT srl.*, sbpl.wCommRate, sbpl.wSettleCommission, sbpl.wDate, sbpl.wTelebetTranRid, sbpl.wRefNo, srl.wTelbSessionID AS wSessionID_Org, sbpl.wRatio 
		FROM #sRollLst srl
		INNER JOIN #sBPlayLst sbpl
			ON sbpl.wCompNo = srl.wCompNo
			AND sbpl.wSettleInstantTranNo = srl.wSettleInstantTranNo
			AND sbpl.wSessionID = srl.wTelbSessionID
	),
	cteInstantRolling AS (
		SELECT 
			ert.*, cr.wCommRate, cr.wSettleCommission, cr.wDate, cr.wTelebetTranRid, cr.wRefNo, cr.wSessionID_Org, cr.wRatio
		FROM #sRollLst ert
		INNER JOIN cteRolling cr 
			ON cr.wSettleInstantTranNo = ert.wSettleInstantTranNo
			AND cr.wCompNo = ert.wCompNo
		WHERE 
			ert.wRolling * -1 = cr.wRolling
			AND ert.wTelbSessionID = 9999999999
	)
	INSERT INTO #tmpTelebetTranLst
			( wCompNo, wCageCodeIn, wLocationGrp, wDate, wSessionID, wYearMth, wAgentCodeIn, wChipCode, wCurrCode, wRolling,
				wTelebetTranRid, wBPlayRefNo, wCommRate_BPlay, wCommRatio_C, wCommRatio_S, wCommRatio_I, wCommRatio_CI,
				wCommRatio_MI, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wRatio, wComm )
	SELECT 
			cr.wCompNo, 
			cr.wCageCodeIn, 
			mc.wLocationGrp,
			cr.wDate,
			cr.wSessionID_Org,
			cr.wYearMth,
			cr.wAgentCodeIn, 
			cr.wChipCode, 
			cr.wCurrCode, 
			cr.wRolling, 
			cr.wTelebetTranRid,
			cr.wRefNo,
			cr.wCommRate,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			0,
			cr.wRatio,
			0
	FROM cteInstantRolling cr
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = cr.wCompNo
	WHERE
		cr.wAgentCodeIn = @pAgentCodeIn	
	-- 舊Flow即出自己俾的 End

	-- 新Flow即出自己俾的 Start
	;WITH cteAllTelebetTran AS (
		SELECT RowID, wSessionID, wAgentCodeIn, wChipCode, wCurrCode, wDate, ett.wRatio FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wSessionID, wAgentCodeIn, wChipCode, wCurrCode, wDate, vtt.wRatio FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
	), 
	cteTeb AS (
		SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission, e.wSettleInstantTranNo, ct.RowID AS wTelebetTranRid, ct.wRatio
		FROM dbo.eTelebetTranSettle e
		INNER JOIN cteAllTelebetTran ct
			ON ct.wSessionID = e.wSessionID
		WHERE 
			e.wYearMth = @pYearMth
			AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
			AND ISNULL(e.wSettleInstantTranNo, '') <> ''
			AND e.wRollTypeCode IN ('C', 'MI')
			AND e.wSettleCommission <> 0
		UNION ALL
		SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission, e.wSettleInstantTranNo, ct.RowID AS wTelebetTranRid, ct.wRatio
		FROM arch.vwTelebetTranSettle e
		INNER JOIN cteAllTelebetTran ct
			ON ct.wSessionID = e.wSessionID
		WHERE 
			e.wYearMth = @pYearMth
			AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
			AND ISNULL(e.wSettleInstantTranNo, '') <> ''
			AND e.wRollTypeCode IN ('C', 'MI')
			AND e.wSettleCommission <> 0
	),
	cteAllRollTran AS (
		SELECT ert.wCompNo, ert.wTranNo, ert.wDate, ert.wChipCode, ert.wCurrCode, ert.wTelbSessionID, cb.wRatio
		FROM dbo.eRollTran ert
		INNER JOIN cteTeb cb
			ON cb.wSessionID = ert.wTelbSessionID
			AND ert.wCompNo = cb.wCompNo
		UNION ALL
		SELECT ert.wCompNo, ert.wTranNo, ert.wDate, ert.wChipCode, ert.wCurrCode, ert.wTelbSessionID, cb.wRatio
		FROM arch.vwRollTran ert
		INNER JOIN cteTeb cb
			ON @sUseArcheRollTran = 'Y'
			AND cb.wSessionID = ert.wTelbSessionID
			AND ert.wCompNo = cb.wCompNo
	),
	cteAllRollTranDtl AS (
		SELECT ertd.wAgentCodeIn, ertd.wSettleInstantTranNo
		FROM dbo.eRollTranDtl ertd
		INNER JOIN cteAllRollTran rt
			ON rt.wTranNo = ertd.wTranNo
	),
	cteRolling AS (
		SELECT 
			ertd.wAgentCodeIn, 
			cb.wCompNo, 
			cb.wCageCodeIn, 
			ert.wDate, 
			cb.wSessionID, 
			cb.wYearMth, 
			ertdr.wRollTypeCode, 
			SUM(ertdr.wRollRatio) AS wRolling, 
			cb.wCommRate,
			ert.wChipCode,
			ert.wCurrCode, 
			cb.wTelebetTranRid,
			SUM(cb.wSettleCommission) AS wSettleCommission,
			cb.wRatio
		FROM cteTeb cb
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON cb.wSessionID = ert.wTelbSessionID
			AND ert.wCompNo = cb.wCompNo
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON ertd.wTranNo = ert.wTranNo
			AND ertd.wSettleInstantTranNo = cb.wSettleInstantTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE 
			ertd.wYear + ertd.wMonth = @pYearMth
			AND ertd.wAgentCodeIn <> cb.wAgentCodeIn
			AND ertdr.wRollRatio <> 0
		GROUP BY
			ertd.wAgentCodeIn, 
			cb.wCompNo, 
			cb.wCageCodeIn, 
			ert.wDate, 
			cb.wSessionID, 
			cb.wYearMth, 
			ertdr.wRollTypeCode, 			
			cb.wCommRate,
			ert.wChipCode,
			ert.wCurrCode, 
			cb.wTelebetTranRid,
			cb.wRatio
	)
	INSERT INTO #tmpTelebetTranLst
			( wCompNo, wCageCodeIn, wLocationGrp, wDate, wSessionID, wYearMth, wAgentCodeIn, wChipCode, wCurrCode, wRolling,
				wTelebetTranRid, wBPlayRefNo, wCommRate_BPlay, wCommRatio_C, wCommRatio_S, wCommRatio_I, wCommRatio_CI,
				wCommRatio_MI, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI, wCommRate_MI, wRatio, wComm )
	SELECT 
		cr.wCompNo, 
		cr.wCageCodeIn,
		mc.wLocationGrp,
		cr.wDate,
		cr.wSessionID,
		cr.wYearMth,
		cr.wAgentCodeIn, 
		cr.wChipCode,
		cr.wCurrCode,		
		cr.wRolling, 
		cr.wTelebetTranRid,
		'',
		cr.wCommRate * 10000,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		0,
		cr.wRatio,
		0
	FROM cteRolling cr
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = cr.wCompNo
	WHERE 
		cr.wAgentCodeIn = @pAgentCodeIn
	-- 新Flow即出自己俾的 End


	SET @sXMLStr = ''   						
	SELECT @sXMLStr = (
		SELECT 
			DISTINCT
			tl.wAgentCodeIn 
		FROM #tmpTelebetTranLst tl
	FOR XML RAW('Record'), ROOT('DataSet'))

	IF (@sXMLStr IS NOT NULL) BEGIN
		INSERT INTO #tmpCommRate
		EXEC [spq].[GetCommRate_AgentLst] 
			@pCompNo = 0, -- int
			@pCageCodeIn = '', -- varchar(14)
			@pYearMth = @pYearMth, -- varchar(6)
			@pAgentLst_XML = @sXMLStr, -- xml
			@pIsDnAgentCodeIn = 'Y', -- varchar(1)
			@pLocationGrp = '', -- varchar(15)
			@pGetAll = 'Y', -- varchar(1)
			@pShowConfirmed = 'Y' -- varchar(1)
	END 

	;WITH cteCommRate AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			--wPlayType, 
			--wChipCode, 
			wCurrCode, 
			wAgentCodeIn, 
			SUM(CASE WHEN wRollTypeCode = 'C' THEN ISNULL(wCommRate, 0) ELSE 0 END) AS wCommRate_C,
			SUM(CASE WHEN wRollTypeCode = 'C' THEN ISNULL(wDrinkRate, 0) ELSE 0 END) AS wDrinkRate_C,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN ISNULL(wCommRate, 0) ELSE 0 END) AS wCommRate_S,
			SUM(CASE WHEN wRollTypeCode = 'S' THEN ISNULL(wDrinkRate, 0) ELSE 0 END) AS wDrinkRate_S,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN ISNULL(wCommRate, 0) ELSE 0 END) AS wCommRate_I,
			SUM(CASE WHEN wRollTypeCode = 'I' THEN ISNULL(wDrinkRate, 0) ELSE 0 END) AS wDrinkRate_I,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN ISNULL(wCommRate, 0) ELSE 0 END) AS wCommRate_CI,
			SUM(CASE WHEN wRollTypeCode = 'CI' THEN ISNULL(wDrinkRate, 0) ELSE 0 END) AS wDrinkRate_CI,
			SUM(CASE WHEN wRollTypeCode = 'MI' THEN ISNULL(wCommRate, 0) ELSE 0 END) AS wCommRate_MI,
			SUM(CASE WHEN wRollTypeCode = 'MI' THEN ISNULL(wDrinkRate, 0) ELSE 0 END) AS wDrinkRate_MI		 
		FROM #tmpCommRate
		GROUP BY
			wCompNo, 
			wCageCodeIn, 
			--wPlayType, 
			--wChipCode, 
			wCurrCode, 
			wAgentCodeIn
	)
	SELECT 
		tl.wCompNo, 
		'' AS wCompCName,
		tl.wCageCodeIn,
		tl.wLocationGrp, 
		mlu.wTitle AS wLocationGrpCName,
		tl.wDate, 
		tl.wSessionID, 
		tl.wYearMth, 
		tl.wAgentCodeIn, 
		tl.wChipCode, 
		tl.wCurrCode,
		tl.wRolling, 
		tl.wTelebetTranRid, 
		tl.wBPlayRefNo, 
		tl.wCommRate_BPlay, 
		tl.wCommRatio_C, 
		tl.wCommRatio_S,
		tl.wCommRatio_I, 
		tl.wCommRatio_CI, 
		tl.wCommRatio_MI, 
		cr.wCommRate_C, 
		cr.wCommRate_S, 
		cr.wCommRate_I,
		cr.wCommRate_CI, 
		cr.wCommRate_MI, 
		tl.wRatio,
		--CASE WHEN tl.wBPlayRefNo != '' THEN 
					(tl.wCommRate_BPlay * tl.wRolling) /10000
				--ELSE 
				--	tl.wRolling * cr.wCommRate_C * tl.wCommRatio_C +
				--	tl.wRolling * cr.wCommRate_S * tl.wCommRatio_S +
				--	tl.wRolling * cr.wCommRate_I * tl.wCommRatio_I +
				--	tl.wRolling * cr.wCommRate_CI * tl.wCommRatio_CI +
				--	tl.wRolling * cr.wCommRate_MI * tl.wCommRatio_MI
				--END 
				AS wComm
	FROM #tmpTelebetTranLst tl
	LEFT join cteCommRate cr
		ON cr.wAgentCodeIn = tl.wAgentCodeIn
		--AND cr.wChipCode = tl.wChipCode
		AND cr.wCurrCode = tl.wCurrCode
		AND cr.wCompNo = tl.wCompNo
		AND cr.wCageCodeIn = tl.wCageCodeIn
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = tl.wCompNo
	LEFT JOIN dbo.mLookUp mlu with (nolock)
		ON mlu.wType = 'COUNTRY'
			AND mc.wLocation = mlu.wCode
	--WHERE
	--	(tl.wLocationGrp IN ('philip01', 'philip02', 'viet01', 'camb01')
	--	AND cr.wPlayType = 'TEL')
	--	OR ISNULL(cr.wPlayType, '') = ''
	


	IF OBJECT_ID('tempdb..#sBPlayLst') IS NOT NULL
		DROP TABLE #sBPlayLst

	IF OBJECT_ID('tempdb..#sRollLst') IS NOT NULL
		DROP TABLE #sRollLst

	IF object_id('tempdb..#tmpCommRate') IS NOT NULL
		DROP TABLE #tmpCommRate

	IF object_id('tempdb..#tmpTelebetTranLst') IS NOT NULL
		DROP TABLE #tmpTelebetTranLst
END

GO
