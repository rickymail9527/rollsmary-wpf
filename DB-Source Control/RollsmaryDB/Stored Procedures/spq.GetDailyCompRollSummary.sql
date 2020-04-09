SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDailyCompRollSummary] 
(
	@pDate DATE)
	/*
	exec [spq].[GetDailyCompRollSummary] '2010-10-05'
	*/
AS
--DECLARE
--	@pDate DATE = '2019-06-25'
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pDate;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime, -- varchar(20)
						@pUseArch = @sUseArcheRollTran OUTPUT;

	DECLARE @sReturn TABLE (
		wNumOfActiveAcc INT,
		wNumOfActiveMacauAcc INT,
		wTotalRollingAmt DECIMAL(18, 4),
		wTotalRollingMacauAmt DECIMAL(18, 4),
		wTopRollingAcc_wAgentCodeIn VARCHAR(14),
		wTopRollingAcc_wCName NVARCHAR(30),
		wTopRollingAcc_wAgentCode_Display NVARCHAR(30),
		wTopRollingAmt DECIMAL(18, 4)
		);

	-- dbml
	--SELECT * FROM @sReturn; RETURN

	DECLARE 
		@sNumOfActiveAcc INT,
		@sNumOfActiveMacauAcc INT,
		@sTotalRollingAmt DECIMAL(18, 4),
		@sTotalRollingMacauAmt DECIMAL(18, 4),
		@sTopRollingAcc_wAgentCodeIn VARCHAR(14),
		@sTopRollingAcc_wCName NVARCHAR(30),
		@sTopRollingAcc_wAgentCode_Display NVARCHAR(30),
		@sTopRollingAmt DECIMAL(18, 4),
		@sTopRollingLocation NVARCHAR(10)
	
	;WITH cteAllRollTranDtl AS
	(
		Select RowID, wDate, wAgentCodeIn, wCompNo, wRolling, wFxRate, wFxRateChip, wSettleInstantTranNo
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wDate, wAgentCodeIn, wCompNo, wRolling, wFxRate, wFxRateChip, wSettleInstantTranNo
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT Distinct rtd.* INTO #sAllRollTranDtl
	FROM cteAllRollTranDtl rtd
	WHERE rtd.wDate = @pDate

	;WITH cteUpdAcc
	AS (
		SELECT DISTINCT a.wAgentCodeIn,
			a.IsMacau
		FROM (
        /*
        	-- Jay: Luis call to comment this
			SELECT DISTINCT ect.wAgentCodeIn,
				CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END AS IsMacau
			FROM eChipTran ect
			INNER JOIN mCompany mc
				ON mc.wCompNo = ect.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ect.wAgentCodeIn = ma.wAgentCodeIn
				AND ma.wType = 'AGENT'
			WHERE wCurDateTime between @pDate and DATEADD(day,1,@pDate)
			
			UNION
			
			SELECT DISTINCT ect.wAgentCodeIn,
				CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END AS IsMacau
			FROM eCapitalTran ect
			INNER JOIN mCompany mc
				ON mc.wCompNo = ect.wCompNo
			INNER JOIN dbo.mAgent ma
				ON ect.wAgentCodeIn = ma.wAgentCodeIn
				AND ma.wType = 'AGENT'
			WHERE wCurDateTime between @pDate and DATEADD(day,1,@pDate)
			
			UNION
			
			SELECT DISTINCT eit.wAgentCodeIn,
				CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END AS IsMacau
			FROM eIOUTran eit
			INNER JOIN mCompany mc
				ON mc.wCompNo = eit.wCompNo
			INNER JOIN dbo.mAgent ma
				ON eit.wAgentCodeIn = ma.wAgentCodeIn
				AND ma.wType = 'AGENT'
			WHERE wCurDateTime between @pDate and DATEADD(day,1,@pDate)
			
			UNION
			
			SELECT DISTINCT esit.wAgentCodeIn,
				CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END AS IsMacau
			FROM eSpecialIOUTran esit
			INNER JOIN mCompany mc
				ON mc.wCompNo = esit.wCompNo
			INNER JOIN dbo.mAgent ma
				ON esit.wAgentCodeIn = ma.wAgentCodeIn
				AND ma.wType = 'AGENT'
			WHERE wCurDateTime between @pDate and DATEADD(day,1,@pDate)
			
			UNION 
			
			SELECT DISTINCT ert.wAgentCodeIn,
				CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END AS IsMacau
			FROM eRollTran ert
			INNER JOIN mCompany mc
				ON mc.wCompNo = ert.wCompNo
			WHERE wDate = @pDate 
            */
			SELECT 
            	rtd.wAgentCodeIn,
				IsMacau = CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END
			FROM 
            	#sAllRollTranDtl rtd WITH (nolock)
			INNER JOIN 
            	mCompany mc ON mc.wCompNo = rtd.wCompNo
			WHERE 
            	rtd.wDate = @pDate
            GROUP BY
            	rtd.wAgentCodeIn, CASE WHEN mc.wLocation = 'macau' THEN 1 ELSE 0 END
			) AS a
		)

	SELECT @sNumOfActiveAcc = Count(DISTINCT wAgentCodeIn),
		@sNumOfActiveMacauAcc = SUM(IsMacau)
	FROM cteUpdAcc



	SELECT @sTotalRollingAmt = Sum(wRolling * wFxRate * ert.wFxRateChip),
		@sTotalRollingMacauAmt = Sum(CASE WHEN mc.wLocation = 'macau' THEN wRolling * wFxRate * ert.wFxRateChip ELSE 0 END)
	FROM #sAllRollTranDtl ert WITH (nolock)
	INNER JOIN mCompany mc
		ON mc.wCompNo = ert.wCompNo
	WHERE wDate = @pDate		
		and isnull(ert.wSettleInstantTranNo,'')=''  -- Igore Any Instant Settlement

	;WITH cteExAgentList AS (
			SELECT wAgentCodeIn FROM dbo.mAgent WHERE wAgentCode_Old IN ('JJ88888', 'JJ88889')
		)

	SELECT TOP 1 @sTopRollingAmt = SUM(ert.wRolling * ert.wFxRate * ert.wFxRateChip),
		@sTopRollingAcc_wCName = ma.wCName,
		@sTopRollingAcc_wAgentCodeIn = ert.wAgentCodeIn,
		@sTopRollingAcc_wAgentCode_Display = ma.wAgentCode_Display
	FROM #sAllRollTranDtl ert WITH (nolock)
	INNER JOIN mAgent ma
		ON ma.wAgentCodeIn = ert.wAgentCodeIn
	where ert.wDate = @pDate
		and isnull(ert.wSettleInstantTranNo,'')=''  -- Igore Any Instant Settlement
		and ma.wAgentCodeIn NOT IN (
			SELECT wAgentCodeIn FROM cteExAgentList 
		)
	GROUP BY ert.wAgentCodeIn,
		ma.wCName,
		ma.wAgentCode_Display
	ORDER BY SUM(ert.wRolling * ert.wFxRate * ert.wFxRateChip) DESC

	SELECT TOP 1 @sTopRollingLocation = CASE WHEN mc.wLocation = 'cambodia' THEN mc.wCName ELSE lu.wTitle END 
	--SELECT lu.wTitle, SUM(ert.wRolling * ert.wFxRate * ert.wFxRateChip)
	FROM #sAllRollTranDtl ert
	INNER JOIN dbo.mCompany mc
	ON ert.wCompNo = mc.wCompNo
	INNER JOIN mLookUp lu
	ON lu.wType = 'COUNTRY'
	AND  mc.wLocation = lu.wCode
	WHERE ert.wAgentCodeIn = @sTopRollingAcc_wAgentCodeIn
	GROUP BY ert.wAgentCodeIn,
	CASE WHEN mc.wLocation = 'cambodia' THEN mc.wCName ELSE lu.wTitle END 
	ORDER BY SUM(ert.wRolling * ert.wFxRate * ert.wFxRateChip) DESC


	SELECT ISNULL(@sNumOfActiveAcc,0) AS wNumOfActiveAcc,
		ISNULL(@sNumOfActiveMacauAcc,0) AS wNumOfActiveMacauAcc,
		ISNULL(@sTotalRollingAmt,0) AS wTotalRollingAmt,
		ISNULL(@sTotalRollingMacauAmt,0) AS wTotalRollingMacauAmt,
		ISNULL(@sTopRollingAcc_wAgentCodeIn,'') AS wTopRollingAcc_wAgentCodeIn,
		ISNULL(@sTopRollingAcc_wCName,'') AS wTopRollingAcc_wCName,
		ISNULL(@sTopRollingAcc_wAgentCode_Display,'') AS wTopRollingAcc_wAgentCode_Display,
		ISNULL(@sTopRollingAmt,0) AS wTopRollingAmt,
		ISNULL(@sTopRollingLocation, '') AS wTopRollingLocation
			
	IF object_id('tempdb..#sAllRollTranDtl') IS NOT NULL
	DROP TABLE #sAllRollTranDtl


END





GO
GRANT EXECUTE ON  [spq].[GetDailyCompRollSummary] TO [ITUserSU]
GO
