SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCounterBalV2]
(
	/*
	
		exec spqCounterBalV2 'GET', 10, '1000000001', '2013/12/20', '2', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','','B', ''
		exec spqCounterBalV2 'GET', 30, '1000000001', '2013/12/20', '2', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','','', ''
		exec spqCounterBalV2 'GET', 31, '3100000001', '2014/10/28', '1', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','AUD','', 'AUD'			
		exec spqCounterBalV2 'GET', 30, '1000000001', '2014/10/28', '3', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','HKD','', 'HKD'
		exec spqCounterBalV2 'GET', 10, '1000000001', '2014/10/28', '3', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'ZA','HKD','', 'HKD'

		exec [spq].[GetCounterBalV2]  'GET', 10, '1000000001', '2013/12/20', '2', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','HKD','', 'HKD'
	*/
	@pType 		NVARCHAR(3),
	@pCompNo	INT,
	@pCageCodeIn varchar(14),
	@pDate		DATETIME,
	@pShift		VARCHAR(1),
	@pCounter	VARCHAR(2),
	@pTranNo	VARCHAR(14),
	@pNNChip_Cur		NUMERIC (20,5), --本更餘泥碼
	@pNNChip_Safes		NUMERIC (20,5), --夾萬泥碼
	@pCChip_Cur			NUMERIC (20,5), --現金籌碼
	@pCChip_Safes		NUMERIC (20,5), --夾萬現金碼
	@pCompCapital		NUMERIC (20,5), --櫃面銀頭
	@pCompCapital_Lend	NUMERIC (20,5), --對外借入銀頭
	@pStoreChip_Lend	NUMERIC (20,5), --對外借入存碼
	@pCash				NUMERIC (20,5), --現金
	@pCheque			NUMERIC (20,5), --支票
	@pIOU				NUMERIC (20,5),
	@pLineGrp			NVARCHAR(10),
	@pCurrCode			VARCHAR(3),
	@pShowType			VARCHAR(3)='',	-- ''=正常, B=B數
	@pChipCode			VARCHAR(10)
	
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL  Read Uncommitted

	-----------------------
	DECLARE @sCompCapital		NUMERIC (20,5) = 0 --櫃面銀頭
	DECLARE @sCompCapital_Lend	NUMERIC (20,5) = 0 --對外借入銀頭
	DECLARE @sNNChip_Cur		NUMERIC (20,5) = 0 --本更餘泥碼
	DECLARE @sNNChip_Safes		NUMERIC (20,5) = 0 --夾萬泥碼
	DECLARE @sNNChip_BF			NUMERIC (20,5) = 0 --上更餘數
	DECLARE @sNNChipMth_BF		NUMERIC (20,5) = 0 --上月餘泥碼
	DECLARE @sNNChip_Buy		NUMERIC (20,5) = 0 --本日買泥碼
	DECLARE @sCChip_Cur			NUMERIC (20,5) = 0 --現金籌碼
	DECLARE @sCChip_BF			NUMERIC (20,5) = 0 --上更餘數
	DECLARE @sCChip_Safes		NUMERIC (20,5) = 0 --夾萬現金碼
	DECLARE @sCash				NUMERIC (20,5) = 0 --現金
	DECLARE @sCheque			NUMERIC (20,5) = 0 --支票
	DECLARE @sRolling_Cur		NUMERIC (20,5) = 0
	DECLARE @sIOU				NUMERIC (20,5) = 0 --本廳MARKER
	DECLARE @sStoreChip_CC		NUMERIC (20,5) = 0
	DECLARE @sStoreChip_NN		NUMERIC (20,5) = 0
	DECLARE @sStoreChip_Lend	NUMERIC (20,5) = 0 --對外借入存碼
	DECLARE @sRollingBalAmt		NUMERIC (20,5) = 0 --轉碼比對
	DECLARE @sCounterBalAmt		NUMERIC (22,5) = 0 --銀頭比對
	DECLARE @sCounterBalNoIOU		NUMERIC (20,5) = 0 --銀頭結算(包括借入)
	DECLARE @sCanUsedCompCapital	NUMERIC (20,5) = 0 --可動用銀頭(不包括借入)
	DECLARE @sMthBuyChipTot		NUMERIC (20,5) = 0 --本月買碼數
	DECLARE @sMthRollingTot		NUMERIC (20,5) = 0 --本月轉碼數
	DECLARE @sRollingShift		NUMERIC (20,5) = 0 --本更轉碼數
	DECLARE @sRollingDaily		NUMERIC (20,5) = 0 --本日轉碼數
	DECLARE @sCount				INT
	DECLARE @sRowID				BIGINT
	DECLARE @sTranNoRowID		BIGINT
	DECLARE @sTranNo			VARCHAR(14)
	DECLARE @sStartDate			DATE
	DECLARE @sEndDate			DATE	
	DECLARE @sIsCounterExcludeLineGrp	INT
	DECLARE @sLineGrp			NVARCHAR(10)
	DECLARE @sSyncQ_Filter		NVARCHAR(MAX)
	DECLARE @sSyncQ_LastUpdDt	DATETIME2(7)
	DECLARE @sLineGrpCount		INT
	DECLARE @sPrvTranNo			VARCHAR(14)
	DECLARE @sPrvShift			VARCHAR(1)
	DECLARE @sPrvDate			DATE
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	DECLARE @sPeriodCodeIn		VARCHAR(14)
	Declare @sYearMth varchar(6)
	Declare @sCurrCode			VARCHAR(3)
	DECLARE @sFxRate			NUMERIC(12,6)

	/*
	--for edmx
	SELECT 
	ISNULL(CONVERT(NVARCHAR(20),@sRowID),0)		AS RowID,
	ISNULL(@sCompCapital,0) / 10000		AS rCompCapital,
	ISNULL(@sCompCapital_Lend,0)/ 10000	AS rCompCapital_Lend,
	ISNULL(@sNNChip_Cur,0) / 10000	AS rNNChip_Cur,
	ISNULL(@sNNChip_Safes,0)		AS rNNChip_Safes,
	ISNULL(@sNNChip_BF ,0)/10000	AS rNNChip_BF,
	ISNULL(@sNNChip_Buy,0)			AS rNNChip_Buy,
	ISNULL(@sCChip_Cur,0)/ 10000	AS rCChip_Cur,
	ISNULL(@sCChip_Safes,0)			AS rCChip_Safes,
	ISNULL(@sCash,0)/ 10000 		AS rCash,
	ISNULL(@sCheque,0) / 10000		AS rCheque,
	ISNULL(@sRolling_Cur,0)			AS rRolling_Cur,
	ISNULL(@sIOU,0)					AS rIOU,
	ISNULL(@sStoreChip_CC,0)		AS rStoreChip_CC,
	ISNULL(@sStoreChip_NN,0)		AS rStoreChip_NN,
	ISNULL(@sStoreChip_Lend,0) / 10000		AS rStoreChip_Lend,
	ISNULL(@sRollingBalAmt,0)		AS rRollingBalAmt,
	ISNULL(@sCounterBalAmt,0)		AS rCounterBalAmt,
	ISNULL(@sCounterBalNoIOU,0)		AS rCounterBalNoIOU,
	ISNULL(@sCanUsedCompCapital,0)	AS rCanUsedCompCapital,
	ISNULL(@sMthBuyChipTot,0)		AS rMthBuyChipTot,
	ISNULL(@sMthRollingTot,0)		AS rMthRollingTot,
	ISNULL(@sRollingShift,0)		AS rRollingShift,
	@sLineGrp						AS rLineGrp,
	@sTranNo 						AS rTranNo,
	ISNULL(@sRollingDaily,0)		AS rRollingDaily,
	ISNULL(@sNNChipMth_BF/10000,0)		AS rNNChipMth_BF,
	@pChipCode						AS rChipCode

	return
	--*/

	SET @pDate = convert(date , @pDate)	-- fix bug sometime the parameter of pdate include time
	Select @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
	IF @sPeriodCodeIn is null Or @sPeriodCodeIn = '' begin
		GOTO ExitGet
	end
	
	SELECT @sCurrCode = wCurrCode FROM mCompany WHERE wCompNo = @pCompNo

	-- Update CurrCode
	IF @pCurrCode != ''
	BEGIN
		SET @sCurrCode = @pCurrCode
	END

	--SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)

	
	--Create table #vwIOUTran
	--(
	--	wTranType		NVARCHAR(5),
	--	wCageCodeIn		NVARCHAR(10),	
	--	wCompNo			INT,
	--	wLineGrp		NVARCHAR(10),
	--	wDate			DATETIME,
	--	wShift			NVARCHAR(1),
	--	wAgentCodeIn	NVARCHAR(20),
	--	wAmount			NUMERIC(18,4)
	--)

	--INSERT INTO #vwIOUTran(wTranType,wCageCodeIn,wCompNo,wLineGrp,wDate,wShift,wAgentCodeIn,wAmount)
	--SELECT wTranType,wCageCodeIn,wCompNo,wLineGrp,wDate,wShift,wAgentCodeIn,wAmount
	--FROM vwIOUTran WHERE (@sLineGrp='' OR wLineGrp=@sLineGrp) AND wCompNo=@pCompNo AND wCageCodeIn =@pCageCodeIn 

	--IF RTRIM(@pLineGrp) <> ''
	--BEGIN
	--	SET @sLineGrpCount = (SELECT COUNT(*) FROM mCompanyLineGrp g WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo
	--							AND g.wCounterExcludeLineGrp LIKE '%' + @pLineGrp +'%'
	--							AND (g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth)))							
	--END
	--ELSE
	--BEGIN
	--	SET @sLineGrpCount = 0
	--END

	--IF @sLineGrpCount > 0	
	IF RTRIM(@pLineGrp) <> ''
	BEGIN
		SET @sIsCounterExcludeLineGrp = 1
		SET @sLineGrp = @pLineGrp 
	END
	ELSE
	BEGIN
		SET @sIsCounterExcludeLineGrp = 0
		SET @sLineGrp = ''
	END

	CREATE TABLE #tmpRollSum (
		RowID			INT identity(1,1) not null,
		wDate			DATETIME,
		wShift			VARCHAR(1),
		wRolling		NUMERIC (20,5)
	)
	
	--CREATE TABLE #TmpRollTranDtl (
	--	RowID			BIGINT,
	--	rRolling		NUMERIC(18,4),
	--	rDate			DATETIME,
	--	rShift			NVARCHAR(1),
	--	rCageCodeIn		NVARCHAR(20),
	--	rCompNo			INT,
	--	rAgentCodeIn	NVARCHAR(20)
	--)

	CREATE TABLE #TmpAgentLineGrp(
		rAgentCodeIn	VARCHAR(14)
	)
	
	SELECT @sStartDate= wStartDate,@sEndDate = wEndDate FROM mSettlePeriod 
	WHERE wCompNo=@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
	
	SET @sCounterExcludeLineGrp = ''
    SELECT 
    	@sCounterExcludeLineGrp = wCounterExcludeLineGrp 
    FROM 
    	mCompanyLineGrp g 
    WHERE 
    	g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn
    AND
		 (g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))
	
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpAgentLineGrp(rAgentCodeIn)
			SELECT wAgentCodeIn 
				FROM mAgent ag
				INNER JOIN (SELECT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
				--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) or 
				--		wViewGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))	
	END
	
	--INSERT INTO #TmpRollTranDtl(RowID,rRolling,rDate,rShift,rCageCodeIn,rCompNo,rAgentCodeIn)
	--SELECT RowID,wRolling,wDate,wShift,wCageCodeIn,wCompNo,wAgentCodeIn FROM vwRollTranDtl
	--WHERE wDate BETWEEN @sStartDate AND @sEndDate AND wCageCodeIn = @pCageCodeIn  AND wCompNo=@pCompNo
	
