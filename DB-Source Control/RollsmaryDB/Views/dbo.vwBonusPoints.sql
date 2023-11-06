SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwBonusPoints]
AS
SELECT        bp.RowID, bp.wYearMth, bp.wCurDateTime, bp.wCompNo, bp.wLineGrp, bp.wAgentCodeIn, bp.wLineRolling, bp.wPoints, bp.wExpired, DATEADD(DAY, - 1, 
                         DATEADD(MONTH, bp.wExpired, CONVERT(date, bp.wYearMth + '01', 102))) AS wExpireDate, bp.wRemark, bp.wUpdBy, bp.wUpdDt, ag.wAgentCode, ag.wCName, 
                         Usr.wCName AS wUpdByCName, ag.wAgentCode_Old
FROM            dbo.eBonusPoints AS bp INNER JOIN
                         dbo.mAgent AS ag ON ag.wAgentCodeIn = bp.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS Usr ON bp.wUpdBy = Usr.RowID

GO
