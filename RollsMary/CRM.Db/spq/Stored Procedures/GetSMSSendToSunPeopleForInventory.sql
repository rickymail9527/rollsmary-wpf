CREATE PROCEDURE [spq].[GetSMSSendToSunPeopleForInventory]
(	  
    @pAgentCodeIn VARCHAR(14)  --- 使用戶口
)
AS
BEGIN
    SET NOCOUNT ON;

    IF @@TRANCOUNT = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    SET @pAgentCodeIn = NULLIF(@pAgentCodeIn, '');

    SELECT
        u.RowID,
        u.wCName,
        u.wName,
        u.wADAccount
    FROM RollsMary.dbo.mAgent AS a
    INNER JOIN RollsMary.dbo.mAgentFollow AS f ON f.wAgentCodeIn = a.wAgentCodeIn AND f.wStatus = 'A'
    INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON l.wAgentFollowRid = f.RowID AND l.wStatus = 'A'
    INNER JOIN RollsMary.dbo.mDepartment AS d ON d.RowID = f.wDeptRid
    INNER JOIN RollsMary.dbo.mUsr AS u ON u.RowID = l.wUsrRid
    WHERE (@pAgentCodeIn IS NOT NULL AND a.wAgentCodeIn = @pAgentCodeIn) 
        AND NULLIF(f.wYearMth, '') IS NULL
        AND NULLIF(l.wYearMth, '') IS NULL
        AND NULLIF(d.wUserLineGrp, '') IS NULL
        AND d.wCode IN ('DEVELOP', 'HOUSEKEEPER') -- MD、VIP

    END