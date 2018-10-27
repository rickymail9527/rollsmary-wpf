
CREATE PROCEDURE [spq].[GetRptOutstandingComm] (

	/*SELECT * from mAgent where wAgentCode_Old ='AA3' and wType = 'AGENT'
		exec spq.GetRptOutstandingComm '201504', '201505', '', '', 'mac01'
		exec spq.GetRptOutstandingComm '201504', '201505', '', '', 'philip02'
		exec spq.GetRptOutstandingComm '201504', '201505', ''
	*/

	@pFmYearMth		VARCHAR(6),
	@pToYearMth		VARCHAR(6),
	@pAgentCodeIn	VARCHAR(14),
	@pLineGrp		NVARCHAR(10)  = '',
	@pLocationGrp	VARCHAR(15) = ''
	)
AS

BEGIN
	SET NOCOUNT ON


	;With cteSettleTranDtlSum AS (
		SELECT 
			CASE WHEN est.wYearMth >= '201509' THEN '' else est.wLocationGrp END AS wLocationGrp,
			est.wCompNo,
			est.wYearMth,
			estds.wAgentCodeIn,
			estds.wCurrCode,
			SUM(estds.wRolling) AS wRolling,
			SUM(estds.wComm) AS wComm
		FROM eSettleTran est
		INNER JOIN eSettleTranDtlSum estds
			ON est.wSettleTranNo = estds.wSettleTranNo
				AND est.wAgentCodeIn = estds.wAgentCodeIn
		WHERE (
				est.wYearMth >= @pFmYearMth
				AND est.wYearMth <= @pToYearMth
				)
			AND (
				@pAgentCodeIn = ''
				OR est.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				@pLocationGrp = ''
				OR est.wLocationGrp = @pLocationGrp
				)
			AND (
				 est.wSettleLineGrp = @pLineGrp
				)
			AND (
				estds.wTranType = 'H_Paid'
				)
			AND est.wStatus ='O'
			--無comm 唔出
			AND ISNULL(estds.wComm, 0) > 0
		GROUP BY 
			est.wLocationGrp,
			est.wCompNo,
			est.wYearMth,
			estds.wAgentCodeIn,
			estds.wCurrCode
	),
	cteIOUAmt AS (
		SELECT
			i.wAgentCodeIn,
			SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
		FROM  
			eIOUTran i
		INNER JOIN cteSettleTranDtlSum cstds
			ON cstds.wAgentCodeIn = i.wAgentCodeIn
		WHERE 
			i.wTranType IN ('IO','SO','CIO') AND wStatus ='O'
		GROUP BY
			i.wAgentCodeIn
	),
	cteBfExpAmt AS (
		SELECT 
			bf.wAgentCodeIn,
			SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
		FROM eBFTran bf
		INNER JOIN cteSettleTranDtlSum cstds
			ON cstds.wAgentCodeIn = bf.wAgentCodeIn
		WHERE
			bf.wItemGrp='BFEXP' AND wStatus='O'
		GROUP BY
			bf.wAgentCodeIn
	),
	cteRateToHKD AS (
		SELECT 
			c.* 
		FROM mCurrencyPeriod c
		WHERE 
			c.wCurrCode+c.wToCurrCode+c.wYearMth			
				IN (SELECT wCurrCode+wToCurrCode+MAX(wYearMth) AS wYearMth FROM mCurrencyPeriod WHERE wToCurrCode='HKD' 
				GROUP BY wCurrCode, wToCurrCode)
			AND c.wToCurrCode = 'HKD'
	)
	
	SELECT 
		m.wAgentCodeIn, 
		m.wAgentCode_Display, 
		m.wCName AS wAgentCName, 
		m.wEName AS wAgentEName,
		stds.wYearMth, 
		ml.wTitle AS wLocationName, 
		ml.wCode AS wLocationEName, 
		stds.wLocationGrp,
		stds.wCurrCode, 
		stds.wComm AS wCommissionCutoff, 		 
		(CASE WHEN stds.wCurrCode != 'HKD' THEN stds.wComm * crth.wFxRate ELSE 0 END) AS wCommissionCutoffHKD,
		cia.wIOUAmt, 
		cbea.wBFExpAmt 
	FROM cteSettleTranDtlSum AS stds
	INNER JOIN dbo.mAgent m
		ON m.wAgentCodeIn = stds.wAgentCodeIn
	LEFT JOIN mCompany mc 
		ON stds.wCompNo = mc.wCompNo
	LEFT JOIN mLookup ml 
		ON mc.wLocation = ml.wCode AND ml.wType ='COUNTRY'
	LEFT JOIN cteIOUAmt cia
		ON cia.wAgentCodeIn = stds.wAgentCodeIn
	LEFT JOIN cteBfExpAmt cbea
		ON cbea.wAgentCodeIn = stds.wAgentCodeIn
	LEFT JOIN cteRateToHKD crth
		ON crth.wCurrCode = stds.wCurrCode
	
END