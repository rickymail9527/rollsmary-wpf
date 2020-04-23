SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetAgentWinLossRank]
(	
	/*
	Uo Apps 2015, 
	2.4   Get Agent Dashboard Top5 Win / Loss
	列出最多/最少上下數的五位下線
	*/

	-- exec [apiGet].[UO_GetAgentWinlossRank] '1000010180', '201405', 'WIN', 10  
	-- exec [apiGet].[UO_GetAgentWinlossRank] '1000010180', '201405', 'LOSS', 10 

	@pAgentCodeIn	VARCHAR(14),			-- 戶口 (必填)
	@pYearMth		VARCHAR(6),				-- 週期 (必填)
	@pShowType		VARCHAR(5),				-- WIN: 上數, LOSS:下數(必填)
	@pRecordNo		INT
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	declare @sRtnLst as TABLE
	(
	  wRank				int,
	  wAgentCodeIn		VARCHAR(14),
		wAgentCode			NVARCHAR(20),
		wAgentCName			NVARCHAR(50),
	  wWinLoss			NUMERIC(22,4)
	);
	select * from @sRtnLst
	return	
--*/

	CREATE TABLE #sUoAgentWinLossRankResult
	(
		wAgentCodeIn		VARCHAR(14),				-- 下線 CodeIn
		wAgentCode			NVARCHAR(20),				-- 下線
		wAgentCName			NVARCHAR(50),				-- 下線名稱
        wWinLoss			NUMERIC(22,4)				-- 上下數(全部轉成HKD)
	);

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	-- GET 下線
	DECLARE @sAgentCode NVARCHAR(20) ,
			@sType VARCHAR(10)
	 SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
	SELECT * INTO #subAgentCodeInRolling FROM dbo.fnGetLevelListWithFilter(NULL, @pYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
	------------------------------------------------------------------------------------
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);							

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
		),
		cteWinLoss AS (
			SELECT ert.wAgentCodeIn,
				SUM(ecwlt.wWinLoss * ecwlt.wFxRate) AS wWinLoss
			FROM dbo.eCustWinLossTran ecwlt
			INNER JOIN cteAllRollTran ert
				ON ecwlt.wRollTranNo = ert.wTranNo
			INNER JOIN dbo.ePlaceShift eps
				ON ecwlt.wCompNo = eps.wCompNo
					AND ecwlt.wCageCodeIn = eps.wCageCodeIn
					AND eps.wDate = ecwlt.wDate
			INNER JOIN dbo.mSettlePeriod msp
				ON eps.wCompNo = msp.wCompNo
					AND eps.wCageCodeIn = msp.wCageCodeIn
					AND eps.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			WHERE ert.wAgentCodeIn <> @pAgentCodeIn
				AND ISNULL(ert.wShowType, '') IN ('', 'BX','E')
				AND msp.wYear + msp.wMonth = @pYearMth
			GROUP BY ert.wAgentCodeIn

			--SELECT 		
			--	cust.wAgentCodeIn As wAgentCodeIn,
			--	CAST(SUM(winloss.wWinloss * ISNULL(winloss.wFxRate, 1)) AS NUMERIC(22,4)) AS wWinLoss			--轉成HKD
			--FROM 
			--	mCustomer AS cust
			--INNER JOIN 
			--	eCustWinLossTran winloss WITH (NOLOCK)  ON cust.RowID = winloss.wCustomerRid
			--INNER JOIN 
			--	eRollTranDtl AS rd WITH (NOLOCK)  ON winloss.wRollTranNo = rd.wTranNo AND rd.wAgentCodeIn = cust.wAgentCodeIn
			--INNER JOIN 
			--	eRollTran rt  WITH (NOLOCK) ON rt.wTranNo = rd.wTranNo
			--INNER JOIN
   --     		#subAgentCodeInRolling al ON rt.wAgentCodeIn = al.wAgentCodeIn	
			--WHERE winloss.wStatus = 'C'
			--	AND 
			--		wRealEndTime IS NOT NULL
			--	AND 
			--		rd.wAgentCodeIn <> @pAgentCodeIn
			--	AND 
			--		ISNULL(rt.wShowType,'') in ('','BX')
			--	AND 
			--		rd.wYear + rd.wMonth = @pYearMth
			--GROUP BY 
			--	cust.wAgentCodeIn
		)
		INSERT INTO 
			#sUoAgentWinLossRankResult
		SELECT 
			w.wAgentCodeIn, m.wAgentCode, m.wCName AS wAgentCName, w.wWinLoss
		FROM
			cteWinLoss w
		INNER JOIN 
			mAgent m ON w.wAgentCodeIn = m.wAgentCodeIn

	-- return result, order depends on win or loss
	IF(@pShowType = 'WIN')
	BEGIN
		select * from (
			SELECT 
				CAST((ROW_NUMBER() OVER (ORDER BY wWinLoss DESC)) AS INT) as wRank, wAgentCodeIn, wAgentCode, wAgentCName, wWinLoss
			FROM 
				#sUoAgentWinLossRankResult 
			WHERE
				wWinLoss > 0) r
		where r.wRank <= @pRecordNo
		ORDER BY
			r.wRank
	END
	ELSE
	BEGIN
		select * from (
			SELECT 
				CAST((ROW_NUMBER() OVER (ORDER BY wWinLoss)) AS INT) as wRank, wAgentCodeIn, wAgentCode, wAgentCName, wWinLoss
			FROM 
				#sUoAgentWinLossRankResult 
			WHERE
				wWinLoss < 0) r
		where 
			r.wRank <= @pRecordNo
		ORDER BY
			r.wRank
	END


	IF OBJECT_ID('tempdb..#subAgentCodeInRolling') IS NOT NULL
		DROP TABLE #subAgentCodeInRolling
	IF OBJECT_ID('tempdb..#sUoAgentWinLossRankResult') IS NOT NULL
		DROP TABLE #sUoAgentWinLossRankResult
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetAgentWinLossRank] TO [ITUserSU]
GO
