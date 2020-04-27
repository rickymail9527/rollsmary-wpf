SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentByAgentCode]
(
	/*
		DECLARE @pErrCode int, @pErrMsg nvarchar(2000)		
		exec [spq].[GetAgentByAgentCode] 
		@pAgentCode = '',
		@pErrCode = @pErrCode OUTPUT,
		@pErrMsg = @pErrMsg OUTPUT
	*/
    @pAgentCode AS		NVARCHAR(20),
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	--DECLARE @sAgentLevel int;
	SET @pErrCode =0;
	SET @pErrMsg = '';

	IF (@pAgentCode = '')
	BEGIN
	SET @pErrCode = 1000
		SET @pErrMsg = N'請輸入AgentCode'
		RAISERROR (@pErrMsg, 11, 1);
	END
	--SELECT @sAgentLevel = wAgentLevel FROM [RollsMary].dbo.mAgent a WHERE wStatus='A' AND wType  = 'AGENT' AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode);

	--IF EXISTS(SELECT 1 FROM [RollsMary].dbo.mAgent a WHERE wStatus='T'AND wType  = 'AGENT' AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) )
	--BEGIN
	--  SET @pErrCode =1000;
	--  SET @pErrMsg = N'此戶口為中止,不能個人化設置';
	--END
	--ELSE IF EXISTS(SELECT 1 FROM [RollsMary].dbo.mAgent a WHERE wStatus='I'AND wType  = 'AGENT' AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode) )
	--BEGIN
	--  SET @pErrCode =2000;
	--  SET @pErrMsg = N'此戶口不活躍,不能個人化設置';
	--END 
	--ELSE IF (@sAgentLevel <= 2)
	--BEGIN
	--   SET @pErrCode =2000;
	--    SET @pErrMsg = N'戶口第三層開始才可以設置個人化';
	--END


	SELECT TOP 1 a.RowID,
		a.wCompNo AS CompNo,
		a.wCageCodeIn AS CageCodeIn,
		a.wAgentCode AS AgentCode,
		a.wAgentCodeIn AS AgentCodeIn,
		a.wAgentCode_Src AS AgentCodeSrc,
		a.wAgentCode_Old AS AgentCodeOld,
		a.wAgentCode_Display AS AgentCodeDisplay,
		a.wCName AS CName,
		a.wEName AS EName,
		a.wNickName AS NickName
	FROM [RollsMary].dbo.mAgent a
	WHERE wStatus IN ('A', 'I')
		AND wType = 'AGENT'
		AND (
			wAgentCode = @pAgentCode
			OR wAgentCode_Old = @pAgentCode
			OR wAgentCode_Src = @pAgentCode
			)

						
END
GO
