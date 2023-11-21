SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreWithdrawRatio_ByTranList]
(
	@pTranNoJsonList VARCHAR(MAX)
)
AS


BEGIN
	CREATE TABLE #sTranNoList (
        TranNo				VARCHAR(14)
    );

	CREATE TABLE #sSCC_CapitalList (
		BatchGuid			VARCHAR(30),
		TranNo				VARCHAR(14),
		SCC_Capital_ttl		NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_before	NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_after	NUMERIC(18,4) DEFAULT 0,
		SCC_Capital_cash	NUMERIC(18,4) DEFAULT 0
	)

	INSERT INTO #sTranNoList
	(
	    TranNo	
	)
	SELECT
		TranNo
	FROM OPENJSON(@pTranNoJsonList) 
	WITH (			 	  
		TranNo VARCHAR(14) '$.TranNo'		
	);

	INSERT INTO #sSCC_CapitalList
	(
	    BatchGuid,
	    TranNo
	)
	SELECT 
		DISTINCT 
		ercd.wBatchGuid,
		ercd.wRefNo
	FROM RollsMary.dbo.eRollingCentreDtl ercd
	INNER JOIN #sTranNoList stnl
		ON ercd.wRefNo = stnl.TranNo
	WHERE 
		wType = 'ROLLING' 
		AND wStatus IN ('O','C')


	;WITH cteAgentBalDtlTran AS (
		SELECT 
			ercd.wBatchGuid AS BatchGuid,
			SUM(wAmount) AS SCC_Capital_Ttl,
			SUM(wAmount * CASE WHEN wSourceType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN') THEN 1 ELSE 0 END) AS SCC_Capital_before,
			SUM(wAmount * CASE WHEN wSourceType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N','WIN_C_N','WIN_N') THEN 1 ELSE 0 END) AS SCC_Capital_after 
		FROM RollsMary.dbo.eRollingCentreDtl ercd
		INNER JOIN #sSCC_CapitalList sscl
			ON ercd.wBatchGuid = sscl.BatchGuid
		WHERE 
			ercd.wType = 'ECHIP_B' 
			AND wTranType = 'CR'
			AND ercd.wStatus IN ('O','C','S')
		GROUP BY 
			ercd.wBatchGuid
	)
	UPDATE sscl
	SET 
		SCC_Capital_Ttl = ISNULL(ABS(abd.SCC_Capital_Ttl),0),
		SCC_Capital_before = ISNULL(ABS(abd.SCC_Capital_before),0),
		SCC_Capital_after = ISNULL(ABS(abd.SCC_Capital_after),0)
	FROM cteAgentBalDtlTran abd
	INNER JOIN #sSCC_CapitalList sscl
		ON sscl.BatchGuid = abd.BatchGuid
		
	--Check RollingCentre Cash In
	UPDATE sscl
	SET 
		SCC_Capital_cash = ercd.wAmount
	FROM RollsMary.dbo.eRollingCentreDtl ercd
	INNER JOIN #sSCC_CapitalList sscl
		ON sscl.BatchGuid = ercd.wBatchGuid
	WHERE 
		ercd.wType = 'CASH'

	
	UPDATE sscl
	SET
		SCC_Capital_after = sscl.SCC_Capital_after + ISNULL(sscl.SCC_Capital_cash,0),
		SCC_Capital_ttl = sscl.SCC_Capital_ttl + ISNULL(sscl.SCC_Capital_cash,0)
	FROM #sSCC_CapitalList sscl


	UPDATE sscl
	SET
		SCC_Capital_before = CASE WHEN sscl.SCC_Capital_ttl = 0 THEN 0 ELSE ABS(sscl.SCC_Capital_before) / ABS(sscl.SCC_Capital_ttl) * 100 END,
		SCC_Capital_after = CASE WHEN sscl.SCC_Capital_ttl = 0 THEN 0 ELSE 100 - (ABS(sscl.SCC_Capital_before) / ABS(sscl.SCC_Capital_ttl) * 100) END		
	FROM #sSCC_CapitalList sscl


	SELECT 
		sscl.BatchGuid,
        sscl.TranNo,
        sscl.SCC_Capital_ttl,
        sscl.SCC_Capital_before,
        sscl.SCC_Capital_after,
        sscl.SCC_Capital_cash 
	FROM #sSCC_CapitalList sscl


	IF OBJECT_ID('tempdb..#sTranNoList') IS NOT NULL 
		DROP TABLE #sTranNoList
	IF OBJECT_ID('tempdb..#sSCC_CapitalList') IS NOT NULL 
		DROP TABLE #sSCC_CapitalList

END
GO
