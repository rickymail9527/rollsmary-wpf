SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwPropsChipTran]
AS
SELECT        RowID, wCompNo, wCageCodeIn, wEPlayType, wType, wDate, wCurDateTime, wShift, wTranType, wChipCode, wCurrCode, wAmount, wRemark, wChipTranRid, wRollTranRid, wResponseStatus, wUpdBy, wUpdDt
FROM            dbo.ePropsChipTran AS pct
WHERE        (1 = 0)
GO
