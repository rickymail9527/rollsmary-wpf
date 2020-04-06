SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**************賬房銀頭報表***********************/

CREATE PROCEDURE  [spq].[GetRptCounterBalAudit]
(
	@pLineGrp nvarchar(10),
    @pDate			DATE,
	@PType			VARCHAR(1) -- A = A櫃  B = B櫃
	-- exec [spq].[GetRptCounterBalAudit] '', '2015-10-02', 'B'
	-- exec [spq].[GetRptCounterBalAudit] '', '2015-10-02', 'A'
)
AS
BEGIN
	SET NOCOUNT ON;
	SET FMTONLY OFF;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
    
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCounterBalAudit VARCHAR(1);


		SET @sTable = 'eCounterBalAudit';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchCounterBalAudit OUTPUT;	--varchar(1)
    DECLARE 
		@sYearMth varchar(6)
 
   --Excluded LineGrp
	SELECT 
        @sYearMth = wYear + wMonth 
    FROM 
    	dbo.mSettlePeriod 
	WHERE 
    	@pDate BETWEEN wStartDate AND wEndDate group by  wYear + wMonth 

	SELECT 
		wCompNo as  grpCompNo,
		wCageCodeIn as grpCageCodeIn,
		wCounterExcludeLineGrp as grpsCounterExcludeLineGrp 
	INTO 
		#GrpExcludeLineGrp
	FROM 
		dbo.mCompanyLineGrp 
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
				FROM dbo.mCompanyLineGrp WHERE wLineGrp = '' AND (wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
		OPEN gp_cursor;
		FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCageCodeIn, @cuCounterExcludeLineGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (ISNULL(@cuCounterExcludeLineGrp, '') != '') Begin
				INSERT INTO #sExcludeAgentCodeIn (wCompNo, wCageCodeIn, wAgentCodeIn)
					SELECT @cuCompNo, @cuCageCodeIn, wAgentCodeIn FROM dbo.mAgent WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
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
  			dbo.mCompany c
	    INNER JOIN
    		dbo.mAgent a ON a.wLineGrp != @pLineGrp
		INNER JOIN
			dbo.mCage cg ON cg.wCageCodeIn = a.wCageCodeIn
    END
    IF @pType = 'A' BEGIN
    -- 總大薄, 總存款
	;WITH cteAllChipTran AS (
		SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wType, ect.wCashChip, ect.wNNChip, ect.wTranType, ect.wAgentCodeIn, ect.wDate 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wType, vct.wCashChip, vct.wNNChip, vct.wTranType, vct.wAgentCodeIn, vct.wDate  
		FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteAllIOUTran AS (
		  SELECT wCompNo, wCageCodeIn, wCurrCode, wAmount, wTranType, wAmountHKD, wAgentCodeIn, wDate FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wCompNo, wCageCodeIn, wCurrCode, wAmount, wTranType, wAmountHKD, wAgentCodeIn, wDate FROM arch.vwIOUTran AS vit
	), cteChip AS (
		SELECT
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			grpsTotalChipBAmt = SUM((CASE WHEN ct.wType = 'B' THEN ROUND(ct.wCashChip + ct.wNNChip, 4) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmt = SUM((CASE WHEN ct.wType = 'I' THEN ROUND(ct.wCashChip + ct.wNNChip, 4) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipBAmtHKD = SUM((CASE WHEN ct.wType = 'B' THEN ROUND((ct.wCashChip + ct.wNNChip) * ISNULL(cp.wFxRate, 1), 4) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmtHKD = SUM((CASE WHEN ct.wType = 'I' THEN ROUND((ct.wCashChip + ct.wNNChip) * ISNULL(cp.wFxRate, 1), 4) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))
		FROM 
			cteAllChipTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 

		WHERE
    		ct.wAgentCodeIn
			 NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
					  where ct.wCompNo=wCompNo
					  And ct.wCageCodeIn = wCageCodeIn
					)
		AND
			(ct.wDate<=@pDate) 
		group by 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode
	), 
	cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wType, ect.wAmount, ect.wTranType, ect.wAgentCodeIn, ect.wDate 
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wType, vct.wAmount, vct.wTranType, vct.wAgentCodeIn, vct.wDate 
			FROM arch.vwCapitalTran AS vct WITH (nolock) 
	),
    -- 股本, 營運食貨, 凍M, 月息總數
    cteCapital AS (
		SELECT
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			wMthInterestAmt = SUM((CASE WHEN ct.wType = 'M' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			wYellowAmt = SUM((CASE WHEN ct.wType = 'Y' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
            wFreezeAmt = SUM((CASE WHEN ct.wType = 'F' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
            wCapitalAmt = SUM((CASE WHEN ct.wType = 'S' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			wMthInterestAmtHKD = SUM((CASE WHEN ct.wType = 'M' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			wYellowAmtHKD = SUM((CASE WHEN ct.wType = 'Y' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
            wFreezeAmtHKD = SUM((CASE WHEN ct.wType = 'F' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
            wCapitalAmtHKD = SUM((CASE WHEN ct.wType = 'S' THEN ct.wAmount * ISNULL(cp.wFxRate, 1) ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))
		FROM 
			cteAllCapitalTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
					where ct.wCompNo=wCompNo
					AND ct.wCageCodeIn = wCageCodeIn
					)
		AND
			(ct.wDate<=@pDate) 
		GROUP BY 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode
	), 
    -- 總貸歍
    cteIOU AS (
		-- Jacky Special udpate for 暫時解決澳門舊單有其他貨幣問題
		SELECT iou.wCompNo, iou.wCageCodeIn,
				iou.wCurrCode,SUM(iou.grpsTotalIOUAmt) as grpsTotalIOUAmt , SUM(iou.grpsTotalIOUAmtHKD) as grpsTotalIOUAmtHKD 
		FROM (
		SELECT
			iou.wCompNo, iou.wCageCodeIn,
			CASE WHEN mc.wLocationGrp = 'mac01' then 'HKD' else iou.wCurrCode END as wCurrCode,
			grpsTotalIOUAmt = SUM(iou.wAmount * (CASE WHEN iou.wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(iou.wAmountHKD * (CASE WHEN iou.wTranType IN ('SO','IO','CIO','PO') THEN 1 ELSE -1 END))
		FROM 
			cteAllIOUTran iou
			inner join dbo.mCompany mc 
				on iou.wCompNo = mc.wCompNo
			inner join dbo.mCage cg
				on cg.wCageCodeIn = iou.wCageCodeIn
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
									 where iou.wCompNo=wCompNo
									 and iou.wCageCodeIn = wCageCodeIn
									 )    
		AND
			(iou.wDate<=@pDate)  
		group by 
			iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode,mc.wLocationGrp
		) as iou
		group by iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode
	),
	cteAllCounterBalAudit AS (
			SELECT ecba.RowID, ecba.wCashAmt, ecba.wCashChipAmt, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wBalToBeSettledAmt, ecba.wDate, ecba.wShift, ecba.wLineGrp,
			ecba.wCompNo, ecba.wCageCodeIn, ecba.wCurrCode, ecba.wType
			FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
			UNION ALL
			SELECT vcba.RowID, vcba.wCashAmt, vcba.wCashChipAmt, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wBalToBeSettledAmt, vcba.wDate, vcba.wShift, vcba.wLineGrp,
			vcba.wCompNo, vcba.wCageCodeIn, vcba.wCurrCode, vcba.wType
			FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArchCounterBalAudit = 'Y'
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			sum(ct.wCashAmt) as wCashAmt,
    	    sum(ct.wCashChipAmt) as wCashChipAmt,
        	sum(ct.wNNChipAmt) as wNNChipAmt,
			sum(ct.wNNChipForeignAmt) as wNNChipForeignAmt,
    	    sum(ct.wPromissoryNoteAmt) as wPromissoryNoteAmt,
	        sum(ct.wBalToBeSettledAmt) as wBalToBeSettledAmt,
			sum(ct.wCashAmt * ISNULL(cp.wFxRate, 1)) as wCashAmtHKD,
    	    sum(ct.wCashChipAmt  * ISNULL(cp.wFxRate, 1)) as wCashChipAmtHKD,
        	sum(ct.wNNChipAmt * ISNULL(cp.wFxRate, 1)) as wNNChipAmtHKD,
			sum(ct.wNNChipForeignAmt * ISNULL(cp.wFxRate, 1)) as wNNChipForeignAmtHKD,
    	    sum(ct.wPromissoryNoteAmt * ISNULL(cp.wFxRate, 1)) as wPromissoryNoteAmtHKD,
	        sum(ct.wBalToBeSettledAmt * ISNULL(cp.wFxRate, 1)) as wBalToBeSettledAmtHKD
		FROM 
	    	cteAllCounterBalAudit ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
    	WHERE 
    		ct.wDate = @pDate 
	    AND 
    		ct.wLineGrp = @pLineGrp 
		AND 
			ct.wShift = '3'
		AND 
			ct.wType = @pType
		group by 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode
	)


	SELECT 
		cg.wCName,
		ISNULL(CAST(BA.wCompNo AS INT),0) AS wCompNo,
		BA.wCurrCode,
		ROUND(BA.wCashAmt,0) as wCashAmt,
		ROUND(BA.wCashChipAmt,0) as wCashChipAmt,
		ROUND(BA.wNNChipAmt,0) as wNNChipAmt,
		ROUND(BA.wNNChipForeignAmt,0) as wNNChipForeignAmt,
		ROUND(BA.wPromissoryNoteAmt,0) as wPromissoryNoteAmt,
		ROUND(BA.wBalToBeSettledAmt,0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipBAmt AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmt, 0) + 
                            ISNULL(cap.wCapitalAmt, 0) + 
                            ISNULL(cap.wFreezeAmt, 0),0),
		wTotalChipIAmt	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipIAmt AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmt, 0),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ROUND(BA.wCashAmtHKD,0) as wCashAmtHKD,
		ROUND(BA.wCashChipAmtHKD,0) as wCashChipAmtHKD,
		ROUND(BA.wNNChipAmtHKD,0) as wNNChipAmtHKD,
		ROUND(BA.wNNChipForeignAmtHKD,0) as wNNChipForeignAmtHKD,
		ROUND(BA.wPromissoryNoteAmtHKD,0) as wPromissoryNoteAmtHKD,
		ROUND(BA.wBalToBeSettledAmtHKD,0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0) + 
        					ISNULL(cap.wYellowAmtHKD, 0) + 
                            ISNULL(cap.wCapitalAmtHKD, 0) + 
                            ISNULL(cap.wFreezeAmtHKD, 0),0),
		wTotalChipIAmtHKD	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipIAmtHKD AS NUMERIC(18,4)),0) + ISNULL(cap.wMthInterestAmtHKD, 0),0),
		wTotalIOUAmtHKD	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCounterBalAudit as BA 
		left join cteChip as GT  on BA.wCompNo=GT.wCompNo AND BA.wCageCodeIn = GT.wCageCodeIn
			AND BA.wCurrCode = GT.wCurrCode
		left join cteIOU as GTIOU on BA.wCompNo=GTIOU.wCompNo AND BA.wCageCodeIn = GTIOU.wCageCodeIn
			AND BA.wCurrCode = GTIOU.wCurrCode
        LEFT JOIN
        	cteCapital AS cap ON BA.wCompNo = cap.wCompNo AND BA.wCageCodeIn = cap.wCageCodeIn
				AND BA.wCurrCode = cap.wCurrCode
		INNER JOIN dbo.mCompany as mc on BA.wCompNo=mc.wCompNo and mc.wHaveStaff!=0
		INNER JOIN dbo.mCage cg ON BA.wCageCodeIn = cg.wCageCodeIn
    ORDER BY
    	mc.wSortSeq
   END  	
   ELSE BEGIN 
   -- 總大薄, 總存款
	;WITH cteAllCapitalTran AS (
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wType, ect.wAmount, ect.wTranType, ect.wAgentCodeIn, ect.wDate 
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wType, vct.wAmount, vct.wTranType, vct.wAgentCodeIn, vct.wDate 
			FROM arch.vwCapitalTran AS vct WITH (nolock) 
	),
	cteCapital AS (
		SELECT
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			grpsTotalChipBAmt = SUM(ROUND(ct.wAmount, 2) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmt = 0,
			grpsTotalChipBAmtHKD = SUM(ROUND(ct.wAmount * ISNULL(cp.wFxRate, 1) , 2) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
			grpsTotalChipIAmtHKD = 0
		FROM 
			cteAllCapitalTran ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr 
		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
			where ct.wCompNo=wCompNo
			AND ct.wCageCodeIn = wCageCodeIn
			)
		AND
			(ct.wDate<=@pDate) 
		AND 
			ct.wType = 'O'
		group by 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode
	), 
	cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wSettleCurrCode, wAmount, wAmountHKD, wTranType, wAgentCodeIn, wDate, wType 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wSettleCurrCode, wAmount, wAmountHKD, wTranType, wAgentCodeIn, wDate, wType 
		FROM arch.vwSpecialIOUTran AS vsit
	),
    -- 總貸歍
    cteIOU AS (
		SELECT
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wSettleCurrCode AS wCurrCode,
			grpsTotalIOUAmt = SUM(iou.wAmount * (CASE WHEN iou.wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END)),
			grpsTotalIOUAmtHKD = SUM(iou.wAmountHKD * (CASE WHEN iou.wTranType IN ('SO','IO','CIO') THEN 1 ELSE -1 END))

		FROM 
			cteAllSpecialIOUTran iou
		WHERE
    		iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn 
										where iou.wCompNo=wCompNo
										and iou.wCageCodeIn=wCageCodeIn
										)    
		AND
			(iou.wDate<=@pDate)  
		AND
			iou.wType = 'Y'
		group by 
			iou.wCompNo, iou.wCageCodeIn, iou.wSettleCurrCode
	),
	cteAllCounterBalAudit AS (
		SELECT ecba.RowID, ecba.wCashAmt, ecba.wCashChipAmt, ecba.wNNChipAmt, ecba.wNNChipForeignAmt, ecba.wPromissoryNoteAmt, ecba.wBalToBeSettledAmt, ecba.wDate, ecba.wShift, ecba.wLineGrp,
		ecba.wCompNo, ecba.wCageCodeIn, ecba.wCurrCode, ecba.wType
		FROM dbo.eCounterBalAudit AS ecba WITH (nolock)
		UNION ALL
		SELECT vcba.RowID, vcba.wCashAmt, vcba.wCashChipAmt, vcba.wNNChipAmt, vcba.wNNChipForeignAmt, vcba.wPromissoryNoteAmt, vcba.wBalToBeSettledAmt, vcba.wDate, vcba.wShift, vcba.wLineGrp,
		vcba.wCompNo, vcba.wCageCodeIn, vcba.wCurrCode, vcba.wType
		FROM arch.vwCounterBalAudit AS vcba WITH (nolock) WHERE @sUseArchCounterBalAudit = 'Y'
	),
    -- 當天帳房銀頭
	cteCounterBalAudit AS (
	    SELECT
			ct.wCompNo,
			ct.wCageCodeIn,
			ct.wCurrCode,
			sum(ct.wCashAmt) as wCashAmt,
    	    sum(ct.wCashChipAmt) as wCashChipAmt,
        	sum(ct.wNNChipAmt) as wNNChipAmt,
			sum(ct.wNNChipForeignAmt) as wNNChipForeignAmt,
    	    sum(ct.wPromissoryNoteAmt) as wPromissoryNoteAmt,
	        sum(ct.wBalToBeSettledAmt) as wBalToBeSettledAmt,
			sum(ct.wCashAmt * ISNULL(cp.wFxRate, 1)) as wCashAmtHKD,
    	    sum(ct.wCashChipAmt * ISNULL(cp.wFxRate, 1)) as wCashChipAmtHKD,
        	sum(ct.wNNChipAmt * ISNULL(cp.wFxRate, 1)) as wNNChipAmtHKD,
			sum(ct.wNNChipForeignAmt * ISNULL(cp.wFxRate, 1)) as wNNChipForeignAmtHKD,
    	    sum(ct.wPromissoryNoteAmt * ISNULL(cp.wFxRate, 1)) as wPromissoryNoteAmtHKD,
	        sum(ct.wBalToBeSettledAmt * ISNULL(cp.wFxRate, 1)) as wBalToBeSettledAmtHKD
		FROM 
	    	cteAllCounterBalAudit ct
		 LEFT JOIN
        	(Select * from dbo.fnGetCurrList('', 'HKD', '', '', '')) cp ON ct.wCurrCode = cp.wCurr  
    	WHERE 
    		ct.wDate = @pDate 
	    AND 
    		ct.wLineGrp = @pLineGrp 
		AND 
			ct.wShift = '3'
		AND 
			ct.wType = @pType
		group by 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode
	)


	SELECT 
		cg.wCName, 
		ISNULL(CAST(BA.wCompNo AS INT),0) AS wCompNo,
		BA.wCurrCode,
		ROUND(BA.wCashAmt,0) as wCashAmt,
		ROUND(BA.wCashChipAmt,0) as wCashChipAmt,
		ROUND(BA.wNNChipAmt,0) as wNNChipAmt,
		ROUND(BA.wNNChipForeignAmt,0) as wNNChipForeignAmt,
		ROUND(BA.wPromissoryNoteAmt,0) as wPromissoryNoteAmt,
		ROUND(BA.wBalToBeSettledAmt,0) as wBalToBeSettledAmt,
		wTotalChipBAmt	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipBAmt AS NUMERIC(18,4)),0),0),
		wTotalChipIAmt	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmt	=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmt AS NUMERIC(18,4)),0),0),
		ROUND(BA.wCashAmtHKD,0) as wCashAmtHKD,
		ROUND(BA.wCashChipAmtHKD,0) as wCashChipAmtHKD,
		ROUND(BA.wNNChipAmtHKD,0) as wNNChipAmtHKD,
		ROUND(BA.wNNChipForeignAmtHKD,0) as wNNChipForeignAmtHKD,
		ROUND(BA.wPromissoryNoteAmtHKD,0) as wPromissoryNoteAmtHKD,
		ROUND(BA.wBalToBeSettledAmtHKD,0) as wBalToBeSettledAmtHKD,
		wTotalChipBAmtHKD	= 	ROUND(ISNULL(CAST(GT.grpsTotalChipBAmtHKD AS NUMERIC(18,4)),0),0),
		wTotalChipIAmtHKD	= 	ROUND(CAST(0 AS NUMERIC(18,4)),0),
		wTotalIOUAmtHKD		=	ROUND(ISNULL(CAST(GTIOU.grpsTotalIOUAmtHKD AS NUMERIC(18,4)),0),0)
	FROM   
		cteCounterBalAudit as BA 
		left join cteCapital as GT on BA.wCompNo=GT.wCompNo AND BA.wCageCodeIn = GT.wCageCodeIn
			AND BA.wCurrCode = GT.wCurrCode
		left join cteIOU as GTIOU on BA.wCompNo=GTIOU.wCompNo AND BA.wCageCodeIn = GTIOU.wCageCodeIn
			AND BA.wCurrCode = GTIOU.wCurrCode
		INNER JOIN dbo.mCompany as mc on BA.wCompNo=mc.wCompNo and mc.wHaveStaff!=0 
		INNER JOIN dbo.mCage cg on BA.wCageCodeIn = cg.wCageCodeIn
    ORDER BY
    	mc.wSortSeq
   END 

   IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

END





GO
