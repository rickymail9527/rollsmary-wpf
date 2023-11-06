SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCRMOperateOrForeignPeriod]
(
	/*		
		exec spqGetCRMOperateOrForeignCountPeriod '1000010016','201401','201407','Y'
		exec spqGetCRMOperateOrForeignCountPeriod '1000015893','201301','201407','Y'
		exec spqGetCRMOperateOrForeignCountPeriod '1000031104','201312','201405','Y'
		exec spqGetCRMOperateOrForeignCountPeriod '1000010180','201312','201412','F'
		;
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pFYearMth AS VARCHAR(6),
	@pTYearMth AS VARCHAR(6),
	@pType	   AS VARCHAR(1) --Y = Operate ,F =Foreign
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFYearMth)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheForeignTran VARCHAR(1);

	SET @sTable = 'eForeignTran';
	SET @sDateTime = @pFYearMth ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheForeignTran OUTPUT;
							
	DECLARE 
    	@sCountMonth			AS NUMERIC(18, 4),
        @sPlaceCount			AS INT
        
	SELECT @sCountMonth = DATEDIFF(MONTH,CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE), CAST (LEFT(@pTYearMth,4) + '-' + RIGHT(@pTYearMth,2) + '-1' AS DATE))  + 1

	IF @pType = 'Y' BEGIN
		WITH cteAllOperateTran AS (
		  SELECT eot.wCurDateTime, eot.wRefNo, eot.wCapitalHKD, eot.wRollingHKD, eot.wWinLossHKD, eot.wPeriodCodeIn, eot.wIntroducer FROM dbo.eOperateTran AS eot
		--   UNION ALL
		--   SELECT vot.wCurDateTime, vot.wRefNo, vot.wCapitalHKD, vot.wRollingHKD, vot.wWinLossHKD, vot.wPeriodCodeIn, vot.wIntroducer FROM arch.vwOperateTran AS vot
		)
		SELECT 
			e.wCurDateTime, e.wRefNo, wCapital = e.wCapitalHKD, wRolling = e.wRollingHKD, wWinLoss = e.wWinLossHKD, 
            wExpense = CAST(0 AS NUMERIC(18,4))
		FROM 
			cteAllOperateTran e
		INNER JOIN 
			dbo.mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE
			(s.wYear + s.wMonth >=  @pFYearMth  and s.wYear + s.wMonth <= @pTYearMth)
		AND
			(e.wIntroducer = @pAgentCodeIn)
	END 
	ELSE BEGIN
    	;WITH cteAllForeignTran AS (
		  SELECT eft.RowID, eft.wCurDateTime, eft.wRefNo, eft.wCapital, eft.wRolling, eft.wWinLoss, eft.wPeriodCodeIn, eft.wAgentCodeIn FROM dbo.eForeignTran AS eft
		  UNION ALL
		  SELECT vft.RowID, vft.wCurDateTime, vft.wRefNo, vft.wCapital, vft.wRolling, vft.wWinLoss, vft.wPeriodCodeIn, vft.wAgentCodeIn FROM arch.vwForeignTran AS vft WHERE @sUseArcheForeignTran = 'Y'
	   ),
	   cteAllForeignTranDtl AS (
		  SELECT eftd.RowID, eftd.wForeignTranRID FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.RowID, vftd.wForeignTranRID FROM arch.vwForeignTranDtl AS vftd
	   ),
	   cteAllForeignTranDtlInOut AS (
		  SELECT eftdio.wAmount, eftdio.wForeignTranDtlRID FROM dbo.eForeignTranDtlInOut AS eftdio
		  UNION ALL
		  SELECT vftdio.wAmount, vftdio.wForeignTranDtlRID FROM arch.vwForeignTranDtlInOut AS vftdio
	   ),
	   cteExpense AS (
        	SELECT
            	ftd.wForeignTranRID, wAmount = SUM(ftio.wAmount)
            FROM
            	cteAllForeignTranDtl ftd
            INNER JOIN
            	cteAllForeignTranDtlInOut ftio ON ftd.RowID = ftio.wForeignTranDtlRID
            GROUP BY
            	ftd.wForeignTranRID
        )
    
		SELECT 
			ft.wCurDateTime, ft.wRefNo, ft.wCapital, ft.wRolling, ft.wWinLoss, wExpense = exp.wAmount
		FROM 
			cteAllForeignTran ft
        LEFT JOIN
        	cteExpense exp ON ft.RowID = exp.wForeignTranRID
		INNER JOIN 
			dbo.mSettlePeriod s on ft.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE 
			(s.wYear + s.wMonth >=  @pFYearMth  and s.wYear + s.wMonth <= @pTYearMth)
		AND
			(ft.wAgentCodeIn = @pAgentCodeIn)

/*
		SELECT 
			@sPlaceCount = @sPlaceCount +  COUNT(*)
		FROM 
			eRollTran e 
		INNER JOIN 
			mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
		INNER JOIN 
			mCompany mc on e.wCompNo = mc.wCompNo
		WHERE 
	
			(s.wYear + wMonth >=  @pFYearMth  and s.wYear + wMonth <= @pTYearMth)
		AND
			(wAgentCodeIn = @pAgentCodeIn)
		AND
			mc.wLocationGrp != 'mac01'
*/
	END 
	--PRINT @sCountMonth
--	SELECT wAvgCount = CAST (@sPlaceCount / @sCountMonth AS FLOAT)
END


GO
