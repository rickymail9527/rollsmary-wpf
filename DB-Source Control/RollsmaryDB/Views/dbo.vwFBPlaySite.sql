SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwFBPlaySite]
AS
SELECT        bps.wCompNo AS wGameSite, mc.wCName, bps.wCompNo
FROM            dbo.mFBPlaySet AS bps LEFT OUTER JOIN
                         dbo.mCompany AS mc ON bps.wCompNo = mc.wCompNo
GROUP BY bps.wCompNo, mc.wCName, mc.wStatus
HAVING        (mc.wStatus = N'A')






GO
