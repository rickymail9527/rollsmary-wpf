SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetOperateTranFaceGroupGuid](
/*
    版面： 營運記錄Dtl ->Save GroupGuid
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
