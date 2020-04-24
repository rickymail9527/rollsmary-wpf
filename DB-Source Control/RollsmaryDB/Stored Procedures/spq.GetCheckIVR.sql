SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- Stored Procedure
CREATE PROCEDURE [spq].[GetCheckIVR]
	/*
		版面: IVR Double Confirm

		exec [spq].[GetCheckIVR] '','1000010180','1000010180','1000010180',''
	*/
	@pIVRPwd VARCHAR(64),
	@pAgentCodeIn VARCHAR(14),
	@pCheckAgentCodeIn VARCHAR(14),
	@pPageAgentCodeIn VARCHAR(14),
	@pGuid VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;

	---- For dbml
	DECLARE @ResultSet AS TABLE (wResult VARCHAR(1) DEFAULT('N'));
	DECLARE @sResult VARCHAR(1) = 'N'

	--如果AGENT IVR 唔同就FAIL
	IF (
			SELECT COUNT(*)
			FROM mAgent
			WHERE wAgentCodeIn = @pCheckAgentCodeIn
				AND wIVRPwd = @pIVRPwd
			) > 0
	BEGIN
		SET @sResult = 'Y'
	END

	--如果CHECK AGENT 同GUID AGENT 無直接關系都FAIL
	IF ISNULL(@pGuid, '') != ''
	BEGIN
		DECLARE @sOrgAgentCodeIn VARCHAR(14)

		SELECT TOP 1 @sOrgAgentCodeIn = CASE WHEN ma.wType ='Agent' THEN ma.wAgentCodeIn ELSE ma.wUpLvlAgentCodeIn END
		FROM dbo.eTelRequest etr 
		INNER JOIN dbo.mAgent ma
		ON etr.wAgentCodeIn = ma.wAgentCodeIn		
		WHERE etr.wKey = @pGuid

		IF ISNULL(@sOrgAgentCodeIn,'') != ''
		BEGIN
			IF (
					SELECT COUNT(*)
					FROM mAgent
					WHERE wAgentCodeIn = @pCheckAgentCodeIn
					AND (wAgentCodeIn = @sOrgAgentCodeIn OR wUpLvlAgentCodeIn = @sOrgAgentCodeIn)
					) = 0
			BEGIN
				SET @sResult = 'N'
			END
		END
	END

	INSERT INTO @ResultSet (wResult)
	VALUES (
		@sResult 
		)

	INSERT INTO dbo.eIVRByPassChecking (
		wCurDateTime,
		wAgentCodeIn,
		wCheckAgentCodeIn,
		wPageAgentCodeIn,
		wIVRPwd,
		wGuid,
		wStatus
		)
	VALUES (
		dbo.fnUTC8Now(),
		@pAgentCodeIn,
		@pCheckAgentCodeIn,
		@pPageAgentCodeIn,
		@pIVRPwd,
		@pGuid,
		@sResult
		)

	SELECT *
	FROM @ResultSet
END

GO
