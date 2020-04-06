SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetRptCounterBalV2_RL]
(
	/*
		exec spqGetRptCounterBalV2_RL '10', '10/28/2014', '', 'F', 'F', 'HKD','B'
		exec spqGetRptCounterBalV2_RL '31', '10/28/2014', '', '', 'F', 'HKD',''
	*/
	@pCompanies		VARCHAR(200),
	@pDate			DATETIME,
	@pLineGrp		NVARCHAR(10),
	@pIsAllLine		VARCHAR(1) = 'N', -- 是否睇曬所有線
	@pIsViewAll		VARCHAR(1) = 'N', --T/N 隱藏的..因為CHECK 到是會計才會可以看到所有 包括線/場
	--@pCurrCode		NVARCHAR(10),		--CurrCode Filter			-- 注意, Rolling Amount is base on wChipCode but not on wCurrCode
	@pChipCode		VARCHAR(10),		--CurrCode Filter			-- 注意, Rolling Amount is base on wChipCode but not on wCurrCode
	@pShowType		VARCHAR(3)=''		-- ''=正常, 'B'=B數
)
AS
BEGIN	
	DECLARE @TmpRollTranDtl TABLE(
		rRolling		NUMERIC(22,4),
		rDate			DATETIME,
		rShift			VARCHAR(1),
		rCageCodeIn		VARCHAR(14),
		rCompNo			INT,
		rAgentCodeIn	VARCHAR(14)
	)

	DECLARE @TmpAgentLineGrp TABLE (
		rAgentCodeIn	VARCHAR(14)
	)
	
	DECLARE @TmpSettlePeriod TABLE
	(
		rYearMth varchar(6),
		rPeriodCodeIn	VARCHAR(14)
	)
	
	DECLARE @TmpLineGrpAgent TABLE 
	(
		rCompNo		INT,
		rAgentCodeIn	VARCHAR(14),
		rLineGrp	NVARCHAR(10)
	)

	DECLARE @TempLineGrp TABLE 
	(
		rCompNo		INT,
		rLineGrp	NVARCHAR(10)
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
		rLineGrp		NVARCHAR(10),
		rTranNo			VARCHAR(14),
		rRollingDaily	NUMERIC(22,4),
		rNNChipMth_BF	NUMERIC(18,4),
		rBefMthChipStore NUMERIC(18,4)
	)

	DECLARE @TmpMthCounterBalTranNo TABLE
	(
		rTranNo		VARCHAR(14)
	)
	
	DECLARE @TmpExcludeLineGrp TABLE (
		rCompNo		INT,
		rLineGrp	NVARCHAR(10)
	)
	

	DECLARE @sCounterExcludeLineGrp NVARCHAR(10)
	DECLARE @sCompNo	INT
	DECLARE @sRowID		BIGINT
	DECLARE @sYearMth varchar(6)
	
	INSERT INTO @TmpSettlePeriod(rYearMth, rPeriodCodeIn)
		SELECT wYear+wMonth, wPeriodCodeIn FROM mSettlePeriod WHERE @pDate BETWEEN wStartDate AND wEndDate 
			AND wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))

	SET @sYearMth = isnull((Select top 1 rYearMth from @TmpSettlePeriod order by rPeriodCodeIn),'')
	----	
	INSERT INTO @TmpExcludeLineGrp(rCompNo,rLineGrp)
		SELECT rCompNo,rLineGrp FROM dbo.fnExcludeLineCompGrpByStr(@pCompanies, @sYearMth)
	----	
	INSERT INTO @TmpMthCounterBalTranNo(rTranNo)
		SELECT a.wTranNo 
		FROM eCounterBal a LEFT JOIN mSettlePeriod b ON a.wCompNo = b.wCompNo AND a.wDate BETWEEN b.wStartDate AND wEndDate 
		WHERE
		@pDate BETWEEN b.wStartDate AND wEndDate 
		AND a.wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))
		AND (
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(			
									(@pLineGrp = '' 
										AND wLineGrp NOT IN (SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth))
									) 
									OR 
									(wLineGrp =@pLineGrp)
								)
							)
						)
					) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							(
								(@pLineGrp = '' OR @pLineGrp IS NULL) 
								AND wLineGrp NOT IN (SELECT rLineGrp FROM dbo.fnExcludeLineGrpByStr(@pCompanies, @sYearMth)) 
							)
							OR 
							(wLineGrp = @pLineGrp)
						)
					)
				) 
		AND (a.wCurrCode = @pChipCode OR @pChipCode = '')
		AND (isnull(a.wShowType,'')=@pShowType)

	INSERT INTO @TmpCoutnerBal(rType,rDate,rCompNo,rCompCapital,rCompCapital_Lend,rNNChip_Cur,rNNChip_Safes,rNNChip_BF,
			rNNChip_Buy,rCChip_Cur,rCChip_Safes,rCash,rCheque,rRolling_Cur,rIOU,rStoreChip_CC,rStoreChip_NN,rStoreChip_Lend,
			rRollingBalAmt,rCounterBalAmt,rCounterBalNoIOU,rCanUsedCompCapital,rMthBuyChipTot,rMthRollingTot,rRollingShift,rShift,rLineGrp,rTranNo,rRollingDaily,rNNChipMth_BF)
		SELECT 'D',wDate,wCompNo,ISNULL(wCompCapital,0),ISNULL(wCompCapital_Lend,0),ISNULL(wNNChip_Cur,0),ISNULL(wNNChip_Safes,0),
					(SELECT SUM(c.wNNChip_Cur) FROM eCounterBal c WHERE c.wCompNo=a.wCompNo AND c.wShift='3' AND c.wLineGrp = a.wLineGrp  
						AND c.wDate = DATEADD(DAY,-1,a.wDate)
						AND (a.wChipCode = @pChipCode OR @pChipCode = '')
						AND (c.wChipCode = @pChipCode OR @pChipCode = '')
						AND	isnull(c.wShowType,'') =isnull(a.wShowType,'')
						AND isnull(a.wShowType,'')=@pShowType )
				,
				(SELECT SUM(wAmount) FROM eCounterBalDtl b WHERE b.wTranNo=a.wTranNo)
				,ISNULL(wCChip_Cur,0),ISNULL(wCChip_Safes,0),ISNULL(wCash,0),ISNULL(wCheque,0),ISNULL(wRolling_Cur,0),ISNULL(wIOU,0),ISNULL(wStoreChip_CC,0),ISNULL(wStoreChip_NN,0),
				ISNULL(wStoreChip_Lend,0),
				ISNULL(wRollingBalAmt,0),ISNULL(wCounterBalAmt,0),0,0,
				0
				,0,0,wShift,wLineGrp,wTranNo,0,0
				FROM eCounterBal a WHERE wDate = @pDate AND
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
				) 
				AND wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))
				AND (a.wChipCode = @pChipCode OR @pChipCode = '')
				AND isnull(a.wShowType,'')=@pShowType
	
	;with cteRollTranDtl2 as (
		SELECT        rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, 
                         rtd.wMthBal, rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wSettleInstantTranNo, rt.wCardCode, rtd.wPeriodCodeIn, 
                         s.wYear + s.wMonth AS wYearMth, rtd.wCurrCode, rt.wCounter, rt.wRolling AS wRollTranRolling, a.wAgentCodeIn, a.wAgentCode, a.wCName, 
                         c.wCName AS wCageCName, rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, 
                         rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt, 
                         rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, u.wCName AS wUpdCName, 
                         a.wLineGrp, a.wViewGrp
		FROM            dbo.eRollTranDtl AS rtd LEFT OUTER JOIN						 
                         dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                         dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
						-- #tmpRollCurrMapList AS cm ON cm.wCompNo = rtd.wCompNo And cm.wCurrCode = rt.wCurrCode LEFT OUTER JOIN
						 
                         dbo.mSettlePeriod AS s ON rtd.wCompNo = s.wCompNo AND rtd.wPeriodCodeIn = s.wPeriodCodeIn LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
                         dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
		WHERE --((ISNULL(rt.wShowType,'') in ('','BX') and @pShowType ='') or (@pShowType<>'' and ISNULL(rt.wShowType,'')=@pShowType ))
				((ISNULL(rt.wShowType,'') in ('') and @pShowType ='') or (@pShowType<>'' and (ISNULL(rt.wShowType,'')=@pShowType)) 
					Or (@pShowType='B' And ISNULL(rt.wShowType,'')='BX'))					
				AND (rt.wChipCode= @pChipCode OR @pChipCode = '')
				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
	)

	INSERT INTO @TmpRollTranDtl(rRolling,rDate,rShift,rCageCodeIn,rCompNo,rAgentCodeIn)
		SELECT wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn FROM cteRollTranDtl2
		WHERE wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,',')) AND	
				(
					(@pIsViewAll = 'T' AND 
						(@pIsAllLine ='T' OR 
							(@pIsAllLine='F' AND 
								(
									(@pLineGrp = ''
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
										AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp)
									) 
									OR 
									(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)
								)
							)
						)
					) 
						OR
					(@pIsViewAll = 'F' AND 
						(
							(isnull(@pLineGrp,'') = '' 
								AND CONVERT(NVARCHAR,wCompNo)+isnull(wLineGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
								AND CONVERT(NVARCHAR,wCompNo)+isnull(wViewGrp,'') NOT IN (SELECT CONVERT(NVARCHAR,rCompNo)+rLineGrp FROM @TmpExcludeLineGrp) 
							)
							OR 
							(wLineGrp =@pLineGrp Or wViewGrp=@pLineGrp)
						)
					)
				) 
				AND wPeriodCodeIn IN (SELECT rPeriodCodeIn FROM @TmpSettlePeriod)
				AND wDate <= @pDate
				--AND (wCurrCode = @pCurrCode OR @pCurrCode = '')
		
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
		
		UPDATE @TmpCoutnerBal 
		SET rCounterBalAmt	= (( rNNChip_Cur + rCChip_Cur + rIOU + rCash) - 
								(rCompCapital_Lend + rCompCapital + rStoreChip_Lend)),
		rCounterBalNoIOU	= rCompCapital 	- rCompCapital_Lend - rStoreChip_Lend , 
		rMthRollingTot		= (SELECT SUM(rRolling) FROM @TmpRollTranDtl) / 10000,
		rRollingDaily		= (SELECT SUM(rRolling) FROM @TmpRollTranDtl WHERE rDate=@pDate) / 10000,
		rMthBuyChipTot		= (SELECT SUM(wAmount) FROM eCounterBalDtl b WHERE b.wTranNo IN
								(SELECT rTranNo FROM @TmpMthCounterBalTranNo)) / 10000
		WHERE rType ='H'

	UPDATE @TmpCoutnerBal 
		SET rCanUsedCompCapital= rCompCapital + rCompCapital_Lend + rStoreChip_Lend ,
		rRollingBalAmt		= (ISNULL(rNNChip_BF ,0) + ISNULL(rNNChip_Buy ,0) - ISNULL(rRollingDaily,0)) - ( ISNULL(rNNChip_Cur ,0))
	WHERE rType ='H'

	SELECT * FROM @TmpCoutnerBal WHERE rType ='H'
END



GO
