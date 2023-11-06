SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CRM_GetSMSAgentFollowTel]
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
    	@sAgentCodeIn varchar(14), 
        @sAccountType varchar(10), 
        @sRtn int = 0;

	DECLARE @sResult TABLE(
		wIDType VARCHAR(30),
		wSunPeopleID VARCHAR(50),
		wIsMainInCharge CHAR(1),
		wTeamRID BIGINT,
        wTeamName NVARCHAR(40)
	)	
	/*
	SELECT * FROM @sResult AS sr
	--*/
        
	IF ISNULL(@pAgentCodeIn,'') <> '' BEGIN
		--IF @pSmsType IN ('SMS_IOU', 'SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_FOREIGN','SMS_IOU_OPERATE','SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH') BEGIN
		IF @pSmsType IN ('SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH','SMS_ROLLTRAN_EXPIRED_HOLD') BEGIN

			INSERT INTO @sResult
			(
			    wIDType,
			    wSunPeopleID,
			    wIsMainInCharge,
			    wTeamRID,
				wTeamName
			)
			SELECT
			 --   mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				--mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
				'AD', mu.wADAccount, mafd.wIsMainInCharge, maf.wTeamRid, mt.wName
			FROM
			   	RollsMary.dbo.mAgentFollow maf
			INNER JOIN RollsMary.dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			INNER JOIN RollsMary.dbo.eTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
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
			GROUP BY mu.wADAccount, mafd.wIsMainInCharge, maf.wTeamRid, mt.wName
		END
		ELSE BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM RollsMary.arch.vwTeamMembers AS vtm WITH (nolock)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn,
                       maf.wDeptRid,
                       maf.wTeamRid,
                       maf.wStatus,
                       maf.wYearMth,
                       maf.wOrgRID 
				FROM RollsMary.dbo.mAgentFollow AS maf
				WHERE maf.wStatus = 'A' AND maf.wYearMth = ''
				UNION ALL
				SELECT af.RowID,
					   af.AgentCodeIn AS wAgentCodeIn,
					   af.DeptRid     AS wDeptRid,
					   af.TeamRid     AS wTeamRid,
					   af.Status      AS wStatus,
					   af.YearMth     AS wYearMth,
					   af.OrgRID      AS wOrgRID
				FROM SUNERP.dbo.AgentFollow AS af
				WHERE af.Status = 'A' AND af.YearMth = ''
			), cteAllAgentFollowDtl AS (
				SELECT mafd.RowID,
                       mafd.wAgentFollowRid,
                       mafd.wUsrRid,
                       mafd.wStatus,
                       mafd.wYearMth,
                       mafd.wOrgRID,
                       mafd.wIsMainInCharge,
                       mafd.wIsComm
				FROM RollsMary.dbo.mAgentFollowDtl AS mafd
				WHERE mafd.wStatus = 'A' AND mafd.wYearMth = ''
				UNION ALL
				SELECT afd.RowID,
					   afd.AgentFollowRid AS wAgentFollowRid,
					   afd.UsrRid         AS wUsrRid,
					   afd.Status         AS wStatus,
					   afd.YearMth        AS wYearMth,
					   afd.OrgRID         AS wOrgRID,
					   afd.IsMainInCharge AS wIsMainInCharge,
					   afd.IsComm         AS wIsComm
				FROM SUNERP.dbo.AgentFollowDtl AS afd
				WHERE afd.Status = 'A' AND afd.YearMth = ''
			)
			--SELECT
			 --   mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				--mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
			INSERT INTO @sResult
			(
			    wIDType,
			    wSunPeopleID,
			    wIsMainInCharge,
			    wTeamRID,
				wTeamName
			)
			SELECT
			 --   mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				--mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
				'AD', mu.wADAccount, mafd.wIsMainInCharge, maf.wTeamRid, mt.wName
			FROM
			   	cteAllAgentFollow maf
			INNER JOIN cteAllAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			LEFT JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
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
			GROUP BY mu.wADAccount, mafd.wIsMainInCharge, maf.wTeamRid, mt.wName
		END
	END
	
	INSERT INTO @sResult
	(
	    wIDType,
	    wSunPeopleID,
	    wIsMainInCharge,
	    wTeamRID,
		wTeamName
	)
	SELECT 'GROUP', ust.Tel, MAX(sr.wIsMainInCharge), sr.wTeamRID, sr.wTeamName
	FROM @sResult AS sr
	INNER JOIN SUNERP.dbo.UsrSMSTel AS ust ON sr.wTeamRID = ust.RefRID AND ust.RefTable = 'mTeam' AND ust.SMSGrp = ''
	WHERE wIDType = 'AD'
	GROUP BY sr.wTeamRID, ust.Tel, sr.wTeamName

	SELECT wIDType, wSunPeopleID, wIsMainInCharge, wTeamRID, wTeamName FROM @sResult
END

GO
