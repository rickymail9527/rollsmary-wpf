SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPAPI_GetOperateTableHisList]
/*
版面：  營運單記錄版面 ->  报数
exec [apiGet].[OPAPI_GetOperateTableHisList] 20001
*/
(
	@pOperateTranRID	BIGINT
)
AS
BEGIN
	
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	SELECT  [RowID]
      ,[wOperateTranRID]
      ,[wCurDateTime]
      ,[wTableName]
      ,[wTableLimit]
      ,[wTableAmt]
      ,[wWinLoss]
      ,[wRolling]
      ,[wUpdBy]
      ,[wUpdDt]
	  ,[wStatus]
	  ,-- 因為分DB,  wFollowByCName要從RollsMary取得，即SELECT wCName FROM RollsMary.dbo.mUsr WHERE RowID = wUpdBy
			-- RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
	  CAST(NULL AS NVARCHAR) AS wUpdByCName
  FROM [dbo].[eOperateTableHis] AS oth
  WHERE oth.wOperateTranRID = @pOperateTranRID;
END
GO
