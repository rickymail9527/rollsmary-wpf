SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCompSummaryTotal_Offline]
(
	/*
		版面: 轉碼-->櫃數表-->公司總數, 轉碼-->營運櫃數表-->公司總數
		exec spq.[GetCompSummaryTotal] 10, '', '', 'A'
		exec spq.[GetCompSummaryTotal] 31, '', '', 'A'
	*/
    @pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
    @pLineGrp		NVARCHAR(10),
	@pType			VARCHAR(1) -- A = A櫃  B = B櫃
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	/*
	 --for edmx
	DECLARE @sRtnLst TABLE
	(
		wCompNo int, 
		wCageCodeIn Varchar(14),
		wCurrCode VARCHAR(10),
		wCurrCodeAvailable VARCHAR(50),
		wTotalIOU NUMERIC(18,4) NOT NULL, 
		wTotalCashDeposite NUMERIC(19, 4)  NOT NULL, 
		wTotalCardDeposite NUMERIC(18, 4) NOT NULL,
		wTotalRolling NUMERIC(22,4) NOT NULL, 
        wLastUpdateTime datetime NOT NULL
	);
	Select * from @sRtnLst;
	*/

	------------------------------------------------------------------------------------
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	DECLARE @sCurrList TABLE
    (
        wCompNo int,
		wCurrCode VARCHAR(3),
		primary key (wCompNo, wCurrCode)
    );

	DECLARE @sCompIOUAmt TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalIOU NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCompSpecialIOUAmt TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalSpecialIOU NUMERIC(18,4),
		wTotalCashIOU NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCashDepositeAmt TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalCashDep NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCustCashDepositeAmt TABLE
    (
        wCompNo int,
		wCurrCode VARCHAR(3),
		wTotalCustCashDep NUMERIC(18,4),
		primary key (wCompNo, wCurrCode)
    );

	DECLARE @sAgentBal TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalCardDep NUMERIC(18,4),
		wTotalMthlyInterest NUMERIC(18,4),
		wTotalCapitalG NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCompRollingAmt TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalRolling NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCompIOUAmt_B TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalIOU_B NUMERIC(18,4),
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

	DECLARE @sCompCardDep_B TABLE
    (
        wCompNo int,
		wCageCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wTotalCardDep_B NUMERIC(18,4)
		primary key (wCompNo, wCageCodeIn, wCurrCode)
    );

    ------------------------------------------------------------------------------------
	declare 
    	@sCompNo int,       
		@sCageCodeIn VARCHAR(14),  
        @sLastUpdateTime datetime, 
        @sYear varchar(4), 
        @sMonth varchar(2),
		@sYearMth varchar(6)
	
	------------------------------------------------------------------------------------
	Declare @sDate datetime, @sPeriod varchar(6), @sBase int
	Declare @sPeriodCodeIn varchar(14), @sCounterExcludeLineGrp nvarchar(20), @sInclude smallint
	---
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM RollsMary.dbo.mCompanyLineGrp g 
										 WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn AND g.wExpireYearMth = ''),'')	
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT item as wLineGrp FROM RollsMary.dbo.fnSplit(@sCounterExcludeLineGrp,',') Where item!='';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
	---
	SET @sBase = 10000;
	set @sCompNo = @pCompNo;
	SET @sCageCodeIn = @pCageCodeIn
	set @sLastUpdateTime = getdate();

	INSERT INTO @sCurrList ( wCompNo, wCurrCode )
	SELECT 
		DISTINCT @sCompNo, item as wLineGrp 
	FROM dbo.fnSplit((SELECT mc.wCurrCodeAvailable FROM RollsMary.dbo.mCompany mc WHERE mc.wCompNo = @sCompNo),',') Where item!='';

	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn	VARCHAR(14),
		wCompNo 		INT
        primary key (wCompNo, wAgentCodeIn)
	)

	IF ((select COUNT(*) from RollsMary_Offline.dbo.eCompshift with(index(PI_eCompShift01)) WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn) > 0)
		BEGIN
			select top 1 @sDate=wDate from RollsMary_Offline.dbo.eCompshift with(index(PI_eCompShift01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn order by wCompNo, wCageCodeIn, wDate desc, wShift desc
		END
	ELSE
		BEGIN
		   select top 1 @sDate=wDate from RollsMary.dbo.eCompshift with(index(PI_eCompShift01)) 
			WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn order by wCompNo, wCageCodeIn, wDate desc, wShift desc 
		END	

	IF ((Select COUNT(*) from RollsMary_Offline.dbo.mSettlePeriod with(index(PI_mSettlePeriod01)) Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate) > 0)
		BEGIN
			Select @sYear = wYear, @sMonth = wMonth, @sPeriodCodeIn = wPeriodCodeIn from RollsMary_Offline.dbo.mSettlePeriod with(index(PI_mSettlePeriod01)) 
			Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate	    
		END
	ELSE
		BEGIN
			Select @sYear = wYear, @sMonth = wMonth, @sPeriodCodeIn = wPeriodCodeIn from RollsMary.dbo.mSettlePeriod with(index(PI_mSettlePeriod01)) 
			Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate        
		END

	SET @sYearMth = @sYear + @sMonth

	IF @pLineGrp = '' BEGIN
		---------
		Declare @cuCompNo int, @cuCounterExcludeLineGrp nvarchar(10)
		DECLARE gp_cursor CURSOR FOR
			SELECT wCompNo, isnull(wCounterExcludeLineGrp, '')
				FROM RollsMary.dbo.mCompanyLineGrp WHERE wLineGrp = '' AND (wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth>= @sYearMth))
		OPEN gp_cursor;
		FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (ISNULL(@cuCounterExcludeLineGrp, '') != '') Begin
				INSERT INTO #sExcludeAgentCodeIn (wCompNo, wAgentCodeIn)
					SELECT @cuCompNo, wAgentCodeIn FROM mAgent WHERE wLineGrp IN (SELECT item FROM RollsMary.dbo.fnSplit(@cuCounterExcludeLineGrp,','))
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
			--c.wCompNo, a.wAgentCodeIn   
			a.wAgentCodeIn,c.wCompNo   
		FROM
  			RollsMary.dbo.mCompany c
	    INNER JOIN
    		RollsMary.dbo.mAgent a ON a.wLineGrp != @pLineGrp
    END


	IF(@pType = 'A')
	BEGIN
		--- IOU
		WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
		  FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
		  FROM RollsMary.arch.vwIOUTran AS vit WITH (NOLOCK)
		)
		INSERT INTO @sCompIOUAmt( wCompNo, wCageCodeIn, wCurrCode, wTotalIOU )
		select
			i.wCompNo, 
			i.wCageCodeIn,
			i.wCurrCode, 
			SUM(isnull(wAmount,0)-isnull(wtotSetAmt,0))/@sBase 
		FROM cteAllIOUTran i
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = i.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			i.wCompNo=@pCompNo 
			AND i.wCageCodeIn = @pCageCodeIn
			AND i.wStatus ='O' 
			AND i.wTranType In ('IO','SO','CIO','PO') 
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		GROUP BY i.wCompNo, i.wCageCodeIn, i.wCurrCode


		--- Special IOU	(營運,海外)
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wType, wAmountHKD, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
			FROM RollsMary.dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wType, wAmountHKD, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
			FROM RollsMary.arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO @sCompSpecialIOUAmt (wCompNo, wCageCodeIn, wCurrCode, wTotalSpecialIOU, wTotalCashIOU)
		Select 
			i.wCompNo, 
			i.wCageCodeIn,
			i.wCurrCode, 
			SUM((CASE WHEN i.wType In ('F','Y') THEN isnull(wAmountHKD,0)-isnull(wtotSetAmt,0) ELSE 0 END))/@sBase, 
			SUM((CASE WHEN i.wType In ('C') THEN isnull(wAmountHKD,0)-isnull(wtotSetAmt,0) ELSE 0 END))/@sBase 
		From cteAllSpecialIOUTran i WITH (NOLOCK)
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = i.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			i.wCompNo=@pCompNo 
			AND i.wCageCodeIn = @pCageCodeIn
			AND i.wStatus ='O' 
			AND i.wTranType In ('IO','SO','CIO','TSO','CWO') 				
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		GROUP BY i.wCompNo, i.wCageCodeIn, i.wCurrCode

		--- 存單 Cash Deposite
		;WITH cteAllWriteChipTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType
			FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType 
			FROM RollsMary_Offline.arch.vwChipTran AS vct WITH (nolock) 
		), cteAllReadChipTran AS (
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wCurrCode, ect.wAgentCodeIn, ect.wCashChip, ect.wNNChip, ect.wTotSetAmt_Cash, ect.wTotSetAmt_NN, ect.wStatus, ect.wType, ect.wTranType
			FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
			LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
			WHERE wct.RowID IS NULL
			UNION ALL
			SELECT vct.RowID, vct.wCompNo, vct.wCageCodeIn, vct.wCurrCode, vct.wAgentCodeIn, vct.wCashChip, vct.wNNChip, vct.wTotSetAmt_Cash, vct.wTotSetAmt_NN, vct.wStatus, vct.wType, vct.wTranType 
			FROM RollsMary.arch.vwChipTran AS vct WITH (nolock) 
			LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = vct.RowID
			WHERE wct.RowID IS NULL
		), cteAllChipTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType
			FROM cteAllWriteChipTran
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType 
			FROM cteAllReadChipTran
		)
		INSERT INTO @sCashDepositeAmt (wCompNo, wCageCodeIn, wCurrCode, wTotalCashDep)
		SELECT 
			c.wCompNo, c.wCageCodeIn, c.wCurrCode,	SUM(isnull(wCashChip,0)+isnull(wNNCHip,0)-isnull(wTotSetAmt_Cash,0)-isnull(wTotSetAmt_NN,0))/@sBase
		From cteAllChipTran c with (NOLOCK)
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = c.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			c.wCompNo=@pCompNo 
			AND c.wCageCodeIn = @pCageCodeIn
			AND c.wStatus = 'O' 
			AND c.wType='I' 
			AND c.wTranType ='CS'
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	 
		GROUP BY c.wCompNo, c.wCageCodeIn, c.wCurrCode

		--- 客人 Cash Deposite
		INSERT INTO @sCustCashDepositeAmt ( wCompNo, wCurrCode, wTotalCustCashDep )
		SELECT 
			mcb.wCompNo, mcb.wCurrCode, SUM(isnull(mcb.wTelBChip,0)) / @sBase
		FROM RollsMary.dbo.mCustomerBal mcb
		INNER JOIN RollsMary.dbo.mCustomer mc
			ON mcb.wCustomerRID = mc.RowID
			AND mc.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.mAgent m
			ON m.wAgentCodeIn = mc.wAgentCodeIn
		LEFT JOIN @sLineGrpLst g
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		WHERE 
			mcb.wCompNo = @pCompNo
			AND mcb.wCageCodeIn = @pCageCodeIn
			AND ((@sInclude = 0 AND g.wLineGrp IS NULL) OR (@sInclude = 1 AND g.wLineGrp IS NOT NULL))
		GROUP BY mcb.wCompNo, mcb.wCurrCode

		--- 存卡 (no need wNNChip)
  		-- 存月息 Monthly Ineterest
		-- 存卡 + 凍M卡 + 股本卡(未有) + 營卡(未有)
		INSERT INTO @sAgentBal (wCompNo, wCageCodeIn, wCurrCode, wTotalCardDep, wTotalMthlyInterest, wTotalCapitalG)
		Select 
    		ab.wCompNo, 
			ab.wCageCodeIn,
			ab.wCurrCode,
			(SUM(isnull(ab.wStoreCashChip,0)) + sum(isnull(ab.wCapitalAmt,0)) + sum(isnull(ab.wFreezeAmt,0)) + sum(isnull(ab.wYellowAmt,0)) + sum(isnull(ab.wForeignCapitalAmt,0)))/@sBase,
			sum(isnull(ab.wMthInterestAmt,0))/@sBase,
			sum(isnull(ab.wGroupMarkerAmt,0))/@sBase
		From RollsMary.dbo.mAgentBal ab WITH (NOLOCK)
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = ab.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			ab.wCompNo=@pCompNo
			AND ab.wCageCodeIn = @pCageCodeIn
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		GROUP BY ab.wCompNo, ab.wCageCodeIn, ab.wCurrCode

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYear, @sMonth, '01') ;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheRollTran OUTPUT; 

		--- Rolling
		;With cteAllWriteRollTran AS
		(
			Select RowID, wTranNo, wShowType, wChipCode from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wShowType, wChipCode  from RollsMary_Offline.dbo.eRollTran WITH (nolock)
		), cteAllReadRollTran AS
		(
			Select vrt.RowID, vrt.wTranNo, vrt.wShowType, vrt.wChipCode from RollsMary.arch.vwRollTran vrt WITH (nolock) 
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
			WHERE wrt.wTranNo IS NULL
			AND @sUseArcheRollTran = 'Y'
			UNION ALL
			Select ert.RowID, ert.wTranNo, ert.wShowType, ert.wChipCode  from RollsMary.dbo.eRollTran ert WITH (nolock)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
			WHERE wrt.wTranNo IS NULL
		), cteAllRollTran AS
		(
			Select RowID, wTranNo, wShowType, wChipCode from cteAllWriteRollTran
			UNION ALL
			Select RowID, wTranNo, wShowType, wChipCode  from cteAllReadRollTran
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from RollsMary.dbo.eRollTranDtl WITH (nolock)
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
		)
		INSERT INTO @sCompRollingAmt ( wCompNo, wCageCodeIn, wCurrCode, wTotalRolling )
		Select 
			s.wCompNo, 
			s.wCageCodeIn,
			ISNULL(rd.wCurrCode, ''), 
			ISNULL(sum(isnull(rd.wRolling,0))/@sBase,0)
		From mSettlePeriod s
		Left Join cteAllRollTranDtl rd with (NOLOCK)
			ON rd.wCompNo = s.wCompNo AND rd.wCageCodeIn = s.wCageCodeIn And rd.wPeriodCodeIn = s.wPeriodCodeIn
		LEFT JOIN cteAllRollTran rt WITH (NOLOCK) 
			ON rd.wTranNo = rt.wTranNo					
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = rd.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理							
		Where 
			s.wCompNo = @pCompNo 
			AND s.wCageCodeIn = @pCageCodeIn
			AND s.wYear = @sYear 
			AND s.wMonth = @sMonth
			And rd.wPeriodCodeIn is not null 
			AND rd.wAgentCodeIn is not null 
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			And (ISNULL(rt.wShowType,'') in ('','BX','E'))
		GROUP BY s.wCompNo, s.wCageCodeIn, rd.wCurrCode

		SELECT 
			mc.wCompNo,
			mca.wCageCodeIn,
			scl.wCurrCode,
			mc.wCurrCodeAvailable,
			ISNULL(scia.wTotalIOU, 0) + ISNULL(scsia.wTotalCashIOU, 0) AS wTotalIOU,
			ISNULL(scda.wTotalCashDep, 0) + ISNULL(sab.wTotalMthlyInterest, 0) AS wTotalCashDeposite,
			ISNULL(sab.wTotalCardDep, 0) + ISNULL(sccda.wTotalCustCashDep, 0) + ISNULL(sab.wTotalCapitalG, 0) AS wTotalCardDeposite,
			ISNULL(scra.wTotalRolling, 0) AS wTotalRolling,
			ISNULL(@sLastUpdateTime,0) AS wLastUpdateTime
		FROM RollsMary.dbo.mCompany mc
		INNER JOIN RollsMary.dbo.mCage mca
			ON mc.wCompNo = mca.wCompNo
		INNER JOIN RollsMary.dbo.mCurrency scl
			ON scl.wCompNo = 10
		LEFT JOIN @sCompIOUAmt scia
			ON scia.wCurrCode = scl.wCurrCode
			AND scia.wCompNo = @sCompNo
		LEFT JOIN @sCompSpecialIOUAmt scsia
			ON scsia.wCurrCode = scl.wCurrCode
			AND scsia.wCompNo = @sCompNo
		LEFT JOIN @sCashDepositeAmt scda
			ON scda.wCurrCode = scl.wCurrCode
			AND scda.wCompNo = @sCompNo
		LEFT JOIN @sCustCashDepositeAmt sccda
			ON sccda.wCurrCode = scl.wCurrCode
			AND sccda.wCompNo = @sCompNo
		LEFT JOIN @sAgentBal sab
			ON sab.wCurrCode = scl.wCurrCode
			AND sab.wCompNo = @sCompNo
		LEFT JOIN @sCompRollingAmt scra
			ON scra.wCurrCode = scl.wCurrCode
			AND scra.wCompNo = @sCompNo
		WHERE 
			mc.wCompNo = @sCompNo
			AND mca.wCageCodeIn = @sCageCodeIn
			AND mca.wCageCodeIn = @sCageCodeIn
			AND (ISNULL(scia.wTotalIOU, 0) + ISNULL(scsia.wTotalCashIOU, 0) > 0
			OR ISNULL(scda.wTotalCashDep, 0) + ISNULL(sab.wTotalMthlyInterest, 0) > 0
			OR ISNULL(sab.wTotalCardDep, 0) + ISNULL(sccda.wTotalCustCashDep, 0) + ISNULL(sab.wTotalCapitalG, 0) > 0
			OR ISNULL(scra.wTotalRolling, 0) > 0)

	END
	ELSE BEGIN
		-- B櫃總貸款
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wAgentCodeIn, wType, wCheckOutDateTime, wStatus, wTranType 
			FROM RollsMary.dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wAgentCodeIn, wType, wCheckOutDateTime, wStatus, wTranType 
			FROM RollsMary.arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO @sCompIOUAmt_B (wCompNo,wCageCodeIn, wCurrCode, wTotalIOU_B)
		SELECT
			iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, ISNULL(SUM(ISNULL(wAmountHKD, 0)) / @sBase, 0)
		FROM cteAllSpecialIOUTran iou
		Left Join RollsMary.dbo.mAgent m 
			ON m.wAgentCodeIn = iou.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		WHERE
			iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo)      
			AND	iou.wType = 'Y'
			AND	iou.wCompNo = @pCompNo
			AND iou.wCageCodeIn = @pCageCodeIn
			AND	((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND	iou.wCheckOutDateTime is not null
			AND	iou.wStatus = 'O'
			AND	iou.wTranType in ('SO','IO','CIO')	
		group by 
			iou.wCompNo,iou.wCageCodeIn, iou.wCurrCode

		-- B櫃總大簿
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wAmount, wTranType, wType, wCurrCode
			FROM RollsMary.dbo.eCapitalTran AS ect WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wAmount, wTranType, wType, wCurrCode  
			FROM RollsMary.arch.vwCapitalTran AS vct WITH (NOLOCK)
		)
		INSERT INTO @sCompCardDep_B (wCompNo,wCageCodeIn, wCurrCode, wTotalCardDep_B)
		SELECT
			ct.wCompNo,ct.wCageCodeIn, ct.wCurrCode, SUM(ROUND(ISNULL(wAmount, 0), 2)) /@sBase
		FROM 
			cteAllCapitalTran ct
			LEFT JOIN RollsMary.dbo.mAgent m ON m.wAgentCodeIn = ct.wAgentCodeIn
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		WHERE
			ct.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sExcludeAgentCodeIn WHERE ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
			AND ct.wType = 'O'
			AND	ct.wCompNo = @pCompNo
			AND ct.wCageCodeIn = @pCageCodeIn
			AND ((@sInclude=0 AND g.wLineGrp IS NULL) OR (@sInclude=1 AND g.wLineGrp IS NOT NULL))
			AND wTranType = 'CS'
		GROUP BY 
			ct.wCompNo, ct.wCageCodeIn, ct.wCurrCode

		SELECT 
			mc.wCompNo,
			mca.wCageCodeIn,
			scl.wCurrCode,
			mc.wCurrCodeAvailable,
			ISNULL(sciab.wTotalIOU_B, 0) AS wTotalIOU,
			0.000 AS wTotalCashDeposite,
			ISNULL(sccdb.wTotalCardDep_B, 0) AS wTotalCardDeposite,
			0.000 AS wTotalRolling,
			ISNULL(@sLastUpdateTime,0) AS wLastUpdateTime
		FROM RollsMary.dbo.mCompany mc
		INNER JOIN RollsMary.dbo.mCage mca
			ON mc.wCompNo = mca.wCompNo
		INNER JOIN @sCurrList scl
			ON scl.wCompNo = mc.wCompNo
		LEFT JOIN @sCompIOUAmt_B sciab
			ON sciab.wCurrCode = scl.wCurrCode
			AND sciab.wCompNo = scl.wCompNo
		LEFT JOIN @sCompCardDep_B sccdb
			ON sccdb.wCurrCode = scl.wCurrCode
			AND sccdb.wCompNo = scl.wCompNo
		WHERE 
			mc.wCompNo = @sCompNo
			AND mca.wCageCodeIn = @sCageCodeIn
	END

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

END






GO
