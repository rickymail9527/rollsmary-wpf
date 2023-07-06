SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetAgentByAgentCode_Old]
(
/*
	版面: API
*/
	@pAgentCode_Old		VARCHAR(14),
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''
	DECLARE @cnt INT = 0

	DECLARE @vRtn TABLE (
		AgentCodeIn VARCHAR(14),
		AgentCode_Old NVARCHAR(20),
		AgentName NVARCHAR(50),
		Nationality VARCHAR(3)
	)

	SELECT @cnt = COUNT(1)
	FROM RollsMary.dbo.mAgent ma
	WHERE (ma.wAgentCode_Old = @pAgentCode_Old OR ma.wAgentCode = @pAgentCode_Old OR ma.wAgentCode_Src = @pAgentCode_Old)
		AND ma.wStatus = 'A'
		AND ma.wType = 'AGENT'
	
	IF (@cnt = 1)
	BEGIN

		--OP#45527 封不能login agent site
		DECLARE @sAgentCodeIn NVARCHAR(14),
				@sAgentCode NVARCHAR(20)
/*
		SELECT TOP 1 
			@sAgentCode = ma.wAgentCode, 
			@sAgentCodeIn = ma.wAgentCodeIn
		FROM RollsMary.dbo.mAgent ma
		LEFT JOIN RollsMary.dbo.mTelebetComp mtc
			ON mtc.wAgentCodeIn = ma.wAgentCodeIn
		WHERE (
				ma.wAgentCode_Old = @pAgentCode_Old
				OR ma.wAgentCode = @pAgentCode_Old
				OR ma.wAgentCode_Src = @pAgentCode_Old
				)
			AND ma.wStatus = 'A'
			AND ma.wType = 'AGENT'

		CREATE TABLE #sAgentShareList (
			wAgentCodeIn VARCHAR(14)
		)

		INSERT INTO #sAgentShareList
		(
			wAgentCodeIn
		)
		EXEC Rollsmary.spq.GetAgentShareList @pShowDirectDownLine = 'Y', -- varchar(14)
									@pShowAllDownLine = 'Y'     -- varchar(14)
		IF(
			SELECT COUNT(1)
			FROM #sAgentShareList
			WHERE wAgentCodeIn = @sAgentCodeIn
		) = 0
		AND
		(
			SELECT COUNT(1) 
			FROM RollsMary.dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @sAgentCodeIn
				AND ma.wShareGrp = 'JJE'
		) = 0
		BEGIN
			SET @pErrCode = 4011
			SET @pErrMsg = N'戶口身份限制'
		END

		IF(
			SELECT COUNT(1) 
			FROM RollsMary.dbo.mAgent ma
			WHERE ma.wAgentCode = @sAgentCode
				AND ma.wStatus <> 'T'
				AND ma.wIDType IN ('ID', 'PERMIT', 'HKID', 'MOID','CNID')
		) > 0
		BEGIN
			SET @pErrCode = 4011
			SET @pErrMsg = N'戶口身份限制'
		END

		IF(
			SELECT COUNT(1) 
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN RollsMary.dbo.eUsrSMSTel eust
				ON eust.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wAgentCode = @sAgentCode
				AND ma.wStatus <> 'T'
				AND eust.wDialCode IN ('86')
		) > 0
		BEGIN
			SET @pErrCode = 4012
			SET @pErrMsg = N'戶口電話限制'
		END
		
	*/
	END
	ELSE 
	BEGIN 
	        SET @pErrCode = 4004
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND'
	END

	IF (@pErrCode = 0)
	BEGIN
		INSERT INTO @vRtn (
			AgentCodeIn,
			AgentCode_Old,
			AgentName,
			Nationality
			)
		SELECT ma.wAgentCodeIn,
			IIF(ma.wAgentCode_Old = '', ma.wAgentCode, ma.wAgentCode_Old),
			ma.wCName,
			ISNULL(ma.wNationality, '')
		FROM RollsMary.dbo.mAgent ma
		WHERE (
				ma.wAgentCode_Old = @pAgentCode_Old
				OR ma.wAgentCode = @pAgentCode_Old
				OR ma.wAgentCode_Src = @pAgentCode_Old
				)
			AND ma.wType = 'AGENT'
			AND ma.wStatus = 'A'
	END

	SELECT vr.AgentCodeIn,
           vr.AgentCode_Old,
           vr.AgentName,
           vr.Nationality 
	FROM @vRtn vr
	
	IF object_id('tempdb..#sAgentShareList') IS NOT NULL
		DROP TABLE #sAgentShareList
END


GO
