SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetCustAvailCredit] (
	@pCustomerRid BIGINT
	/*
		exec [spq].[GetTelebetCustAvailCredit] 33000000010027
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @sAvailcredit NUMERIC(18, 4)

	;WITH cteAllTelebetTran 
	AS (
		SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM dbo.eTelebetCustBal AS etcb WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCustomerRid, wAmount, wCurrCode FROM arch.vwTelebetCustBal AS etcb WITH (nolock)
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
			SUM(mctl.wRolling * cl.wFxRate) AS wRollingAmt
		FROM dbo.mCustomerTelebetLog mctl
		INNER JOIN cteActiveTelbCust catc
			ON mctl.wSessionID = catc.wSessionID
		LEFT JOIN dbo.mCustomer mc
			ON mc.RowID = mctl.wCustomerRid
		LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrListByDate('', '', NULL)
			) cl
			ON mctl.wCurrCode = cl.wCurr
				AND mc.wTelbCurrCode = cl.wToCurr
		WHERE mctl.wType IN ('BUYCHIP', 'BUYCHIPONCE')
			AND mctl.wRequestStatus = 'S'
		GROUP BY mctl.wAgentCodeIn,
			mctl.wCustomerRid
		),
	ctePoint
	AS (
		SELECT etcb.wAgentCodeIn,
			etcb.wCustomerRid,
			SUM(wAmount * cl.wFxRate) AS wTotAmount
		FROM cteAllTelebetTran etcb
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
	SELECT mc.RowID,
		cl.wToCurr AS wCurrCode,
		(ISNULL(cp.wTotAmount, 0) - ISNULL(ctr.wRollingAmt, 0)) * cl.wFxRate AS wAvailCreditAmt
	FROM dbo.mCustomer mc
	LEFT JOIN ctePoint cp
		ON cp.wCustomerRid = mc.RowID
			AND cp.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN cteTelbRolling ctr
		ON ctr.wCustomerRid = mc.RowID
			AND ctr.wAgentCodeIn = mc.wAgentCodeIn
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', '', NULL)
		) cl
		ON mc.wTelbCurrCode = cl.wCurr
	WHERE (
			mc.RowID = @pCustomerRid
			OR @pCustomerRid = 0
			)
		AND mc.wIsTelbet = 'Y'
END
GO
