SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetTableDtl_ByRowId]
	@pRowId bigint
AS
BEGIN
	SELECT 
	   [wType]
      ,[wRoomCName]
      ,[wTableCName]
      ,[RowID]
      ,[wCompNo]
      ,[wCustName]
      ,[wBookDateTime]
      ,[wTableCodeIn]
      ,[wStatus]
      ,[wRemark]
      ,[wCurrCode]
      ,[wFxRate]
      ,[wAgentCodeIn]
      ,[wAgentCode]
      ,[wAgentCName]
      ,[wAgentCode_Display]
      ,[wCurDateTime]
      ,[wUpdBy]
      ,[wUpdDt]
  FROM [dbo].[vwTableDtl] WHERE RowID = @pRowId OR @pRowId IS NULL;
END


GO
