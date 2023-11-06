SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUnCompletedApprovedAgentApplicationCount] 
(
	@pDeptCode VARCHAR(30)
)
AS
    BEGIN
        SET NOCOUNT ON;

	SELECT  
		COUNT(1) AS Total
	FROM dbo.AgentApplication aga
	WHERE
		(@pDeptCode = 'CAGE' AND aga.RecStatus = 'A' AND aga.RecType IN ('ACCOUNT_APP', 'CREDIT_APP', 'SHARE_APP'))
	OR
		(@pDeptCode = 'MEMBER' AND aga.RecStatus IN ('A', 'F') AND aga.RecType = 'POINT_APP')
	OR
		(@pDeptCode = 'CENTRALCREDIT' AND aga.RecStatus IN ('A', 'F') AND aga.RecType IN ('PENALTY_APP', 'RETURNCOMM_APP'))
	OR
		(@pDeptCode = 'ACCOUNT' AND aga.RecStatus IN ('A', 'F') AND aga.RecType IN ('SPECIFICCOMM_APP','RETURNCOMM_APP'))
    END;
GO
