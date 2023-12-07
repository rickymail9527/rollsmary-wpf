SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwFBPlaySet]
AS
SELECT        bps.RowID, bps.wCompNo, bps.wCapitalType, bps.wCustType, bps.wAgentRatio, bps.wShareRatio, bps.wCommRate, bps.wEffectDate, ISNULL(bps.wExpireDate, 
                         DATEADD(hour, 9, getutcdate())) AS wExpireDate, bps.wUpdBy, bps.wUpdDt, mc.wCName, mu.wCName AS wUpdByCName
FROM            dbo.mFBPlaySet AS bps LEFT OUTER JOIN
                         dbo.mCompany AS mc ON bps.wCompNo = mc.wCompNo LEFT OUTER JOIN
                         dbo.mUsr AS mu ON bps.wUpdBy = mu.RowID

GO
