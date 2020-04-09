SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerChipTranByCustRid] @pCustomerRid BIGINT
AS
BEGIN
	SET NOCOUNT ON;;

	WITH cteAllCustomerChipTran AS
	(
		SELECT RowID, wCurDateTime, wCashChip, wType, wCustomerRid, wCurrCode, wCompNo, wAgentCodeIn, wUpdBy, wAuthBy
		FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wCurDateTime, wCashChip, wType, wCustomerRid, wCurrCode, wCompNo, wAgentCodeIn, wUpdBy, wAuthBy 
		FROM arch.vwCustomerChipTran AS vcct
	), cteData
	AS (
		SELECT ct.RowID, ct.wCurDateTime, mc.wCustCName AS wDepositor, a.wAgentCode_Display, a.wCName AS 
			wAgentCName, ct.wCashChip, ct.wType, u.wCName AS wUserName, ct.wCustomerRid AS wCustomerRowID, 
			mc.wTelbCustomerID, ct.wCurrCode
		--------------------------------
		FROM cteAllCustomerChipTran ct WITH (NOLOCK)
		LEFT JOIN mCompany m WITH (NOLOCK)
			ON m.wCompNo = ct.wCompNo
		LEFT JOIN mAgent a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN mUsr u WITH (NOLOCK)
			ON ct.wUpdBy = u.RowID
		LEFT JOIN mUsr uu WITH (NOLOCK)
			ON ct.wAuthBy = uu.RowID
		LEFT JOIN (
			SELECT wCustomerRID, mab.wCurrCode, mc2.wLocationGrp, SUM(mab.wTelBChip) AS wTotalCashChip
			FROM mCustomerBal mab WITH (NOLOCK)
			INNER JOIN mCompany mc2
				ON mab.wCompNo = mc2.wCompNo
			GROUP BY wCustomerRID, mab.wCurrCode, mc2.wLocationGrp
			) AS ctAll
			ON ct.wCustomerRid = ctAll.wCustomerRID
				AND m.wLocationGrp = ctAll.wLocationGrp
				AND ct.wCurrCode = ctAll.wLocationGrp
		LEFT JOIN mCustomer mc
			ON ct.wCustomerRid = mc.RowID
		LEFT JOIN mCurrency AS cu
			ON ct.wCurrCode = cu.wCurrCode
		)
	SELECT RowID, wCustomerRowID, wCurDateTime, wTelbCustomerID, wDepositor, wAgentCode_Display, 
		wAgentCName, wCashChip, wType, wUserName
	FROM cteData
	WHERE wCustomerRowID = @pCustomerRid
	ORDER BY wCurDateTime
END
GO
