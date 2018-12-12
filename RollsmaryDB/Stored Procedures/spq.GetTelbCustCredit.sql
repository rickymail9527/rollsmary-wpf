SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelbCustCredit]
(
/*
	EXEC [dbo].[spqGetTelbCustCredit] 'AA9707-0123'
	EXEC [dbo].[spqGetTelbCustCredit] 'AA1-0037'
	EXEC [dbo].[spqGetTelbCustCredit] 'AA9999-0005'
*/
	@pTelbCustId	AS VARCHAR(25)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sCurrCode VARCHAR(3),
			@sCustomerRid BIGINT,
			@sCredit DECIMAL(18,4)

	;WITH cteCust
	AS (
		SELECT TOP 1 RowID AS wCustomerRid,
			CASE WHEN wCustCName <> '' THEN wCustCName WHEN wCustEName <> '' THEN wCustEName WHEN wNickName <> '' THEN wNickName ELSE '' END 
			AS wCustCName,
			wTelbCredit AS wTelbCredit,
			wTelbCurrCode AS wTelbCurrCode,
			wTelbCustomerID AS wTelbCustomerID,
			wTelbSMS AS wTelbSMS,
			wTelbCreditType AS wTelbCreditType,
			wTelbExpireDate AS wTelbExpireDate,
			wAgentCodeIn AS wAgentCodeIn
		FROM mCustomer
		WHERE wTelbCustomerID = @pTelbCustId
			AND dbo.mCustomer.wStatus = 'A'
		),
	cteAllTelebetCustBal 
	AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM arch.vwTelebetCustBal AS vtcb WITH (nolock)
		),
	cteActiveTelbCust
	AS (
		SELECT mctl.wSessionID
		FROM dbo.mCustomerTelebetLog mctl
		WHERE mctl.wType = 'CUSTLOG'
			AND mctl.wRollTranID > 0
			AND mctl.wRollingStatus NOT IN ('2', '9')
		),
	cteTelbRolling
	AS (
		SELECT mctl.wAgentCodeIn,
			mctl.wCustomerRid,
			SUM(mctl.wRolling) AS wRollingAmt
		FROM dbo.mCustomerTelebetLog mctl
		INNER JOIN cteActiveTelbCust catc
			ON mctl.wSessionID = catc.wSessionID
		WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
		GROUP BY mctl.wAgentCodeIn,
			mctl.wCustomerRid
		),
	ctePoint AS (
		SELECT etcb.wAgentCodeIn,
			etcb.wCustomerRid,
			SUM(wAmount * cl.wFxRate) AS wTotAmount
		FROM cteAllTelebetCustBal etcb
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
	SELECT wAgentCodeIn = cust.wAgentCodeIn,
		wAgentCode = a.wAgentCode,
		wAgentCName = a.wCName,
		wTelbCustomerID = cust.wTelbCustomerID,
		wCustCName = cust.wCustCName,
		wTelbCredit = ISNULL(cust.wTelbCredit, 0),
		wTelbAvailCredit = isnull(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0),
		wTelbCurrCode = cust.wTelbCurrCode,
		wTelbSMS = cust.wTelbSMS,
		wTelbCreditType = cust.wTelbCreditType,
		wTelbExpireDate = cust.wTelbExpireDate
	FROM cteCust cust
	LEFT JOIN ctePoint cp
		ON cp.wCustomerRid = cust.wCustomerRid
			AND cp.wAgentCodeIn = cust.wAgentCodeIn
	LEFT JOIN cteTelbRolling ctr
		ON ctr.wCustomerRid = cust.wCustomerRid
			AND ctr.wAgentCodeIn = cust.wAgentCodeIn
	LEFT JOIN mAgent a
		ON cust.wAgentCodeIn = a.wAgentCodeIn
    	
END
GO
