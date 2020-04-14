SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetActionCodeCountForGen]
(
--for GenActionCode , if count >0 , Re gen
	@pActionCode  VARCHAR(64),
	@pRecordCount	int = 0	OUTPUT
)
AS
BEGIN
	Declare @sRecordCount1 int = 0
	Declare @sRecordCount2 int = 0
	SET @pActionCode = ISNULL(@pActionCode,'');
	SELECT @sRecordCount1 = COUNT(*) FROM dbo.mUsrLog WITH (NOLOCK) WHERE wActionCode = @pActionCode;
	SELECT @sRecordCount2 = COUNT(*) FROM dbo.mUsr WITH (NOLOCK) WHERE wActionCode = @pActionCode;
	
	SET @pRecordCount = @sRecordCount1 + @sRecordCount2
END

GO
