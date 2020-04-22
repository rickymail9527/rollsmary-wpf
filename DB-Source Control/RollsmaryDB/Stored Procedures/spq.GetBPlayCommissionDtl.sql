SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBPlayCommissionDtl] (
	/*
		exec spq.GetBPlayCommissionDtl '201506', '1000010180', 'Y'
		exec spq.GetBPlayCommissionDtl '201506', '1000031235', 'N'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRun varchar(1)
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1),
			@sUseArcheTelebetTranInfo_EasyBet VARCHAR(1),
			@sUseArcheTelebetTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;

	SET @sTable = 'eTelebetTranInfo_EasyBet';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTranInfo_EasyBet OUTPUT;
						
	SET @sTable = 'eTelebetTran';	
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheTelebetTran OUTPUT;
																								 	
	DECLARE @cnt int

	DECLARE @rtn TABLE (
		RowID bigint,
		wCompNo int,
		wCompCName nvarchar(30),
		wCageCodeIn varchar(14),
		wCageCName nvarchar(30),
		wLocation varchar(30),
		wLocationGrp varchar(30),
		wLocationGrpCName nvarchar(50),
		wSettleDateTime datetime2(7),
		wRefNo varchar(20),
		wRolling numeric(18, 4),
		wRatio numeric(18, 4),
		wShareRatio numeric(18, 4),
		wCommRate numeric(18, 4),
		wSettleCurrCode nvarchar(30),
		wSettleCurrCName nvarchar(50),
		wSettleCommission numeric(18, 4)
	)

	IF (@pTryRun = 'Y')
	BEGIN
		;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		)
		SELECT @cnt = COUNT(1)
		FROM cteAllSettleTranDtl_TryRun estd with (nolock)
		WHERE estd.wYearMth = @pYearMth
		AND estd.wAgentCodeIn = @pAgentCodeIn
		AND estd.wShowType = 'B'
	END
	ELSE
	BEGIN
		;WITH cteAllSettleTranDtl AS (
			SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wYearMth, wAgentCodeIn, wShowType FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		)
		SELECT @cnt = COUNT(1)
		FROM cteAllSettleTranDtl estd with (nolock)
		WHERE estd.wYearMth = @pYearMth
		AND estd.wAgentCodeIn = @pAgentCodeIn
		AND estd.wShowType = 'B'
	END

	IF (@cnt > 0)
	BEGIN
		;WITH cteAllTelebetTranInfo_EasyBet AS (
			SELECT RowID, wSessionID, wYearMth FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wYearMth FROM arch.vwTelebetTranInfo_EasyBet AS vttieb WITH (nolock) WHERE @sUseArcheTelebetTranInfo_EasyBet = 'Y'
		), cteAllTelebetTranDtl AS (
			SELECT RowID, wBPlayRefNo, wTelebetTranRid FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
			UNION ALL
			SELECT RowID, wBPlayRefNo, wTelebetTranRid FROM arch.vwTelebetTranDtl AS vttd WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
		), cteAllTelebetTran AS (
			SELECT RowID, wSessionID, wAgentCodeIn FROM dbo.eTelebetTran AS ett WITH (nolock)
			UNION ALL
			SELECT RowID, wSessionID, wAgentCodeIn FROM arch.vwTelebetTran AS vtt WITH (nolock) WHERE @sUseArcheTelebetTran = 'Y'
		), cteEasyBet AS (
			SELECT 
				DISTINCT ettd.wBPlayRefNo 
			FROM cteAllTelebetTranInfo_EasyBet ettieb
			INNER JOIN cteAllTelebetTran ett
				ON ett.wSessionID = ettieb.wSessionID
			INNER JOIN cteAllTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE 
				ettieb.wYearMth = @pYearMth
				AND ett.wAgentCodeIn = @pAgentCodeIn
		)
		INSERT INTO @rtn(
			RowID,
			wCompNo,
			wCompCName,
			wCageCodeIn,
			wCageCName,
			wLocation,
			wLocationGrp,
			wLocationGrpCName,
			wSettleDateTime,
			wRefNo,
			wRolling,
			wRatio,
			wShareRatio,
			wCommRate,
			wSettleCurrCode,
			wSettleCurrCName,
			wSettleCommission
		)
		SELECT ROW_NUMBER() OVER (
				ORDER BY ebts.wRefNo
				) AS RowID,
			ebt.wCompNo,
			mc.wCName AS wCompCName,
			ebt.wCageCodeIn,
			cg.wCName AS wCageCName,
			mc.wLocation,
			mc.wLocationGrp,
			mlu.wTitle AS wLocationGrpCName,
			ebts.wSettleDateTime,
			ebts.wRefNo,
			ebt.wRolling,
			ebta.wRatio,
			ebta.wShareRatio,
			ebts.wCommRate,
			ebts.wSettleCurrCode,
			mc2.wCName AS wSettleCurrCName, 
			ebts.wSettleCommission
		FROM eBPlayTranSettle ebts with (nolock)
		INNER JOIN dbo.eBPlayTran ebt with (nolock)
			ON ebts.wBPlayTranRID = ebt.RowID
		INNER JOIN dbo.eBPlayTranAgent ebta with (nolock)
			ON ebta.wBPlayTranRID = ebts.wBPlayTranRID
				AND ebts.wBPlayAgentCodeIn = ebta.wAgentCodeIn
		INNER JOIN dbo.mCompany mc with (nolock)
			ON mc.wCompNo = ebt.wCompNo
		INNER JOIN dbo.mCage cg with (nolock)
			ON cg.wCageCodeIn = ebt.wCageCodeIn
		LEFT JOIN dbo.mCurrency mc2 with (nolock)
			ON mc2.wCurrCode = ebts.wSettleCurrCode
		LEFT JOIN dbo.mLookUp mlu with (nolock)
			ON mlu.wType = 'COUNTRY'
				AND mc.wLocation = mlu.wCode
		LEFT JOIN cteEasyBet ceb
			ON ceb.wBPlayRefNo = ebts.wRefNo
		WHERE ebts.wType = 'MTHCOMM'
			AND ebt.wIsSecretPlay <> 'Y'
			AND ebts.wRollTranYearMth = @pYearMth
			AND ebts.wBPlayAgentCodeIn = @pAgentCodeIn
			AND ISNULL(ebts.wSettleInstantTranNo ,'') = ''
			AND ebts.wSettleCommission > 0
			AND ceb.wBPlayRefNo IS NULL
	END
		
	SELECT * FROM @rtn ORDER BY wLocationGrp, wCompNo, wCageCodeIn, wSettleCurrCode
END
GO
