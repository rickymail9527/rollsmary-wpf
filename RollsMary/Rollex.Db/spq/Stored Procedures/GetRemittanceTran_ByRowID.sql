CREATE PROCEDURE [spq].[GetRemittanceTran_ByRowID]
	@pRowId bigint
AS
BEGIN
	/*
		版面：其他-> 匯款管理
			
	*/
	SELECT r.RowID,r.wRefNo, r.wCompNo, c.wCName as wCompCName, r.wCageCodeIn, r.wCurDateTime, r.wDate, 
    r.wShift, r.wAgentCodeIn, a.wAgentCode as wAgentCode,r.wTranType, r.wFromCurrCode, fmCurr.wCName as wFromCurrCName, fmCurr.wEName as wFromCurrEName, r.wAmount, 
    r.wFromFxRate, r.wFromFxRateDiv, r.wToCurrCode, toCurr.wCName as wToCurrCName, toCurr.wEName as wToCurrEName, r.wHandlingRate, 
    r.wHandlingAmt, r.wTrasferredAmt, r.wSysRemark, r.wPeriodCodeIn, 
    r.wUpdBy, r.wUpdDt, r.wInputDate, r.wStore, r.wLocation, r.wRemark, r.wExchangeStatus, r.wGuid, r.wIsVoid, r.wAuthBy
FROM
		eRemittanceTran AS r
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