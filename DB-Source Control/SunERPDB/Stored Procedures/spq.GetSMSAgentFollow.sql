SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentFollow]
(
	@pSmsType		varchar(50),
	@pReferRid		bigint,
	@pAgentCodeIn   varchar(14),
	@pDepartment    varchar(15),
	@pIsMainInCharge varchar(1)
)
AS
BEGIN
	DECLARE 
    	@sAgentCodeIn varchar(14)

    	DECLARE @sHasFollower BIT
		DECLARE @sTeamList TABLE (
			UsrRid					BIGINT,
			UsrId					VARCHAR(15),
			CName					NVARCHAR(30),
			DeptCode				VARCHAR(15),
			DeptCName				NVARCHAR(50),
			AgentCodeIn				VARCHAR(14),
			TeamName				NVARCHAR(100),
			ADAccount				VARCHAR(40),
			IsMainInCharge			CHAR(1),
			TeamSunPeopleID			VARCHAR(50)
		)   
	IF (@pSmsType IN ('PITTRAN', 'PITTRAN_TRIP', 'MD_TRIP', 'POKERTRAN', 'PITTRAN_RELATED_AGENT','PITTRAN_RELATED_AGENT_V2','PITTRAN_CASHCUST_CHECKOUT','MTB_TELB_MANAGE'))
	BEGIN
		IF(@pSmsType = 'POKERTRAN') BEGIN
			SELECT TOP 1 @sAgentCodeIn = ptar.AgentCodeIn
			FROM dbo.PokerTranAgentRoll AS ptar
			WHERE ptar.RowID = @pReferRid
		END 
		ELSE IF (@pSmsType = 'MTB_TELB_MANAGE') BEGIN
			SELECT @sAgentCodeIn = tt.AgentCodeIn FROM dbo.TelebetTranDtl AS ttd    
			INNER JOIN dbo.TelebetTran AS tt ON tt.AdmissionID = ttd.AdmissionID
			WHERE ttd.RowID = @pReferRid                                         
		END
		ELSE BEGIN
			;With cteAllRollTran AS
			(
				Select RowID, wAgentCodeIn, wTranNo from RollsMary.arch.vwRollTran WITH (nolock)
				UNION ALL
				Select RowID, wAgentCodeIn, wTranNo from RollsMary.dbo.eRollTran WITH (nolock)
			), cteAllCustWinLossTran AS (
				SELECT RowID, RollTranNo FROM dbo.PitTran AS ecwlt WITH (nolock)
				--UNION ALL
				--SELECT RowID, wRollTranNo FROM arch.PitTran AS vcwlt WITH (nolock)
			)
			SELECT TOP 1 @sAgentCodeIn = a.wAgentCodeIn
				FROM cteAllCustWinLossTran AS cwt 
					 INNER JOIN cteAllRollTran AS rt ON cwt.RollTranNo = rt.wTranNo 
					 INNER JOIN RollsMary.dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
				WHERE cwt.RowID = @pReferRid;

			IF ISNULL(@sAgentCodeIn, '') = '' AND ISNULL(@pAgentCodeIn, '') <> ''
			BEGIN
			    SET @sAgentCodeIn = @pAgentCodeIn
			END
		END
		

		IF @sAgentCodeIn IS NOT NULL 
		BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers AS vtm WITH (nolock)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn	AS AgentCodeIn,
                       maf.wDeptRid		AS DeptRid,
                       maf.wTeamRid		AS TeamRid,
                       maf.wStatus		AS Status,
                       maf.wYearMth		AS YearMth,
                       maf.wOrgRID 		AS OrgRID
				FROM RollsMary.dbo.mAgentFollow AS maf
				WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
				UNION ALL
				SELECT af.RowID,
					   af.AgentCodeIn AS AgentCodeIn,
					   af.DeptRid     AS DeptRid,
					   af.TeamRid     AS TeamRid,
					   af.Status      AS Status,
					   af.YearMth     AS YearMth,
					   af.OrgRID      AS OrgRID
				FROM SUNERP.dbo.AgentFollow AS af
				WHERE af.Status = 'A' AND af.YearMth = ''
			), cteAllAgentFollowDtl AS (
				SELECT mafd.RowID,
					   mafd.wAgentFollowRid AS AgentFollowRid,
					   mafd.wUsrRid         AS UsrRid,
					   mafd.wStatus         AS Status,
					   mafd.wYearMth        AS YearMth,
					   mafd.wOrgRID         AS OrgRID,
					   mafd.wIsMainInCharge AS IsMainInCharge,
					   mafd.wIsComm         AS IsComm
				FROM RollsMary.dbo.mAgentFollowDtl AS mafd
				WHERE mafd.wStatus = 'A'
					  AND mafd.wYearMth = ''
				UNION ALL
				SELECT afd.RowID,
					   afd.AgentFollowRid AS AgentFollowRid,
					   afd.UsrRid         AS UsrRid,
					   afd.Status         AS Status,
					   afd.YearMth        AS YearMth,
					   afd.OrgRID         AS OrgRID,
					   afd.IsMainInCharge AS IsMainInCharge,
					   afd.IsComm         AS IsComm
				FROM SUNERP.dbo.AgentFollowDtl AS afd
				WHERE afd.Status = 'A' AND afd.YearMth = ''
			), cteCreditTeam AS (
				SELECT 
					ct.RowID AS TeamRid,
					ct.TeamName,
					ctm.UserRID
				FROM dbo.CreditTeam ct
				INNER JOIN dbo.CreditTeamMember ctm
					ON ctm.TeamRid = ct.RowID
				WHERE
					ctm.RecStatus = 'A'
				AND 
					ct.RecStatus = 'A'
			)
			INSERT INTO @sTeamList
			(
				UsrRid,
				UsrId,
				CName,
				DeptCode,
				DeptCName,
				AgentCodeIn,
				TeamName,
				ADAccount,
				IsMainInCharge,
				TeamSunPeopleID
			)
			SELECT mafd.UsrRid,
				   mu.wUsrId,
				   mu.wCName,
				   mu.wDept,
				   md.wCName,
				   maf.AgentCodeIn,
				   CASE WHEN mu.wDept = 'CENTRALCREDIT' THEN ctm.TeamName ELSE mt.wName END,
				   mu.wADAccount,
				   mafd.IsMainInCharge,
				   mt.wSunPeopleID
			FROM cteAllAgentFollow          AS maf
			INNER JOIN cteAllAgentFollowDtl AS mafd
				ON mafd.AgentFollowRid = maf.RowID
				   AND mafd.YearMth = maf.YearMth
			INNER JOIN RollsMary.dbo.mUsr            AS mu
				ON mu.RowID = mafd.UsrRid
			LEFT JOIN cteAllTeamMembers             AS etm
				ON etm.wUsrRID = mafd.UsrRid
				   AND etm.wTeamRID = maf.TeamRid
				   AND etm.wStatus = 'A'
				   AND ISNULL(etm.wYearMth, '') = ''
			LEFT JOIN RollsMary.dbo.mTeam           AS mt
				ON mt.RowID = maf.TeamRid
				   AND mt.wStatus = 'A'
				   AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN RollsMary.dbo.mDepartment     AS md
				ON md.RowID = maf.DeptRid
			LEFT JOIN Rollsmary.dbo.mAgentLevel mal
				ON mu.wDept = 'CENTRALCREDIT'
					AND maf.AgentCodeIn = mal.wLvlAgentCodeIn
					AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
					AND mal.wExpireYearMth = ''
			LEFT JOIN cteCreditTeam ctm
				ON mu.wDept = 'CENTRALCREDIT'
					AND ctm.UserRID = mu.RowID
			WHERE (maf.AgentCodeIn = @sAgentCodeIn OR mal.wAgentCodeIn = @sAgentCodeIn)
				  AND maf.Status = 'A'
				  AND mafd.Status = 'A'
				  AND
				  (
					  (
						  mu.wDept IN ( 'DEVELOP', 'HOUSEKEEPER' )
						  AND @pSmsType IN ( 'PITTRAN', 'POKERTRAN','PITTRAN_CASHCUST_CHECKOUT','MTB_TELB_MANAGE' )
					  )
					  OR
					  (
						  @pSmsType IN ( 'PITTRAN_TRIP', 'MD_TRIP' )
						  AND mu.wDept = 'DEVELOP'
					  )
					  OR
					  (
						  mu.wDept IN ( 'DEVELOP', 'HOUSEKEEPER', 'CENTRALCREDIT' )
						  AND @pSmsType IN ( 'PITTRAN_RELATED_AGENT', 'PITTRAN_RELATED_AGENT_V2' )
					  )
				  )
				  AND maf.YearMth = ''
				  AND 
					(@pIsMainInCharge = mafd.IsMainInCharge OR ISNULL(@pIsMainInCharge,'N') = 'N')

			--AND mafd.wIsMainInCharge = 'Y'
			GROUP BY mafd.UsrRid,
					 mu.wUsrId,
					 mu.wCName,
					 mu.wDept,
					 md.wCName,
					 maf.AgentCodeIn,
					 ctm.TeamName,
					 mt.wName,
					 mu.wADAccount,
					 mafd.IsMainInCharge,
					 mt.wSunPeopleID

			IF EXISTS(SELECT 1 FROM @sTeamList WHERE AgentCodeIn = @sAgentCodeIn AND DeptCode = 'CENTRALCREDIT')
			BEGIN
				SET @sHasFollower = 1
			END
			ELSE
			BEGIN
				SET @sHasFollower = 0
			END

			SELECT
				UsrRid,
				UsrId,
				CName,
				DeptCode,
				DeptCName,
				TeamName,
				ADAccount,
				IsMainInCharge,
				TeamSunPeopleID
			FROM
				@sTeamList
			WHERE
				DeptCode <> 'CENTRALCREDIT'
			OR
				(@sHasFollower = 1 AND AgentCodeIn = @sAgentCodeIn)
			OR
				@sHasFollower = 0
			ORDER BY DeptCode;
		END
	END
	ELSE IF ISNULL(@pAgentCodeIn,'') <> '' 
	BEGIN
		--IF @pSmsType IN ('SMS_IOU', 'SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_FOREIGN','SMS_IOU_OPERATE','SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH') BEGIN
		IF @pSmsType IN ('SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH','SMS_ROLLTRAN_EXPIRED_HOLD') 
		BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers AS vtm WITH (nolock)
			)
			SELECT
			    mafd.wUsrRid AS UsrRid, mu.wUsrId AS UsrId, mu.wCName AS CName, mu.wDept AS DeptCode, md.wCName AS DeptCName, mt.wName AS TeamName, mu.wADAccount AS ADAccount, 
				mafd.wIsMainInCharge AS IsMainInCharge, mt.wSunPeopleID AS TeamSunPeopleID
			FROM
			   	RollsMary.dbo.mAgentFollow maf
			INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			INNER JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
			   WHERE
			   	maf.wAgentCodeIn = @pAgentCodeIn
			AND
				maf.wStatus = 'A'
			AND 
				mafd.wStatus = 'A' 
			AND 
				mu.wDept IN ('DEVELOP', 'HOUSEKEEPER')
			AND 
				(@pIsMainInCharge = mafd.wIsMainInCharge OR ISNULL(@pIsMainInCharge,'N') = 'N')
			AND maf.wYearMth = '' 
			GROUP BY mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept, md.wCName, mt.wName, mu.wADAccount, mafd.wIsMainInCharge, mt.wSunPeopleID
		END
		ELSE 
		BEGIN
			;WITH cteCreditTeam AS (
				SELECT 
					ct.RowID AS TeamRid,
					ct.TeamName,
					ctm.UserRID
				FROM dbo.CreditTeam ct
				INNER JOIN dbo.CreditTeamMember ctm
					ON ctm.TeamRid = ct.RowID
				WHERE 
					ctm.RecStatus = 'A'
					AND ct.RecStatus = 'A'
			)
			INSERT INTO @sTeamList
			(
				UsrRid,
				UsrId,
				CName,
				DeptCode,
				DeptCName,
				AgentCodeIn,
				TeamName,
				ADAccount,
				IsMainInCharge
			)
			SELECT 
				DISTINCT
					afd.UsrRid, 
					mu.wUsrId, 
					mu.wCName, 
					mu.wDept, 
					md.wCName, 
					af.AgentCodeIn,
					ctm.TeamName, 
					mu.wADAccount,
					afd.IsMainInCharge
			FROM dbo.AgentFollow af	
			INNER JOIN RollsMary.dbo.mDepartment md
				ON md.wUserLineGrp = ''
				AND md.wCode = 'CENTRALCREDIT'
				AND af.DeptRid = md.RowID
			INNER JOIN dbo.AgentFollowDtl afd
				ON afd.AgentFollowRid = af.OrgRID
				AND afd.YearMth = ''
				AND afd.[Status] = 'A'
			INNER JOIN RollsMary.dbo.mUsr mu
				ON afd.UsrRid = mu.RowID
			LEFT JOIN cteCreditTeam ctm
				ON ctm.UserRID = mu.RowID
			LEFT JOIN Rollsmary.dbo.mAgentLevel mal
				ON af.AgentCodeIn = mal.wLvlAgentCodeIn
				AND mal.wAgentCodeIn <> mal.wLvlAgentCodeIn
				AND mal.wExpireYearMth = ''
			WHERE 
				af.YearMth = ''
			AND 
				af.[Status] = 'A'
			AND
				(af.AgentCodeIn = @pAgentCodeIn OR mal.wAgentCodeIn = @pAgentCodeIn)
			AND 
				(mu.wDept = @pDepartment OR @pDepartment = '')
			AND 
				(@pIsMainInCharge = afd.IsMainInCharge OR ISNULL(@pIsMainInCharge,'N') = 'N')

			IF EXISTS(SELECT 1 FROM @sTeamList WHERE AgentCodeIn = @pAgentCodeIn)
			BEGIN
				SET @sHasFollower = 1
			END
			ELSE
			BEGIN
				SET @sHasFollower = 0
			END
			--;WITH cteAllTeamMembers AS (
			--	SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
			--	UNION ALL
			--	SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers AS vtm WITH (nolock)
			--),cteAllAgentFollow AS (
			--	SELECT maf.RowID,
   --                    maf.wAgentCodeIn	AS AgentCodeIn,
   --                    maf.wDeptRid		AS DeptRid,
   --                    maf.wTeamRid		AS TeamRid,
   --                    maf.wStatus		AS Status,
   --                    maf.wYearMth		AS YearMth,
   --                    maf.wOrgRID 		AS OrgRID
			--	FROM RollsMary.dbo.mAgentFollow AS maf
			--	WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
			--	UNION ALL
			--	SELECT af.RowID,
			--		   af.AgentCodeIn AS AgentCodeIn,
			--		   af.DeptRid     AS DeptRid,
			--		   af.TeamRid     AS TeamRid,
			--		   af.Status      AS Status,
			--		   af.YearMth     AS YearMth,
			--		   af.OrgRID      AS OrgRID
			--	FROM SUNERP.dbo.AgentFollow AS af
			--	WHERE af.Status = 'A' AND af.YearMth = ''
			--), cteAllAgentFollowDtl AS (
			--	SELECT mafd.RowID,
			--		   mafd.wAgentFollowRid AS AgentFollowRid,
			--		   mafd.wUsrRid         AS UsrRid,
			--		   mafd.wStatus         AS Status,
			--		   mafd.wYearMth        AS YearMth,
			--		   mafd.wOrgRID         AS OrgRID,
			--		   mafd.wIsMainInCharge AS IsMainInCharge,
			--		   mafd.wIsComm         AS IsComm
			--	FROM RollsMary.dbo.mAgentFollowDtl AS mafd
			--	WHERE mafd.wStatus = 'A'
			--		  AND mafd.wYearMth = ''
			--	UNION ALL
			--	SELECT afd.RowID,
			--		   afd.AgentFollowRid AS AgentFollowRid,
			--		   afd.UsrRid         AS UsrRid,
			--		   afd.Status         AS Status,
			--		   afd.YearMth        AS YearMth,
			--		   afd.OrgRID         AS OrgRID,
			--		   afd.IsMainInCharge AS IsMainInCharge,
			--		   afd.IsComm         AS IsComm
			--	FROM SUNERP.dbo.AgentFollowDtl AS afd
			--	WHERE afd.Status = 'A' AND afd.YearMth = ''
			--)
			SELECT
			    mafd.wUsrRid AS UsrRid, mu.wUsrId AS UsrId, mu.wCName AS CName, mu.wDept AS DeptCode, md.wCName AS DeptCName, mt.wName AS TeamName, mu.wADAccount AS ADAccount, 
				mafd.wIsMainInCharge AS IsMainInCharge, mt.wSunPeopleID AS TeamSunPeopleID
			FROM
			   	RollsMary.dbo.mAgentFollow maf
			INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			LEFT JOIN RollsMary.dbo.eTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			LEFT JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
			   WHERE
			   	maf.wAgentCodeIn = @pAgentCodeIn
			AND
				maf.wStatus = 'A'
			AND 
				mafd.wStatus = 'A'
			AND 
				(mu.wDept = @pDepartment OR @pDepartment = '')
			AND 
				(@pIsMainInCharge = mafd.wIsMainInCharge OR ISNULL(@pIsMainInCharge,'N') = 'N')
			AND maf.wYearMth = '' 
			GROUP BY mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept, md.wCName, mt.wName, mu.wADAccount, mafd.wIsMainInCharge, mt.wSunPeopleID
			UNION ALL
			SELECT UsrRid, UsrId, CName, DeptCode, DeptCName, TeamName, ADAccount, 
				IsMainInCharge, '' AS TeamSunPeopleID
			FROM 
				@sTeamList
			WHERE
				(@sHasFollower = 1 AND AgentCodeIn = @pAgentCodeIn)
			OR
				@sHasFollower = 0
		END
	END 
END
 
GO
