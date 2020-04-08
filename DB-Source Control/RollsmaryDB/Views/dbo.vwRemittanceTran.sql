SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwRemittanceTran]
AS
SELECT        remit.RowID, remit.wCompNo, c.wCName AS wCompCName, remit.wCageCodeIn, remit.wCurDateTime, remit.wDate, remit.wShift, remit.wAgentCodeIn, a.wAgentCode, 
                         a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, remit.wTranType, remit.wFromCurrCode, fmCurr.wCName AS wFromCurrCName, 
                         fmCurr.wEName AS wFromCurrEName, remit.wAmount, remit.wFromFxRate, remit.wFromFxRateDiv, remit.wToCurrCode, toCurr.wCName AS wToCurrCName, 
                         toCurr.wEName AS wToCurrEName, remit.wHandlingRate, remit.wHandlingAmt, remit.wTrasferredAmt, remit.wSysRemark, remit.wPeriodCodeIn, remit.wUpdBy, 
                         remit.wUpdDt, remit.wInputDate, u.wCName AS wUpdByCName, ISNULL(store.wTitle, '') AS wStore, ISNULL(loc.wTitle, '') AS wLocation, remit.wRemark
FROM            dbo.eRemittanceTran AS remit INNER JOIN
                         dbo.mAgent AS a ON remit.wAgentCodeIn = a.wAgentCodeIn INNER JOIN
                         dbo.mCompany AS c ON remit.wCompNo = c.wCompNo LEFT OUTER JOIN
                         dbo.mUsr AS u ON remit.wUpdBy = u.RowID INNER JOIN
                         dbo.mCurrency AS fmCurr ON remit.wFromCurrCode = fmCurr.wCurrCode INNER JOIN
                         dbo.mCurrency AS toCurr ON remit.wToCurrCode = toCurr.wCurrCode LEFT OUTER JOIN
                         dbo.mLookUp AS store ON store.wCode = remit.wStore AND store.wType = 'REMIT_STORE' LEFT OUTER JOIN
                         dbo.mLookUp AS loc ON loc.wCode = remit.wLocation AND loc.wType = 'REMIT_LOC'
WHERE        (remit.wIsVoid = 'N')
GO
