SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompSummary]
(
	/*
		版面:轉碼-->營運櫃數表 貨幣OptList
		exec spq.[GetCompSummary] 10, '', 'A'
		exec spq.[GetCompSummary] 31, '', 'A'
		----------------------
		exec spq.[GetCompSummary] 10, '', 'A', ''
		exec spq.[GetCompSummary] 10, '', 'B', ''
		exec spq.[GetCompSummary] 16, 'V', 'A'
		exec spq.[GetCompSummary] 31, '', 'A' ,''     -- default AUD
		exec spq.[GetCompSummary] 31, '', '', 'A' ,'HKD'
	*/
    @pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
    @pLineGrp		NVARCHAR(10),
	@pType			VARCHAR(1), -- A = A櫃  B = B櫃
	@pCurrCode		VARCHAR(3)
)
WITH RECOMPILE
AS
BEGIN

/*
	 --for edmx
	DECLARE @sRtnLst TABLE
	(
		wCompNo int, 
		wCageCodeIn Varchar(14),
		wCurrCode VARCHAR(10),
		wCurrCodeAvailable VARCHAR(50),
		wTotalIOU NUMERIC(18,4) , 
		wTotalCashDeposite NUMERIC(19, 4), 
		wTotalCardDeposite NUMERIC(18, 4) NOT NULL,
		wTotalRolling NUMERIC(22,4) NOT NULL, 
        wLastUpdateTime datetime NOT NULL
	);
	Select * from @sRtnLst;

	return;
--*/

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	------------------------------------------------------------------------------------
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );
    ------------------------------------------------------------------------------------
	declare 
    	@sCompNo int, 
		@sCageCodeIn VARCHAR(14),
        @sTotalIOU NUMERIC(18,4), 
        @sTotalSpecialIOU NUMERIC(18,4), 
		@sTotalCashIOU NUMERIC(18, 4),
        @sTotalCashDeposite NUMERIC(18, 4), 
        @sTotalMonthlyInterest NUMERIC(18, 4),
        @sTotalCardDeposite NUMERIC(18, 4),
		@sTotalRolling NUMERIC(22,4), 
        @sLastUpdateTime datetime, 
        @sYear varchar(4), 
        @sMonth varchar(2),
		@sCounterBTotalIOU NUMERIC(18, 4),
		@sCounterBTotalCardDeposite NUMERIC(18, 4),
		@sYearMth varchar(6),
		@sIsMultiCurrency bit,
		@sCurrCode VARCHAR(10),
		@sCurrCodeAvailable VARCHAR(50)
	
	DECLARE 
		@sTotalCustCashDeposite numeric(18, 4)
	------------------------------------------------------------------------------------
	Declare @sDate datetime, @sPeriod varchar(6), @sBase int
	Declare @sPeriodCodeIn varchar(14), @sCounterExcludeLineGrp nvarchar(20), @sInclude smallint
	---
	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										 WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn AND g.wExpireYearMth = ''),'')	
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',') Where item!='';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * from @sLineGrpLst
	---
	SET @sBase = 10000;
	set @sCompNo = @pCompNo;
	SET @sCageCodeIn = @pCageCodeIn;
	set @sLastUpdateTime = getdate();

	SELECT @sIsMultiCurrency = (CASE WHEN wCurrCode = wCurrCodeAvailable THEN 0 ELSE 1 END) FROM mCompany WHERE wCompNo = @sCompNo
	SELECT @sCurrCode = (CASE WHEN ISNULL(@pCurrCode, '') = '' THEN wCurrCode ELSE @pCurrCode END) FROM mCompany WHERE wCompNo = @sCompNo
	SELECT @sCurrCodeAvailable = wCurrCodeAvailable FROM mCompany WHERE wCompNo = @sCompNo
	--SELECT @sIsMultiCurrency, @sCurrCode; return

	--- IOU
	;WITH cteAllIOUTran AS (
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus, wTranType, wCurrCode FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wAmount, wTotSetAmt, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus, wTranType, wCurrCode FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		)
     SELECT @sTotalIOU = SUM(isnull(wAmount,0)-isnull(wtotSetAmt,0))/@sBase From cteAllIOUTran i
			Left Join mAgent m on m.wAgentCodeIn = i.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			Where i.wCompNo=@pCompNo AND i.wCageCodeIn = @pCageCodeIn And i.wStatus ='O' And i.wTranType In ('IO','SO','CIO','PO') 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
                AND ((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND i.wCurrCode = @sCurrCode))
	--- Special IOU	(營運,海外)
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wType, wAmountHKD, wTotSetAmt, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus, wTranType, wCurrCode FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wType, wAmountHKD, wTotSetAmt, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus, wTranType, wCurrCode FROM arch.vwSpecialIOUTran AS vsit
	)
    Select @sTotalSpecialIOU = SUM((CASE WHEN i.wType In ('F','Y') THEN isnull(wAmountHKD,0)-isnull(wtotSetAmt,0) ELSE 0 END))/@sBase, 
		   @sTotalCashIOU = SUM((CASE WHEN i.wType In ('C') THEN isnull(wAmountHKD,0)-isnull(wtotSetAmt,0) ELSE 0 END))/@sBase 
		From cteAllSpecialIOUTran i WITH (NOLOCK)
			Left Join mAgent m on m.wAgentCodeIn = i.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			Where i.wCompNo=@pCompNo AND i.wCageCodeIn = @pCageCodeIn And i.wStatus ='O' And i.wTranType In ('IO','SO','CIO','TSO','CWO','PO') 				
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND i.wCurrCode = @sCurrCode))
--select @sTotalIOU
--select @sTotalCashIOU

	--- 存單 Cash Deposite
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wStatus, wType, wTranType, wCurrCode, wCashChip, wNNChip, wTotSetAmt_NN, wTotSetAmt_Cash, wAgentCodeIn 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wStatus, wType, wTranType, wCurrCode, wCashChip, wNNChip, wTotSetAmt_NN, wTotSetAmt_Cash, wAgentCodeIn  
		FROM arch.vwChipTran AS vct WITH (nolock) 
	)
	Select @sTotalCashDeposite = (select sum(isnull(wCashChip,0)+isnull(wNNCHip,0)-isnull(wTotSetAmt_Cash,0)-isnull(wTotSetAmt_NN,0))/@sBase
			From cteAllChipTran c with (NOLOCK)
			Left Join mAgent m on m.wAgentCodeIn = c.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			Where c.wCompNo=@pCompNo AND c.wCageCodeIn=@pCageCodeIn And c.wStatus = 'O' And c.wType='I' And c.wTranType ='CS'
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND c.wCurrCode = @sCurrCode)))			 
	
	--- 客人 Cash Deposite				 
	Set @sTotalCustCashDeposite = (SELECT sum(isnull(mcb.wTelBChip,0)) / @sBase
								   FROM dbo.mCustomerBal mcb
								   INNER JOIN mCustomer mc
								   	ON mcb.wCustomerRID = mc.RowID
								   		AND mc.wStatus = 'A'
								   LEFT JOIN mAgent m
								   	ON m.wAgentCodeIn = mc.wAgentCodeIn
								   LEFT JOIN @sLineGrpLst g
								   	ON g.wLineGrp IN (m.wLineGrp, m.wViewGrp)
								   WHERE mcb.wCompNo = @pCompNo
								   	AND (
								   		(
								   			@sInclude = 0
								   			AND g.wLineGrp IS NULL
								   			)
								   		OR (
								   			@sInclude = 1
								   			AND g.wLineGrp IS NOT NULL
								   			)
								   		)
								   	AND (
								   		(@sIsMultiCurrency = 0)
								   		OR (
								   			@sIsMultiCurrency = 1
								   			AND mcb.wCurrCode = @sCurrCode
								   			)
								   		)
									)

	--- 存卡 (no need wNNChip)
  	-- 存月息 Monthly Ineterest
	-- 存卡 + 凍M卡 + 股本卡(未有) + 營卡(未有)
	Select 
    	@sTotalCardDeposite =  (sum(isnull(ab.wStoreCashChip,0)) + sum(isnull(ab.wCapitalAmt,0)) +
									  sum(isnull(ab.wFreezeAmt,0)) + sum(isnull(ab.wYellowAmt,0)) +
									  sum(isnull(ab.wForeignCapitalAmt,0)))/@sBase + ISNULL(@sTotalCustCashDeposite, 0),
		@sTotalMonthlyInterest = sum(isnull(ab.wMthInterestAmt,0))/@sBase
			From mAgentBal ab WITH (NOLOCK)
			Left Join mAgent m on m.wAgentCodeIn = ab.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			Where ab.wCompNo=@pCompNo
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND ((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND ab.wCurrCode = @sCurrCode))
	--- Rolling
	select top 1 @sDate=wDate from eCompshift with(index(PI_eCompShift01)) 
			Where wCompNo = @pCompNo order by wCompNo, wDate desc, wShift desc				
			--Where wCompNo = @pCompNo And wLineGrp = @pLineGrp order by wCompNo, wDate desc, wShift desc	

	Select @sYear = wYear, @sMonth = wMonth, @sPeriodCodeIn = wPeriodCodeIn from mSettlePeriod with(index(PI_mSettlePeriod01)) 
			Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@sYear, @sMonth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 	

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wShowType  from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from dbo.eRollTranDtl WITH (nolock)
	)
	Select @sTotalRolling = (Select isnull(sum(isnull(rd.wRolling,0))/@sBase,0)
							From mSettlePeriod s
							Left Join cteAllRollTranDtl rd with (NOLOCK) on rd.wCompNo = s.wCompNo AND rd.wCageCodeIn = s.wCageCodeIn And rd.wPeriodCodeIn = s.wPeriodCodeIn	
							LEFT JOIN cteAllRollTran rt WITH (NOLOCK) ON rd.wTranNo = rt.wTranNo					
							Left Join mAgent m on m.wAgentCodeIn = rd.wAgentCodeIn
							Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理							
							Where s.wCompNo = @pCompNo AND s.wCageCodeIn = @pCageCodeIn
									AND s.wYear = @sYear And s.wMonth = @sMonth
									And rd.wPeriodCodeIn is not NULL
									AND rd.wAgentCodeIn is not null
									And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
									And ISNULL(rt.wShowType,'') in ('','BX','E')
									AND ((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND rd.wCurrCode = @sCurrCode))
									)
									

	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn	VARCHAR(14),
		wCompNo 		INT
        primary key (wCompNo, wAgentCodeIn)
	)

	SET @sYearMth = @sYear + @sMonth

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
					SELECT @cuCompNo, wAgentCodeIn FROM mAgent WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@cuCounterExcludeLineGrp,','))
			END
			------
			FETCH NEXT FROM gp_cursor INTO @cuCompNo, @cuCounterExcludeLineGrp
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
			c.wCompNo, a.wAgentCodeIn
		FROM
  			mCompany c
	    INNER JOIN
    		mAgent a ON a.wLineGrp != @pLineGrp
    END
	-- B櫃總大簿
	;WITH cteAllCapitalTran AS (
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wAmount, wTranType, wType, wCurrCode
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wAmount, wTranType, wType, wCurrCode
			FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
	Select @sCounterBTotalCardDeposite = (SELECT
			grpsTotalChipBAmt = SUM(ROUND(ISNULL(wAmount, 0), 2)) /@sBase
		FROM 
			cteAllCapitalTran ct
			Left Join mAgent m on m.wAgentCodeIn = ct.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		WHERE
    		ct.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sExcludeAgentCodeIn where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
		AND 
			ct.wType = 'O'
		AND
			ct.wCompNo = @pCompNo
		AND 
			ct.wCageCodeIn = @pCageCodeIn
		AND 
			((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		AND 
			wTranType = 'CS'
		AND
			((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND ct.wCurrCode = @sCurrCode))
		group by 
			ct.wCompNo,ct.wCageCodeIn
			)
	-- B櫃總貸款
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wAmountHKD, wCompNo, wType, wCageCodeIn, wCheckOutDateTime, wStatus, wTranType, wCurrCode 
		FROM dbo.eSpecialIOUTran AS esit
		UNION ALL
		SELECT RowID, wAgentCodeIn, wAmountHKD, wCompNo, wType, wCageCodeIn, wCheckOutDateTime, wStatus, wTranType, wCurrCode  
		FROM arch.vwSpecialIOUTran AS vsit
	)
	SELECT @sCounterBTotalIOU = (
		SELECT
				grpsTotalIOUAmt = ISNULL(SUM(ISNULL(wAmountHKD, 0)) / @sBase, 0)
			FROM 
				cteAllSpecialIOUTran iou
				Left Join mAgent m on m.wAgentCodeIn = iou.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			WHERE
    			iou.wAgentCodeIn NOT IN (SELECT wAgentCOdeIn FROM #sExcludeAgentCodeIn where iou.wCompNo=#sExcludeAgentCodeIn.wCompNo)      
			AND
				iou.wType = 'Y'
			AND 
				iou.wCompNo = @pCompNo
			AND 
				iou.wCageCodeIn = @pCageCodeIn
			AND 
				((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND 
				iou.wCheckOutDateTime is not null
			AND
				iou.wStatus = 'O'
			AND 
				iou.wTranType in ('SO','IO','CIO')
			AND
				((@sIsMultiCurrency = 0) or (@sIsMultiCurrency = 1 AND iou.wCurrCode = @sCurrCode))
			group by 
				iou.wCompNo,iou.wCageCodeIn
	)

	IF(@pType = 'A')
	BEGIN
		SELECT 
			@sCompNo AS wCompNo,
			@sCageCodeIn AS wCageCodeIn,
			@sCurrCode AS wCurrCode,
			@sCurrCodeAvailable AS wCurrCodeAvailable,
		    ISNULL(@sTotalIOU,0) + ISNULL(@sTotalCashIOU, 0) /* + ISNULL(@sTotalSpecialIOU, 0) */ AS wTotalIOU, 
			ISNULL(@sTotalCashDeposite,0) + ISNULL(@sTotalMonthlyInterest,0) AS wTotalCashDeposite, 
		    ISNULL(@sTotalCardDeposite,0) AS wTotalCardDeposite, 
			ISNULL(@sTotalRolling,0) AS wTotalRolling, 
		    ISNULL(@sLastUpdateTime,0) AS wLastUpdateTime
	END
	ELSE BEGIN
		SELECT 
			@sCompNo AS wCompNo, 
			@sCageCodeIn AS wCageCodeIn,
			@sCurrCode AS wCurrCode,
			@sCurrCodeAvailable AS wCurrCodeAvailable,
		    ISNULL(@sCounterBTotalIOU,0) AS wTotalIOU, 
			0.000 AS wTotalCashDeposite, 
		    ISNULL(@sCounterBTotalCardDeposite,0) AS wTotalCardDeposite, 
			0.000 AS wTotalRolling, 
		    ISNULL(@sLastUpdateTime,0) AS wLastUpdateTime
	END

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn



END




GO
