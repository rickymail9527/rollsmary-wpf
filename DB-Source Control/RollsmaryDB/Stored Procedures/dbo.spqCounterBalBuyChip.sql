SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqCounterBalBuyChip]
(
@pType			VARCHAR(10),
@pRowID			BIGINT,
@pTranNo		VARCHAR(14),		
@pCompNo		INT,
@pCageCodeIn	VARCHAR(14),
@pAmount		NUMERIC(18,4),
@pUpdBy			BIGINT
)AS
BEGIN
	DECLARE @sRowID BIGINT
	DECLARE @sSyncQ_Filter		NVARCHAR(MAX)
	DECLARE @sSyncQ_LastUpdDt	DATETIME
	DECLARE @sPeriodCodeIn		VARCHAR(14)
	

	
	Declare @sYearMth	VARCHAR(6)
	DECLARE @sFxRate	NUMERIC(12,6)
	DECLARE @sDate		DATE
	DECLARE @sCurrCode	VARCHAR(3)
	
	SET @sDate = convert(date , GETDATE())	-- fix bug sometime the parameter of pdate include time
	SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo=@pCompNo
	SELECT @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND @sDate BETWEEN wStartDate AND wEndDate
	
	SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)

	IF @pType = 'ADD'
	BEGIN
		SET @sPeriodCodeIn = (SELECT wPeriodCodeIn FROM eCounterBal WHERE wTranNo =@pTranNo)
		EXEC [spaGetRowID] @pCompNo,'eCounterBalDtl',0,@sRowID OUTPUT
		
		SET @pAmount = @pAmount
			-- Add SyncQ, not in used anymore
		--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
		--	+ ' RowID=' + CONVERT(NVARCHAR,@sRowID) 
		--SET @sSyncQ_LastUpdDt = getdate();
		--EXEC spaInsertSyncQ @pCompNo, 'eCounterBalDtl', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
		
		INSERT INTO eCounterBalDtl( [RowID],[wCompNo],[wCageCodeIn],[wTranNo],[wCurDateTime],[wItemCode]
						,[wChipCode],[wAmount],[wUpdBy],[wUpdDt],wPeriodCodeIn,wCurrCode,wFxRate)
		SELECT @sRowID,@pCompNo,@pCageCodeIn,@pTranNo,GETDATE(),'BUYCHIP','BUYCHIP',@pAmount,@pUpdBy,GETDATE(),@sPeriodCodeIn,@sCurrCode,@sFxRate
	END 
	ELSE IF @pType = 'DEL'
	BEGIN
		DELETE FROM eCounterBalDtl WHERE RowID=@pRowID AND wCompNo=@pCompNo 
	END
	SELECT [RowID],[wCompNo],[wCageCodeIn],[wTranNo],[wCurDateTime],[wItemCode]
					,[wChipCode],[wAmount],[wUpdBy],[wUpdDt] FROM eCounterBalDtl 
					WHERE  wCompNo =@pCompNo AND wItemCode = 'BUYCHIP' AND wCageCodeIn = @pCageCodeIn AND wTranNo = @pTranNo 
END





GO
