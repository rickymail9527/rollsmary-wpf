SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRemittanceTran_ByRowID]
	@pRowId bigint
AS
BEGIN
	/*
		版面：其他-> 匯款管理
			
	*/
     WITH cteAllRemittanceTran AS (
	   SELECT ert.RowID,
			ert.wRefNo,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wCurDateTime,
			ert.wDate,
			ert.wShift,
			ert.wAgentCodeIn,
			ert.wTranType,
			ert.wFromCurrCode,
			ert.wAmount,
			ert.wFromFxRate,
			ert.wFromFxRateDiv,
			ert.wToCurrCode,
			ert.wHandlingRate,
			ert.wHandlingAmt,
			ert.wTrasferredAmt,
			ert.wSysRemark,
			ert.wPeriodCodeIn,
			ert.wUpdBy,
			ert.wUpdDt,
			ert.wInputDate,
			ert.wLocation,
			ert.wStore,
			ert.wRemark,
			ert.wIsVoid,
			ert.wExchangeStatus,
			ert.wAuthBy,
			ert.wGuid ,
			ert.wMoneyChanger
	   FROM dbo.eRemittanceTran AS ert
	   UNION ALL
	   SELECT vrt.RowID,
			vrt.wRefNo,
			vrt.wCompNo,
			vrt.wCageCodeIn,
			vrt.wCurDateTime,
			vrt.wDate,
			vrt.wShift,
			vrt.wAgentCodeIn,
			vrt.wTranType,
			vrt.wFromCurrCode,
			vrt.wAmount,
			vrt.wFromFxRate,
			vrt.wFromFxRateDiv,
			vrt.wToCurrCode,
			vrt.wHandlingRate,
			vrt.wHandlingAmt,
			vrt.wTrasferredAmt,
			vrt.wSysRemark,
			vrt.wPeriodCodeIn,
			vrt.wUpdBy,
			vrt.wUpdDt,
			vrt.wInputDate,
			vrt.wLocation,
			vrt.wStore,
			vrt.wRemark,
			vrt.wIsVoid,
			vrt.wExchangeStatus,
			vrt.wAuthBy,
			vrt.wGuid ,
			vrt.wMoneyChanger
			FROM arch.vwRemittanceTran AS vrt
    )
    SELECT r.RowID,r.wRefNo, r.wCompNo, c.wCName as wCompCName, r.wCageCodeIn, r.wCurDateTime, r.wDate, 
    r.wShift, r.wAgentCodeIn, a.wAgentCode as wAgentCode,r.wTranType, r.wFromCurrCode, fmCurr.wCName as wFromCurrCName, fmCurr.wEName as wFromCurrEName, r.wAmount, 
    r.wFromFxRate, r.wFromFxRateDiv, r.wToCurrCode, toCurr.wCName as wToCurrCName, toCurr.wEName as wToCurrEName, r.wHandlingRate, 
    r.wHandlingAmt, r.wTrasferredAmt, r.wSysRemark, r.wPeriodCodeIn, 
    r.wUpdBy, r.wUpdDt, r.wInputDate, r.wStore, r.wLocation, r.wRemark, r.wExchangeStatus, r.wGuid, r.wIsVoid, r.wAuthBy, r.wMoneyChanger
FROM
		cteAllRemittanceTran AS r
	INNER JOIN
		mAgent AS a ON r.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		mCompany AS c ON r.wCompNo = c.wCompNo
	INNER JOIN
		mCurrency fmCurr on r.wFromCurrCode = fmCurr.wCurrCode
	INNER JOIN
		mCurrency toCurr on r.wToCurrCode = toCurr.wCurrCode

	
	WHERE r.RowID = @pRowId AND r.wIsVoid = 'N';

END


GO
