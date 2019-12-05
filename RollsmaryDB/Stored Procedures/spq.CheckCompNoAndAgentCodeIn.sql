SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckCompNoAndAgentCodeIn]
	@pCompNo		AS int,
	@pAgentCodeIn	AS varchar(14),
	@pErrCode		AS int OUTPUT,
	@pErrMsg		AS nvarchar(300) OUTPUT
AS
BEGIN
	SELECT @pErrCode = 0, @pErrMsg = '';
	IF NOT EXISTS(SELECT RowID FROM dbo.mCompany WHERE wCompNo = @pCompNo AND wStatus = 'A')
		SELECT @pErrCode = 1, @pErrMsg = 'Company number not exists';
	ELSE IF NOT EXISTS(SELECT RowID FROM dbo.mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A')
		SELECT @pErrCode = 2, @pErrMsg = 'Agent not exists';
END
GO
