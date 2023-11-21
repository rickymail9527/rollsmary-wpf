SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollingLatest3Months]
(

	/*
	EXEC [dbo].[spqGetRollingLatest3Months] 'AA9707'
	*/
	@pAgentCode AS				NVARCHAR(50),
    @pIncludeChildAgents AS		VARCHAR(1) = 'N'
)
AS
BEGIN
	/* FOR edmx */
/*
	Declare @sAfterRtnList Table
		(
			wYear					CHAR(4),
			wMonth					CHAR(2),
			wRolling				NUMERIC(22, 4) default 0,
			wRolling_FC				NUMERIC(22, 4) default 0,
			wRolling_F				NUMERIC(22, 4) default 0,
			wRolling_Y				NUMERIC(22, 4) default 0,
			wIOURtn					NUMERIC(18, 4) default 0
	);
	SELECT * from @sAfterRtnList;
	return

*/

	DECLARE @sTblAgentCodeIn TABLE
	(
		wAgentCodeIn varchar(14)
	)
    
    CREATE TABLE #sTblAgentCodeIn
	(
		wAgentCodeIn varchar(14) NOT NULL 
	)
    
    INSERT INTO #sTblAgentCodeIn SELECT wAgentCodeIn FROM mAgent 
		WHERE (wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode) AND wStatus='A' AND wType = 'AGENT'
    
    IF (@pIncludeChildAgents = 'Y')
	BEGIN
	    INSERT INTO 
        	#sTblAgentCodeIn 
        SELECT 
        	wAgentCodeIn 
        FROM 
        	mAgentLevel al 
        WHERE 
        	al.wLvlAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #sTblAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        AND
       		wAgentCodeIn NOT IN (SELECT wAGentCodeIn FROM #sTblAgentCodeIn)
    END
    
    ;WITH cteReturnYearMonth AS
    (
		SELECT 
        	TOP 4 wYear, wMonth 
        FROM 
        	mSettlePeriod sp 
        WHERE 
        	GETDATE() BETWEEN wStartDatetime AND DATEADD(MONTH, 3, wEndDateTime)
        GROUP BY 
        	wYear, wMonth 
        ORDER BY 
        	wYear DESC, wMonth DESC
    ),
    cteRolling AS
    (
    	SELECT 
        	TOP 4
        	rtd.wYear, rtd.wMonth, 
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
		WHERE ISNULL(rt.wShowType,'') in ('','BX','E')
        GROUP BY 
        	rtd.wYear, rtd.wMonth 
        ORDER BY 
        	rtd.wYear DESC, rtd.wMonth DESC
    ),
	cteForeignCageRolling AS
	(
    	SELECT 
        	TOP 4
        	rtd.wYear, rtd.wMonth, 
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	eRollTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		eRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
		WHERE
			rt.wCompNo IN (SELECT wCompNo FROM mCompany WHERE wLocationGrp !='mac01')
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
        GROUP BY 
        	rtd.wYear, rtd.wMonth 
        ORDER BY 
        	rtd.wYear DESC, rtd.wMonth DESC
	),
	cteForeignRolling AS
    (
    	SELECT 
        	TOP 4
			sp.wYear,
			sp.wMonth,
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	eForeignTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		eForeignTranDtl rtd WITH (NOLOCK) ON rtd.wForeignTranRID = rt.RowID
		INNER JOIN
			dbo.mSettlePeriod sp ON rt.wPeriodCodeIn = rt.wPeriodCodeIn
        GROUP BY 
        	sp.wYear, sp.wMonth
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
    ),
    cteOperateRolling AS
	(
    	SELECT 
        	TOP 4
			sp.wYear,
			sp.wMonth,
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	eOperateTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		eOperateTranDtl rtd WITH (NOLOCK) ON rtd.wOperateTranRID = rt.RowID
		INNER JOIN
			dbo.mSettlePeriod sp ON rt.wPeriodCodeIn = rt.wPeriodCodeIn
        GROUP BY 
        	sp.wYear, sp.wMonth
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
    ),
	cteIOURtn AS
	(
		SELECT TOP 4 
			rtn.wYear AS wYear,
			rtn.wMonth AS wMonth,
			SUM(wIOURtn) AS wIOURtn
		FROM (
			SELECT
				TOP 4
				sp.wYear,
				sp.wMonth,
				SUM(wAmount) AS wIOURtn
			FROM
				eIOUTran iou WITH (NOLOCK)
			INNER JOIN
				#sTblAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN
				mSettlePeriod sp ON iou.wPeriodCodeIn = sp.wPeriodCodeIn
			WHERE
				iou.wIOUType = 'IOU'
				AND iou.wTranType IN ('SR','IR','CIR','PR')
			GROUP BY 
        		sp.wYear, sp.wMonth

			UNION ALL
			SELECT
				TOP 4
				sp.wYear,
				sp.wMonth,
				SUM(wAmount) AS wIOURtn
			FROM
				eSpecialIOUTran siou WITH (NOLOCK)
			INNER JOIN
				dbo.mSettlePeriod sp ON siou.wPeriodCodeIn = sp.wPeriodCodeIn          
	        INNER JOIN
	        	#sTblAgentCodeIn a ON siou.wAgentCodeIn = a.wAgentCodeIn
			WHERE
				siou.wType IN ('F','Y')
				AND siou.wTranType in ('SR','IR','CIR','CWR','TSR')
			GROUP BY 
        		sp.wYear, sp.wMonth
		) rtn
		GROUP BY rtn.wYear, rtn.wMonth
		ORDER BY rtn.wYear DESC, rtn.wMonth DESC
	)
	SELECT
		rym.wYear, rym.wMonth, 
		ISNULL(rtd.wRolling, 0) AS wRolling,
		ISNULL(rfc.wRolling, 0) AS wRolling_FC,
		ISNULL(rf.wRolling, 0) AS wRolling_F,
		ISNULL(ro.wRolling, 0) AS wRolling_Y,
		ISNULL(iou.wIOURtn, 0) AS wIOURtn
	FROM
    	cteReturnYearMonth rym
    LEFT JOIN
    	cteRolling rtd ON rym.wYear = rtd.wYear AND rym.wMonth = rtd.wMonth
	LEFT JOIN
		cteForeignCageRolling rfc ON rym.wYear = rfc.wYear AND rym.wMonth = rfc.wMonth
	LEFT JOIN
		cteForeignRolling rf ON rym.wYear = rf.wYear AND rym.wMonth = rf.wMonth
	LEFT JOIN
		cteOperateRolling ro ON rym.wYear = ro.wYear AND rym.wMonth = ro.wMonth
	LEFT JOIN
		cteIOURtn iou ON rym.wYear = iou.wYear AND rym.wMonth = iou.wMonth
    ORDER BY 
		rym.wYear DESC, rym.wMonth DESC


	IF OBJECT_ID('tempdb..#sTblAgentCodeIn') IS NOT NULL
		DROP TABLE #sTblAgentCodeIn

END





GO
