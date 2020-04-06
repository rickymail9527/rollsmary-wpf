SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**************賬房銀頭報表***********************/

CREATE PROCEDURE  [dbo].[spqGetRptCounterBalAudit]
(
	/*
		exec dbo.spqGetRptCounterBalAudit '', '04/01/2015', 'A'
		exec dbo.spqGetRptCounterBalAudit 'ZA', '10/28/2014', 'A'
	*/
	@pLineGrp nvarchar(10),
    @pDate			DATE,
	@PType			VARCHAR(1) -- A = A櫃  B = B櫃
	-- exec dbo.spqGetRptCounterBalAudit '', '2013-02-12', 'B'
	-- exec dbo.spqGetRptCounterBalAudit '', '2013-02-12', 'A'
)
AS
BEGIN
	SET NOCOUNT ON;
	SET FMTONLY OFF;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
  
    DECLARE 
		@sYearMth varchar(6)
 
   /*
   --Excluded LineGrp
	SELECT 
        @sYearMth = wYear + wMonth 
    FROM 
    	mSettlePeriod 
	WHERE 
    	@pDate BETWEEN wStartDate AND wEndDate group by  wYear + wMonth 

	SELECT 
		wCompNo as  grpCompNo,
		wCounterExcludeLineGrp as grpsCounterExcludeLineGrp 
	INTO 
		#GrpExcludeLineGrp
	FROM 
		mCompanyLineGrp 
	WHERE 
		wLineGrp = @pLineGrp 
	AND  
		(wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
	*/

--	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'')
    
    --Excluded Agent
    --temp table method
    
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn varchar(14) 	COLLATE Chinese_Taiwan_Stroke_CI_AS,
		wCompNo 		BIGINT
        primary key (wCompNo, wAgentCodeIn)
	)
