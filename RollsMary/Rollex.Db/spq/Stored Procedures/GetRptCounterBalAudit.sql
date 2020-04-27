/**************賬房銀頭報表***********************/

CREATE PROCEDURE  [spq].[GetRptCounterBalAudit]
(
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
 
   --Excluded LineGrp
	SELECT 
        @sYearMth = wYear + wMonth 
    FROM 
    	mSettlePeriod 
	WHERE 
    	@pDate BETWEEN wStartDate AND wEndDate group by  wYear + wMonth 

	SELECT 
		wCompNo as  grpCompNo,
		wCageCodeIn as grpCageCodeIn,
		wCounterExcludeLineGrp as grpsCounterExcludeLineGrp 
	INTO 
		#GrpExcludeLineGrp
	FROM 
		mCompanyLineGrp 
	WHERE 
		wLineGrp = @pLineGrp 
	AND  
		(wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
	   
--	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp WHERE wLineGrp = @pLineGrp AND wCompNo = @pCompNo AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))),'')
    
    --Excluded Agent
    --temp table method
    --DECLARE @sExcludeAgentCodeIn TABLE
	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn varchar(14),
		wCompNo 		BIGINT,
		wCageCodeIn		varchar(14)
        primary key (wCompNo, wCageCodeIn, wAgentCodeIn)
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
		Declare @cuCompNo int, @cuCageCodeIn varchar(14), @cuCounterExcludeLineGrp nvarchar(10)
		DECLARE gp_cursor CURSOR FOR
			SELECT wCompNo, wCageCodeIn, isnull(wCounterExcludeLineGrp, '')
				FROM mCompanyLineGrp WHERE wLineGrp = '' AND (wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
		OPEN gp_cursor;
		FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCageCodeIn, @cuCounterExcludeLineGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (ISNULL(@cuCounterExcludeLineGrp, '') != '') Begin
				INSERT INTO #sExcludeAgentCodeIn (wCompNo, wCageCodeIn, wAgentCodeIn)
					SELECT @cuCompNo, @cuCageCodeIn, wAgentCodeIn FROM mAgent WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
			END
			------
			FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCageCodeIn, @cuCounterExcludeLineGrp
		END;
		CLOSE gp_cursor;
		DEALLOCATE gp_cursor;
		/*
    		INSERT INTO
        		#sExcludeAgentCodeIn
			SELECT 
				exLineGrp.grpCompNo AS wCompNo, a.wAgentCodeIn
			FROM
  				#GrpExcludeLineGrp exLineGrp
			INNER JOIN
    			mAgent a ON ',' + exLineGrp.grpsCounterExcludeLineGrp + ',' LIKE '%,' + a.wLineGrp + ',%'  --a.wLineGrp IN (SELECT item FROM dbo.fnSplit(exLineGrp.grpsCounterExcludeLineGrp, ','))
			WHERE
    			grpsCounterExcludeLineGrp != ''
		*/
    END
    ELSE BEGIN
    	INSERT INTO
        	#sExcludeAgentCodeIn
    	SELECT 
			c.wCompNo, cg.wCageCodeIn, a.wAgentCodeIn
		FROM
  			mCompany c
	    INNER JOIN
    		mAgent a ON a.wLineGrp != @pLineGrp
		INNER JOIN
			mCage cg ON cg.wCageCodeIn = a.wCageCodeIn
    END
    IF @pType = 'A' BEGIN
    -- 總大薄, 總存款
	;WITH cteChip AS (
		SELECT
			wCompNo,
			wCageCodeIn,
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
    		ct.wAgentCodeIn
			 NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
					  where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo
					  And ct.wCageCodeIn = #sExcludeAgentCodeIn.wCageCodeIn
					)
		AND
			(wDate<=@pDate) 
		group by 
			wCompNo, wCageCodeIn, ct.wCurrCode
	), 
    -- 股本, 營運食貨, 凍M, 月息總數
    cteCapital AS (
		SELECT
			wCompNo,
			wCageCodeIn,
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
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
					where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo
					AND ct.wCageCodeIn = #sExcludeAgentCodeIn.wCageCodeIn
					)
		AND
			(wDate<=@pDate) 
		GROUP BY 
			wCompNo, wCageCodeIn, ct.wCurrCode
	), 
    -- 總貸歍
    cteIOU AS (
		-- Jacky Special udpate for 暫時解決澳門舊單有其他貨幣問題
		SELECT wCompNo, wCageCodeIn,
				wCurrCode,SUM(grpsTotalIOUAmt) as grpsTotalIOUAmt , SUM(grpsTotalIOUAmtHKD) as grpsTotalIOUAmtHKD 
		FROM (
		SELECT
			iou.wCompNo, iou.wCageCodeIn,
			CASE WHEN mc.wLocationGrp = 'mac01' then 'HKD' else iou.wCurrCode END as wCurrCode,
			grpsTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(wAmountHKD * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END))
		FROM 
			eIOUTran iou
			inner join mCompany mc 
				on iou.wCompNo = mc.wCompNo
			inner join mCage cg
				on cg.wCageCodeIn = iou.wCageCodeIn
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
									 where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo
									 and iou.wCageCodeIn = #sExcludeAgentCodeIn.wCageCodeIn
									 )    
		AND
			(wDate<=@pDate)  
		group by 
			iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode,mc.wLocationGrp
		) as iou
		group by iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			wCompNo,
			wCageCodeIn,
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
			wCompNo, wCageCodeIn, wCurrCode
	)


	SELECT 
		mc.wCName, 
		cg.wCName As wCageCName,
		BA.wCurrCode,
		ISNULL(CAST(BA.wCompNo AS BIGINT),0) AS wCompNo,
		ISNULL(BA.wCageCodeIn, '') AS wCageCodeIn,
		ROUND(BA.wCashAmt,0) as wCashAmt,
		ROUND(BA.wCashChipAmt,0) as wCashChipAmt,
		ROUND(BA.wNNChipAmt,0) as wNNChipAmt,
		ROUND(BA.wNNChipForeignAmt,0) as wNNChipForeignAmt,
		ROUND(BA.wPromissoryNoteAmt,0) as wPromissoryNoteAmt,
		ROUND(BA.wBalToBeSettledAmt,0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmt AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmt, 0) + 
                            ISNULL(cap.wCapitalAmt, 0) + 
                            ISNULL(cap.wFreezeAmt, 0),0),
		wTotalChipIAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipIAmt AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmt, 0),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ROUND(BA.wCashAmtHKD,0) as wCashAmtHKD,
		ROUND(BA.wCashChipAmtHKD,0) as wCashChipAmtHKD,
		ROUND(BA.wNNChipAmtHKD,0) as wNNChipAmtHKD,
		ROUND(BA.wNNChipForeignAmtHKD,0) as wNNChipForeignAmtHKD,
		ROUND(BA.wPromissoryNoteAmtHKD,0) as wPromissoryNoteAmtHKD,
		ROUND(BA.wBalToBeSettledAmtHKD,0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmtHKD, 0) + 
                            ISNULL(cap.wCapitalAmtHKD, 0) + 
                            ISNULL(cap.wFreezeAmtHKD, 0),0),
		wTotalChipIAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipIAmtHKD AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmtHKD, 0),0),
		wTotalIOUAmtHKD	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCounterBalAudit as BA 
		left join cteChip as GT  on BA.wCompNo=GT.wCompNo AND BA.wCageCodeIn = GT.wCageCodeIn
			AND ba.wCurrCode = gt.wCurrCode
		left join cteIOU as GTIOU on BA.wCompNo=GTIOU.wCompNo AND BA.wCageCodeIn = GTIOU.wCageCodeIn
			AND ba.wCurrCode = gtiou.wCurrCode
        LEFT JOIN
        	cteCapital AS cap ON BA.wCompNo = cap.wCompNo AND BA.wCageCodeIn = cap.wCageCodeIn
				AND ba.wCurrCode = cap.wCurrCode
		INNER JOIN mCompany as mc on BA.wCompNo=mc.wCompNo and mc.wHaveStaff!=0
		INNER JOIN mCage cg ON BA.wCageCodeIn = cg.wCageCodeIn
    ORDER BY
    	mc.wSortSeq
   END  	
   ELSE BEGIN 
   -- 總大薄, 總存款
	;WITH cteCapital AS (
		SELECT
			wCompNo,
			wCageCodeIn,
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
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
			where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo
			AND ct.wCageCodeIn = #sExcludeAgentCodeIn.wCageCodeIn
			)
		AND
			(wDate<=@pDate) 
		AND 
			wType = 'O'
		group by 
			wCompNo, wCageCodeIn, ct.wCurrCode
	), 
   
    -- 總貸歍
    cteIOU AS (
		SELECT
			wCompNo,
			wCageCodeIn,
			iou.wSettleCurrCode AS wCurrCode,
			grpsTotalIOUAmt = SUM(wAmount * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(wAmountHKD * (CASE WHEN wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END))

		FROM 
			eSpecialIOUTran iou
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
										where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo
										and iou.wCageCodeIn=#sExcludeAgentCodeIn.wCageCodeIn
										)    
		AND
			(wDate<=@pDate)  
		AND
			wType = 'Y'
		group by 
			wCompNo, wCageCodeIn, iou.wSettleCurrCode
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			wCompNo,
			wCageCodeIn,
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
			wCompNo, wCageCodeIn, wCurrCode
	)


	SELECT 
		mc.wCName, 
		ISNULL(CAST(BA.wCompNo AS INT),0) AS wCompNo,
		ISNULL(BA.wCageCodeIn,'') AS wCageCodeIn,
		BA.wCurrCode,
		ROUND(BA.wCashAmt,0) as wCashAmt,
		ROUND(BA.wCashChipAmt,0) as wCashChipAmt,
		ROUND(BA.wNNChipAmt,0) as wNNChipAmt,
		ROUND(BA.wNNChipForeignAmt,0) as wNNChipForeignAmt,
		ROUND(BA.wPromissoryNoteAmt,0) as wPromissoryNoteAmt,
		ROUND(BA.wBalToBeSettledAmt,0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmt AS NUMERIC(18,4)),0),0),
		wTotalChipIAmt	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ROUND(BA.wCashAmtHKD,0) as wCashAmtHKD,
		ROUND(BA.wCashChipAmtHKD,0) as wCashChipAmtHKD,
		ROUND(BA.wNNChipAmtHKD,0) as wNNChipAmtHKD,
		ROUND(BA.wNNChipForeignAmtHKD,0) as wNNChipForeignAmtHKD,
		ROUND(BA.wPromissoryNoteAmtHKD,0) as wPromissoryNoteAmtHKD,
		ROUND(BA.wBalToBeSettledAmtHKD,0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(gt.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0),0),
		wTotalChipIAmtHKD	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmtHKD		=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCounterBalAudit as BA 
		left join cteCapital as GT on BA.wCompNo=GT.wCompNo AND BA.wCageCodeIn = GT.wCageCodeIn
			AND ba.wCurrCode = gt.wCurrCode
		left join cteIOU as GTIOU on BA.wCompNo=GTIOU.wCompNo AND BA.wCageCodeIn = GTIOU.wCageCodeIn
			AND ba.wCurrCode = GTIOU.wCurrCode
		INNER JOIN mCompany as mc on BA.wCompNo=mc.wCompNo and mc.wHaveStaff!=0 
		INNER JOIN mCage cg on ba.wCageCodeIn = cg.wCageCodeIn
    ORDER BY
    	mc.wSortSeq
   END 

   IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

END