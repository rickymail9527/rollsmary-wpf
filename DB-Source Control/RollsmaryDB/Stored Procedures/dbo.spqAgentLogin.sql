SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqAgentLogin]
(
	@pLogin AS nvarchar(20),
	@pPwd AS varchar(64),
	@pMsg AS varchar(100) OUTPUT
)
AS
BEGIN
	DECLARE @wAgentCodeIn varchar(14),
			@wAgentCode nvarchar(20),
			@wPwd varchar(64),
			@wStatus varchar(2)
	DECLARE @tCount int,@pCheckStatus varchar(2)

	SELECT @tCount = COUNT(*)
	FROM dbo.mAgent
	WHERE  wType='AGENT' AND wAgentCode = @pLogin

	IF(@tCount >1) SET @pCheckStatus = 'A'

	SELECT @wAgentCodeIn = wAgentCodeIn,@wAgentCode = wAgentCode,@wPwd = wWebPassword,@wStatus = wStatus
	FROM dbo.mAgent
	WHERE  wType='AGENT' AND wAgentCode = @pLogin and wStatus = ISNULL(@pCheckStatus,wStatus)

	IF @wPwd IS NULL
		SET @pMsg = 'USR_NOT_FOUND';
	ELSE
		BEGIN
			IF(@wStatus = 'A')
				IF(@wPwd = @pPwd)
					SET @pMsg = 'OK';
				ELSE
					SET @pMsg = 'PWD_NOT_MATCH';
			ELSE
				SET @pMsg = 'STATUS_NOT_MATCH';


		END

		IF(@pMsg = 'OK')
			SELECT wAgentCode,wAgentCodeIn,wCompNo,wCName,wCageCodeIn FROM dbo.mAgent WHERE wAgentCodeIn = @wAgentCodeIn

	


END



GO
