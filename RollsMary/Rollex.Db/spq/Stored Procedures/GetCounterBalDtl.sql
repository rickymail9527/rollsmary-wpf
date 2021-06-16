CREATE PROCEDURE [spq].[GetCounterBalDtl]
	@pTranNo	AS VARCHAR(14),
	@pItemCode	AS VARCHAR(15),
	@pChipCode  AS VARCHAR(10)
AS
    SET NOCOUNT ON;

	SET @pTranNo = ISNULL(@pTranNo,'');
	SET @pItemCode = ISNULL(@pItemCode,'');
	SET @pChipCode = ISNULL(@pChipCode,'');

	SELECT RowID
		  ,wCompNo
		  ,wCageCodeIn
		  ,wTranNo
		  ,wCurDateTime
		  ,wItemCode
		  ,wChipCode
		  ,wAmount
		  ,wUpdBy
		  ,wUpdDt
		  ,wPeriodCodeIn
		  ,wRemark
		  ,wCurrCode
		  ,wFxRate
	  FROM [dbo].[eCounterBalDtl] 
	  WHERE --(wTranNo = @pTranNo OR @pTranNo='') AND 
			(wTranNo = @pTranNo) AND 
			(wItemCode = @pItemCode OR @pItemCode='')  AND
			(wChipCode = @pChipCode OR @pChipCode='')
	 ORDER BY wCurDateTime DESC;