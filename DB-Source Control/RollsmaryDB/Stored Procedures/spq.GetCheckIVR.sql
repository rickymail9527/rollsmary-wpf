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

	IF (
			SELECT COUNT(*)
			FROM mAgent
			WHERE wAgentCodeIn = @pCheckAgentCodeIn
				AND wIVRPwd = @pIVRPwd
			) > 0
	BEGIN
		SET @sResult = 'Y'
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
