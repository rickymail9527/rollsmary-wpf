SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetTranInfo_Store] (
	@pCustomerRID BIGINT,
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pTelebetTranDtlRid BIGINT
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sChipCodeExchangeList TABLE (
		wLocationGrp VARCHAR(30),
		wChipCode varchar(10),
		wFinalChipCode VARCHAR(10)
	)
	INSERT INTO @sChipCodeExchangeList ( wLocationGrp , wChipCode , wFinalChipCode )
	VALUES  ( 'philip02', 'HKDCNYA', 'HKDCNYA' ),
			( 'philip02', 'HKDCNYB', 'HKDCNYB' ),
			( 'philip02', 'CNYA', 'HKDCNYA' ),
			( 'philip02', 'CNYB', 'HKDCNYB' ),
			( 'philip01', 'HKDCNYA', 'CNYA' ),
			( 'philip01', 'HKDCNYB', 'CNYB' ),
			( 'philip01', 'CNYA', 'CNYA' ),
			( 'philip01', 'CNYB', 'CNYB' )

	;WITH cteAllTelebetTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wCurrCode, wChipCode, wTotWinLoss, wSysStage, 
		wTelbTranVer, wRollTranRid, wSessionID, wUpdBy
		FROM dbo.eTelebetTran AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wCurrCode, wChipCode, wTotWinLoss, wSysStage, 
		wTelbTranVer, wRollTranRid, wSessionID, wUpdBy
		FROM arch.vwTelebetTran AS vtt WITH (nolock)
	), cteAllTelebetTranDtl AS (
		SELECT RowID, ettd.wCompNo, ettd.wCageCodeIn, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wSysStatus, wTelebetTranRid 
		FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wSysStatus, wTelebetTranRid  
		FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
	)
	SELECT ett.RowID,
		ett.wCompNo,
		ett.wCageCodeIn,
		ett.wAgentCodeIn,
		ma.wAgentCode_Old,
		mc.wTelbCustomerID AS wCustomerID,
		mc.wCustCName,
		ett.wCustomerRid,
		ettd.wType,
		ettd.wAmount,
		ettd.wAmount_C,
		ettd.wAmount_S,
		ettd.wAmount_I,
		ettd.wAmount_CI,
		ettd.wAmount_MI,
		ett.wCurrCode,
		sccel.wFinalChipCode AS wChipCode,
		ett.wTotWinLoss AS wWinLossAmt,
		ett.wSysStage,
		ettd.wSysStatus,
		ett.wTelbTranVer,
		ett.RowID AS wTelebetTranRid,
		ettd.RowID AS wTelebetTranDtlRid,
		ett.wRollTranRid,
		ett.wSessionID,
		ett.wUpdBy
	FROM cteAllTelebetTran ett
	LEFT JOIN cteAllTelebetTranDtl ettd
		ON ett.RowID = ettd.wTelebetTranRid
	LEFT JOIN dbo.mCustomer mc
		ON ett.wCustomerRid = mc.RowID
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ett.wAgentCodeIn
	LEFT JOIN dbo.mCompany mcy
		ON mcy.wCompNo = ettd.wCompNo
	LEFT JOIN @sChipCodeExchangeList sccel
		ON sccel.wChipCode = ett.wChipCode
		AND sccel.wLocationGrp = mcy.wLocationGrp
	WHERE ett.wCustomerRid = @pCustomerRID
		AND ett.wCompNo = @pCompNo
		AND ett.wCageCodeIn = @pCageCodeIn
		AND (
				ettd.RowID = @pTelebetTranDtlRid
				OR ISNULL(@pTelebetTranDtlRid, 0) = 0
				)

END
GO
