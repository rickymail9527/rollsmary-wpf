SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrSMSTel_FollowFlow]
	/*
		--2019-12-27 R#67520,OP#35810 [新會籍] 需要對應跟進人組別發送SMS到不同的sunpeople群
	*/
    @pSMSType     VARCHAR(50),
    @pAgentCodeIn VARCHAR(14),
    @pDeptCode    VARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;

			DECLARE @sIsMainInCharge CHAR(1),
					@sHasFollower BIT,
					@sIsCreditDept BIT
			SELECT 
				@sIsMainInCharge = FollowIsMain
			FROM 
				dbo.SMSFlowSet 
			WHERE
				DeptCode = @pDeptCode
			AND 
				SMSType = @pSMSType

			IF @sIsMainInCharge IS NULL
				SET @sIsMainInCharge = 'N'
			DECLARE @sTeamList TABLE (
				UsrRid					BIGINT,
				UsrId					VARCHAR(15),
				CName					NVARCHAR(30),
				DeptRid					BIGINT,
				AgentCodeIn				VARCHAR(14),
				TeamRid					BIGINT,
				ADAccount				VARCHAR(40),
				SysLang					VARCHAR(20),
				IsMainInCharge			CHAR(1)
			)

		IF @pDeptCode = 'CENTRALCREDIT'
			SET @sIsCreditDept = 1
		ELSE
			SET @sIsCreditDept = 0

		INSERT INTO @sTeamList
		(
			UsrRid,
			UsrId,
			CName,
			DeptRid,
			AgentCodeIn,
			TeamRid,
			ADAccount,
			SysLang,
			IsMainInCharge
		)
		SELECT
			DISTINCT
				mafd.wUsrRid, 
				mu.wUsrId, 
				mu.wCName, 
				maf.wDeptRid, 
				maf.wAgentCodeIn,
				maf.wTeamRid,
				mu.wADAccount,
				mu.wSysLang,
				mafd.wIsMainInCharge
        FROM Rollsmary.dbo.mAgentFollow          AS maf
        INNER JOIN Rollsmary.dbo.mAgentFollowDtl AS mafd
            ON mafd.wAgentFollowRid = maf.wOrgRID
               AND mafd.wYearMth = maf.wYearMth
               AND mafd.wStatus = maf.wStatus
		INNER JOIN RollsMary.dbo.mUsr mu
					ON mafd.wUsrRid = mu.RowID
		LEFT JOIN Rollsmary.dbo.mAgentLevel mal
			ON @sIsCreditDept = 1
				AND maf.wAgentCodeIn = mal.wLvlAgentCodeIn
				AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
				AND mal.wExpireYearMth = ''
        WHERE 
			(maf.wAgentCodeIn = @pAgentCodeIn OR mal.wAgentCodeIn = @pAgentCodeIn)
        AND 
			maf.wYearMth = ''
        AND 
			maf.wStatus = 'A'
		AND 
			mu.wDept = @pDeptCode
		AND 
			((@sIsMainInCharge = 'Y' AND maf.wAgentCodeIn = @pAgentCodeIn AND mafd.wIsMainInCharge = 'Y') OR @sIsMainInCharge = 'N')  
        
		UNION ALL

        SELECT
			DISTINCT
				mafd.UsrRid, 
				mu.wUsrId, 
				mu.wCName, 
				maf.DeptRid, 
				maf.AgentCodeIn,
				maf.TeamRid,
				mu.wADAccount,
				mu.wSysLang,
				mafd.IsMainInCharge
        FROM dbo.AgentFollow          AS maf
        INNER JOIN dbo.AgentFollowDtl AS mafd
            ON mafd.AgentFollowRid = maf.OrgRID
               AND mafd.YearMth = maf.YearMth
               AND mafd.Status = maf.Status
		INNER JOIN RollsMary.dbo.mUsr mu
			ON mafd.UsrRid = mu.RowID
		LEFT JOIN Rollsmary.dbo.mAgentLevel mal
			ON @sIsCreditDept = 1
				AND maf.AgentCodeIn = mal.wLvlAgentCodeIn
				AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
				AND mal.wExpireYearMth = ''
        WHERE 
			(maf.AgentCodeIn = @pAgentCodeIn OR mal.wAgentCodeIn = @pAgentCodeIn)
        AND 
			maf.YearMth = ''
        AND 
			maf.Status = 'A'
		AND 
			mu.wDept = @pDeptCode
		AND 
			((@sIsMainInCharge = 'Y' AND maf.AgentCodeIn = @pAgentCodeIn AND mafd.IsMainInCharge = 'Y') OR @sIsMainInCharge = 'N')

	IF @sIsCreditDept = 1
		BEGIN
			IF @sIsMainInCharge = 'N'
			BEGIN
				IF EXISTS(SELECT 1 FROM @sTeamList WHERE AgentCodeIn = @pAgentCodeIn)
				BEGIN
					SET @sHasFollower = 1
				END
				ELSE
				BEGIN
					SET @sHasFollower = 0
				END
			END
			ELSE
			BEGIN
				SET @sHasFollower = 1
			END
		END


	;WITH cteCreditTeam AS (
		SELECT 
			ct.RowID AS TeamRid,
			ct.TeamName,
			ctm.UserRID
		FROM dbo.CreditTeam ct
		INNER JOIN dbo.CreditTeamMember ctm
			ON ctm.TeamRid = ct.RowID
		WHERE 
			@sIsCreditDept = 1
		AND
			ctm.RecStatus = 'A'
		AND 
			ct.RecStatus = 'A'
	)
    SELECT DISTINCT sfs.DeptCode,
           maf.CName             AS UsrName,
           maf.UsrId            AS UsrID,
           maf.ADAccount        AS UsrADAccount,
           maf.SysLang          AS UsrLang,
           CASE WHEN @sIsCreditDept = 1 THEN ctm.TeamName ELSE ISNULL(mt.wName, '') END AS TeamName,
           ISNULL(ust.Tel, '')  AS SunPeopleID,
           'HKG'                AS TeamLang,
           maf.IsMainInCharge  AS IsMainInCharge
    FROM dbo.SMSFlowSet                  AS sfs
    INNER JOIN Rollsmary.dbo.mDepartment AS md
        ON md.wCode = sfs.DeptCode
    INNER JOIN @sTeamList         AS maf
        ON md.RowID = maf.DeptRid
    --INNER JOIN RollsMary.dbo.mAgentFollow    AS maf
    --    ON md.RowID = maf.wDeptRid
    --       AND maf.wAgentCodeIn = @pAgentCodeIn
    --       AND maf.wYearMth = ''
    --       AND maf.wStatus = 'A'
    --INNER JOIN RollsMary.dbo.mAgentFollowDtl AS mafd
    --    ON mafd.wAgentFollowRid = maf.wOrgRID
    --       AND mafd.wYearMth = maf.wYearMth
    --       AND mafd.wStatus = maf.wStatus
    LEFT JOIN Rollsmary.dbo.mTeam        AS mt
        ON mt.RowId = maf.TeamRid
		   AND @sIsCreditDept = 0
	LEFT JOIN cteCreditTeam ctm
		ON ctm.UserRID = maf.UsrRid
		   AND @sIsCreditDept = 1
	LEFT JOIN dbo.UsrSMSGroup			 AS msg
		ON msg.SMSType = sfs.SMSType
		   AND msg.FlowType = 'FOLLOW' 
    LEFT JOIN dbo.UsrSMSTel              AS ust
        ON ((@sIsCreditDept = 1 AND ust.RefTable = 'CreditTeam' AND ust.RefRID = ctm.TeamRid) OR (@sIsCreditDept = 0 AND ust.RefTable = 'mTeam' AND ust.RefRID = mt.RowId))
		   AND ((msg.RowID IS NOT NULL AND ust.SMSGrp = msg.SMSGrp) OR (msg.RowID IS NULL AND ust.SMSGrp = '')) --因為有些Team要求的GROUPID跟默認的不同(類似OP#35810)，所以需要特別處理
    WHERE 
		sfs.DeptCode = @pDeptCode
     AND 
		sfs.SMSType = @pSMSType
	AND 
		(((@sHasFollower IS NULL OR @sHasFollower = 1) AND maf.AgentCodeIn = @pAgentCodeIn)
		OR
			@sHasFollower = 0)
END;



GO
