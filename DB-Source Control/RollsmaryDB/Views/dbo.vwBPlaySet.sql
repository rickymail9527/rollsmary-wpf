SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwBPlaySet]
--2020-01-03, OP#35022, mBPlaySet 加wYearMth
AS
SELECT        bps.RowID, bps.wCompNo,bps.wYearMth, bps.wPlayType, bps.wCapitalType, bps.wCustType, bps.wAgentRatio, bps.wShareRatio, bps.wCommRate, bps.wEffectDate, ISNULL(bps.wExpireDate, 
                         DATEADD(hour, 9, getutcdate())) AS wExpireDate, bps.wUpdBy, bps.wUpdDt, mc.wCName, mu.wCName AS wUpdByCName, bps.wForeignType, 
                         bps.wForeignCommRate, ISNULL(bps.wChipCode, '') AS wChipCode, ISNULL(bps.wCurrCode, '') AS wCurrCode, ISNULL(bps.wConsumeRate, 0) AS wConsumeRate
FROM            dbo.mBPlaySet AS bps LEFT OUTER JOIN
                         dbo.mCompany AS mc ON bps.wCompNo = mc.wCompNo LEFT OUTER JOIN
                         dbo.mUsr AS mu ON bps.wUpdBy = mu.RowID









GO