/*
		SELECT
			 wAgentCode, wAgentCodeIn,wCompNo 
        INTO
        	#sExcludeAgentCodeIn
		FROM 
			mAgent 
		WHERE 
			wLineGrp IN 
				(	SELECT 
						item 
					FROM 
						dbo.fnSplit((select grpsCounterExcludeLineGrp from #GrpExcludeLineGrp where mAgent.wCompNo=#GrpExcludeLineGrp.grpCompNo and #GrpExcludeLineGrp.grpsCounterExcludeLineGrp!='' ),','))
*/
	
	IF @pLineGrp = '' BEGIN
		---------
		Declare @cuCompNo int, @cuCounterExcludeLineGrp nvarchar(10)
		DECLARE gp_cursor CURSOR FOR
			SELECT wCompNo, isnull(wCounterExcludeLineGrp, '')
				FROM mCompanyLineGrp WHERE wLineGrp = '' AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
		OPEN gp_cursor;
		FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (ISNULL(@cuCounterExcludeLineGrp, '') != '') Begin
				INSERT INTO #sExcludeAgentCodeIn (wCompNo, wAgentCodeIn)
					SELECT @cuCompNo, wAgentCodeIn 
						FROM mAgent ag
						INNER JOIN (SELECT item as wLineGrp FROM dbo.fnSplit(@cuCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
						--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
						--		Or wViewGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
			END
			------
			FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
		END;
		CLOSE gp_cursor;
		DEALLOCATE gp_cursor;
    END
    ELSE BEGIN
    	INSERT INTO
        	#sExcludeAgentCodeIn
    	SELECT 
			c.wCompNo, a.wAgentCodeIn
		FROM
  			mCompany c
	    INNER JOIN
    		mAgent a ON a.wLineGrp != @pLineGrp and a.wViewGrp != @pLineGrp
    END
    IF @pType = 'A' BEGIN
    -- 總大薄, 總存款
	;WITH cteChip AS (
		SELECT
			wCompNo,
			ct.wCurrCode,
			grpsTotalChipBAmt = SUM((CASE WHEN wType = 'B' THEN ROUND(wCashChip + wNNChip, 4) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmt = SUM((CASE WHEN wType = 'I' THEN ROUND(wCashChip + wNNChip, 4) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipBAmtHKD = SUM((CASE WHEN wType = 'B' THEN ROUND((wCashChip + wNNChip) * ISNULL(cp.wFxRate, 1), 4) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmtHKD = SUM((CASE WHEN wType = 'I' THEN ROUND((wCashChip + wNNChip) * ISNULL(cp.wFxRate, 1), 4) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END))
		FROM 
			eChipTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 

		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
		AND
			(wDate<=@pDate) 
		group by 
			wCompNo,ct.wCurrCode
	), 
    -- 股本, 營運食貨, 凍M, 月息總數
    cteCapital AS (
		SELECT
			wCompNo,
			ct.wCurrCode,
			wMthInterestAmt = SUM((CASE WHEN wType = 'M' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			wYellowAmt = SUM((CASE WHEN wType = 'Y' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
            wFreezeAmt = SUM((CASE WHEN wType = 'F' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
            wCapitalAmt = SUM((CASE WHEN wType = 'S' THEN wAmount ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			wMthInterestAmtHKD = SUM((CASE WHEN wType = 'M' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			wYellowAmtHKD = SUM((CASE WHEN wType = 'Y' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
            wFreezeAmtHKD = SUM((CASE WHEN wType = 'F' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
            wCapitalAmtHKD = SUM((CASE WHEN wType = 'S' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END))
		FROM 
			eCapitalTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
		AND
			(wDate<=@pDate) 
		GROUP BY 
			wCompNo,ct.wCurrCode
	), 
    -- 總貸歍
    cteIOU AS (
		-- Jacky Special udpate for 暫時解決澳門舊單有其他貨幣問題
		SELECT wCompNo,wCurrCode,SUM(grpsTotalIOUAmt) as grpsTotalIOUAmt , SUM(grpsTotalIOUAmtHKD) as grpsTotalIOUAmtHKD 
		FROM (
		SELECT
			iou.wCompNo,
			CASE WHEN mc.wLocationGrp = 'mac01' then 'HKD' else iou.wCurrCode END as wCurrCode,
			grpsTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(wAmountHKD * (CASE WHEN wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END))
		FROM 
			eIOUTran iou
			inner join mCompany mc 
				on iou.wCompNo = mc.wCompNo
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sExcludeAgentCodeIn where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo)    
		AND
			(wDate<=@pDate)  
		group by 
			iou.wCompNo,iou.wCurrCode,mc.wLocationGrp
		) as iou
		group by iou.wCompNo,iou.wCurrCode
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			wCompNo,
			wCurrCode,
			sum(wCashAmt) as wCashAmt,
    	    sum(wCashChipAmt) as wCashChipAmt,
        	sum(wNNChipAmt) as wNNChipAmt,
			sum(wNNChipForeignAmt) as wNNChipForeignAmt,
    	    sum(wPromissoryNoteAmt) as wPromissoryNoteAmt,
	        sum(wBalToBeSettledAmt) as wBalToBeSettledAmt,
			sum(wCashAmt * ISNULL(cp.wFxRate, 1)) as wCashAmtHKD,
    	    sum(wCashChipAmt  * ISNULL(cp.wFxRate, 1)) as wCashChipAmtHKD,
        	sum(wNNChipAmt * ISNULL(cp.wFxRate, 1)) as wNNChipAmtHKD,
			sum(wNNChipForeignAmt * ISNULL(cp.wFxRate, 1)) as wNNChipForeignAmtHKD,
    	    sum(wPromissoryNoteAmt * ISNULL(cp.wFxRate, 1)) as wPromissoryNoteAmtHKD,
	        sum(wBalToBeSettledAmt * ISNULL(cp.wFxRate, 1)) as wBalToBeSettledAmtHKD
		FROM 
	    	eCounterBalAudit ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
    	WHERE 
    		wDate = @pDate 
	    AND 
    		wLineGrp = @pLineGrp 
		AND 
			wShift = '3'
		AND 
			wType = @pType
		group by 
			wCompNo,wCurrCode
	),
	-- CurrCode List
	cteCurrList as (
		SELECT wCompNo, wCurrCode From cteChip 
			Where grpsTotalChipBAmt <> 0 or grpsTotalChipIAmt <>0
			Group by wCompNo, wCurrCode
		UNION
		SELECT wCompNo, wCurrCode From cteCapital 
			Where wMthInterestAmt <> 0 or wYellowAmt <> 0 or wFreezeAmt <> 0 or wCapitalAmt <> 0
			Group by wCompNo, wCurrCode		
		UNION
		SELECT wCompNo, wCurrCode From cteIOU 
			Where grpsTotalIOUAmt <>0
			Group by wCompNo, wCurrCode
		UNION
		SELECT wCompNo, wCurrCode From cteCounterBalAudit Group by wCompNo, wCurrCode		
	)
	SELECT 
		mc.wCName, 
		cu.wCurrCode,
		ISNULL(CAST(cu.wCompNo AS BIGINT),0) AS wCompNo,
		ISNULL(ROUND(BA.wCashAmt,0),0) as wCashAmt,
		ISNULL(ROUND(BA.wCashChipAmt,0),0) as wCashChipAmt,
		ISNULL(ROUND(BA.wNNChipAmt,0),0) as wNNChipAmt,
		ISNULL(ROUND(BA.wNNChipForeignAmt,0),0) as wNNChipForeignAmt,
		ISNULL(ROUND(BA.wPromissoryNoteAmt,0),0) as wPromissoryNoteAmt,
		ISNULL(ROUND(BA.wBalToBeSettledAmt,0),0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmt AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmt, 0) + 
                            ISNULL(cap.wCapitalAmt, 0) + 
                            ISNULL(cap.wFreezeAmt, 0),0),
		wTotalChipIAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipIAmt AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmt, 0),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ISNULL(ROUND(BA.wCashAmtHKD,0),0) as wCashAmtHKD,
		ISNULL(ROUND(BA.wCashChipAmtHKD,0),0) as wCashChipAmtHKD,
		ISNULL(ROUND(BA.wNNChipAmtHKD,0),0) as wNNChipAmtHKD,
		ISNULL(ROUND(BA.wNNChipForeignAmtHKD,0),0) as wNNChipForeignAmtHKD,
		ISNULL(ROUND(BA.wPromissoryNoteAmtHKD,0),0) as wPromissoryNoteAmtHKD,
		ISNULL(ROUND(BA.wBalToBeSettledAmtHKD,0),0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmtHKD, 0) + 
                            ISNULL(cap.wCapitalAmtHKD, 0) + 
                            ISNULL(cap.wFreezeAmtHKD, 0),0),
		wTotalChipIAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipIAmtHKD AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmtHKD, 0),0),
		wTotalIOUAmtHKD	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCurrList cu
		Left join cteCounterBalAudit as BA on BA.wCompNo=cu.wCompNo And BA.wCurrCode=cu.wCurrCode
		left join cteChip as GT on GT.wCompNo=cu.wCompNo AND GT.wCurrCode = cu.wCurrCode
		left join cteIOU as GTIOU on GTIOU.wCompNo=cu.wCompNo AND GTIOU.wCurrCode = cu.wCurrCode
        LEFT JOIN
        	cteCapital AS cap ON cap.wCompNo = cu.wCompNo AND cap.wCurrCode = cu.wCurrCode
		INNER JOIN mCompany as mc on mc.wCompNo=cu.wCompNo and mc.wHaveStaff!=0
    ORDER BY
    	mc.wSortSeq
   END  	
   ELSE BEGIN 
   -- 總大薄, 總存款
	;WITH cteCapital AS (
		SELECT
			wCompNo,
			ct.wCurrCode,
			grpsTotalChipBAmt = SUM(ROUND(wAmount, 2) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmt = 0,
			grpsTotalChipBAmtHKD = SUM(ROUND(ct.wAmount * ISNULL(cp.wFxRate, 1) , 2) * (CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmtHKD = 0
		FROM 
			eCapitalTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
		AND
			(wDate<=@pDate) 
		AND 
			wType = 'O'
		group by 
			wCompNo,ct.wCurrCode
	), 
   
    -- 總貸歍
    cteIOU AS (
		SELECT
			wCompNo,
			iou.wSettleCurrCode AS wCurrCode,
			grpsTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(wAmountHKD * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END))

		FROM 
			eSpecialIOUTran iou
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo)    
		AND
			(wDate<=@pDate)  
		AND
			wType = 'Y'
		group by 
			wCompNo,iou.wSettleCurrCode
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			wCompNo,
			wCurrCode,
			sum(wCashAmt) as wCashAmt,
    	    sum(wCashChipAmt) as wCashChipAmt,
        	sum(wNNChipAmt) as wNNChipAmt,
			sum(wNNChipForeignAmt) as wNNChipForeignAmt,
    	    sum(wPromissoryNoteAmt) as wPromissoryNoteAmt,
	        sum(wBalToBeSettledAmt) as wBalToBeSettledAmt,
			sum(wCashAmt * ISNULL(cp.wFxRate, 1)) as wCashAmtHKD,
    	    sum(wCashChipAmt * ISNULL(cp.wFxRate, 1)) as wCashChipAmtHKD,
        	sum(wNNChipAmt * ISNULL(cp.wFxRate, 1)) as wNNChipAmtHKD,
			sum(wNNChipForeignAmt * ISNULL(cp.wFxRate, 1)) as wNNChipForeignAmtHKD,
    	    sum(wPromissoryNoteAmt * ISNULL(cp.wFxRate, 1)) as wPromissoryNoteAmtHKD,
	        sum(wBalToBeSettledAmt * ISNULL(cp.wFxRate, 1)) as wBalToBeSettledAmtHKD
		FROM 
	    	eCounterBalAudit ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr  
    	WHERE 
    		wDate = @pDate 
	    AND 
    		wLineGrp = @pLineGrp 
		AND 
			wShift = '3'
		AND 
			wType = @pType
		group by 
			wCompNo,wCurrCode
	),
	-- CurrCode List
	cteCurrList as (
		SELECT wCompNo, wCurrCode From cteCapital
			Where grpsTotalChipBAmt <> 0 or grpsTotalChipIAmt <> 0
			Group by wCompNo, wCurrCode	
		UNION
		SELECT wCompNo, wCurrCode From cteIOU 
			Where grpsTotalIOUAmt <>0
			Group by wCompNo, wCurrCode
		UNION
		SELECT wCompNo, wCurrCode From cteCounterBalAudit Group by wCompNo, wCurrCode		
	)

	SELECT 
		mc.wCName, 
		cu.wCurrCode,
		ISNULL(CAST(cu.wCompNo AS BIGINT),0) AS wCompNo,
		ISNULL(ROUND(BA.wCashAmt,0),0) as wCashAmt,
		ISNULL(ROUND(BA.wCashChipAmt,0),0) as wCashChipAmt,
		ISNULL(ROUND(BA.wNNChipAmt,0),0) as wNNChipAmt,
		ISNULL(ROUND(BA.wNNChipForeignAmt,0),0) as wNNChipForeignAmt,
		ISNULL(ROUND(BA.wPromissoryNoteAmt,0),0) as wPromissoryNoteAmt,
		ISNULL(ROUND(BA.wBalToBeSettledAmt,0),0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmt AS NUMERIC(18,4)),0),0),
		wTotalChipIAmt	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ISNULL(ROUND(BA.wCashAmtHKD,0),0) as wCashAmtHKD,
		ISNULL(ROUND(BA.wCashChipAmtHKD,0),0) as wCashChipAmtHKD,
		ISNULL(ROUND(BA.wNNChipAmtHKD,0),0) as wNNChipAmtHKD,
		ISNULL(ROUND(BA.wNNChipForeignAmtHKD,0),0) as wNNChipForeignAmtHKD,
		ISNULL(ROUND(BA.wPromissoryNoteAmtHKD,0),0) as wPromissoryNoteAmtHKD,
		ISNULL(ROUND(BA.wBalToBeSettledAmtHKD,0),0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0),0),
		wTotalChipIAmtHKD	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmtHKD		=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCurrList cu
		Left join cteCounterBalAudit as BA on BA.wCompNo=cu.wCompNo And BA.wCurrCode=cu.wCurrCode
		left join cteCapital as GT on GT.wCompNo=cu.wCompNo AND GT.wCurrCode = cu.wCurrCode
		left join cteIOU as GTIOU on GTIOU.wCompNo=cu.wCompNo AND GTIOU.wCurrCode = cu.wCurrCode
		INNER JOIN mCompany as mc on mc.wCompNo=cu.wCompNo and mc.wHaveStaff!=0 
	Where GT.wCompNo is not null or GT.wCompNo is not null or GTIOU.wCompNo is not null
    ORDER BY
    	mc.wSortSeq
   END 

   IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

END




GO
