SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [eli].[vwAgentHasNoTranWithin45Days]
AS
WITH cte45HasRolling AS (SELECT        rd.wAgentCodeIn, SUM(rd.wRolling) AS wROlling
                                                          FROM            dbo.eRollTranDtl AS rd INNER JOIN
                                                                                    dbo.eRollTran AS rt ON rt.wTranNo = rd.wTranNo
                                                          WHERE        (rd.wRollDateTime >= DATEADD(DAY, - 45, GETDATE())) AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E'))
                                                          GROUP BY rd.wAgentCodeIn), cteNoChipTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eChipTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoCapitalTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eCapitalTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoExpTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eExpTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoIOUTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eIOUTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoSIOUTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eSpecialIOUTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteExcludeLineGrp AS
    (SELECT        wLineGrp
      FROM            dbo.mCompanyLineGrp AS clg
      WHERE        (wExpireYearMth = '') AND (wLineGrp <> ''))
    SELECT        a.wAgentCode_Display, a.wCName, a.wTel
     FROM            dbo.mAgent AS a LEFT OUTER JOIN
                              cte45HasRolling AS r ON a.wAgentCodeIn = r.wAgentCodeIn LEFT OUTER JOIN
                              cteNoChipTran AS ct ON a.wAgentCodeIn = ct.wAgentCodeIn LEFT OUTER JOIN
                              cteNoCapitalTran AS cap ON a.wAgentCodeIn = cap.wAgentCodeIn LEFT OUTER JOIN
                              cteNoExpTran AS exp ON a.wAgentCodeIn = exp.wAgentCodeIn LEFT OUTER JOIN
                              cteNoIOUTran AS iou ON a.wAgentCodeIn = iou.wAgentCodeIn LEFT OUTER JOIN
                              cteNoSIOUTran AS siou ON a.wAgentCodeIn = siou.wAgentCodeIn LEFT OUTER JOIN
                              cteExcludeLineGrp AS lg ON a.wLineGrp = lg.wLineGrp
     WHERE        (a.wType = 'AGENT') AND (a.wStatus = 'A') AND (a.wAgentLevel >= 3) AND (r.wAgentCodeIn IS NULL) AND (ct.wAgentCodeIn IS NULL) AND 
                              (cap.wAgentCodeIn IS NULL) AND (exp.wAgentCodeIn IS NULL) AND (iou.wAgentCodeIn IS NULL) AND (siou.wAgentCodeIn IS NULL) AND (lg.wLineGrp IS NULL)




GO
