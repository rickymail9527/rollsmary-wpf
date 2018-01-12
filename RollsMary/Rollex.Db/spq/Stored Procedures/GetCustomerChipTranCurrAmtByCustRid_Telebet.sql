
CREATE PROCEDURE [spq].[GetCustomerChipTranCurrAmtByCustRid_Telebet] (@pCustomerRid BIGINT)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ROW_NUMBER() OVER (
			ORDER BY ecct.wCurrCode
			) AS wSeqRID,
		ecct.wCustomerRid,
		ecct.wCompNo,
		ecct.wCurrCode,
		SUM(CASE WHEN (ecct.wTranType = 'CR') THEN ecct.wCashChip * - 1 ELSE ecct.wCashChip END) AS wTotAmount
	FROM dbo.eCustomerChipTran ecct
	WHERE ecct.wCustomerRid = @pCustomerRid
	GROUP BY ecct.wCustomerRid,
		ecct.wCompNo,
		ecct.wCurrCode
END