SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetCRMOperateOrForeignPeriod]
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
	DECLARE 
    	@sCountMonth			AS NUMERIC(18, 4),
        @sPlaceCount			AS INT
        
	SELECT @sCountMonth = DATEDIFF(MONTH,CAST (LEFT(@pFYearMth,4) + '-' + RIGHT(@pFYearMth,2) + '-1' AS DATE), CAST (LEFT(@pTYearMth,4) + '-' + RIGHT(@pTYearMth,2) + '-1' AS DATE))  + 1

	IF @pType = 'Y' BEGIN
		SELECT 
			e.wCurDateTime, e.wRefNo, wCapital = e.wCapitalHKD, wRolling = e.wRollingHKD, wWinLoss = e.wWinLossHKD, 
            wExpense = CAST(0 AS NUMERIC(18,4))
		FROM 
			eOperateTran e
		INNER JOIN 
			mSettlePeriod s on e.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE
			(s.wYear + wMonth >=  @pFYearMth  and s.wYear + wMonth <= @pTYearMth)
		AND
			(wIntroducer = @pAgentCodeIn)
	END 
	ELSE BEGIN
    	;WITH cteExpense AS (
        	SELECT
            	ftd.wForeignTranRID, wAmount = SUM(ftio.wAmount)
            FROM
            	eForeignTranDtl ftd
            INNER JOIN
            	eForeignTranDtlInOut ftio ON ftd.RowID = ftio.wForeignTranDtlRID
            GROUP BY
            	ftd.wForeignTranRID
        )
    
		SELECT 
			ft.wCurDateTime, ft.wRefNo, ft.wCapital, ft.wRolling, ft.wWinLoss, wExpense = exp.wAmount
		FROM 
			eForeignTran ft
        LEFT JOIN
        	cteExpense exp ON ft.RowID = exp.wForeignTranRID
		INNER JOIN 
			mSettlePeriod s on ft.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE 
			(s.wYear + wMonth >=  @pFYearMth  and s.wYear + wMonth <= @pTYearMth)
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
