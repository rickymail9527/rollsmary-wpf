SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_ActionAgentLogin]
/*
	版面: API
*/
(
    @pLoginID VARCHAR(50),
	@pLoginPW VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[SCM_ActionAgentLogin] @pLoginID = 'AA1',               -- varchar(15)
	                                    @pLoginPW = 'Hg0USYx7lVu6lfXiNGnkAA==',               -- varchar(64)
	                                    @pErrCode = @pErrCode OUTPUT, -- int
	                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	select @pErrCode, @pErrMsg
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	DECLARE @vRtn TABLE (
		AgentCodeIn VARCHAR(14),
		AgentCode_Old NVARCHAR(20),
		AgentName NVARCHAR(50),
		Nationality VARCHAR(3),
		TelbCashType VARCHAR(10),
		IsGameOP VARCHAR(1),
		IsSysTelbPW VARCHAR(1)
	)

	IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgent ma WHERE (ma.wAgentCode_Old = @pLoginID OR ma.wAgentCode = @pLoginID OR ma.wAgentCode_Src = @pLoginID) AND ma.wStatus = 'A' AND ma.wType = 'AGENT') = 0
	BEGIN
		SET @pErrCode = 4004
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND'
	END
	ELSE 
	BEGIN
		IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgent ma WHERE (ma.wAgentCode_Old = @pLoginID OR ma.wAgentCode = @pLoginID OR ma.wAgentCode_Src = @pLoginID) AND ma.wStatus = 'A' AND ma.wType = 'AGENT' AND ma.wWebPassword = @pLoginPW) = 0
		BEGIN
			SET @pErrCode = 4006
			SET @pErrMsg = 'ERR_PASSWORD_MISMATCH'
		END
		ELSE
		BEGIN
			INSERT INTO @vRtn
			(
			    AgentCodeIn,
			    AgentCode_Old,
			    AgentName,
			    Nationality,
			    TelbCashType,
			    IsGameOP,
			    IsSysTelbPW
			)
			SELECT ma.wAgentCodeIn,
				IIF(ma.wAgentCode_Old = '', ma.wAgentCode, ma.wAgentCode_Old),
				ma.wCName,
				ISNULL(ma.wNationality, ''),
				ISNULL(ma.wTelbCashType, ''),
				IIF(mtc.RowID IS NULL, 'N', 'Y'),
				ISNULL(ma.wIsSysTelbPw, 'N')
			FROM RollsMary.dbo.mAgent ma
			LEFT JOIN RollsMary.dbo.mTelebetComp mtc
				ON mtc.wAgentCodeIn = ma.wAgentCodeIn
			WHERE (
					ma.wAgentCode_Old = @pLoginID
					OR ma.wAgentCode = @pLoginID
					OR ma.wAgentCode_Src = @pLoginID
					)
				AND ma.wStatus = 'A'
				AND ma.wType = 'AGENT'
				AND ma.wWebPassword = @pLoginPW
		END
	END

	SELECT vr.AgentCodeIn,
           vr.AgentCode_Old,
           vr.AgentName,
           vr.Nationality,
           vr.TelbCashType,
           vr.IsGameOP,
           vr.IsSysTelbPW 
	FROM @vRtn vr
	
END
GO
