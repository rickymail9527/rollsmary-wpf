SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCard_Queue]
	@pRowId	BIGINT
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT 
		[RowID]
      ,[wCompNo]
      ,[wAgentCodeIn]
      ,[wMainCardCodeIn]
      ,[wCardCodeIn]
      ,[wCardNo]
      ,[wCName_First]
      ,[wCName_Last]
      ,[wEName_First]
      ,[wEName_Last]
      ,[wBirthDay]
      ,[wIdNo]
      ,[wTelCountryCode]
      ,[wTelNo]
      ,[wShowIOU]
      ,[wShowIOU_DnLv]
      ,[wShowDeposit]
      ,[wShowDepositCard]
      ,[wShowRoll]
      ,[wShowRoll_DnLv]
      ,[wShowExp]
      ,[wShowComm]
      ,[wShowDrink]
      ,[wCardPass]
      ,[wCreditType]
      ,[wCreditAmt]
      ,[wRemark]
      ,[wType]
      ,[wStatus]
      ,[wExpireDate]
      ,[wUpdBy]
      ,[wUpdDt]
      ,[wIsReceive]
  FROM [dbo].[mAgentCard] WHERE RowID = @pRowId

  COMMIT;
END
GO
