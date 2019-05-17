SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseByCode]
	@pExpCode	VARCHAR(30)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT TOP 1 [RowID]
      ,[wCompNo]
      ,[wCageCodeIn]
      ,[wExpTypeCode]
      ,[wExpTargetCode]
      ,[wExpCode]
      ,[wExpSubCode1]
      ,[wExpParentCode]
      ,[wCName]
      ,[wEName]
      ,[wPrice]
      ,[wDeductType]
      ,[wStatus]
      ,[wTerminateDate]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wSortNo]
      ,[wPrtGrp]
      ,[wLevel]
      ,[wType]
      ,[wCurrCode]
      ,[wFxRate]
  FROM [RollsMary].[dbo].[mExpense] AS me
  WHERE me.wExpTypeCode = @pExpCode
END
GO
