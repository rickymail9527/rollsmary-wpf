SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetOperateTranCount]
/*
	版面:	運營管理
	Remark:  用於初始化數據		@LoadOpTranCount   function
*/

	@pHRowID BIGINT = 0,
	@pCount  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
	SELECT @pCount = COUNT(1) 
	FROM [dbo].[eOperateTranDtl]
	WHERE wOperateTranRID = @pHRowID
END

GO
