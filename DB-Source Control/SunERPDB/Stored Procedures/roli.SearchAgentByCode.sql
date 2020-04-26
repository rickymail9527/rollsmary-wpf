SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SearchAgentByCode]
	/*
	Description:
	************
	This SP searches the agents results by matching the search phrase with either 
	wAgentCode, wAgentCode_Old or wAgentCode_Src
	@pActionType -> 'S' (noraml search)
	@pActionType -> 'E' (Search for Edit)

	Remarks: 
	********
	
	Example Execution:
	******************
	EXEC SUNERP.roli.SearchAgentByCode @pPhrase = N'001組 9999',
									@pIsOnlyAgent = 0,
									@pLoginName = '02050043',
									@pActionType = 'S',
									@pCount = 0,
									@pErrCode = '',
									@pErrMsg = ''

	*/
	@pPhrase		NVARCHAR(200),
	@pIsOnlyAgent	INT = 0,
	@pLoginName		VARCHAR(200),
	@pActionType	CHAR(1), -- S/E (Search/Edit)
	@pCount			INT = 0 OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @sResult TABLE(
			wUsrRid	BIGINT,
			wAgentCode NVARCHAR(20),
			wAgentCode_Old NVARCHAR(20),
			wAgentCode_Src NVARCHAR(20),
			wAgentNo NVARCHAR(20),
			wCName NVARCHAR(50),
			wEName NVARCHAR(40),
			wGroupNo NVARCHAR(15),
			wShareGrp NVARCHAR(10),  -- ActionType = 'S'
			wCompNo INT,
			wUpLvlAgentCodeIn VARCHAR(14),
			wAgentCodeDisplay NVARCHAR(30)
			wAgentPhone NVARCHAR(150),
			wAgentCodeIn VARCHAR(14)
			wAuthIdentity VARCHAR(10),
			wType VARCHAR(50),
			wNickName NVARCHAR(40),
			wNationality VARCHAR(3),
			wAddress NVARCHAR(200),
			wTel NVARCHAR(150),
			wLineGrp NVARCHAR(10),
			wAgentLevel INT,  -- ActionType = 'S'
			wIsNewFormatLineGrp_V CHAR(1)  -- ActionType = 'S'

		); 
	 */
		-- Declare VARs Here
		DECLARE
		@sPhrase		NVARCHAR(200) = @pPhrase,
		@sIsOnlyAgent	INT = @pIsOnlyAgent,
		@sLoginName		VARCHAR(200) = @pLoginName,
		@sActionType	CHAR(1) = @pActionType, -- S/E (Search/Edit)

		@sLoginUserLineGroup NVARCHAR(10) = '',
		@sIsJOUser INT = 0,
		@sValue NVARCHAR(3000) = '',
		@sIsNewFormatLineGroup_V CHAR(1) = 'N',
		@sMaxCalulatedLevel INT = 9,
		@sCalculatedLevel INT = 11,
		@sUpperAgentLevel INT = 0,
		@sUpperShareLevel INT = 1;


		CREATE TABLE #agentInfo(
			UsrRid					BIGINT,
			AgentCode				NVARCHAR(20),
			AgentCode_Old			NVARCHAR(20),
			AgentCode_Src			NVARCHAR(20),
			AgentNo				NVARCHAR(20),
			CName					NVARCHAR(50),
			EName					NVARCHAR(40),
			GroupNo				NVARCHAR(15),
			ShareGrp				NVARCHAR(10),  -- ActionType = 'S'
			CompNo					INT,
			UpLvlAgentCodeIn		VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentPhone				NVARCHAR(150),
			AgentCodeIn			VARCHAR(14),
			AuthIdentity			VARCHAR(10),
			RecType					VARCHAR(50),
			NickName				NVARCHAR(40),
			Nationality			VARCHAR(3),
			AgentAddress		NVARCHAR(200),
			Tel					NVARCHAR(150),
			LineGrp				NVARCHAR(10),
			wAgentlevel				INT,
			wShareLevel				INT
		)
	
		SELECT TOP (1) 
			@sLoginUserLineGroup = u.wLineGrp
		FROM
		[RollsMary].[dbo].[mUsr] u
		WHERE
			u.wUsrId = @sLoginName
			AND
			u.wStatus = 'ACTIVE'
	

		SELECT TOP (1) 
			@sValue = st.wValue 
		FROM 
			RollsMary.dbo.mSysTable st
		WHERE 
			st.wItemCode = 'JO_USER'

		IF (UPPER(@sValue) = UPPER(@sLoginName))
		BEGIN
			-- SET sisJOUser to 1 (true) if upperCase of pLoginName is the same as that of wValue 	
			SET @sIsJOUser = 1;	
		END

		IF (SELECT COUNT(*) 
		FROM RollsMary.dbo.mSysTable st 
		WHERE
			st.wValue = 'Y'
			AND
			st.wItemCode = 'CHK_AGENTCODE_V' ) > 0
		BEGIN
			SET @sIsNewFormatLineGroup_V = 'Y'
			-- PRINT @sIsNewFormatLineGroup_V;
		END
		-- query for Data checking and result preparation
		
		-- GET agents TO temptable
		INSERT INTO #agentInfo
		(
		    UsrRid,
		    AgentCode,
		    AgentCode_Old,
		    AgentCode_Src,
		    AgentNo,
		    CName,
		    EName,
		    GroupNo,
		    ShareGrp,
		    CompNo,
		    UpLvlAgentCodeIn,
		    AgentCodeDisplay,
		    AgentPhone,
		    AgentCodeIn,
		    AuthIdentity,
		    RecType,
		    NickName,
		    Nationality,
		    AgentAddress,
		    Tel,
		    LineGrp,
			wAgentLevel,
			wShareLevel
		)
		SELECT
		a.RowID,
		a.wAgentCode,
		a.wAgentCode_Old,
		a.wAgentCode_Src,
		a.wAgentNo,
		a.wCName,
		a.wEName,
		a.wGroupNo,
		a.wShareGrp,
		a.wCompNo,
		a.wUpLvlAgentCodeIn,
		a.wAgentCode_Display,
		a.wTel,
		a.wAgentCodeIn,
		a.wAuthIdentity,
		a.wType,
		a.wNickName,
		a.wNationality,
		a.wAddress,
		a.wTel,
		a.wLineGrp,
		a.wAgentLevel,
		a.wShareLevel
		FROM RollsMary.dbo.mAgent a
		WHERE 
			a.wStatus = 'A'
			AND
			(a.wType = 'AGENT' OR @sIsOnlyAgent <> 1)
			AND 
			(a.wAgentCode = @sPhrase OR a.wAgentCode_Src = @sPhrase OR a.wAgentCode_Old = @sPhrase)
			AND
			(a.wLineGrp = @sLoginUserLineGroup OR a.wViewGrp = @sLoginUserLineGroup OR @sLoginUserLineGroup='')
			AND
			(a.wShareGrp = 'JO' OR @sIsJOUser <> 1)

		-- Check if the result set is non-empty
		SET @pCount = (SELECT COUNT(*)  FROM #agentInfo)
		IF @pCount > 0
		BEGIN
			-- DO extra validation for S(Search) Type
			IF(@sActionType = 'S')
			BEGIN

				SELECT TOP (1)
					@sUpperAgentLevel = ai.wAgentLevel,
					@sUpperShareLevel = ISNULL(ai.wShareLevel,1)
				FROM #agentInfo ai
		
				SET @sCalculatedLevel = @sUpperAgentLevel + 1 - @sUpperShareLevel
				-- throw error if the calculated level exceeded the maxLevel defined
				IF @sCalculatedLevel > @sMaxCalulatedLevel
				BEGIN
				-- 戶口超過了最大層數
				SET @pErrCode = 1;
				SET @pErrMsg = N'戶口超過了最大層數';
				RAISERROR (@pErrMsg, 16, 1);
				END
			END
		END
		ELSE
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'找不到戶口';
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Result Set
		-- cteUsrSMSTel: added on -- 27/12/2019
		;WITH cteUsrSMSTel AS (
			SELECT 
			ai.AgentCodeIn,
			ISNULL( STRING_AGG( '+' + eust.wDialCode + ' ' + eust.wTel , ','), '') AS Tel
			FROM #agentInfo ai
			INNER JOIN
			RollsMary.dbo.eUsrSMSTel eust
			ON ai.AgentCodeIn = eust.wAgentCodeIn
			AND eust.wSMSGrp = 'TEL_GRP_TEL'
			AND eust.wStatus <> 'T'
			GROUP BY ai.AgentCodeIn
		)
		SELECT TOP (30)
		ai.UsrRid,
		ai.AgentCode,
		ai.AgentCode_Old,
		ai.AgentCode_Src,
		ai.AgentNo,
		ai.CName,
		ai.EName,
		ai.GroupNo,
		CASE WHEN @sActionType = 'S' THEN ai.ShareGrp ELSE '' END AS ShareGrp,
		ai.CompNo,
		ai.UpLvlAgentCodeIn,
		ai.AgentCodeDisplay,
		ai.AgentPhone,
		ai.AgentCodeIn,
		ai.AuthIdentity,
		ai.RecType,
		ai.NickName,
		ai.Nationality,
		ai.AgentAddress,
		ISNULL(cust.Tel,'') AS Tel,
		ai.LineGrp,
		CASE WHEN @sActionType = 'S' THEN (@sUpperAgentLevel + 1) ELSE 0 END AS AgentLevel,
		CASE WHEN @sActionType = 'S' THEN @sIsNewFormatLineGroup_V ELSE 'N' END AS IsNewFormatLineGrp_V
		FROM #agentInfo ai
		LEFT JOIN cteUsrSMSTel cust 
			ON cust.AgentCodeIn = ai.AgentCodeIn

		IF OBJECT_ID('tempdb..#agentInfo') IS NOT NULL 
		DROP TABLE #agentInfo

END
GO
