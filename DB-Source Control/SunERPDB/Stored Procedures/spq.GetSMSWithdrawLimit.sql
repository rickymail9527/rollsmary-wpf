SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSWithdrawLimit](
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;


	SELECT @pAgentCodeIn AS AgentCodeIn, mal.wLabelTitle AS CFLabel 
	FROM RollsMary.dbo.mAgentIdentity    AS mai
    LEFT JOIN RollsMary.dbo.mDepartment  AS md
        ON md.RowID = mai.wDeptRid
    INNER JOIN RollsMary.dbo.mAgentLabel AS mal
        ON mal.wLabelCode = mai.wType
           AND
           (
               mal.wDepartmentCD = md.wCode
               OR mal.wDepartmentCD = 'SYSTEM'
           )
    WHERE mai.wValue = 'Y'
          AND mai.wAgentCodeIn = @pAgentCodeIn
          AND mai.wType IN ( 'CF_INACTIVE', 'CF_NON_STANDARD' )
	ORDER BY mal.wLabelTitle DESC

END;

GO