--銀頭結算(包括借入) = 櫃面銀頭- 對外借入銀頭
--可動用銀頭(不包括借入) = 櫃面銀頭 - 銀頭結算(包括借入)
--txtCompCapital	- txtCompCapital_Lend = txtCounterBalNoIOU
--txtCompCapital	- txtCounterBalNoIOU = txtCanUsedCompCapital
	
	--@sCounterBalAmt = (@sCChip_BF + @sNNChip_BF + @sNNChip_Buy) - ( @sNNChip_Cur + @sNNChip_Safes)
	
--過碼比對
	--   (上更餘數 + 本更買泥碼  - 本更轉碼)   - ( 本更餘泥碼 + 夾萬泥碼)

--銀頭比對
	--  (本更餘泥碼 + 夾萬泥碼 + 現金籌碼 + iou借貨 + 夾萬現碼 + 現金) - (公司銀頭 +  借用存碼 )
	--	(@sCSum + @sCStore + @sNSum + @sIOU + @sShareIOU + @sNStore + @sNExchange) - (@sOpenBal + @sAddIn)
--可運作銀頭
	-- @sOperaOpenBal = (@sOpenBal + @sAddIn) - @sShareIOU
--轉碼總數
	--@sRollGTotal = @sRollLastDate + @sRollShift1 + @sRollShift2 + @sRollShift3
