
CREATE PROCEDURE [spq].[GetTelebetRollingRequest] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pChipCode VARCHAR(10),
	@pCurrCode VARCHAR(3)
	)
AS
BEGIN
	SELECT etrr.RowID,
		etrr.wCompNo,
		etrr.wCageCodeIn,
		mc.wCName AS wCageCName,
		etrr.wCurDateTime,
		etrr.wTranNo,
		etrr.wCustomerRid,
		mc2.wCustCName,
		ISNULL(mc2.wTelbCustomerID, '') AS wTelbCustomerID,
		ert.wAgentCodeIn,
		ert.wCardCode,
		etrr.wRollTranRid,
		etrr.wChipCode,
		etrr.wCurrCode,
		etrr.wAmount,
		etrr.wStatus,
		etrr.wTableDesc,
		etrr.wRequestUpdBy,
		mu.wCName AS wRequestByCName,
		etrr.wUpdBy,
		mu2.wCName AS wUpdByCName,
		etrr.wUpdDt
	FROM dbo.eTelebetRollingRequest etrr
	INNER JOIN dbo.eRollTran ert
		ON ert.RowID = etrr.wRollTranRid
	LEFT JOIN dbo.mCage mc
		ON mc.wCageCodeIn = etrr.wCageCodeIn
	LEFT JOIN dbo.mUsr mu
		ON wRequestUpdBy = mu.RowID
	LEFT JOIN dbo.mUsr mu2
		ON etrr.wUpdBy = mu2.RowID
	LEFT JOIN dbo.mCustomer mc2
		ON etrr.wCustomerRid = mc2.RowID
	WHERE (
			etrr.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			etrr.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
		AND (
			etrr.wChipCode = @pChipCode
			OR @pChipCode = ''
			)
		AND (
			etrr.wCurrCode = @pCurrCode
			OR @pCurrCode = ''
			)
END