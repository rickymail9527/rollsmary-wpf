SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTableHis_ByRowID]
(
/*
	版面: 營運單記錄版面 ->  报数 Get ByRowID
	exec [spq].[GetOperateTableHis_ByRowID] 100000002
*/
	@pRowID  BIGINT
)
AS
BEGIN
	SELECT	[RowID]
      ,[wOperateTranRID]
      ,[wCurDateTime]
      ,[wTableName]
      ,[wTableLimit]
      ,[wTableAmt]
      ,[wWinLoss]
      ,[wRolling]
	  ,[wStatus]
      ,[wUpdBy]
      ,[wUpdDt]
	  ,	-- 因為分DB,  wFollowByCName要從RollsMary取得，即SELECT wCName FROM RollsMary.dbo.mUsr WHERE RowID = wUpdBy
			-- RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
	  CAST(NULL AS NVARCHAR) AS wUpdByCName
	FROM dbo.eOperateTableHis AS oth
	WHERE	 oth.RowID = @pRowID;

END
GO