--總買碼額
	--@sRollTotalBuy = @sRollGTotal + @sCSum
 --本月買碼
	--@sMthRollTotalBuy = @sRollTotalBuy - @sPrvMthRollCSum
	
	IF @pShift = '1'
	BEGIN
		SET @sPrvShift = '3'
		SET @sPrvDate = DATEADD(d,-1,@pDate)
	END
	ELSE IF @pShift = '2'
	BEGIN
		SET @sPrvShift = '1'
		SET @sPrvDate = @pDate 
	END
	ELSE IF @pShift = '3'
	BEGIN
		SET @sPrvShift = '2'
		SET @sPrvDate = @pDate 
	END
	
	;WITH cteAllCounterBal AS (
		SELECT RowID, wCompNo, wCageCodeIn, wLineGrp, wCurrCode, wShowType, wNNChip_Cur, wCChip_Cur, wCompCapital, wCompCapital_Lend, wStoreChip_Lend, wCash, wCheque,
		wShift, wDate, wTranNo, wIOU, wChipCode
		FROM dbo.eCounterBal AS ecb WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wLineGrp, wCurrCode, wShowType, wNNChip_Cur, wCChip_Cur, wCompCapital, wCompCapital_Lend, wStoreChip_Lend, wCash, wCheque,
		wShift, wDate, wTranNo, wIOU, wChipCode
		FROM arch.vwCounterBal AS vcb WITH (nolock)
	)
	SELECT * INTO #sAllCounterBal
	FROM cteAllCounterBal WITH (nolock)
	WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
	AND (wChipCode = @pChipCode OR @pChipCode = '') 
	AND isnull(wShowType,'')= @pShowType

	IF @pType = 'GET'
	BEGIN
		SELECT @sCount = COUNT(*) FROM #sAllCounterBal 
						WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp 
								--AND (wCurrCode = @sCurrCode OR @pCurrCode = '') 
								--AND (ISNULL(wChipCode, wCurrCode) = @pChipCode OR @pCurrCode = '') 
								AND (wChipCode = @pChipCode OR @pChipCode = '') 
								AND isnull(wShowType,'')= @pShowType
		IF @sCount = 0 BEGIN
			SELECT @sCount = COUNT(*) FROM #sAllCounterBal 
							WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn AND wLineGrp=@sLineGrp 
									--AND (wCurrCode = @sCurrCode OR @pCurrCode = '') 
									--AND (ISNULL(wChipCode, wCurrCode) = @pChipCode OR @pCurrCode = '') 
									AND (wChipCode = @pChipCode OR @pChipCode = '') 
									AND isnull(wShowType,'')= @pShowType

			IF @sCount = 0 BEGIN
				--Get 上一間
				SET @pType = 'ADD'
				SET @sNNChip_Cur		= 0
				SET @sCChip_Cur			= 0
				SET @sCompCapital		= 0
				SET @sCompCapital_Lend	= 0
				SET @sStoreChip_Lend	= 0
				SET @sCash				= 0
				SET @sCheque			= 0
				SET @sIOU				= 0
			END
			ELSE
			BEGIN
				SET @pType = 'ADD'

				SELECT @sCount = COUNT(*) FROM #sAllCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						--AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCurrCode = @sCurrCode OR @pCurrCode = '') AND isnull(wShowType,'')=@pShowType)	
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wChipCode = @pChipCode OR @pChipCode = '') AND isnull(wShowType,'')=@pShowType
				
				IF @sCount > 0
				BEGIN
					SELECT @sPrvTranNo = wTranNo FROM #sAllCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						--AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCurrCode = @sCurrCode OR @pCurrCode = '') AND isnull(wShowType,'')=@pShowType)
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wChipCode = @pChipCode OR @pChipCode = '') AND isnull(wShowType,'')=@pShowType
					
					SELECT 
						@sNNChip_Cur = wNNChip_Cur,
						@sCChip_Cur = wCChip_Cur,
						@sCompCapital=wCompCapital,
						@sCompCapital_Lend =wCompCapital_Lend,
						@sStoreChip_Lend =wStoreChip_Lend,
						@sCash=wCash,
						@sCheque =wCheque ,
						@sNNChip_BF = wNNChip_Cur,
						@sCChip_BF = wCChip_Cur FROM #sAllCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						--AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCurrCode = @sCurrCode OR @pCurrCode = '') AND isnull(wShowType,'')=@pShowType
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wChipCode = @pChipCode OR @pChipCode = '') AND isnull(wShowType,'')=@pShowType
						
				END
			END
		END	
		ELSE
		BEGIN	
			SET @sTranNo = (SELECT wTranNo FROM #sAllCounterBal WHERE  wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
							--AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp AND (wCurrCode = @sCurrCode OR @pCurrCode = '') AND isnull(wShowType,'')=@pShowType)
							AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp AND (wChipCode = @pChipCode OR @pChipCode = '') AND isnull(wShowType,'')=@pShowType)

			SELECT 
				@sNNChip_Cur		= wNNchip_Cur,
				@sCChip_Cur			= wCChip_Cur,
				@sCompCapital		= wCompCapital,
				@sCompCapital_Lend	= wCompCapital_Lend,
				@sStoreChip_Lend	= wStoreChip_Lend,
				@sCash				= wCash,
				@sCheque			= wCheque,
				@sIOU				= wIOU 
			 FROM #sAllCounterBal WHERE wTranNo=@sTranNo AND wCompNo=@pCompNo AND wCageCodeIn = @pCageCodeIn AND wLineGrp=@sLineGrp  
			 AND (wChipCode = @pChipCode OR @pChipCode = '')  --AND (wCurrCode = @sCurrCode OR @pCurrCode = '')
									AND isnull(wShowType,'')=@pShowType

			SELECT @sNNChip_BF = wNNChip_Cur,@sCChip_BF = wCChip_Cur 
			FROM #sAllCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
			AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp 
			AND (wChipCode = @pChipCode OR @pChipCode ='') --AND (wCurrCode = @sCurrCode OR @pCurrCode = '') 
			AND isnull(wShowType,'')=@pShowType
		END
	END
	ELSE IF @pType = 'UPD'
	BEGIN
		SET @sTranNo			= @pTranNo 
		SET @sNNChip_Cur		= @pNNChip_Cur
		SET @sCChip_Cur			= @pCChip_Cur
		SET @sCompCapital		= @pCompCapital
		SET @sCompCapital_Lend	= @pCompCapital_Lend
		SET @sStoreChip_Lend	= @pStoreChip_Lend
		SET @sCash				= @pCash
		SET @sCheque			= @pCheque
		SET @sIOU				= @pIOU
		SELECT @sNNChip_BF = wNNChip_Cur,@sCChip_BF = wCChip_Cur 
		FROM #sAllCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
		AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp
		AND wChipCode = @pChipCode OR @pChipCode ='' --AND (wCurrCode = @sCurrCode OR @pCurrCode = '')
		AND isnull(wShowType,'')=@pShowType
	END

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@sStartDate)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sStartDate ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 
							
	-- All Roll Tran Data
	;With cteAllRollTranDtl AS
	(
		Select RowID, wDate, wShift, wTranNo, wRolling, wCompNo, wCageCodeIn from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wDate, wShift, wTranNo, wRolling, wCompNo, wCageCodeIn from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	Where ((rtd.wDate >= @sStartDate and rtd.wDate < @pDate) 
	OR	 (rtd.wDate = @pDate and rtd.wShift <= @pShift) )

	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wChipCode, wShowType, wCompNo, wCageCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wChipCode, wShowType, wCompNo, wCageCodeIn from dbo.eRollTran WITH (nolock)
	)
	Select Distinct rt.* Into #sAllRollTran
	From cteAllRollTran rt WITH (NOLOCK)
	INNER JOIN #sAllRollTranDtl rtd ON rtd.wTranNo = rt.wTranNo


	IF @sIsCounterExcludeLineGrp > 0
	BEGIN
		IF @pShowType=''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM #sAllRollTranDtl rd WITH (NOLOCK) 
					inner join #sAllRollTran rt WITH (NOLOCK) on rd.wTranNo = rt.wTranNo 
					inner join mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo 
					AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rd.wCompNo = @pCompNo 
				and		rd.wCageCodeIn = @pCageCodeIn
				and		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				--AND		(rd.wCurrCode = @sCurrCode OR @pCurrCode = '')
				
				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
				AND	ISNULL(rt.wShowType,'') = ''
				--AND	(ISNULL(rt.wShowType,'') = ''
				--		OR  (ISNULL(rt.wShowType,'') = 'BX' AND mc.wSecretPlayGrpChip = @pChipCode))
				AND (rt.wChipCode = @pChipCode OR @pChipCode = '')				
				group by rd.wDate, rd.wShift 
		END
		ELSE
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM #sAllRollTranDtl rd WITH (NOLOCK) 
					inner join #sAllRollTran rt WITH (NOLOCK) on rd.wTranNo = rt.wTranNo 
					inner join mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rd.wCompNo = @pCompNo
				and		rd.wCageCodeIn = @pCageCodeIn
				and		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				--AND		(rd.wCurrCode = @sCurrCode OR @pCurrCode = '')

				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
				AND ( rt.wChipCode = @pChipCode OR @pChipCode = '')
				AND	(isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'')='BX')) 
				group by rd.wDate, rd.wShift 
		END		
		--本更轉碼 
		SET @sRollingShift = ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)
		
		--本日轉碼 
		SET @sRollingDaily=  ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate ),0)
		
		--本月轉碼 
		SET @sMthRollingTot= ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd ),0)
						
		IF @pType = 'ADD' and @pShowType=''
		BEGIN
			--- IOU
			--SET @sIOU = ISNULL((
			--	SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
			--		FROM eIOUTran iou WITH (NOLOCK) inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
			--		WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR'))
			--		And (wDate<@pDate Or 
			--			(wDate=@pDate And wShift<=@pShift))
			--		And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
			--		AND iou.wCompNo=@pCompNo 
			--		AND iou.wCageCodeIn =@pCageCodeIn 
			--		AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '')
			--	) ,0)

			WITH cteAllIOUTran AS (
				SELECT RowID, wTranType, wAmount, wAgentCodeIn, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode  
				FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wTranType, wAmount, wAgentCodeIn, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode  
				FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		     )
			SELECT @sIOU = ISNULL(ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','PO') THEN 1 ELSE -1 END) * wAmount),0) / 10000, 0)
					FROM cteAllIOUTran iou inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
					WHERE (wTranType in ('SO', 'SR', 'IO','PO','IR', 'CIO', 'CIR','PR'))
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
					AND iou.wCompNo=@pCompNo 
					AND iou.wCageCodeIn =@pCageCodeIn 
					AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '') 				
			--- 現金借貸
			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wTranType, wAmountHKD, wAgentCodeIn, wType, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode 
				FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wTranType, wAmountHKD, wAgentCodeIn, wType, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode 
				FROM arch.vwSpecialIOUTran AS vsit
			)
			SELECT @sIOU = @sIOU + ISNULL((
				SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','TSO','CWO') THEN 1 ELSE -1 END) * wAmountHKD),0) / 10000
					FROM cteAllSpecialIOUTran iou WITH (NOLOCK) inner join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
					WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR', 'TSO', 'TSR', 'CWO', 'CWR'))
					And iou.wType ='C'
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
					AND iou.wCompNo=@pCompNo 
					AND iou.wCageCodeIn =@pCageCodeIn
					AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '') 
				) ,0)
		END
	END
	ELSE
	BEGIN
		IF @pShowType =''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM #sAllRollTranDtl rd WITH (NOLOCK) 
					inner join #sAllRollTran rt WITH (NOLOCK) on rd.wTranNo = rt.wTranNo 
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo 
					AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				and		rt.wCageCodeIn = @pCageCodeIn
				AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				--AND		(rd.wCurrCode = @sCurrCode OR @pCurrCode = '') 

				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
				AND	ISNULL(rt.wShowType,'') = ''
					--OR  (ISNULL(rt.wShowType,'') = 'BX' AND mc.wSecretPlayGrpChip = @pChipCode)
				AND (rt.wChipCode = @pChipCode OR @pChipCode = '')
					
				group by rd.wDate, rd.wShift 
		END
		ELSE
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM #sAllRollTranDtl rd WITH (NOLOCK) 
					inner join #sAllRollTran rt WITH (NOLOCK) on rd.wTranNo = rt.wTranNo
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				and     rt.wCageCodeIn = @pCageCodeIn
				AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				--AND		(rd.wCurrCode = @sCurrCode OR @pCurrCode = '') 
				
				--AND ((CASE WHEN cm.wCompNo is null THEN rt.wCurrCode ELSE cm.wMapCurrCode END) = @pCurrCode OR @pCurrCode = '')
				AND (rt.wChipCode = @pChipCode OR @pChipCode = '')
				AND	(isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'')='BX')) 
				group by rd.wDate, rd.wShift 
		END
		--本更轉碼 
		SET @sRollingShift = ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)
		
		--本日轉碼 
		SET @sRollingDaily=  ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate ),0)
		
		--本月轉碼 
		SET @sMthRollingTot= ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd ),0)

		----本更轉碼 
		--SET @sRollingShift = ISNULL((		
		--SELECT SUM(rRolling)/10000 FROM #TmpRollTranDtl WHERE 
		--			rDate=@pDate AND rShift=@pShift AND rCompNo=@pCompNo AND rCageCodeIn = @pCageCodeIn 
		--			AND rAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b) ),0)
		----本日轉碼 
		--SET @sRollingDaily = ISNULL((SELECT SUM(rRolling)/10000 FROM #TmpRollTranDtl WHERE rDate=@pDate AND rCompNo=@pCompNo AND rCageCodeIn = @pCageCodeIn 
		--						AND rAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b) ),0)
		----本月轉碼 
		--SET @sMthRollingTot = ISNULL((SELECT SUM(rRolling)/10000 FROM #TmpRollTranDtl WHERE rDate BETWEEN @sStartDate AND @pDate AND rCompNo=@pCompNo AND rCageCodeIn = @pCageCodeIn
		--						AND (RowID NOT IN (SELECT b.RowID FROM #TmpRollTranDtl b WHERE rDate=@pDate AND rShift > @pShift)) 
		--						AND rAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b) ),0)
		
		IF @pType = 'ADD' and @pShowType=''
		BEGIN
			--- IOU + 現金借貸
			--SET @sIOU = ISNULL((
			--	SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
			--		FROM eIOUTran iou WITH (NOLOCK) inner join mAgent ag WITH (NOLOCK) on iou.wAgentCodeIn = ag.wAgentCodeIn 
			--		WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR'))
			--		And (wDate<@pDate Or 
			--			(wDate=@pDate And wShift<=@pShift))
			--		And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp OR ag.wViewGrp=@sLineGrp) AND iou.wCompNo=@pCompNo AND iou.wCageCodeIn =@pCageCodeIn 
			--		AND iou.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
			--		AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '')
			--	) ,0)
			WITH cteAllIOUTran AS (
				SELECT RowID, wTranType, wAmount, wAgentCodeIn, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode FROM dbo.eIOUTran AS eit WITH (NOLOCK)
				UNION ALL
				SELECT RowID, wTranType, wAmount, wAgentCodeIn, wDate, wShift, wCompNo, wCageCodeIn, wCurrCode FROM arch.vwIOUTran AS vit WITH (NOLOCK)
		     )
			SELECT @sIOU = ISNULL(ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','PO') THEN 1 ELSE -1 END) * wAmount),0) / 10000, 0)
					FROM cteAllIOUTran iou inner join mAgent ag WITH (NOLOCK) on iou.wAgentCodeIn = ag.wAgentCodeIn 
					WHERE (wTranType in ('SO', 'SR', 'IO', 'PO','IR', 'CIO', 'CIR','PR'))
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp OR ag.wViewGrp=@sLineGrp) AND iou.wCompNo=@pCompNo AND iou.wCageCodeIn =@pCageCodeIn 
					AND iou.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
					AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '') 
			--- 現金借貸
			--SET @sIOU = @sIOU + ISNULL((
			--	SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','TSO','CWO') THEN 1 ELSE -1 END) * wAmountHKD),0) / 10000
			--		FROM eSpecialIOUTran iou WITH (NOLOCK) inner join mAgent ag WITH (NOLOCK) on iou.wAgentCodeIn = ag.wAgentCodeIn 
			--		WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR', 'TSO', 'TSR', 'CWO', 'CWR'))
			--		And iou.wType ='C'
			--		And (wDate<@pDate Or 
			--			(wDate=@pDate And wShift<=@pShift))
			--		And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp OR ag.wViewGrp=@sLineGrp) AND iou.wCompNo=@pCompNo AND iou.wCageCodeIn =@pCageCodeIn 
			--		AND iou.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
			--		AND	(iou.wCurrCode = @sCurrCode OR @pCurrCode = '')
			--	) ,0)
		END

	END
	
	SET @sNNChipMth_BF  = (SELECT wNNChip_Cur FROM #sAllCounterBal WITH (NOLOCK)
					WHERE wDate = DATEADD(DAY,-1,@sStartDate) AND wCompNo=@pCompNo And wCageCodeIn = @pCageCodeIn AND wLineGrp=@pLineGrp AND wShift=3 
					AND (wChipCode = @pChipCode OR @pChipCode = '') --AND (wCurrCode = @sCurrCode OR @pCurrCode = '') 
					AND isnull(wShowType,'')=@pShowType)
	
	IF @pType = 'ADD'
	BEGIN
		SET @sNNChip_Buy = 0
	END
	ELSE
	BEGIN
		;With cteAllCounterBalDtl AS (
			SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wChipCode FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
			UNION ALL
			SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wChipCode FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
		)
		Select @sNNChip_Buy = ISNULL((SELECT SUM(wAmount)/10000 FROM cteAllCounterBalDtl WITH (NOLOCK) WHERE wItemCode = 'BUYCHIP' AND wTranNo = @sTranNo
		AND wCompNo=@pCompNo AND wCageCodeIn =@pCageCodeIn 
		AND (wChipCode = @pChipCode OR @pChipCode = '') --AND (wCurrCode = @sCurrCode OR @pCurrCode = '')
		),0)
	END
	

	----銀頭比對
	--SET @sCounterBalAmt = 	( @sNNChip_Cur +  ISNULL(@sNNChip_Safes,0) + @sCChip_Cur + @sIOU +  @sCChip_Safes + @sCash) - 
	--						(@sCompCapital_Lend + @sCompCapital + @sStoreChip_Lend)
	
	----轉碼比對
	--SET @sRollingBalAmt = (ISNULL(@sCChip_BF,0) + ISNULL(@sNNChip_BF,0) + ISNULL(@sNNChip_Buy,0) - ISNULL(@sRollingShift,0)) - ( ISNULL(@sNNChip_Cur,0) + ISNULL(@sNNChip_Safes,0))
	--銀頭比對
	--select  @sNNChip_Cur ,@sCChip_Cur ,@sIOU * 10000 ,@sCash
	SET @sCounterBalAmt = 	CONVERT(NUMERIC (22,5),(( 
							CAST(@sNNChip_Cur/10000 AS NUMERIC(20,5)) + 
							CAST(@sCChip_Cur/10000 AS NUMERIC(20,5)) + 
							CAST(@sIOU  AS NUMERIC(20,5)) + 
							CAST(@sCash/10000 AS NUMERIC(20,5))) - 
							(
							CAST(@sCompCapital_Lend/10000 AS NUMERIC(20,5)) + 
							CAST(@sCompCapital/10000 AS NUMERIC(20,5)) + 
							CAST(@sStoreChip_Lend/10000 AS NUMERIC(20,5)))) )
	
	--select @sNNChip_Cur ,@sCChip_Cur ,(@sIOU * 10000) , @sCash,@sCompCapital_Lend , @sCompCapital , @sStoreChip_Lend
	
	--select ISNULL(@sNNChip_BF/10000,0) ,ISNULL(@sNNChip_Buy ,0) ,ISNULL(@sRollingShift,0) ,  ISNULL(@sNNChip_Cur/10000,0)
	
	--轉碼比對
	SET @sRollingBalAmt = ( ISNULL(@sNNChip_BF/10000,0) + ISNULL(@sNNChip_Buy ,0) - ISNULL(@sRollingShift,0)) - ( ISNULL(@sNNChip_Cur/10000,0))

