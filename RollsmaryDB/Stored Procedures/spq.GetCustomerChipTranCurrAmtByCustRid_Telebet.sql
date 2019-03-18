SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerChipTranCurrAmtByCustRid_Telebet] (@pCustomerRid BIGINT)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wCustomerRid, wCompNo, wCurrCode, wTranType, wCashChip FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wCustomerRid, wCompNo, wCurrCode, wTranType, wCashChip FROM arch.vwCustomerChipTran AS vcct
	)
	SELECT ROW_NUMBER() OVER (
			ORDER BY ecct.wCurrCode
			) AS wSeqRID,
		ecct.wCustomerRid,
		ecct.wCompNo,
		ecct.wCurrCode,
		SUM(CASE WHEN (ecct.wTranType = 'CR') THEN ecct.wCashChip * - 1 ELSE ecct.wCashChip END) AS wTotAmount
	FROM cteAllCustomerChipTran ecct
	WHERE ecct.wCustomerRid = @pCustomerRid
	GROUP BY ecct.wCustomerRid,
		ecct.wCompNo,
		ecct.wCurrCode
END
GO
