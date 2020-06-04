SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrInfo_ByRowID] ( 
	/*
	  版面: R#67042，OP#35687，[新會籍] 新增一熊api, 把狀態返回給apps 後台
	  EXEC [spq].[GetUsrInfo_ByRowID] 1000000124
	*/
	@pRowID BIGINT 
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT u.RowID,
		   u.wEmail
	FROM dbo.mUsr AS u
	WHERE u.RowID = @pRowID;
END;
GO
