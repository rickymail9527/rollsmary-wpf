SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [test].[vwCustomerTelebetLog]
AS
/* wRollingStatus: 0: 已入場(無用), 1: 已買碼, 2: 己離場, 3:已買碼但未入場, 5: 未買碼, 9: Invalid */
WITH cteIOUSession
AS (
 SELECT CAST(Left(ei.wTelbSessionID, charindex('_', ei.wTelbSessionID) - 1) AS BIGINT) AS wSessionID,
   ei.wAgentCodeIn,
   ei.wCustomerRid,
   ei.wAmount,
   ei.wTotSetAmt,
   ei.wCurrCode
  FROM dbo.eIOUTran ei
  WHERE RIGHT(ei.wTranType, 1) = 'O'
   AND ei.wStatus = 'O'
   AND ei.wTelbSessionID IS NOT NULL
   AND ei.wTelbSessionID NOT LIKE 'T%'
 ),
cteActiveTelbCust
AS (
	SELECT mctl.wSessionID
	FROM dbo.mCustomerTelebetLog mctl
	WHERE mctl.wType = 'CUSTLOG'
		AND mctl.wSessionID > 0
		AND mctl.wRollTranID > 0
		AND mctl.wRollingStatus NOT IN ('2', '9')
	)
,cteIOUTran
AS (
	SELECT ci.wAgentCodeIn,
		ci.wCustomerRid,
		sum(wAmount * cl.wFxRate) AS wAmount,
		sum(wTotSetAmt * cl.wFxRate) AS wTotSetAmt
	FROM cteActiveTelbCust catc
	INNER JOIN cteIOUSession ci
		ON catc.wSessionID = ci.wSessionID
	LEFT JOIN dbo.mCustomer mc
		ON mc.RowID = ci.wCustomerRid
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', '', NULL)
		) cl
		ON ci.wCurrCode = cl.wCurr
			AND mc.wTelbCurrCode = cl.wToCurr
	GROUP BY ci.wAgentCodeIn,
		ci.wCustomerRid
	)
,ctePoint
AS (
	SELECT etcb.wAgentCodeIn,
		etcb.wCustomerRid,
		SUM(wAmount * cl.wFxRate) AS wTotAmount
	FROM eTelebetCustBal etcb
	LEFT JOIN dbo.mCustomer mc
		ON mc.RowID = etcb.wCustomerRid
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', '', NULL)
		) cl
		ON etcb.wCurrCode = cl.wCurr
			AND mc.wTelbCurrCode = cl.wToCurr
	GROUP BY etcb.wAgentCodeIn,
		etcb.wCustomerRid
	)
,cteSessionCnt AS (
	SELECT mctl.wSessionID,
		count(1) AS wCnt
	FROM dbo.mCustomerTelebetLog mctl
	WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
		AND mctl.wRequestStatus <> 'F'
	GROUP BY mctl.wSessionID
)
SELECT mctl.RowID,
	mctl.wAgentCodeIn,
	ma.wAgentCode_Display,
	ma.wCName,
	mctl.wType,
	mctl.wCurDateTime,
	mc.wCustCName,
	(mc.wTelbCustomerID + (CASE WHEN mctl.wRollingStatus = 3 THEN + N' (未登入)' ELSE '' END)) AS wTelbCustomerID,
	mctl.wRolling,
	mctl.wExtNo,
	mctl.wRollingStatus,
	mctl.wRequestStatus,
	mctl.wSessionID,
	CASE WHEN mctl.wType = 'BUYCHIPONCE' THEN 0 ELSE mc.wTelbCredit END AS wTelbCredit,	
	isnull(cp.wTotAmount, 0) - isnull(ciou.wAmount, 0) - isnull(ciou.wTotSetAmt, 0) AS wTelbCreditAvaliable,
	isnull(ciou.wAmount, 0) - isnull(ciou.wTotSetAmt, 0) AS wOutstandingAmt,
	mctl.wCreditType AS wTelbCreditType,
	bPlay.wBPlayTranDtlRID,
	ebt.RowID AS wHRowID,
	mc.wTelbCurrCode AS wTelbCurrCode,
	mctl.wCompNo,
	mc.RowID AS wCustomerRid,
	mctl.wRollTranID,
	ma.wAgentCode,
	wOperateType,
	ma.wLineGrp,
	mc.wTelbBPlayRatio,
	ma.wTelbCashType,
	csc.wCnt
FROM dbo.mCustomerTelebetLog mctl
INNER JOIN dbo.mAgent ma
	ON ma.wAgentCodeIn = mctl.wAgentCodeIn
INNER JOIN dbo.mCustomer mc
	ON mc.wTelbCustomerID = mctl.wCustomerID
LEFT JOIN cteSessionCnt csc
	ON csc.wSessionID = mctl.wSessionID
LEFT JOIN ctePoint cp
	ON mctl.wAgentCodeIn = cp.wAgentCodeIn
		AND mctl.wCustomerRid = cp.wCustomerRid
LEFT JOIN cteIOUTran ciou
	ON mctl.wAgentCodeIn = ciou.wAgentCodeIn
		AND mctl.wCustomerRid = ciou.wCustomerRid
LEFT JOIN dbo.eBPlayTran ebt
	ON ebt.wTelbSessionID = CASE WHEN mctl.wType = 'BUYCHIPONCE' THEN 'T' + CAST(mctl.rowID AS VARCHAR) ELSE CAST(mctl.wSessionID AS 
					VARCHAR) END + '_' + CAST(mctl.rowID AS VARCHAR)
		AND ISNULL(ebt.wTelbSessionID, '') != ''
LEFT JOIN (
	SELECT MAX(ebtd.RowID) AS wBPlayTranDtlRID,
		ebtd.wBPlayTranRID
	FROM dbo.eBPlayTranDtl ebtd
	GROUP BY ebtd.wBPlayTranRID
	) bPlay
	ON bPlay.wBPlayTranRID = ebt.RowID
WHERE (
		(
			mctl.wOperateType = 'PLACE'
			OR mctl.wOperateType = 'CAGE'
			)
		AND mctl.wRequestStatus = 'I'
		)
	OR (
		mctl.wType = 'CUSTLOG'
		AND (
			mctl.wRollingStatus != '2'
			AND mctl.wRollingStatus != '5'
			)
		)

GO
