SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterBalDtl]
	@pTranNo	AS VARCHAR(14),
	@pItemCode	AS VARCHAR(15),
	@pChipCode  AS VARCHAR(10)
	/*
	2019-10-08 9:27:11 OP#33237,櫃數表 買碼Popup Add週期&日期
	*/
AS
    SET NOCOUNT ON;

	SET @pTranNo = ISNULL(@pTranNo,'');
	SET @pItemCode = ISNULL(@pItemCode,'');
	SET @pChipCode = ISNULL(@pChipCode,'');

	With cteAllCounterBalDtl AS (
		SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn,
		wRemark, wFxRate
		FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wCurDateTime, wChipCode, wUpdBy, wUpdDt, wPeriodCodeIn,
		wRemark, wFxRate
		FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
	)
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
		  ,'' AS wYearMth
		  ,CONVERT(DATE, '') AS wDate
	  FROM cteAllCounterBalDtl
	  WHERE --(wTranNo = @pTranNo OR @pTranNo='') AND 
			(wTranNo = @pTranNo) AND 
			(wItemCode = @pItemCode OR @pItemCode='')  AND
			(wChipCode = @pChipCode OR @pChipCode='')
	 ORDER BY wCurDateTime DESC;

GO
