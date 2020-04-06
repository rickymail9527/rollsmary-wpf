SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingLatest3Months]
(
	/*
	  版面：RollsMary.Web\Api_For_CRM\AgentNumbersInfo.aspx.cs
	  Remark:這個sp是為了GetRollingLastest3Months分Operate DB
	  EXEC [dbo].[spqGetRollingLatest3Months] 'AA9707'
	*/
	@pAgentCode AS				NVARCHAR(50),
    @pIncludeChildAgents AS		VARCHAR(1) = 'N',
	@pXML				AS		XML = NULL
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
    DECLARE @sOpNewDbFlow  VARCHAR(1);

	DECLARE @sTblAgentCodeIn TABLE
	(
		wAgentCodeIn varchar(14)
	)

	DECLARE @sTblOperateRolling TABLE
	(
		wYear varchar(4),
		wMonth varchar(2),
		wRolling numeric(18,4)
	)
    
    CREATE TABLE #sTblAgentCodeIn
	(
		wAgentCodeIn varchar(14) NOT NULL 
	)

	SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();
    
    INSERT INTO #sTblAgentCodeIn SELECT wAgentCodeIn FROM dbo.mAgent 
		WHERE (wAgentCode = @pAgentCode or wAgentCode_Old = @pAgentCode) AND wStatus='A' AND wType = 'AGENT'
    
    IF (@pIncludeChildAgents = 'Y')
	BEGIN
	    INSERT INTO 
        	#sTblAgentCodeIn 
        SELECT 
        	al.wAgentCodeIn 
        FROM 
        	dbo.mAgentLevel al 
        WHERE 
        	al.wLvlAgentCodeIn = (SELECT TOP 1 wAgentCodeIn FROM #sTblAgentCodeIn)
        AND
        	al.wExpireYearMth = ''
        AND
       		al.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sTblAgentCodeIn)
    END

	IF(ISNULL(@sOpNewDbFlow,'') = 'Y')
	BEGIN
		DECLARE @sDocHandle	INT

		DECLARE @sKeyList TABLE (
			wPeriodCodeIn VARCHAR(14),
			wRolling NUMERIC(18,4)
		);

		EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
		INSERT INTO @sKeyList(wPeriodCodeIn,wRolling)
		SELECT
			wPeriodCodeIn,wRolling
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wPeriodCodeIn VARCHAR(14),
			wRolling NUMERIC(18,4)
		);

		INSERT INTO @sTblOperateRolling(wYear,wMonth,wRolling)
		SELECT 
			TOP 4
			sp.wYear,
			sp.wMonth,
			SUM(k.wRolling) AS wRolling
		FROM 
			@sKeyList k
		INNER JOIN
			dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = k.wPeriodCodeIn 
		GROUP BY 
        	sp.wYear, sp.wMonth
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
	END
	ELSE
	BEGIN
	    WITH cteAllOperateTran AS (
		  SELECT eot.RowID, eot.wAgentCodeIn, eot.wPeriodCodeIn FROM dbo.eOperateTran AS eot WITH (NOLOCK)
		--   UNION ALL
		--   SELECT vot.RowID, vot.wAgentCodeIn, vot.wPeriodCodeIn FROM arch.vwOperateTran AS vot WITH (NOLOCK)
	    ),
	    cteAllOperateTranDtl AS (
			 SELECT eotd.wRolling, eotd.wOperateTranRID FROM dbo.eOperateTranDtl AS eotd WITH (NOLOCK)
			--  UNION ALL
			--  SELECT votd.wRolling, votd.wOperateTranRID FROM arch.vwOperateTranDtl AS votd WITH (NOLOCK)
	    )
	    INSERT INTO @sTblOperateRolling(wYear,wMonth,wRolling)
		SELECT 
        	TOP 4
			sp.wYear,
			sp.wMonth,
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	cteAllOperateTran rt
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		cteAllOperateTranDtl rtd ON rtd.wOperateTranRID = rt.RowID
		INNER JOIN
			dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = rt.wPeriodCodeIn
        GROUP BY 
        	sp.wYear, sp.wMonth
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
	END
    
    ;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wShowType, wCompNo, wCageCodeIn  from dbo.eRollTran WITH (nolock)
	), 
	cteAllRollTranDtl AS
	(
		Select RowID, wYear, wMonth, wTranNo, wRolling from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wYear, wMonth, wTranNo, wRolling from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllIOUTran AS (
		  SELECT eit.wAmount, eit.wAgentCodeIn, eit.wPeriodCodeIn, eit.wIOUType, eit.wTranType FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT vit.wAmount, vit.wAgentCodeIn, vit.wPeriodCodeIn, vit.wIOUType, vit.wTranType FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	),
	cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wAgentCodeIn, eft.wPeriodCodeIn FROM dbo.eForeignTran AS eft WITH (NOLOCK)
	   UNION ALL
	   SELECT vft.RowID, vft.wAgentCodeIn, vft.wPeriodCodeIn FROM arch.vwForeignTran AS vft WITH (NOLOCK)
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.wForeignTranRID, eftd.wRolling FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK)
		  UNION ALL
		  SELECT vftd.wForeignTranRID, vftd.wRolling FROM arch.vwForeignTranDtl AS vftd WITH (NOLOCK)
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wPeriodCodeIn, wAmount, wType, wTranType FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wPeriodCodeIn, wAmount, wType, wTranType FROM arch.vwSpecialIOUTran AS vsit
	),
	cteReturnYearMonth AS
    (
		SELECT 
        	TOP 4 sp.wYear, sp.wMonth 
        FROM 
        	dbo.mSettlePeriod sp 
        WHERE 
        	GETDATE() BETWEEN sp.wStartDateTime AND DATEADD(MONTH, 3, sp.wEndDateTime)
        GROUP BY 
        	sp.wYear, sp.wMonth 
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
    ),
    cteRolling AS
    (
    	SELECT 
        	TOP 4
        	rtd.wYear, rtd.wMonth, 
        	SUM(rtd.wRolling) AS wRolling
        FROM
        	cteAllRollTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		cteAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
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
        	cteAllRollTran rt WITH (NOLOCK)
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		cteAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
		WHERE
			rt.wCompNo IN (SELECT wCompNo FROM dbo.mCompany WHERE wLocationGrp !='mac01')
			AND rt.wCageCodeIn IN 
				(SELECT cg.wCageCodeIn from dbo.mCage cg
				 INNER JOIN dbo.mCompany c
				 ON c.wCompNo = cg.wCompNo
				 WHERE c.wLocationGrp !='mac01'
				)
			AND ISNULL(rt.wShowType,'') in ('','BX', 'E')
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
        	cteAllForeignTran rt
        INNER JOIN
        	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
        INNER JOIN
    		cteAllForeignTranDtl rtd ON rtd.wForeignTranRID = rt.RowID
		INNER JOIN
			dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = rt.wPeriodCodeIn
        GROUP BY 
        	sp.wYear, sp.wMonth
        ORDER BY 
        	sp.wYear DESC, sp.wMonth DESC
    ),
 --   cteOperateRolling AS
	--(
 --   	SELECT 
 --       	TOP 4
	--		sp.wYear,
	--		sp.wMonth,
 --       	SUM(rtd.wRolling) AS wRolling
 --       FROM
 --       	eOperateTran rt WITH (NOLOCK)
 --       INNER JOIN
 --       	#sTblAgentCodeIn a ON rt.wAgentCodeIn = a.wAgentCodeIn
 --       INNER JOIN
 --   		eOperateTranDtl rtd WITH (NOLOCK) ON rtd.wOperateTranRID = rt.RowID
	--	INNER JOIN
	--		dbo.mSettlePeriod sp ON sp.wPeriodCodeIn = rt.wPeriodCodeIn
 --       GROUP BY 
 --       	sp.wYear, sp.wMonth
 --       ORDER BY 
 --       	sp.wYear DESC, sp.wMonth DESC
 --   ),
	cteIOURtn AS
	(
		SELECT TOP 4 
			rtn.wYear AS wYear,
			rtn.wMonth AS wMonth,
			SUM(rtn.wIOURtn) AS wIOURtn
		FROM (
			SELECT
				TOP 4
				sp.wYear,
				sp.wMonth,
				SUM(iou.wAmount) AS wIOURtn
			FROM
				cteAllIOUTran iou
			INNER JOIN
				#sTblAgentCodeIn a ON iou.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN
				dbo.mSettlePeriod sp ON iou.wPeriodCodeIn = sp.wPeriodCodeIn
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
				SUM(siou.wAmount) AS wIOURtn
			FROM
				cteAllSpecialIOUTran siou WITH (NOLOCK)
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
		@sTblOperateRolling ro ON rym.wYear = ro.wYear AND rym.wMonth = ro.wMonth
	LEFT JOIN
		cteIOURtn iou ON rym.wYear = iou.wYear AND rym.wMonth = iou.wMonth
    ORDER BY 
		rym.wYear DESC, rym.wMonth DESC


	IF OBJECT_ID('tempdb..#sTblAgentCodeIn') IS NOT NULL
		DROP TABLE #sTblAgentCodeIn

END
GO
