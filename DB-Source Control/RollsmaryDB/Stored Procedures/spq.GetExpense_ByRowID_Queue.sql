SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetExpense_ByRowID_Queue]
(
	/*Get所有Field，等於Select * from mExpense where RowID = @pRowID
	   For sync to Cali	*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼  mExpense _expense = pDb.mExpenses.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();*/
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
	WHERE RowID = @pRowID;
END
GO
