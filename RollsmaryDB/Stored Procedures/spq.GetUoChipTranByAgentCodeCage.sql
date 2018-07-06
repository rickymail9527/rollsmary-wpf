SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoChipTranByAgentCodeCage]
(
 @pAgentCodeIn		varchar(14),
 @pType				varchar(2),
 @pDate				DateTime,  
 @pCurrCode			varchar(3), 
 @pLocationGrp		varchar(15)
)
AS
BEGIN	
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wCashChip, wGrpTotAmt_Cash, wCurDateTime, wRefNo, wCurrCode, wType, wStatus,
		wIsInternal, wLastSettleDate, wCustomerRid
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wAgentCodeIn, wTranType, wCashChip, wGrpTotAmt_Cash, wCurDateTime, wRefNo, wCurrCode, wType, wStatus,
		wIsInternal, wLastSettleDate, wCustomerRid 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	SELECT ct.RowID,m.wLocationGrp AS wCompLocationGrp,ct.wCompNo,ct.wAgentCodeIn,m.wCName AS wCompCName,a.wAgentCode,a.wCName AS wAgentCName,
		   ISNULL(mc.wCustCName,'') AS wDepositor,ct.wTranType,ct.wCashChip,ct.wGrpTotAmt_Cash,ct.wCurDateTime,ct.wRefNo,ct.wCurrCode,
		   ct.wType,ct.wStatus,ct.wIsInternal,ct.wLastSettleDate
	FROM
		cteAllChipTran ct WITH (NOLOCK)
	LEFT JOIN
		mCompany m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN 
		mCustomer mc ON ct.wCustomerRid=mc.RowID
	WHERE ct.wAgentCodeIn = @pAgentCodeIn AND 
		ct.wType = @pType AND 
		ct.wStatus = 'O' AND 
		ct.wIsInternal <> 'Y'
		AND (ct.wCurrCode = @pCurrCode OR @pCurrCode = '')
		AND (m.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND ((@pDate IS NULL AND @pType = 'I' AND ct.wTranType = 'CS')
				OR (@pDate IS NOT NULL AND @pType = 'I' AND ct.wCurDateTime <= @pDate AND ct.wLastSettleDate > @pDate AND ct.wTranType = 'CS')
				OR (@pDate IS NOT NULL AND @pType = 'B' AND ct.wCurDateTime <= @pDate)
				OR (@pDate IS NULL AND @pType <> 'I')
				OR (@pDate IS NOT NULL AND @pType NOT IN ('I','B')))
	ORDER BY ct.wCurDateTime DESC
END
GO
