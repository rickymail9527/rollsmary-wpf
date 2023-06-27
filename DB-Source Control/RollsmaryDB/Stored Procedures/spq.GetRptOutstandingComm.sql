SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	@pLocationGrp	VARCHAR(15) = '',
	@pIncludeInactiveAccount VARCHAR(1)	
	)
AS

BEGIN
	SET NOCOUNT ON

	--for dbml
	/*
	DECLARE @sRtn TABLE (
		wAgentCodeIn	varchar(14)	not NULL,
		wAgentCode_Display	nvarchar(30)	NULL,
		wAgentCName	nvarchar(50)	NULL,
		wAgentEName	nvarchar(40)	NULL,
		wYearMth	varchar(6)	NULL,
		wLocationName	nvarchar(50)	NULL,
		wLocationEName	varchar(30)	not NULL,
		wLocationGrp	VARCHAR(15)	NULL,
		wCurrCode	varchar(3)	NULL,
		wCommissionCutoff	NUMERIC(18,4)	NULL,
		wCommissionCutoffHKD	NUMERIC(18,4)	NULL,
		wIOUAmt		NUMERIC(18,4) NULL,
		wBFExpAmt	NUMERIC(18,4)	NULL
	)

	SELECT * FROM @sRtn
	RETURN;
		--*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pFmYearMth, '01'))

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1);


		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pFmYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	;With cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
	),
	cteAllSettleTran AS (
		 SELECT wYearMth, wLocationGrp, wCompNo, wSettleTranNo, wAgentCodeIn, wSettleLineGrp, wStatus FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT wYearMth, wLocationGrp, wCompNo, wSettleTranNo, wAgentCodeIn, wSettleLineGrp, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
     ),
	 cteAllSettleTranDtlSum AS (
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wRolling, wComm, wSettleTranNo, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wRolling, wComm, wSettleTranNo, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	),
	cteSettleTranDtlSum AS (
		SELECT 
			CASE WHEN est.wYearMth >= '201509' THEN '' else est.wLocationGrp END AS wLocationGrp,
			est.wCompNo,
			est.wYearMth,
			estds.wAgentCodeIn,
			estds.wSettleCurrCode AS wCurrCode,
			SUM(estds.wRolling) AS wRolling,
			SUM(estds.wComm) AS wComm
		FROM cteAllSettleTran est
		INNER JOIN cteAllSettleTranDtlSum estds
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
			estds.wSettleCurrCode
	),
	cteIOUAmt AS (
		SELECT
			i.wAgentCodeIn,
			SUM(i.wAmountHKD - i.wTotSetAmtHKD) AS wIOUAmt
		FROM  
			cteAllIOUTran i
		INNER JOIN cteSettleTranDtlSum cstds
			ON cstds.wAgentCodeIn = i.wAgentCodeIn
		WHERE 
			i.wTranType IN ('IO','SO','CIO','PO') AND i.wStatus ='O'
		GROUP BY
			i.wAgentCodeIn
	),
	cteAllBFTran AS (
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD FROM dbo.eBFTran AS ebt WHERE ebt.wItemGrp = 'BFEXP' AND ebt.wStatus = 'O'
	   UNION ALL
	   SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD FROM arch.vwBFTran AS vbt WHERE vbt.wItemGrp = 'BFEXP' AND vbt.wStatus = 'O'
	),
	cteBfExpAmt AS (
		SELECT 
			bf.wAgentCodeIn,
			SUM(bf.wInAmtHKD - bf.wTotSetAmtHKD) AS wBFExpAmt
		FROM cteAllBFTran bf
		INNER JOIN cteSettleTranDtlSum cstds
			ON cstds.wAgentCodeIn = bf.wAgentCodeIn
		--WHERE
		--	bf.wItemGrp='BFEXP' AND bf.wStatus='O'
		GROUP BY
			bf.wAgentCodeIn
	),
	cteRateToHKD AS (
		SELECT 
			c.* 
		FROM dbo.mCurrencyPeriod c
		WHERE 
			c.wCurrCode+c.wToCurrCode+c.wYearMth			
				IN (SELECT wCurrCode+wToCurrCode+MAX(wYearMth) AS wYearMth FROM dbo.mCurrencyPeriod WHERE wToCurrCode='HKD' 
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
		ON m.wAgentCodeIn = stds.wAgentCodeIn AND (m.wStatus='A' OR @pIncludeInactiveAccount='Y')
	LEFT JOIN dbo.mCompany mc 
		ON stds.wCompNo = mc.wCompNo
	LEFT JOIN dbo.mLookUp ml 
		ON mc.wLocation = ml.wCode AND ml.wType ='COUNTRY'
	LEFT JOIN cteIOUAmt cia
		ON cia.wAgentCodeIn = stds.wAgentCodeIn
	LEFT JOIN cteBfExpAmt cbea
		ON cbea.wAgentCodeIn = stds.wAgentCodeIn
	LEFT JOIN cteRateToHKD crth
		ON crth.wCurrCode = stds.wCurrCode
	
END






GO
