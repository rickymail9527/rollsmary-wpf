SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwBonusGift]
AS
SELECT        bg.wCompNo, mc.wCName AS wCompCName, bg.wAgentCodeIn, ag.wAgentCode, ag.wCName, bg.wType, lu.wTitle, bg.wDate, ISNULL(bg.wRollingToday, 0) 
                         AS wRollingToday, bg.wChecked, bg.wRemark
FROM            dbo.eBonusGift AS bg LEFT OUTER JOIN
                         dbo.mAgent AS ag ON bg.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mCompany AS mc ON bg.wCompNo = mc.wCompNo LEFT OUTER JOIN
                         dbo.mLookUp AS lu ON bg.wType = lu.wCode AND lu.wType = 'BONUSGIFT_TYPE'

GO
