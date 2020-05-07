SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetExpenseList]
(
  @pLevel int=0,
  @pType varchar(20) = 'TYPE',
  @pCompNo int
)
AS
BEGIN
	SELECT wCompNo,wCageCodeIn,wExpTypeCode,wCName,wEName 
	FROM mExpense 
	WHERE wLevel = @pLevel AND wType = @pType AND wCompNo = @pCompNo AND wStatus = 'A'

END



GO
