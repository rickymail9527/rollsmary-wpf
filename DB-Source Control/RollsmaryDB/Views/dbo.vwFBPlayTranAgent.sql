SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwFBPlayTranAgent]
AS
SELECT        eft.RowID, eft.wFBPlayTranRID, eft.wAgentCodeIn, eft.wRatio, eft.wCommRate, eft.wUpdBy, eft.wUpdDt, 
                         (CASE WHEN eft.wParticipantName != '' THEN eft.wParticipantName ELSE m.wCName END) AS wCName, eft.wParticipantType, eft.wParticipantName, m.wAgentCode, 
                         m.wAgentCode_Old, m.wSex, m.wAgentLevel, m.wStatus, m.wStoreLock, m.wStoreNegative, m.wCageCodeIn, m.wRemark, m.wSort1, m.wSort2, m.wSort3, 
                         ISNULL(eft.wShareRatio, 0) AS wShareRatio
FROM            dbo.eFBPlayTranAgent AS eft LEFT OUTER JOIN
                         dbo.mAgent AS m ON eft.wAgentCodeIn = m.wAgentCodeIn

GO
