SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [dbo].[spqGetGlobalChipTran] (@pAgentCodeIn varchar(14))
/*		
		exec spqGetGlobalChipTran '1000048649'
		
	*/
AS
BEGIN
;With cteCashChip AS (
	SELECT
		ct.wAgentCodeIn,
		c.wLocation,
		ct.wCurrCode,
		SUM(CASE WHEN ISNULL(ct.wStoreType,'') <> 'WIN' THEN (ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)) ELSE 0 END) as wCashChip,
		SUM(CASE WHEN ISNULL(ct.wStoreType,'') = 'WIN' THEN (ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)) ELSE 0 END) as wCashChipWin,
		SUM(CASE WHEN ISNULL(ct.wStoreType,'') <> 'WIN' THEN (ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * ISNULL(cp.wFxRate, 1)) ELSE 0 END) as wCashChipHKD,
		SUM(CASE WHEN ISNULL(ct.wStoreType,'') = 'WIN' THEN (ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END) * ISNULL(cp.wFxRate, 1)) ELSE 0 END) as wCashChipWinHKD

	FROM
		eChipTran ct
	LEFT JOIN
		(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
	INNER JOIN
		mAgent a ON ct.wAgentCodeIn=a.wAgentCodeIn
	LEFT JOIN
		mCompany c ON ct.wCompNo = c.wCompNo
	WHERE
		ct.wType='B'
	GROUP BY
		ct.wAgentCodeIn, c.wLocation, ct.wCurrCode
)
	SELECT ab.wAgentCodeIn,
		mc.wLocation,
		ab.wCurrCode,
		mlu.wTitle AS wLocationName,
		--wStoreCashChipHKD = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
		wStoreCashChipHKD = ISNULL(cc.wCashChipHKD, 0),
		wStoreCashChipWinHKD = ISNULL(cc.wCashChipWinHKD, 0),
		wHoldChipAmtHKD = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
		--wStoreCashChip = SUM(wStoreCashChip),
		wStoreCashChip = ISNULL(cc.wCashChip , 0),
		wStoreCashChipWin = ISNULL(cc.wCashChipWin, 0),
		wHoldChipAmt = SUM(wHoldChipAmt)
	FROM mAgentBal ab WITH (NOLOCK)
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
		) cp
		ON ab.wCurrCode = cp.wCurr
	INNER JOIN dbo.mCompany mc
		ON ab.wCompNo = mc.wCompNo
	--And (@pLocation In ('', 'macau') or mc.wLocation =@pLocation)
	LEFT JOIN cteCashChip cc
		ON cc.wAgentCodeIn = ab.wAgentCodeIn AND cc.wLocation = mc.wLocation AND ab.wCurrCode = cc.wCurrCode
	INNER JOIN dbo.mLookUp mlu
		ON mlu.wCode = mc.wLocation
	WHERE ab.wAgentCodeIn = @pAgentCodeIn
		AND mlu.wType = 'COUNTRY'
	GROUP BY ab.wAgentCodeIn,
		ab.wCurrCode,
		mc.wLocation,
		mlu.wTitle,
		cc.wCashChip,
		cc.wCashChipWin,
		cc.wCashChipHKD,
		cc.wCashChipWinHKD
END



GO
