SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [uoa].[spqGetUoRollingWinLossByYearMth]
(
	--account_A11_part2
    --exec [uoa].[spqGetUoRollingWinLossByYearMth] '7000013892', '201212',10
    @pAgentCodeIn varchar(14),
    @pYearMth varchar(6),
	@pCompNo AS		    int,
	@pCurrCode varchar(3),
	@pLocationGrp varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
/*
    SELECT
    	CAST('1900-01-01 00:00:00' AS DATETIME) AS wInDateTime,
        CAST('1900-01-01 00:00:00' AS DATETIME) AS wOutDateTime,
        CAST('' AS NVARCHAR(5)) AS wCardCode,
        CAST(0 AS INT) AS wCompNo,
        CAST('' AS NVARCHAR(10)) AS wCompShortName,
		CAST('' AS NVARCHAR(15)) AS wAgentCodeIn,
        CAST(0 AS NUMERIC(22,4)) AS wRollingAmount,
        CAST(0 AS NUMERIC(18,4)) AS wCustWinLoss,
        CAST('' AS NVARCHAR(6)) AS wYearMth,
        CAST('' AS nvarchar(10)) AS wTranNo
    RETURN
*/

	DECLARE @sAgentCode nvarchar(20) ,
			@sType VARCHAR(10)
	SELECT @sAgentCode =  ma.wAgentCode,@sType = ma.wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn
	 IF (@sType != 'AGENT') BEGIN
		SELECT @pAgentCodeIn = wAgentCodeIn FROM dbo.mAgent ma WHERE ma.wAgentCode = @sAgentCode AND ma.wType = 'AGENT' AND ma.wStatus = 'A'
	 END
		
	CREATE TABLE #TranNoTable 
	(
	   wTranNo varchar(14) ,
	   wRollingAmount NUMERIC(22,4),
	   wMaxYearMth varchar(6),
	   wPeriodCodeIn varchar(14)
	)  
	
	INSERT INTO #TranNoTable(wTranNo,wMaxYearMth,wPeriodCodeIn)
	SELECT rtd.wTranNo ,MAX(CONCAT(rtd.wYear, rtd.wMonth)) AS pYearMth , MAX(sp.wYear + sp.wMonth) -- MAX(dbo.fnGetPeriodCodeInYearMth(rt.wPeriodCodeIn, 'N','N'))
	                FROM dbo.eRollTran rt
	               INNER  JOIN eRollTranDtl  rtd
				   ON rt.wTranNo = rtd.wTranNo
				   INNER JOIN mCompany mc
				   ON mc.wCompNo = rt.wCompNo
				   LEFT JOIN dbo.mSettlePeriod sp ON rt.wPeriodCodeIn = sp.wPeriodCodeIn
	               WHERE rt.wAgentCodeIn = @pAgentCodeIn 
				     --AND (dbo.fnGetPeriodCodeInYearMth(rt.wPeriodCodeIn, 'N', 'N') = @pYearMth OR CONCAT(rtd.wYear, rtd.wMonth) = @pYearMth ) 
					 AND ((sp.wYear + sp.wMonth) = @pYearMth OR CONCAT(rtd.wYear, rtd.wMonth) = @pYearMth)
					 AND (rt.wCompNo = @pCompNo OR @pCompNo = 0)
					 AND ISNULL(rt.wShowType,'') in ('','BX','E')
					 AND (rtd.wCurrCode = @pCurrCode or @pCurrCode = '')
					 AND (mc.wLocationGrp = @pLocationGrp or @pLocationGrp = '')
			    GROUP BY rtd.wTranNo


	--SELECT * FROM #TranNoTable


	UPDATE t SET  t.wRollingAmount  = a.wRollamt 
	FROM #TranNoTable AS t  INNER JOIN 
		(SELECT  wRollAmt = SUM(
				case when (@pCurrCode = '' OR @pCurrCode = 'HKD') then
					wRollingHKD
				else
					wRolling
				End), wTranNo
	         from eRollTranDtl 
			 WHERE wTranNo IN (SELECT wTranNo FROM #TranNoTable)
			 AND (wYear + wMonth) = @pYearMth
			 GROUP BY wTranNo) a  
		  ON  t.wTranNo = a.wTranNo 

   --SELECT * FROM #TranNoTable

   SELECT rt.wInDateTime, ISNULL(rt.wOutDateTime,'1900-01-01 00:00:00') AS wOutDateTime,rt.wCardCode,rt.wCompNo,m.wShortName AS wCompShortName ,rt.wAgentCodeIn,t.wRollingAmount,
			ISNULL((CASE WHEN  (t.wMaxYearMth <> t.wPeriodCodeIn) THEN 0 ELSE  rt.wCustWinLoss END),0) AS wCustWinLoss,
			rt.wTranNo,@pYearMth AS wYearMth   
		  FROM dbo.eRollTran rt 
          INNER JOIN  #TranNoTable AS t 
		  ON  rt.wTranNo = t.wTranNo 
		  LEFT  JOIN mCompany m
		  ON m.wCompNo = rt.wCompNo
		  where m.wStatus = 'A' and m.wNotForRolling = 0
		  AND ISNULL(rt.wShowType,'') in ('','BX','E')
		  ORDER  BY rt.wInDateTime
	

    IF OBJECT_ID('tempdb..#TranNoTable') IS NOT NULL
		DROP TABLE #TranNoTable

END



GO
