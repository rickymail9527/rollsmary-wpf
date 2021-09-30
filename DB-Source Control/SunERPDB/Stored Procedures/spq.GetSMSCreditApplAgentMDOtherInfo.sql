SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSCreditApplAgentMDOtherInfo]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    WITH cteOtherInfo AS
    (
        SELECT eamoi.RowID,
               eamoi.OtherComp       AS OtherComp,
               eamoi.StartDateTime   AS StartDateTime,
               eamoi.EndDateTime     AS EndDateTime,
               eamoi.OperateTopAmt   AS OperateTopAmt,
               eamoi.OperateAvgAmt   AS OperateAvgAmt,
               eamoi.RollingMonthAmt AS RollingMonthAmt,
			   eamoi.DetailValue     AS DetailValue,
			   eamoi.DetailRemark	  AS DetailRemark,
               eamoi.CapitalAmt      AS CapitalAmt,
               eamoi.CreditAmt       AS CreditAmt,
               eamoi.OutstandingAmt  AS OutstandingAmt,
               eamoi.Remark          AS Remark
        FROM dbo.AgentMD                AS eam
        INNER JOIN dbo.AgentMDOtherInfo AS eamoi
            ON eamoi.RefRID = eam.RowID
        WHERE eamoi.Category = 'OTHERROLLING'
              AND eam.AgentCodeIn = @pAgentCodeIn
    )
    SELECT oi.RowID,
           ISNULL(oc.Title, '') AS OtherComp,
           oi.StartDateTime,
           oi.EndDateTime,
           oi.OperateTopAmt,
           oi.OperateAvgAmt,
           oi.RollingMonthAmt,
		   oi.DetailValue,
		   oi.DetailRemark,
           oi.CapitalAmt,
           oi.CreditAmt,
           oi.OutstandingAmt,
           oi.Remark
    FROM cteOtherInfo        AS oi
    LEFT JOIN dbo.LookUpItem AS oc
        ON oc.RecCode = oi.OtherComp
           AND oc.RecType = 'MDCOMP';
END;

GO
