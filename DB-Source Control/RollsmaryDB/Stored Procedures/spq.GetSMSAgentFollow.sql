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
    	@sAgentCodeIn varchar(14), 
        @sAccountType varchar(10), 
        @sRtn int = 0;
        
	IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'SMS_PROVIDER') = 'UO' AND 
	   (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY' AND @pSmsType IN ('SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2', 'SMS_MD_TRIP')
	BEGIN
		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wRollTranNo FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wRollTranNo FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock)
		)
		SELECT TOP 1 @sAgentCodeIn = a.wAgentCodeIn, @sAccountType = a.wAccountType
			FROM cteAllCustWinLossTran AS cwt 
				 INNER JOIN cteAllRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo 
				 INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
			WHERE cwt.RowID = @pReferRid;
	

		IF @sAgentCodeIn IS NOT NULL BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn,
                       maf.wDeptRid,
                       maf.wTeamRid,
                       maf.wStatus,
                       maf.wYearMth,
                       maf.wOrgRID 
				FROM dbo.mAgentFollow AS maf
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
				FROM dbo.mAgentFollowDtl AS mafd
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
			SELECT
		        mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount,mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
		    FROM
		    	cteAllAgentFollow maf
			INNER JOIN cteAllAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid 
			INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			INNER JOIN dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
		    WHERE
		    	maf.wAgentCodeIn = @sAgentCodeIn
			AND
				maf.wStatus = 'A'
			AND 
				mafd.wStatus = 'A' 		
			AND ((mu.wDept IN ('DEVELOP', 'HOUSEKEEPER')
			 AND @pSmsType IN ('SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_OPEN')) OR (@pSmsType IN ('SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2', 'SMS_MD_TRIP') AND mu.wDept = 'DEVELOP'))
			AND maf.wYearMth = '' 
			--AND mafd.wIsMainInCharge = 'Y'
			GROUP BY mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept, md.wCName, mt.wName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, mafd.wIsMainInCharge, mt.wSunPeopleID;
		END
	END
	ELSE IF ISNULL(@pAgentCodeIn,'') <> '' BEGIN
		--IF @pSmsType IN ('SMS_IOU', 'SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_FOREIGN','SMS_IOU_OPERATE','SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH') BEGIN
		IF @pSmsType IN ('SMS_ACCOUNTTYPE', 'SMS_ROLLING_CASH','SMS_ROLLTRAN_EXPIRED_HOLD') BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
			)
			SELECT
			    mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
			FROM
			   	dbo.mAgentFollow maf
			INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			INNER JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			INNER JOIN dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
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
			GROUP BY mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept, md.wCName, mt.wName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
			mafd.wIsMainInCharge, mt.wSunPeopleID
		END
		ELSE BEGIN
			;WITH cteAllTeamMembers AS (
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM dbo.eTeamMembers AS etm WITH (nolock)
				UNION ALL
				SELECT RowID, wUsrRID, wTeamRID, wStatus, wYearMth FROM arch.vwTeamMembers AS vtm WITH (nolock)
			), cteAllAgentFollow AS (
				SELECT maf.RowID,
                       maf.wAgentCodeIn,
                       maf.wDeptRid,
                       maf.wTeamRid,
                       maf.wStatus,
                       maf.wYearMth,
                       maf.wOrgRID 
				FROM dbo.mAgentFollow AS maf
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
				FROM dbo.mAgentFollowDtl AS mafd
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
			SELECT
			    mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, 
				mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
			FROM
			   	cteAllAgentFollow maf
			INNER JOIN cteAllAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID AND mafd.wYearMth = maf.wYearMth
			INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
			LEFT JOIN cteAllTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wTeamRID = maf.wTeamRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
			LEFT JOIN dbo.mTeam AS mt ON mt.RowID = maf.wTeamRid AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
			INNER JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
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
			GROUP BY mafd.wUsrRid, mu.wUsrId, mu.wCName, mu.wDept, md.wCName, mt.wName, mu.wADAccount, mu.wPrivateTelCountryCode, mu.wPrivateTel, mafd.wIsMainInCharge, mt.wSunPeopleID
		END
	END 
END
 



GO
