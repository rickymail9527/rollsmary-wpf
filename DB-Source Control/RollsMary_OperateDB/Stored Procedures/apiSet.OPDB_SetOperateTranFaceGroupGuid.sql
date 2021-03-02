SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[OPDB_SetOperateTranFaceGroupGuid](
/*
    版面： WebAPI.OpAPI ->Call WebApiInfo->Call RollsMary.WebAPI.OPDB->Call WebApiOperateDbInfo->Save GroupGuid
	From Task: OP#14753 [OpsMan Api] 上載客人圖片

	DECLARE @pOperateTranRID BIGINT =10021 ,
			@sGuid UNIQUEIDENTIFIER = NewID();
	SELECT wFaceGroupGuid,'Before Update',RowID,wRefNo  FROM [dbo].[eOperateTran] WHERE RowID = @pOperateTranRID;
	EXEC [apiSet].[OPDB_SetOperateTranFaceGroupGuid] @pOperateTranRID,@sGuid
	SELECT wFaceGroupGuid,'Updated',RowID,wRefNo  FROM [dbo].[eOperateTran] WHERE RowID = @pOperateTranRID;
*/
	@pOperateTranRID BIGINT,
	@pFaceGroupGuid  UNIQUEIDENTIFIER
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;
	UPDATE [dbo].[eOperateTran]
		SET wFaceGroupGuid = @pFaceGroupGuid
		WHERE RowID = @pOperateTranRID;

	COMMIT
END
GO
