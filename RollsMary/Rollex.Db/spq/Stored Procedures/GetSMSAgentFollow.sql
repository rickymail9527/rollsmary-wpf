CREATE PROCEDURE [spq].[GetSMSAgentFollow]
(
	@pSmsType		varchar(50),
	@pReferRid		bigint
)
AS
BEGIN
	DECLARE 
    	@sAgentCodeIn varchar(14), 
        @sAccountType varchar(10), 
        @sRtn int = 0;
        
	IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'SMS_PROVIDER') = 'UO' AND 
	   (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY' AND @pSmsType IN ('SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_OPEN')
	BEGIN
		SELECT TOP 1 @sAgentCodeIn = a.wAgentCodeIn, @sAccountType = a.wAccountType
			FROM dbo.eCustWinLossTran AS cwt 
				 INNER JOIN dbo.eRollTran AS rt ON cwt.wRollTranNo = rt.wTranNo 
				 INNER JOIN dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn
			WHERE cwt.RowID = @pReferRid;

		IF @sAgentCodeIn IS NOT NULL
		BEGIN
			IF @sAccountType IN ('3', '4', '5', '6', '7') OR (SELECT COUNT(1) FROM dbo.eCreditTran WHERE wAgentCodeIn = @sAgentCodeIn AND wCapitalAmt > 0 AND wStatus = 'O') > 0
				SET @sRtn = 1;

				PRINT @sAgentCodeIn;
				PRINT @sAccountType;
		END
	END

	IF @sRtn = 1 BEGIN
    	SELECT
            mafd.wUsrRid, mu.wCName, mu.wDept AS wDeptCode, md.wCName AS wDeptCName, mt.wName AS wTeamName, mu.wADAccount, mafd.wIsMainInCharge, mt.wSunPeopleID AS wTeamSunPeopleID
        FROM
        	dbo.mAgentFollow maf
		INNER JOIN dbo.mAgentFollowDtl mafd ON mafd.wAgentFollowRid = maf.RowID
		INNER JOIN dbo.mUsr mu ON mu.RowID = mafd.wUsrRid
		INNER JOIN dbo.eTeamMembers AS etm ON etm.wUsrRID = mafd.wUsrRid AND etm.wStatus = 'A' AND ISNULL(etm.wYearMth, '') = ''
		INNER JOIN dbo.mTeam AS mt ON mt.RowID = etm.wTeamRID AND mt.wStatus = 'A' AND ISNULL(mt.wYearMth, '') = ''
		INNER JOIN dbo.mDepartment AS md ON md.wCode = mu.wDept
        WHERE
        	maf.wAgentCodeIn = @sAgentCodeIn
		AND
			maf.wStatus = 'A'
		AND 
			mafd.wStatus = 'A' 
		AND mu.wDept IN ('DEVELOP', 'HOUSEKEEPER')
		
    END
END