--select @sNNChip_BF,@sNNChip_Buy,@sRollingShift,@sNNChip_Cur 

	;With cteAllCounterBalDtl AS (
		SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wChipCode FROM dbo.eCounterBalDtl AS ecbd WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wItemCode, wCompNo, wCageCodeIn, wCurrCode, wTranNo, wChipCode FROM arch.vwCounterBalDtl AS vcbd WITH (nolock)
	)
	Select @sMthBuyChipTot = ISNULL(
			(SELECT SUM(wAmount)/10000 FROM cteAllCounterBalDtl WITH (NOLOCK) 
				WHERE wItemCode = 'BUYCHIP' AND 
					wTranNo IN (SELECT b.wTranNo FROM #sAllCounterBal b WITH (NOLOCK) WHERE b.wLineGrp=@sLineGrp AND b.wDate BETWEEN @sStartDate AND @sEndDate 
						AND (wChipCode = @pChipCode OR @pChipCode = '') --AND (wCurrCode = @sCurrCode OR @pCurrCode = '') 
						AND isnull(wShowType,'')=@pShowType ) 
					AND wCompNo=@pCompNo AND wCageCodeIn =@pCageCodeIn),0)

	SET @sCounterBalNoIOU		= (@sCompCapital-  @sCompCapital_Lend - @sStoreChip_Lend) /10000
	SET @sCanUsedCompCapital	= (@sCompCapital+  @sCompCapital_Lend + @sStoreChip_Lend) /10000

	IF @pType = 'ADD'
	BEGIN
		EXEC [spaGetRowID] @pCompNo,'eCounterBal',0,@sRowID OUTPUT

		SET @sTranNo = CONVERT(NVARCHAR,@sRowID)

		INSERT INTO eCounterBal(RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift,wCounter, wLineGrp, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, 
                      wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC, wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, 
                      wCounterBalAmt, wLastUpdateTime, wUpdBy, wUpdDt,wPeriodCodeIn,wCurrCode,wFxRate, wShowType, wChipCode)
		SELECT @sRowID,@pCompNo,@pCageCodeIn,@sTranNo,@pDate ,GETDATE(),@pShift,'1',@sLineGrp,@sCompCapital ,@sCompCapital_Lend , @sNNChip_Cur, @sNNChip_Safes, 
                      @sNNChip_BF, @sNNChip_Buy, @sCChip_Cur, @sCChip_Safes, @sCash, @sCheque, @sRolling_Cur, @sIOU, @sStoreChip_CC, @sStoreChip_NN, @sStoreChip_Lend, @sRollingBalAmt, 
                      @sCounterBalAmt, GETDATE(), 0, GETDATE(),@sPeriodCodeIn,@sCurrCode, null, @pShowType, @pChipCode
		
		--Add SyncQ, not in used anymore
		--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
		--+ ' wTranNo=' + CONVERT(NVARCHAR,@sTranNo) 
		--SET @sSyncQ_LastUpdDt = getdate();
		--EXEC spaInsertSyncQ @pCompNo, 'eCounterBal', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
	END
	ELSE IF @pType = 'UPD'
	BEGIN
		UPDATE eCounterBal SET
			wNNChip_Cur = @sNNChip_Cur,
			wCChip_Cur	= @sCChip_Cur,
			wCompCapital= @sCompCapital,
			wCompCapital_Lend = @sCompCapital_Lend,
			wStoreChip_Lend =  @sStoreChip_Lend,
			wCash		= @sCash	,
			wCheque		= @sCheque,
			wIOU		= @sIOU 
			WHERE wCompNo=@pCompNo AND wTranNo=@pTranNo AND wCageCodeIn=@pCageCodeIn
		
		--Add SyncQ, not in used anymore	
		--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
		--+ ' wTranNo=' + CONVERT(NVARCHAR,@sTranNo) 
		--SET @sSyncQ_LastUpdDt = getdate();
		--EXEC spaInsertSyncQ @pCompNo, 'eCounterBal', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
	END	

