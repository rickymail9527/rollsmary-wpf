SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spq].[GetRptMonthTotalPoint] (
    /*	
	  2019-11-07,OP#34731 報表: 食津累數報表->月結總積分(report) 
	*/
    -- EXEC  [spq].[GetRptMonthTotalPoint] '201707'
    @pYearMonth VARCHAR (6)
)
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   ;WITH cteMonthlyPoint AS (
	   SELECT  SUBSTRING(wSettleTranNo, 4, 6) AS YearMonth,
			   CASE WHEN wProcessType IN ('CURRENT_POINT', 'CUR_WYNN_NONSHARE_PT') THEN N'轉碼積分' 
					WHEN wProcessType = 'BONUS_POINT' THEN N'贈送積分'  
					ELSE '' END AS wDrinkGrp,
			   CASE WHEN wProcessType IN ('CUR_WYNN_NONSHARE_PT') THEN N'永利' 
			        ELSE N'通用' END AS WynnCommon,
			   wCurrCode ,
			   SUM(wPoint) AS TotalAmt,
			   SUBSTRING(wSettleTranNo, 1, 2) AS CompNo 
			FROM eSettleTranDtlSum
			WHERE SUBSTRING(wSettleTranNo, 4, 6) = @pYearMonth
				AND wTranType = 'H_PointExpDtl'
				AND wProcessType IN ('CURRENT_POINT', 'BONUS_POINT', 'CUR_WYNN_NONSHARE_PT')
			GROUP BY SUBSTRING(wSettleTranNo, 4, 6),
				wProcessType,
				wDrinkGrp,
				wCurrCode,
				SUBSTRING (wSettleTranNo, 1, 2)
		UNION ALL 
	    SELECT  @pYearMonth AS YearMonth,
				N'月息積分' AS wDrinkGrp,
				N'通用'  AS WynnCommon,
				e.wCurrCode,
				SUM(ISNULL(e.wInAmt, 0)) AS TotalAmt,
				SUBSTRING(e.wPeriodCodeIn, 1, 2) AS CompNo 
			FROM eBFTran e
			INNER JOIN dbo.eMonthlyInterest mi
			    ON mi.wPointID = e.RowID
			WHERE e.wActionType = ''
				AND e.wItemGrp = 'DRINK'
				AND mi.wYearMth = @pYearMonth
				AND mi.wStatus = 'S'
			GROUP BY e.wCurrCode,
			    SUBSTRING(e.wPeriodCodeIn, 1, 2)
 )
  SELECT cmp.YearMonth,
         cmp.wDrinkGrp,
		 cmp.WynnCommon,
		 cmp.wCurrCode,
		 cmp.TotalAmt,
		 CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' 
		      WHEN mc.wLocationGrp = 'aust01' THEN N'墨爾本' 
			  WHEN mc.wLocationGrp = 'philip02' THEN N'菲律賓' 
			  WHEN mc.wLocationGrp = 'viet01' THEN N'越南' 
			  WHEN mc.wLocationGrp = 'camb01' THEN N'柬埔寨' 
			  ELSE mc.wLocationGrp END AS LocationGrp
		 FROM cteMonthlyPoint cmp
        LEFT JOIN mCompany mc ON mc.wCompNo = cmp.CompNo 

END;


GO
