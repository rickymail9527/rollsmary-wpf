SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4UnFinishedComplaintAdviceCnt]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN;
    SET NOCOUNT ON;

    WITH cteComplaintNAdvice AS
    (
        SELECT 'ADVICE' AS wType
        FROM CRM.dbo.eAdvice AS ea
        WHERE ea.wAdviceStatus IN ( N'INPROGRESS', N'OPEN' )
              AND ea.wAgentCodeIn = @pAgentCodeIn
			  AND ea.wStatus = 'A'
        UNION ALL
        SELECT 'COMPLAINT' AS wType
        FROM CRM.dbo.eComplaint AS ec
        WHERE ec.wComplaintStatus IN ( N'PROGRESS', N'UNTREATED' )
              AND ec.wAgentCodeIn = @pAgentCodeIn
			  AND ec.wStatus = 'A'
    )
    SELECT cca.wType,
           COUNT(1) AS wCnt
    FROM cteComplaintNAdvice AS cca
    GROUP BY cca.wType;
END;

GO
