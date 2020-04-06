SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerChipTranReturn]
	@pRefNo AS nvarchar(15)
AS
	SET NOCOUNT ON;
	SET @pRefNo = ISNULL(@pRefNo,'')

	;WITH  cteAllCustomerChipTran AS
	(
		SELECT RowID, wRefNo, wTranType, wCompNo, wAgentCodeIn, wUpdBy, wAuthBy, wCustomerRid, wCurrCode FROM dbo.eCustomerChipTran AS ecct
		UNION
		SELECT RowID, wRefNo, wTranType, wCompNo, wAgentCodeIn, wUpdBy, wAuthBy, wCustomerRid, wCurrCode FROM arch.vwCustomerChipTran AS vcct
	),cteVwCustomerChipTran
	    AS (
			SELECT
			ct.RowID, ct.wRefNo,ct.wTranType
			--------------------------------
			FROM
			cteAllCustomerChipTran ct WITH (NOLOCK)
			LEFT JOIN
			mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
			LEFT JOIN
			mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
			mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
			LEFT JOIN
			mUsr uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID
			LEFT JOIN
			(SELECT 
				wCustomerRID, mab.wCurrCode,mc2.wLocationGrp, SUM(mab.wTelBChip) AS wTotalCashChip 
			FROM 
				mCustomerBal mab WITH (NOLOCK)
			INNER JOIN 
				mCompany mc2 ON mab.wCompNo = mc2.wCompNo
			GROUP BY wCustomerRID, mab.wCurrCode,mc2.wLocationGrp) AS ctAll ON ct.wCustomerRid = ctAll.wCustomerRID AND m.wLocationGrp = ctAll.wLocationGrp AND ct.wCurrCode = ctAll.wLocationGrp
			LEFT JOIN 
			mCustomer mc on ct.wCustomerRid=mc.RowID
			LEFT JOIN
			mCurrency AS cu ON ct.wCurrCode =  cu.wCurrCode
		)
		SELECT COUNT(*) AS RecordCount
			FROM cteVwCustomerChipTran
			WHERE (@pRefNo='' OR wRefNo = @pRefNo) AND
			      (wTranType LIKE '%R')
			
RETURN 0
GO
