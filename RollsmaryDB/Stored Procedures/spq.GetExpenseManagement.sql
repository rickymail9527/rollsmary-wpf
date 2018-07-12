SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpenseManagement]
	@pCompNo int
AS
BEGIN
	SELECT [RowID]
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
  FROM [dbo].[mExpense] 
  WHERE wType <> 'EXP' AND wCompNo =  ISNULL(@pCompNo, wCompNo)
	AND ((wType = 'TYPE' AND wLevel = 0)
		OR (wType = 'TARGET' AND wLevel = 1)
		OR ((wType = 'EXPITEM' AND wLevel = 2) OR wExpCode = '*' OR wExpCode = '')
		OR ((wType = 'EXPITEM' AND wLevel = 3) OR wExpCode = '*' OR wExpCode = ''))
  ORDER BY wSortNo, wExpCode
	--this.ObjectContext.mExpense.Where(q => (q.wType == "TYPE" && q.wLevel == 0)
	 --                                                         || (q.wType == "TARGET" && q.wLevel == 1)
	 --                                                         || ((q.wType == "EXPITEM" && q.wLevel == 2) || q.wExpCode == "*" || q.wExpCode == "")
	 --                                                         || ((q.wType == "EXPITEM" && q.wLevel == 3) || q.wExpCode == "*" || q.wExpCode == ""));
END

GO