ExitGet:
	SELECT 
		ISNULL(CONVERT(NVARCHAR(20),@sRowID),0)		AS RowID,
		ISNULL(@sCompCapital,0) / 10000		AS rCompCapital,
		ISNULL(@sCompCapital_Lend,0)/ 10000	AS rCompCapital_Lend,
		ISNULL(@sNNChip_Cur,0) / 10000	AS rNNChip_Cur,
		ISNULL(@sNNChip_Safes,0)		AS rNNChip_Safes,
		ISNULL(@sNNChip_BF ,0)/10000	AS rNNChip_BF,
		ISNULL(@sNNChip_Buy,0)			AS rNNChip_Buy,
		ISNULL(@sCChip_Cur,0)/ 10000	AS rCChip_Cur,
		ISNULL(@sCChip_Safes,0)			AS rCChip_Safes,
		ISNULL(@sCash,0)/ 10000 		AS rCash,
		ISNULL(@sCheque,0) / 10000		AS rCheque,
		ISNULL(@sRolling_Cur,0)			AS rRolling_Cur,
		ISNULL(@sIOU,0)					AS rIOU,
		ISNULL(@sStoreChip_CC,0)		AS rStoreChip_CC,
		ISNULL(@sStoreChip_NN,0)		AS rStoreChip_NN,
		ISNULL(@sStoreChip_Lend,0) / 10000		AS rStoreChip_Lend,
		ISNULL(@sRollingBalAmt,0)		AS rRollingBalAmt,
		ISNULL(@sCounterBalAmt,0)		AS rCounterBalAmt,
		ISNULL(@sCounterBalNoIOU,0)		AS rCounterBalNoIOU,
		ISNULL(@sCanUsedCompCapital,0)	AS rCanUsedCompCapital,
		ISNULL(@sMthBuyChipTot,0)		AS rMthBuyChipTot,
		ISNULL(@sMthRollingTot,0)		AS rMthRollingTot,
		ISNULL(@sRollingShift,0)		AS rRollingShift,
		@sLineGrp						AS rLineGrp,
		@sTranNo 						AS rTranNo,
		ISNULL(@sRollingDaily,0)		AS rRollingDaily,
		ISNULL(@sNNChipMth_BF/10000,0)		AS rNNChipMth_BF,
		@pChipCode						AS rChipCode


	IF OBJECT_ID('tempdb..#tmpRollSum') IS NOT NULL
		DROP TABLE #tmpRollSum
	IF OBJECT_ID('tempdb..#TmpAgentLineGrp') IS NOT NULL 
		DROP TABLE #TmpAgentLineGrp
	IF OBJECT_ID('tempdb..#sAllCounterBal') IS NOT NULL 
		DROP TABLE #sAllCounterBal
END



GO
