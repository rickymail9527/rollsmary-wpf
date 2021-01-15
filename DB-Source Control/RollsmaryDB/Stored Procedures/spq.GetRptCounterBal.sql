SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptCounterBal]
(
	-- exec spqGetRptCounterBal '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '11/07/2012', 'F', 'F', 'F'

	/*
		exec spq.GetRptCounterBal 
			@pCompanies = '10,40,50,90,16,19,21,22,60,70,18,15,23,25', -- varchar(200)
			@pCageCodeIn = '1000000001,1000000002,1500000001,1600000001,1800000001,1900000001,2100000001,2200000001,2300000001,2500000001,4000000001,5000000001,6000000001,7000000001,9000000001',
			@pDate = '11/07/2012', -- datetime
			@pLineGrp = N'F', -- nvarchar(10)
			@pIsAllLine = 'F', -- varchar(1)
			@pIsViewAll = 'F' -- varchar(1)

	*/

	@pCompanies		VARCHAR(200),
	@pCageCodeIn	VARCHAR(2000),
	@pDate			DATETIME,
	@pLineGrp		NVARCHAR(10),
	@pIsAllLine		VARCHAR(1) = 'N', -- 是否睇曬所有線
	@pIsViewAll		VARCHAR(1) = 'N' --T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
)
AS
BEGIN
	DECLARE @sCompList TABLE
    (
        wCompNo int primary key
    );

	DECLARE @sCageList TABLE
    (
		wCageCodeIn VARCHAR(14) PRIMARY KEY
	)
		
	DECLARE @TmpRollTranDtl TABLE(
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			VARCHAR(1),
		rCageCodeIn varchar(14),
		rCompNo			INT,
		rAgentCodeIn varchar(14)
	)

	DECLARE @TmpAgentLineGrp TABLE (
		rAgentCodeIn varchar(14)
	)
	
	DECLARE @TmpSettlePeriod TABLE
	(
		rYearMth varchar(6),
		rPeriodCodeIn varchar(14)
	)
	
	DECLARE @TmpLineGrpAgent TABLE 
	(
		rCompNo		INT,
		rAgentCodeIn varchar(14),
		rLineGrp nvarchar(10)
	)

	DECLARE @TempLineGrp TABLE 
	(
		rCompNo		INT,
		rLineGrp nvarchar(10)
	)

	DECLARE @TmpCoutnerBal TABLE 
	(
		RowID			BIGINT,
		rType			VARCHAR(1),
		rCompNo			INT,
		rShift			VARCHAR(1),
		rDate			DATETIME,
		rCompCapital	NUMERIC(18,4),
		rCompCapital_Lend NUMERIC(18,4),
		rNNChip_Cur		NUMERIC(18,4),
		rNNChip_Safes	NUMERIC(18,4),
		rNNChip_BF		NUMERIC(18,4),
		rNNChip_Buy		NUMERIC(18,4),
		rCChip_Cur		NUMERIC(18,4),
		rCChip_Safes	NUMERIC(18,4),
		rCash			NUMERIC(18,4),
		rCheque			NUMERIC(18,4),
		rRolling_Cur	NUMERIC(22,4),
		rIOU			NUMERIC(18,4),
		rStoreChip_CC	NUMERIC(18,4),
		rStoreChip_NN	NUMERIC(18,4),
		rStoreChip_Lend	NUMERIC(18,4),
		rRollingBalAmt	NUMERIC(22,4),
		rCounterBalAmt	NUMERIC(18,4),
		rCounterBalNoIOU	NUMERIC(18,4),
		rCanUsedCompCapital	NUMERIC(18,4),
		rMthBuyChipTot	NUMERIC(18,4),
		rMthRollingTot	NUMERIC(22,4),
		rRollingShift	NUMERIC(18,4),
		rLineGrp nvarchar(10),
		rTranNo varchar(14),
		rRollingDaily	NUMERIC(22,4),
		rNNChipMth_BF	NUMERIC(18,4),
		rBefMthChipStore NUMERIC(18,4)
	)
	
	DECLARE @TmpMthCounterBalTranNo TABLE
	(
		rTranNo varchar(14)
	)
	
	DECLARE @TmpExcludeLineGrp TABLE (
		rCompNo		INT,
		rLineGrp nvarchar(10)
	)

	Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompanies, ',');
    Delete from @sCompList Where wCompNo is NULL
    -------------------------------------------------------------------------------
	Insert into @sCageList Select distinct item from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from @sCageList Where wCageCodeIn is NULL
    -------------------------------------------------------------------------------
	
	DECLARE @sCounterExcludeLineGrp nvarchar(10)
	DECLARE @sCompNo	INT
	DECLARE @sRowID		BIGINT
	DECLARE @sYearMth varchar(6)

	----
	INSERT INTO @TmpSettlePeriod(rYearMth, rPeriodCodeIn)
		SELECT wYear+wMonth, wPeriodCodeIn FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate 
			AND wCompNo IN (SELECT wCompNo FROM @sCompList)
			AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)

	SET @sYearMth = isnull((Select top 1 rYearMth from @TmpSettlePeriod order by rPeriodCodeIn),'')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCounterBal  VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCounterBal';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCounterBal  OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)


	----	
	INSERT INTO @TmpExcludeLineGrp(rCompNo,rLineGrp)
		SELECT rCompNo,rLineGrp FROM dbo.fnExcludeLineCompGrpByStr(@pCompanies, @sYearMth)
	----

	;WITH cteAllCounterBal AS (
		SELECT RowID, wTranNo, wCompNo, wDate, wLineGrp, wCageCodeIn
		FROM dbo.eCounterBal AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wTranNo, wCompNo, wDate, wLineGrp, wCageCodeIn
		FROM arch.vwCounterBal AS vcb WITH (nolock) WHERE @sUseArchCounterBal = 'Y'
	)
	INSERT INTO @TmpMthCounterBalTranNo(rTranNo)
		SELECT a.wTranNo FROM cteAllCounterBal a LEFT JOIN mSettlePeriod b ON a.wCompNo = b.wCompNo 
		AND a.wDate BETWEEN b.wStartDate AND wEndDate 
		WHERE
		@pDate BETWEEN b.wStartDate AND wEndDate 
		AND a.wCompNo IN (SELECT wCompNo FROM @sCompList)
		AND a.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
		AND (
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' AND wLineGrp NOT IN 
										(SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth))) OR 
									(wLineGrp =@pLineGrp))
								)
							)
						) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							((@pLineGrp = '' OR @pLineGrp IS NULL) AND wLineGrp NOT IN 
								(SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth)) 
							OR 
							(wLineGrp = @pLineGrp)
							)
						)
					)
				) 

	;WITH cteAllCounterBal AS (
		SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wLineGrp, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, wCChip_Cur, 
		wCChip_Safes, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wShift, wStoreChip_CC, wStoreChip_NN
		FROM dbo.eCounterBal AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wTranNo, wCompNo, wCageCodeIn, wDate, wLineGrp, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, wCChip_Cur, 
		wCChip_Safes, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wShift, wStoreChip_CC, wStoreChip_NN
		FROM arch.vwCounterBal AS vcb WITH (nolock)
	), cteAllCounterBalDtl AS (
		SELECT RowID, wAmount, wTranNo FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wTranNo FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
	)
	INSERT INTO @TmpCoutnerBal(rType,rDate,rCompNo,rCompCapital,rCompCapital_Lend,rNNChip_Cur,rNNChip_Safes,rNNChip_BF,
			rNNChip_Buy,rCChip_Cur,rCChip_Safes,rCash,rCheque,rRolling_Cur,rIOU,rStoreChip_CC,rStoreChip_NN,rStoreChip_Lend,
			rRollingBalAmt,rCounterBalAmt,rCounterBalNoIOU,rCanUsedCompCapital,rMthBuyChipTot,rMthRollingTot,rRollingShift,rShift,rLineGrp,rTranNo,rRollingDaily,rNNChipMth_BF)
		SELECT 'D',wDate,wCompNo,ISNULL(wCompCapital,0),ISNULL(wCompCapital_Lend,0),ISNULL(wNNChip_Cur,0),ISNULL(wNNChip_Safes,0),
					(SELECT SUM(c.wNNChip_Cur) FROM cteAllCounterBal c WHERE c.wCompNo=a.wCompNo AND c.wCageCodeIn = a.wCageCodeIn AND c.wShift='3' AND c.wLineGrp = a.wLineGrp  AND c.wDate = DATEADD(DAY,-1,a.wDate))
				,
				(SELECT SUM(wAmount) FROM cteAllCounterBalDtl b WHERE b.wTranNo=a.wTranNo)
				,ISNULL(wCChip_Cur,0),ISNULL(wCChip_Safes,0),ISNULL(wCash,0),ISNULL(wCheque,0),ISNULL(wRolling_Cur,0),ISNULL(wIOU,0),ISNULL(wStoreChip_CC,0),ISNULL(wStoreChip_NN,0),
				ISNULL(wStoreChip_Lend,0),
				ISNULL(wRollingBalAmt,0),ISNULL(wCounterBalAmt,0),0,0,
				0
				,0,0,wShift,wLineGrp,wTranNo,0,0
				FROM cteAllCounterBal a WHERE wDate = @pDate AND
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' AND wLineGrp NOT IN 
										(SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth))) OR 
									(wLineGrp =@pLineGrp))
								)
							)
						) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							((@pLineGrp = '' OR @pLineGrp IS NULL) AND wLineGrp NOT IN 
								(SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth)) 
							OR 
							(wLineGrp = @pLineGrp)
							)
						)
					)
				) AND wCompNo IN (SELECT wCompNo FROM @sCompList)
				AND a.wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
	

	;with cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
               wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wSettleInstantTranNo, wPeriodCodeIn 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, 
               wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wSettleInstantTranNo, wPeriodCodeIn  
		from dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTran AS
	(
		Select RowID, wTranNo, wCurrCode, wCounter, wRolling, wAgentCodeIn, wShowType, wCardCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCurrCode, wCounter, wRolling, wAgentCodeIn, wShowType, wCardCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wRollInput, wRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArchRollTran = 'Y'
	),
	cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rt.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, rtdrMIO.wRollInput AS wMIOUAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, rtdrMIO.wRollRatio AS wMIOURatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio,  rtdrMIO.wRatio AS wMIOURatio,u.wCName AS wUpdCName, 
                         a.wLineGrp
		FROM             cteAllRollTranDtl AS rtd WITH (nolock) LEFT OUTER JOIN
                         cteAllRollTran AS rt WITH (nolock) ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                         dbo.mSettlePeriod AS s ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn LEFT OUTER JOIN
                         cteAllRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                         cteAllRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                         cteAllRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                         cteAllRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
                         cteAllRollTranDtlRatio AS rtdrMIO ON rtdrMIO.wReferRID = rtd.RowID AND rtdrMIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
                         dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
						 dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
		WHERE ISNULL(rt.wShowType,'') in ('','BX', 'E')
	)

	INSERT INTO @TmpRollTranDtl(rRolling,rDate,rShift,rCageCodeIn,rCompNo,rAgentCodeIn)
		SELECT wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn FROM cteRollTranDtl2
		WHERE wCompNo IN (SELECT wCompNo FROM @sCompList) 
			AND wCageCodeIn IN (SELECT wCageCodeIn FROM @sCageList)
			AND	
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' AND CONVERT(NVARCHAR,wCompNo)+wLineGrp NOT IN 
										(SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)) OR 
									(wLineGrp =@pLineGrp))
								)
							)
						) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							((@pLineGrp = '' OR @pLineGrp IS NULL) AND CONVERT(NVARCHAR,wCompNo)+wLineGrp NOT IN 
								(SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
							OR 
							(wLineGrp = @pLineGrp)
							)
						)
					)
				) 
				AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM @TmpSettlePeriod)
				AND wDate <= @pDate
		
	INSERT INTO @TmpCoutnerBal(RowID,rType,rDate,rNNChip_BF,rNNChip_Buy,rCompCapital_Lend,rStoreChip_Lend,
			rNNChip_Cur,rCChip_Cur,rCash  ,rCompCapital,rMthBuyChipTot,rIOU,rCheque,rMthRollingTot,rRollingDaily,
			rCounterBalAmt,rRollingBalAmt ,rCanUsedCompCapital ,rCounterBalNoIOU,rBefMthChipStore,rRollingShift )	
		SELECT 0,'H',@pDate,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_BF,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_Buy,0)) FROM @TmpCoutnerBal b WHERE  b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCompCapital_Lend,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rStoreChip_Lend,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rNNChip_Cur,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCChip_Cur,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCash,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rCompCapital,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rMthBuyChipTot,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rIOU,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0),
		ISNULL((SELECT SUM(ISNULL(b.rCheque,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rMthRollingTot,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		ISNULL((SELECT SUM(ISNULL(b.rRollingDaily,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000,
		0,
		0,
		0,
		0,
		0,
		ISNULL((SELECT SUM(ISNULL(b.rRollingShift,0)) FROM @TmpCoutnerBal b WHERE b.rShift='3' AND b.rType='D'),0)/10000
		FROM @TmpCoutnerBal WHERE rType ='D' GROUP BY rType 
		
		--;WITH cteAllCounterBalDtl AS (
		--	SELECT RowID, wTranNo, wAmount
		--	FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
		--	UNION ALL
		--	SELECT RowID, wTranNo, wAmount
		--	FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
		--)
		--SELECT * INTO #sAllCounterBalDtl
		--FROM cteAllCounterBalDtl WITH (nolock)
		--WHERE wTranNo IN (SELECT rTranNo FROM @TmpMthCounterBalTranNo)

		;WITH cteAllCounterBalDtl AS (
			SELECT RowID, wTranNo, wAmount
			FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
			UNION ALL
			SELECT RowID, wTranNo, wAmount
			FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
		)
		UPDATE @TmpCoutnerBal 
		SET rCounterBalAmt	= (( rNNChip_Cur + rCChip_Cur + rIOU + rCash) - 
								(rCompCapital_Lend + rCompCapital + rStoreChip_Lend)),
		rCounterBalNoIOU	= rCompCapital 	- rCompCapital_Lend - rStoreChip_Lend , 
		rMthRollingTot		= (SELECT SUM(rRolling) FROM @TmpRollTranDtl) / 10000,
		rRollingDaily		= (SELECT SUM(rRolling) FROM @TmpRollTranDtl WHERE rDate=@pDate) / 10000,
		rMthBuyChipTot		= (SELECT SUM(wAmount) FROM cteAllCounterBalDtl b WHERE b.wTranNo IN
								(SELECT rTranNo FROM @TmpMthCounterBalTranNo)) / 10000
		WHERE rType ='H'

	UPDATE @TmpCoutnerBal 
		SET rCanUsedCompCapital= rCompCapital + rCompCapital_Lend + rStoreChip_Lend ,
		rRollingBalAmt		= (ISNULL(rNNChip_BF ,0) + ISNULL(rNNChip_Buy ,0) - ISNULL(rRollingDaily,0)) - ( ISNULL(rNNChip_Cur ,0))
	WHERE rType ='H'

	SELECT * FROM @TmpCoutnerBal WHERE rType ='H'
END



GO
