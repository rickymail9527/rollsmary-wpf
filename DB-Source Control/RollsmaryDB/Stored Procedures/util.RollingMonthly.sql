SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RollingMonthly]
AS
BEGIN
	SET NOCOUNT ON;
    
    WITH cteAllRollTran AS (
		  SELECT ert.wTranNo, ert.wCompNo, ert.wShowType FROM dbo.eRollTran AS ert WHERE ISNULL(ert.wShowType,'') in ('','BX','E')
		  UNION ALL
		  SELECT vrt.wTranNo, vrt.wCompNo, vrt.wShowType FROM arch.vwRollTran AS vrt WHERE ISNULL(vrt.wShowType,'') in ('','BX','E')
		),
		cteAllRollTranDtl AS (
		  SELECT ertd.wYear, ertd.wMonth, ertd.wRollDateTime, ertd.wRolling, ertd.wFxRate, ertd.wTranNo, ertd.wSettleInstantTranNo FROM dbo.eRollTranDtl AS ertd 
		  WHERE ISNULL(ertd.wSettleInstantTranNo, '') = ''
		  UNION ALL
		  SELECT vrtd.wYear, vrtd.wMonth, vrtd.wRollDateTime, vrtd.wRolling, vrtd.wFxRate, vrtd.wTranNo, vrtd.wSettleInstantTranNo FROM arch.vwRollTranDtl AS vrtd 
		  WHERE ISNULL(vrtd.wSettleInstantTranNo, '') = ''
		)
	select
    	RowID = ROW_NUMBER() OVER (order by wYear, wMonth, DATEPART(WK, rtd.wRollDateTime)),
		wYear, wMonth, wWeek = DATEPART(WK, rtd.wRollDateTime),
		wRollingHKD = SUM(rtd.wRolling * rtd.wFxRate)
	INTO 
		#sRollingMacau
	from 
		cteAllRollTranDtl rtd WITH (NOLOCK) 
	INNER JOIN
		cteAllRollTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	INNER JOIN
		mCompany c ON c.wCompNo = rt.wCompNo and c.wLocationGrp = 'mac01'
	WHERE
		ISNULL(rtd.wSettleInstantTranNo, '') = ''
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
	GROUP BY
		wYear, wMonth, DATEPART(WK, rtd.wRollDateTime)
    HAVING
    	wYear IS NOT NULL AND wMonth IS NOT NULL
	ORDER BY
		wYear, wMonth, DATEPART(WK, rtd.wRollDateTime)
        
        
    SELECT
    	cur.wYear, cur.wMonth, cur.wWeek, cur.wRollingHKD,
        wWeekRatio = CASE WHEN ISNULL(lastWeek.wRollingHKD, 0) = 0 THEN 0 ELSE ISNULL(cur.wRollingHKD, 0) / lastWeek.wRollingHKD END
    FROM
    	#sRollingMacau cur
    LEFT JOIN
    	#sRollingMacau lastWeek ON (cur.RowID - 1) = lastWeek.rowid
        
        
    ;WITH cteMonthly AS (
    	SELECT
        	RowID = ROW_NUMBER() OVER (order by wYear, wMonth),
	        wYear, wMonth, wRollingHKD = SUM(wRollingHKD)
        FROM
        	#sRollingMacau
        GROUP BY 
        	wYear, wMonth       
    )
    
    SELECT
    	cur.wYear, cur.wMonth, cur.wRollingHKD,
        wWeekRatio = CASE WHEN ISNULL(l.wRollingHKD, 0) = 0 THEN 0 ELSE ISNULL(cur.wRollingHKD, 0) / l.wRollingHKD END
    FROM
    	cteMonthly cur
    LEFT JOIN
    	cteMonthly l ON (cur.RowID - 1) = l.rowid
        



    ;WITH cteYearly AS (
    	SELECT
        	RowID = ROW_NUMBER() OVER (order by wYear),
	        wYear, wRollingHKD = SUM(wRollingHKD)
        FROM
        	#sRollingMacau
        GROUP BY 
        	wYear
    )
    
    SELECT
    	cur.wYear, cur.wRollingHKD,
        wYearRatio = CASE WHEN ISNULL(l.wRollingHKD, 0) = 0 THEN 0 ELSE ISNULL(cur.wRollingHKD, 0) / l.wRollingHKD END
    FROM
    	cteYearly cur
    LEFT JOIN
    	cteYearly l ON (cur.RowID - 1) = l.rowid
        
	DROP TABLE #sRollingMacau;
END


GO
