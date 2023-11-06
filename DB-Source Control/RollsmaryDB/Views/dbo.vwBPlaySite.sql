SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwBPlaySite]
AS
SELECT        bps.wCompNo AS wGameSite, mc.wCName, bps.wCompNo, mc.wLocation, mc.wCurrCodeAvailable
FROM            dbo.mBPlaySet AS bps LEFT OUTER JOIN
                         dbo.mCompany AS mc ON bps.wCompNo = mc.wCompNo
GROUP BY bps.wCompNo, mc.wCName, mc.wStatus, mc.wLocation, mc.wCurrCodeAvailable
HAVING        (mc.wStatus = N'A')






GO
