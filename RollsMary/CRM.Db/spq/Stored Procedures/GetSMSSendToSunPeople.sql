CREATE PROCEDURE [spq].[GetSMSSendToSunPeople]
(	  
  @pReqAgentCodeIn VARCHAR(14)  --- 使用戶口
)
AS
BEGIN
    SET NOCOUNT ON;
    IF @@TRANCOUNT = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SELECT u.wADAccount 
            FROM RollsMary.dbo.mAgent AS a
            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
        WHERE a.wAgentCodeIn = @pReqAgentCodeIn 
              AND a.wAgentType = 'GAMBLERS' AND d.wCode = 'DEVELOP' AND d.wUserLineGrp = ''
              AND u.wADAccount != ''
        GROUP BY u.wADAccount;
END