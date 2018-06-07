SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateCurrencyRec]
(
	/*
		exec util.spzCreateCurrencyRec 10, 'RMB', '人民幣', 'RMB', 0, 0.829, '201302', 'HKD', 'Y'
		exec util.spzCreateCurrencyRec 10, 'RMB', '人民幣', 'RMB', 1.27, 0, '201302', 'HKD', 'Y'
		exec util.spzCreateCurrencyRec 10, 'RMB', '人民幣', 'RMB', 1.27, 0.810, '201302', 'HKD', 'Y'
		exec util.spzCreateCurrencyRec 10, 'RMB', '人民幣', 'RMB', 0, 0.807, '201211', 'HKD', 'N'
	*/
	@pCompNo int,
	@pCurrCode varchar(3),	
	@pCName nvarchar(20),
	@pEName nvarchar(20),
	@pFxRate numeric(12,6),
	@pFxRateDivide numeric(12,6),
	@pYearMth varchar(6),
	@pToCurrCode varchar(3),
	@pPreview varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON;
	Declare @sRID bigint, @sRecCount int, @sCageCodeIn varchar(14)
	Declare @sSysUsr bigint, @sPeriodCodeIn varchar(14)
	Set @sSysUsr = 1000000000;
	Select @sCageCodeIn = wCageCodeIn From mCage Where wCompNo = @pCompNo
	Select @sPeriodCodeIn = wPeriodCodeIn from mSettlePeriod Where wCompNo = @pCompNo And wYear+wMonth = @pYearMth
	--------------------------------------------------------------------------------------------------------------------------------
	IF (@pFxRate = 0) BEGIN
		SET @pFxRate = 1
		IF isnull(@pFxRateDivide, 0) > 0 BEGIN
			SET @pFxRate = Round(1/@pFxRateDivide,4)
		END
	END
	IF (@pFxRateDivide = 0) BEGIN
		SET @pFxRateDivide = 1
		IF isnull(@pFxRate, 0) > 0 BEGIN
			SET @pFxRateDivide = Round(1/@pFxRate,4)
		END
	END
	--------------------------------------------------------------------------------------------------------------------------------
	Select @pCompNo, @sCageCodeIn, @pCurrCode, @pCName, @pEName, @pFxRate, @pFxRateDivide, @pToCurrCode, @sSysUsr, GETDATE()
	Select @pCompNo, @sCageCodeIn, @pCurrCode, @sPeriodCodeIn, @pFxRate, @pFxRateDivide, @pToCurrCode, @sSysUsr, GETDATE()
	IF @pPreview = 'N'
	BEGIN
		--- Create mCurrency if not found
		IF (Select COUNT(*) from mCurrency Where wCurrCode=@pCurrCode) = 0
		BEGIN 
			EXEC spaGetRowID @pCompNo, 'mCurrency', 1, @rtn = @sRID output ;
			Insert into mCurrency (RowID, wCompNo, wCageCodeIn, wCurrCode, wCName, wEName, wUpdBy, wUpdDt)
				Select @sRID, @pCompNo, @sCageCodeIn, @pCurrCode, @pCName, @pEName, @sSysUsr, GETDATE()	
			---
			EXEC spaGetRowID @pCompNo, 'mCurrencyPeriod', 1, @rtn = @sRID output ;
			Insert into mCurrencyPeriod (RowID, wCompNo, wCageCodeIn, wCurrCode, wPeriodCodeIn, wYearMth, wFxRate, wFxRateDivide, wToCurrCode, wUpdBy, wUpdDt)
				Select @sRID, @pCompNo, @sCageCodeIn, @pCurrCode, '', '', @pFxRate, @pFxRateDivide, @pToCurrCode, @sSysUsr, GETDATE()	
		END
		--- Create mCurrency if not found
		IF (Select COUNT(*) from mCurrencyPeriod Where wCurrCode=@pCurrCode And wToCurrCode=@pToCurrCode And wYearMth=@pYearMth) = 0
		BEGIN 
			EXEC spaGetRowID @pCompNo, 'mCurrencyPeriod', 1, @rtn = @sRID output ;
			Insert into mCurrencyPeriod (RowID, wCompNo, wCageCodeIn, wCurrCode, wPeriodCodeIn, wYearMth, wFxRate, wFxRateDivide, wToCurrCode, wUpdBy, wUpdDt)
				Select @sRID, @pCompNo, @sCageCodeIn, @pCurrCode, '', @pYearMth, @pFxRate, @pFxRateDivide, @pToCurrCode, @sSysUsr, GETDATE()	
		END
		ELSE
		BEGIN
			Update mCurrencyPeriod Set wFxRate=@pFxRate, wUpdDt=GETDATE() 
				 Where wCurrCode=@pCurrCode And wYearMth=@pYearMth
		END
	END
	--------------------------------------------------------------------------------------------------------------------------------
END




GO
