SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwAgentLock]
AS
SELECT        al.wCompNo, mc.wCName AS wCompCName, al.wActionCode, lu.wTitle, al.wUpdDt, al.wAgentCodeIn, ag1.wAgentCode, ag1.wCName, al.wUpdBy, 
                         usr1.wCName AS wUpdByCName, al.wAuthID, usr2.wCName AS wAuthCName, ISNULL(al.wRemark, '') AS wRemark, al.wHasIVR
FROM            dbo.eAgentLock AS al LEFT OUTER JOIN
                         dbo.mLookUp AS lu ON lu.wType = 'AgentLockType' AND lu.wCode = al.wActionCode LEFT OUTER JOIN
                         dbo.mAgent AS ag1 ON al.wAgentCodeIn = ag1.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS usr1 ON al.wUpdBy = usr1.RowID LEFT OUTER JOIN
                         dbo.mUsr AS usr2 ON al.wAuthID = usr2.RowID LEFT OUTER JOIN
                         dbo.mCompany AS mc ON al.wCompNo = mc.wCompNo
WHERE        (al.wAuthID IS NOT NULL)
GO
