SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SC_GetAgentTelLst] (
	@pADAccount AS VARCHAR(40)
	
	/*
		EXEC apiGet.SC_GetAgentTelLst @pADAccount = 'alfred.hon' -- varchar(40)
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	/*
	DECLARE @sRtnLst TABLE (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(30),
		wIsMDBoss VARCHAR(1),
		wDialCode VARCHAR(5),
		wTel VARCHAR(20)
	)

	SELECT * FROM @sRtnLst srl
	RETURN;
	--*/

	CREATE TABLE #sAgentList (
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sRtnLst (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(30),
		wIsMDBoss VARCHAR(1),
		wDialCode VARCHAR(5),
		wTel VARCHAR(20)
	)

	DECLARE @sUsrRid BIGINT
	DECLARE @sRole VARCHAR(20)

	SELECT @sUsrRid = mu.RowID 
	FROM dbo.mUsr mu
	WHERE mu.wADAccount = @pADAccount

	IF (@sUsrRid IS NOT NULL)
	BEGIN
		SELECT TOP 1 @sRole = etm.wRole
		FROM dbo.eTeamMembers etm
		WHERE etm.wUsrRID = @sUsrRid
		AND etm.wYearMth = ''
		GROUP BY etm.wRole

		IF (@sRole IS NOT NULL)
		BEGIN 
			INSERT INTO #sAgentList
			        ( wAgentCodeIn )
			SELECT fgmaf.wLvlAgentCodeIn 
			FROM dbo.fnGet_AgentFollow(@sUsrRid, '', '', @sRole, 'Y', '') fgmaf
			WHERE fgmaf.wIsFollow = 'Y'

			INSERT INTO #sRtnLst
			        ( wAgentCodeIn ,
			          wAgentCode_Display ,
			          wCName ,
			          wNickName ,
			          wIsMDBoss ,
			          wDialCode ,
			          wTel
			        )
			SELECT sal.wAgentCodeIn,
				ma.wAgentCode_Display,
				ma.wCName,
				ma.wNickName,
				'N',
				'+' + eust.wDialCode,
				eust.wTel
			FROM #sAgentList sal
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN dbo.eUsrSMSTel eust
				ON eust.wAgentCodeIn = sal.wAgentCodeIn
					AND LEFT(eust.wSMSGrp, 4) = 'TEL_'
			WHERE eust.wType = 'AGENT'
				AND ma.wStatus = 'A'
				AND eust.wStatus <> 'T'

			INSERT INTO #sRtnLst
			        ( wAgentCodeIn ,
			          wAgentCode_Display ,
			          wCName ,
			          wNickName ,
			          wIsMDBoss ,
			          wDialCode ,
			          wTel
			        )
			SELECT sal.wAgentCodeIn,
				ma.wAgentCode_Display,
				ma.wCName,
				ma.wNickName,
				'N',
				'+' + eust.wDialCode,
				eust.wTel
			FROM #sAgentList sal
			INNER JOIN dbo.mAgent ma
				ON ma.wUpLvlAgentCodeIn = sal.wAgentCodeIn
			INNER JOIN dbo.eUsrSMSTel eust
				ON eust.wAgentCodeIn = sal.wAgentCodeIn
					AND LEFT(eust.wSMSGrp, 4) = 'TEL_'
			WHERE ma.wAuthIdentity = 'MDBOSS'
				AND ma.wStatus = 'A'
				AND eust.wStatus <> 'T'

			SELECT wAgentCodeIn ,
                   wAgentCode_Display ,
                   wCName ,
                   wNickName ,
                   wIsMDBoss ,
                   wDialCode ,
                   wTel 
			FROM #sRtnLst
			ORDER BY wAgentCodeIn
		END
	END

	IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
		DROP TABLE #sAgentList
	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
END
GO
