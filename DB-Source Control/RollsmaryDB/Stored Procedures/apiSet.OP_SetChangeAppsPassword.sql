SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[OP_SetChangeAppsPassword]
(
	@pAgentCodeIn		varchar(14),
	@pNewPassword		varchar(64),
	@pbigNewPassword	varchar(64),

	@pMsg				varchar(200)	OUTPUT
)
AS
BEGIN
	IF @pNewPassword = ''
		SET @pNewPassword = NULL;
	IF @pbigNewPassword = ''
		SET @pbigNewPassword = NULL;
	DECLARE @dRowID AS bigint;
	SELECT TOP 1 @dRowID = ROWID FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn AND wStatus = 'A' AND wType = 'AGENT';
	IF @dRowID IS NOT NULL BEGIN
		UPDATE mAgent SET wOperateAppsPwd = ISNULL(@pNewPassword, wOperateAppsPwd), wOperateBidPwd = ISNULL(@pbigNewPassword, wOperateBidPwd) WHERE RowID = @dRowID
	END 
	ELSE BEGIN
		SET @pMsg = 'LOGIN_USER_NOT_FOUND';
	END
END

GO
