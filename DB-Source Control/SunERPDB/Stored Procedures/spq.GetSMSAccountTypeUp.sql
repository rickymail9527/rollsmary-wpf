SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAccountTypeUp]
(
	/*
		版面：R#63634,OP#34381 會籍部需要發送SMS, 會籍已升級

		exec [spq].[GetSMSAccountTypeUp] 10000000015522

		2019-11-04 OP#34987，[新會籍] SMS 內的助理電話優化
		2019-12-19 R#67377，OP#35507, [新會籍] 停止發送會籍SMS （不發給Agent）
	*/
	@pAgentAccountTypeTranV2RowID BIGINT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sExclusiveAssistantCName NVARCHAR(MAX),
			@sHasDownLvl VARCHAR(1) = 'N'

	DECLARE @sRtn TABLE(
		AgentCodeIn VARCHAR(14) NOT NULL,
		AgentCode NVARCHAR(20) NOT NULL,
		AgentCName NVARCHAR(50),
		Sex CHAR(1) NOT NULL,
		AccountTypeTo VARCHAR(10) NOT NULL,
		ExclusiveAssistantCName NVARCHAR(MAX), --專屬助理 
		ExclusiveAssistantTel VARCHAR(20), --專屬電話 --2019-11-04 OP#34987，[新會籍] SMS 內的助理電話優化 改完后已经没用了
		HasDownLvl VARCHAR(1) NOT NULL,--是否有下線
		IsSendAgent VARCHAR(1) NOT NULL --是否發給Agent
	)

	;WITH cteSpecialAgentList AS(
		--ZU88,AM1,ZZZZZK1的所有下線不發，本戶要發
		SELECT mal.wAgentCodeIn
		FROM Rollsmary.dbo.mAgentLevel mal
		WHERE mal.wLvlAgentCodeIn IN ('4000029818','1000010278','9500031063') AND 
			  mal.wExpireYearMth = '' AND
			  mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
		GROUP BY mal.wAgentCodeIn
	)
	INSERT INTO @sRtn
	(
		AgentCodeIn,
		AgentCode,
	    AgentCName,
	    Sex,
	    AccountTypeTo,
	    ExclusiveAssistantCName,
	    ExclusiveAssistantTel,
		HasDownLvl,
		IsSendAgent
	)
	SELECT eaattv.wAgentCodeIn,
		   ma.wAgentCode,
		   ma.wCName,
		   ma.wSex,
		   eaattv.wAccountTypeTo,
		   '',
		   '',
		   @sHasDownLvl,
		   IIF(csal.wAgentCodeIn IS NULL,'Y','N')
	FROM RollsMary.dbo.eAgentAccountTypeTranV2 eaattv
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = eaattv.wAgentCodeIn
	LEFT JOIN cteSpecialAgentList csal ON csal.wAgentCodeIn = eaattv.wAgentCodeIn
	WHERE eaattv.RowID = @pAgentAccountTypeTranV2RowID;

	;WITH cteAllTeamMembers AS (
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers etm WITH (NOLOCK)
		UNION ALL
		SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers vtm WITH (NOLOCK)
	),cteAgentFollow AS(
		SELECT ROW_NUMBER() OVER(ORDER BY wDept) AS RowNum ,CONCAT('<wtxtName_',mu.wDept,'>',' - ',mt.wName,' - ',mu.wCName,N'(主):',mu.wPrivateTel) AS ExclusiveAssistantCName
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentFollow maf WITH(NOLOCK) ON maf.wAgentCodeIn = sr.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd WITH(NOLOCK) ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN cteAllTeamMembers etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mTeam mt WITH(NOLOCK) ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = mafd.wUsrRid
		INNER JOIN RollsMary.dbo.mDepartment md WITH(NOLOCK) ON md.wCode = mu.wDept
		WHERE maf.wStatus = 'A' AND
			  mafd.wStatus = 'A'  AND		
			  mu.wDept IN ('DEVELOP','HOUSEKEEPER') AND
			  mafd.wIsMainInCharge = 'Y' AND
			  maf.wYearMth = '' AND
			  mafd.wYearMth = ''
	)
	SELECT @sExclusiveAssistantCName = CONCAT(@sExclusiveAssistantCName,',',caf.ExclusiveAssistantCName)
	FROM cteAgentFollow caf
	ORDER BY caf.RowNum

	SET @sExclusiveAssistantCName = STUFF(@sExclusiveAssistantCName,1,1,'')

	IF EXISTS(
		SELECT *
		FROM @sRtn sr
		INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = sr.AgentCodeIn
		WHERE mal.wExpireYearMth = '' AND
			  mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
	)
	BEGIN
		SET @sHasDownLvl = 'Y'
	END

	UPDATE @sRtn
	SET ExclusiveAssistantCName = ISNULL(@sExclusiveAssistantCName,''), HasDownLvl = @sHasDownLvl

	SELECT *
	FROM @sRtn
END

GO
