SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerTelebetLog_Others]
	@pCompNo INT,
	@pOperateType VARCHAR(10)
AS
	;WITH cteAllBplayTran
     AS (
	   SELECT RowID, wTelebetRid, wTelebetSessionID, wTelbSessionID FROM dbo.eBPlayTran AS ebpt WITH (nolock)
	   UNION ALL
	   SELECT RowID, wTelebetRid, wTelebetSessionID, wTelbSessionID FROM arch.vwBPlayTran AS vbpt WITH (nolock)
     ),
	cteAllBplayTranDtl
	AS (
	   SELECT RowID, wBPlayTranRID FROM dbo.eBPlayTranDtl AS ebptd WITH (nolock)
	   UNION ALL
	   SELECT RowID, wBPlayTranRID FROM arch.vwBPlayTranDtl AS vbptd WITH (nolock)
     ),
	cteAllIOUTran AS (
		  SELECT RowID, wCustomerRid, wAmount, wTotSetAmt, wCurrCode, wTelbSessionID, wTranType, wStatus FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wCustomerRid, wAmount, wTotSetAmt, wCurrCode, wTelbSessionID, wTranType, wStatus FROM arch.vwIOUTran AS vit WITH (nolock)
     ),
	cteCust
	AS (
		SELECT mctl.wCustomerRid,
			wCurrCode
		FROM dbo.mCustomerTelebetLog mctl
		WHERE (
				(
					mctl.wOperateType = 'PLACE'
					OR mctl.wOperateType = 'CAGE'
					)
				AND mctl.wRequestStatus = 'I'
				)
		),
	cteIOU
	AS (
			SELECT 
				ei.wCustomerRid,
				sum((ei.wAmount * cl.wFxRate) - (ei.wTotSetAmt * cl.wFxRate)) as wOutstandingAmt
			FROM cteAllIOUTran ei
			LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrListByDate('', 'CNY', NULL)
				) cl
				ON ei.wCurrCode = cl.wCurr
			WHERE isnull(ei.wTelbSessionID, '') <> ''
				AND RIGHT(ei.wTranType, 1) = 'O'
				AND ei.wStatus = 'O'
			GROUP BY ei.wCustomerRid
		),
	cteData
	AS (
	SELECT mctl.RowID,
		mctl.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName,
		mctl.wType,
		mctl.wCurDateTime,
		mc.wCustCName,
		(mc.wTelbCustomerID + (CASE WHEN mctl.wRollingStatus = 3 THEN + N' (未登入)' ELSE '' END)) as wTelbCustomerID,
		mctl.wRolling,
		mctl.wExtNo,
		mctl.wRollingStatus,
		mctl.wRequestStatus,
		mctl.wSessionID,
		CASE WHEN mctl.wType = 'BUYCHIPONCE' THEN  0 ELSE  mc.wTelbCredit END AS wTelbCredit,
		CASE WHEN mctl.wType = 'BUYCHIPONCE' THEN  0 ELSE  mc.wTelbCredit - ciou.wOutstandingAmt END AS wTelbCreditAvaliable,
		ciou.wOutstandingAmt,
		mctl.wCreditType AS wTelbCreditType,
		bPlay.wBPlayTranDtlRID,
		ebt.RowID AS wHRowID,
		isnull(mctl.wCurrCode, mc.wTelbCurrCode) AS wTelbCurrCode,
		mctl.wCompNo,
		mc.RowID AS wCustomerRid,
		mctl.wRollTranID,
		ma.wAgentCode,
		wOperateType,
		ma.wLineGrp,
		mctl.wReservedBy
	
	FROM dbo.mCustomerTelebetLog mctl
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = mctl.wAgentCodeIn
	INNER JOIN dbo.mCustomer mc
		ON mc.wTelbCustomerID = mctl.wCustomerID
	--LEFT JOIN dbo.eRollTranDtlBPlay ert
	--	ON mctl.wRollTranID = ert.wTranNo
	LEFT JOIN cteAllBplayTran ebt
		ON ISNULL(ebt.wTelbSessionID,'') != ''
		AND ebt.wTelebetRid = mctl.RowID
		AND ebt.wTelebetSessionID = mctl.wSessionID
		--ON ebt.wTelbSessionID = CASE WHEN mctl.wType = 'BUYCHIPONCE' THEN 'T' + CAST(mctl.rowID AS VARCHAR) ELSE CAST(mctl.wSessionID AS VARCHAR) END  + '_' + CAST(mctl.rowID AS varchar)  AND ISNULL(ebt.wTelbSessionID,'') != ''
	LEFT JOIN (
		SELECT MAX(ebtd.RowID) AS wBPlayTranDtlRID,
			ebtd.wBPlayTranRID
		FROM cteAllBplayTranDtl ebtd
		GROUP BY ebtd.wBPlayTranRID
		) bPlay
		ON bPlay.wBPlayTranRID = ebt.RowID
	--WHERE (mctl.wRollingStatus != 3 AND mctl.wRequestStatus= 'S' AND mctl.wType = 'CustLogin') OR  (mctl.wRequestStatus = 'I'AND  mctl.wType != 'CustLogin')
	LEFT JOIN (
		SELECT *
		FROM cteIOU ci
		) ciou ON ciou.wCustomerRid = mctl.wCustomerRid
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
     )
     SELECT * 
	 FROM cteData
	 WHERE wCompNo=@pCompNo AND
	       ((wRequestStatus='I' AND wOperateType=@pOperateType) OR (wType='CUSTLOG'))
		   
	 ORDER BY wCurDateTime DESC

RETURN 0
GO
