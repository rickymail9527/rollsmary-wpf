SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CheckCounter_CompSummary]
(
	/*
		exec [util].[CheckCounter_CompSummary] 21, '2100000001', '', 'A', '1900-04-12T02:01:10.567', '2018-04-12T04:59:53.78'
	*/
    @pCompNo		INT=21,
	@pCageCodeIn	VARCHAR(14)='2100000001',
    @pLineGrp		nvarchar(10)='',
	@pType			VARCHAR(1)='A', -- A = A櫃  B = B櫃
	@pSelectStartDateTime	Datetime2='1900-04-12T02:01:10.567',
	@pSelectEndDateTime	Datetime2='2018-04-12T04:59:53.78'
	--@sSelectDate	DATE='2018/04/11',
	--@sSelectShift	VARCHAR(1)='1'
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
	---
	SET @sBase = 10000;
	set @sCompNo = @pCompNo;
	SET @sCageCodeIn = @pCageCodeIn
	set @sLastUpdateTime = getdate();

	INSERT INTO @sCurrList ( wCompNo, wCurrCode )
	SELECT 
		DISTINCT @sCompNo, item as wLineGrp 
	FROM dbo.fnSplit((SELECT mc.wCurrCodeAvailable FROM dbo.mCompany mc WHERE mc.wCompNo = @sCompNo),',') Where item!='';

	CREATE TABLE #sExcludeAgentCodeIn (
		wAgentCodeIn	VARCHAR(14),
		wCompNo 		INT
        primary key (wCompNo, wAgentCodeIn)
	)

	select top 1 @sDate=wDate from eCompshift with(index(PI_eCompShift01)) 
	Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn order by wCompNo, wCageCodeIn, wDate desc, wShift desc

	Select @sYear = wYear, @sMonth = wMonth, @sPeriodCodeIn = wPeriodCodeIn from mSettlePeriod with(index(PI_mSettlePeriod01)) 
	Where wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn And wStartDate <= @sDate And wEndDate >= @sDate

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
    END
    ELSE BEGIN
    	INSERT INTO
        	#sExcludeAgentCodeIn
    	SELECT 
			--c.wCompNo, a.wAgentCodeIn   
			a.wAgentCodeIn,c.wCompNo   
		FROM
  			mCompany c
	    INNER JOIN
    		mAgent a ON a.wLineGrp != @pLineGrp
    END


	IF(@pType = 'A')
	BEGIN
		--- IOU
		;WITH cteAllIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wRefNo, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType
			FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			WHERE eit.wCompNo = @pCompNo 
				AND eit.wCageCodeIn = @pCageCodeIn
				AND eit.wTranType like '%O%'		
				And (eit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wRefNo, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
			FROM arch.vwIOUTran AS vit WITH (NOLOCK)
			WHERE vit.wCompNo = @pCompNo 
				AND vit.wCageCodeIn = @pCageCodeIn
				AND vit.wTranType like '%O%'		
				And (vit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
		)
		,cteAllIOUTranRtn AS (
			SELECT wCompNo, wCageCodeIn, wRefNo, wCurrCode, sum(wAmount) as wIOURtnAmt
			FROM dbo.eIOUTran AS eit WITH (NOLOCK)
			WHERE eit.wCompNo = @pCompNo 
				AND eit.wCageCodeIn = @pCageCodeIn
				AND eit.wTranType like '%R%'		
				And (eit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			Group by wCompNo, wCageCodeIn, wRefNo, wCurrCode
			UNION ALL
			SELECT wCompNo, wCageCodeIn, wRefNo, wCurrCode, sum(wAmount) as wIOURtnAmt
			FROM arch.vwIOUTran AS vit WITH (NOLOCK)
			WHERE vit.wCompNo = @pCompNo 
				AND vit.wCageCodeIn = @pCageCodeIn
				AND vit.wTranType like '%R%'		
				And (vit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			Group by wCompNo, wCageCodeIn, wRefNo, wCurrCode
		)
		INSERT INTO @sCompIOUAmt( wCompNo, wCageCodeIn, wCurrCode, wTotalIOU )
		select 
			i.wCompNo, i.wCageCodeIn, i.wCurrCode, Sum(isnull(i.wAmount,0)-isnull(ir.wIOURtnAmt,0))/@sBase
		from cteAllIOUTran i
		Left join cteAllIOUTranRtn ir on i.wCompNo=ir.wCompNo and i.wCageCodeIn=ir.wCageCodeIn and i.wRefNo=ir.wRefNo --and i.wCurrCode=ir.wCurrCode
		Left Join mAgent m 
			ON m.wAgentCodeIn = i.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		group by i.wCompNo, i.wCageCodeIn, i.wCurrCode
		
		--- Special IOU	(營運,海外)
		;WITH cteAllIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wRefNo, wType, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType
			FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
			WHERE eit.wCompNo = @pCompNo 
				AND eit.wCageCodeIn = @pCageCodeIn
				AND eit.wTranType like '%O%'		
				AND eit.wTranType In ('IO','SO','CIO','TSO','CWO') 
				AND eit.wType In ('F','Y','C')
				And (eit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wRefNo, wType, wCurrCode, wAmount, wTotSetAmt, wAgentCodeIn, wStatus, wTranType 
			FROM arch.vwSpecialIOUTran AS vit WITH (NOLOCK)
			WHERE vit.wCompNo = @pCompNo 
				AND vit.wCageCodeIn = @pCageCodeIn
				AND vit.wTranType like '%O%'	
				AND vit.wTranType In ('IO','SO','CIO','TSO','CWO') 
				AND vit.wType In ('F','Y','C')	
				And (vit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
		)
		,cteAllIOUTranRtn AS (
			SELECT wCompNo, wCageCodeIn, wRefNo, wType, wCurrCode, sum(wAmount) as wIOURtnAmt
			FROM dbo.eSpecialIOUTran AS eit WITH (NOLOCK)
			WHERE eit.wCompNo = @pCompNo 
				AND eit.wCageCodeIn = @pCageCodeIn
				AND eit.wTranType like '%R%'		
				AND eit.wTranType In ('IR','SR','CIR','TSR','CWR') 
				AND eit.wType In ('F','Y','C')
				And (eit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			Group by wCompNo, wCageCodeIn, wRefNo, wType, wCurrCode
			UNION ALL
			SELECT wCompNo, wCageCodeIn, wRefNo, wType, wCurrCode, sum(wAmount) as wIOURtnAmt
			FROM arch.vwSpecialIOUTran AS vit WITH (NOLOCK)
			WHERE vit.wCompNo = @pCompNo 
				AND vit.wCageCodeIn = @pCageCodeIn
				AND vit.wTranType like '%R%'
				AND vit.wTranType In ('IR','SR','CIR','TSR','CWR') 
				AND vit.wType In ('F','Y','C')
				And (vit.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
			Group by wCompNo, wCageCodeIn, wRefNo, wType, wCurrCode
		)
		INSERT INTO @sCompSpecialIOUAmt (wCompNo, wCageCodeIn, wCurrCode, wTotalSpecialIOU, wTotalCashIOU)
		select 
			i.wCompNo, i.wCageCodeIn, i.wCurrCode, 
			SUM((CASE WHEN i.wType In ('F','Y') THEN isnull(i.wAmount,0)-isnull(ir.wIOURtnAmt,0) ELSE 0 END))/@sBase, 
			SUM((CASE WHEN i.wType In ('C') THEN isnull(i.wAmount,0)-isnull(ir.wIOURtnAmt,0) ELSE 0 END))/@sBase 
		from cteAllIOUTran i
		Left join cteAllIOUTranRtn ir on i.wCompNo=ir.wCompNo and i.wCageCodeIn=ir.wCageCodeIn and i.wRefNo=ir.wRefNo --and i.wCurrCode=ir.wCurrCode
		Left Join mAgent m 
			ON m.wAgentCodeIn = i.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		group by i.wCompNo, i.wCageCodeIn, i.wCurrCode

		--- 存單 Cash Deposite
		;WITH cteAllChipTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCurDateTime, wDate, wShift, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType
			FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCurDateTime, wDate, wShift, wAgentCodeIn, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wStatus, wType, wTranType 
			FROM arch.vwChipTran AS vct WITH (nolock) 
		)
		INSERT INTO @sCashDepositeAmt (wCompNo, wCageCodeIn, wCurrCode, wTotalCashDep)
		SELECT 
			c.wCompNo, c.wCageCodeIn, c.wCurrCode, sum((c.wCashChip+c.wNNChip) * (CASE WHEN c.wTranType='CS' THEN 1 ELSE -1 END))/@sBase
		From cteAllChipTran c with (NOLOCK)
		Left Join mAgent m 
			ON m.wAgentCodeIn = c.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			c.wCompNo=@pCompNo 
			AND c.wCageCodeIn = @pCageCodeIn
			AND c.wType='I' 
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	 
			--And (c.wDate <= dateadd(day, -1, @sSelectDate) or (c.wDate =@sSelectDate And c.wShift<=@sSelectShift))
			And (c.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
		GROUP BY c.wCompNo, c.wCageCodeIn, c.wCurrCode

		--- 客人 Cash Deposite
		INSERT INTO @sCustCashDepositeAmt (wCompNo, wCurrCode, wTotalCustCashDep )
		SELECT 
			mcb.wCompNo, mcb.wCurrCode, SUM(isnull(mcb.wTelBChip,0)) / @sBase
		FROM 
			(Select c.wCompNo, c.wCageCodeIn, c.wCustomerRid, c.wCurrCode, sum(c.wCashChip * (CASE WHEN c.wTranType='CS' THEN 1 ELSE -1 END)) as wTelBChip
				From eCustomerChipTran c
				where c.wCompNo = @pCompNo
					AND c.wCageCodeIn = @pCageCodeIn
					--And (c.wDate <= dateadd(day, -1, @sSelectDate) or (c.wDate = @sSelectDate And c.wShift<= @sSelectShift))
					And (c.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
				Group by c.wCompNo, c.wCageCodeIn, c.wCustomerRid, c.wCurrCode
			) mcb
		INNER JOIN mCustomer mc
			ON mcb.wCustomerRID = mc.RowID
			AND mc.wStatus = 'A'
		LEFT JOIN mAgent m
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
		From 
			(SELECT
					ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wCurrCode, 
						wStoreCashChip=SUM((CASE WHEN wType='B' THEN ct.wCashChip ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
						wCapitalAmt=0,
						wFreezeAmt=0,
						wYellowAmt=0,
						wForeignCapitalAmt=0,
						wMthInterestAmt=0,
						wGroupMarkerAmt=0
				FROM
					eChipTran ct WITH (NOLOCK)
				Where 
					ct.wCompNo=@pCompNo
					AND ct.wCageCodeIn = @pCageCodeIn
					AND ct.wType='B'	-- wStoreCashChip
					--And (ct.wDate <= dateadd(day, -1, @sSelectDate) or (ct.wDate = @sSelectDate And ct.wShift<= @sSelectShift))
					And (ct.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
				Group by ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, wCurrCode
				
				UNION ALL
				
				SELECT
					ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, ct.wCurrCode, 
						wStoreCashChip=0,
						wCapitalAmt=SUM((CASE WHEN wType='S' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
						wFreezeAmt=SUM((CASE WHEN wType='F' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
						wYellowAmt=SUM((CASE WHEN wType='Y' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
						wForeignCapitalAmt=0,
						wMthInterestAmt=SUM((CASE WHEN wType='M' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)),
						wGroupMarkerAmt=SUM((CASE WHEN wType='G' THEN ct.wAmount ELSE 0 END) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END))
				FROM
					eCapitalTran ct WITH (NOLOCK)
				Where ct.wCompno=21 And wType In ('S', 'F', 'Y', 'M', 'G')	-- wCapitalAmt, wFreezeAmt, wYellowAmt, wMthInterestAmt, wGroupMarkerAmt
					--And (ct.wDate <= dateadd(day, -1, @sSelectDate) or (ct.wDate = @sSelectDate And ct.wShift<= @sSelectShift))
					And (ct.wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
				Group by ct.wCompNo, ct.wCageCodeIn, ct.wAgentCodeIn, wCurrCode
			) ab		
		Left Join mAgent m 
			ON m.wAgentCodeIn = ab.wAgentCodeIn
		Left Join @sLineGrpLst g 
			ON g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		Where 
			ab.wCompNo=@pCompNo
			AND ab.wCageCodeIn = @pCageCodeIn
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		GROUP BY ab.wCompNo, ab.wCageCodeIn, ab.wCurrCode


		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

		--- Rolling
		;With cteAllRollTran AS
		(
			Select RowID, wTranNo, wShowType, wChipCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wShowType, wChipCode  from dbo.eRollTran WITH (nolock)
		), cteAllRollTranDtl AS
		(
			Select RowID, wAgentCodeIn, wRollDateTime as wCurDateTime, wDate, wShift, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wRollDateTime as wCurDateTime, wDate, wShift, wTranNo, wCompNo, wCageCodeIn, wRolling, wPeriodCodeIn, wCurrCode from dbo.eRollTranDtl WITH (nolock)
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
		Left Join mAgent m 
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
			--And (rd.wDate <= dateadd(day, -1, @sSelectDate) or (rd.wDate =@sSelectDate And rd.wShift<=@sSelectShift))			
			And (rd .wCurDateTime between @pSelectStartDateTime And @pSelectEndDateTime)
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
		FROM dbo.mCompany mc
		INNER JOIN dbo.mCage mca
			ON mc.wCompNo = mca.wCompNo
		INNER JOIN @sCurrList scl
			ON scl.wCompNo = mc.wCompNo
		LEFT JOIN @sCompIOUAmt scia
			ON scia.wCurrCode = scl.wCurrCode
			AND scia.wCompNo = scl.wCompNo
		LEFT JOIN @sCompSpecialIOUAmt scsia
			ON scsia.wCurrCode = scl.wCurrCode
			AND scsia.wCompNo = scl.wCompNo
		LEFT JOIN @sCashDepositeAmt scda
			ON scda.wCurrCode = scl.wCurrCode
			AND scda.wCompNo = scl.wCompNo
		LEFT JOIN @sCustCashDepositeAmt sccda
			ON sccda.wCurrCode = scl.wCurrCode
			AND sccda.wCompNo = scl.wCompNo
		LEFT JOIN @sAgentBal sab
			ON sab.wCurrCode = scl.wCurrCode
			AND sab.wCompNo = scl.wCompNo
		LEFT JOIN @sCompRollingAmt scra
			ON scra.wCurrCode = scl.wCurrCode
			AND scra.wCompNo = scl.wCompNo
		WHERE 
			mc.wCompNo = @sCompNo
			AND mca.wCageCodeIn = @sCageCodeIn

	END
	/*
	ELSE BEGIN
		-- B櫃總貸款
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wAgentCodeIn, wType, wCheckOutDateTime, wStatus, wTranType 
			FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wAmountHKD, wAgentCodeIn, wType, wCheckOutDateTime, wStatus, wTranType 
			FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO @sCompIOUAmt_B (wCompNo,wCageCodeIn, wCurrCode, wTotalIOU_B)
		SELECT
			iou.wCompNo, iou.wCageCodeIn, iou.wCurrCode, ISNULL(SUM(ISNULL(wAmountHKD, 0)) / @sBase, 0)
		FROM cteAllSpecialIOUTran iou
		Left Join mAgent m 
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
			FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wAmount, wTranType, wType, wCurrCode  
			FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		INSERT INTO @sCompCardDep_B (wCompNo,wCageCodeIn, wCurrCode, wTotalCardDep_B)
		SELECT
			ct.wCompNo,ct.wCageCodeIn, ct.wCurrCode, SUM(ROUND(ISNULL(wAmount, 0), 2)) /@sBase
		FROM 
			cteAllCapitalTran ct
			Left Join mAgent m on m.wAgentCodeIn = ct.wAgentCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp IN (m.wLineGrp,m.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
		WHERE
			ct.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sExcludeAgentCodeIn where ct.wCompNo=#sExcludeAgentCodeIn.wCompNo)
			AND ct.wType = 'O'
			AND	ct.wCompNo = @pCompNo
			AND ct.wCageCodeIn = @pCageCodeIn
			AND ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			AND wTranType = 'CS'
		group by 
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
		FROM dbo.mCompany mc
		INNER JOIN dbo.mCage mca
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
	*/


select '@sCompIOUAmt', * from @sCompIOUAmt
select '@sCompSpecialIOUAmt', * from @sCompSpecialIOUAmt
select '@sCashDepositeAmt', * from @sCashDepositeAmt
select '@sCustCashDepositeAmt', * from @sCustCashDepositeAmt
select '@sAgentBal', * from @sAgentBal

	IF OBJECT_ID('tempdb..#sExcludeAgentCodeIn') IS NOT NULL
		DROP TABLE #sExcludeAgentCodeIn

END





GO
