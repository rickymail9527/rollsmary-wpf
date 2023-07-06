SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCounterBalV3] 
(
	/*
	版面: 櫃數表, 好E投櫃數表, B數櫃數表

	 2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')
	 2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
	 2019-11-21 OP#33389,利澳AB櫃數 Share用同一籌碼
	 2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新 USB AB 共用

		exec SetCounterBalV3 'GET', 10, '1000000001', '2013/12/20', '2', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','','B', ''
		exec SetCounterBalV3 'GET', 30, '1000000001', '2013/12/20', '2', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','','', ''
		exec SetCounterBalV3 'GET', 31, '3100000001', '2014/10/28', '1', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','AUD','', 'AUD'			
		exec SetCounterBalV3 'GET', 30, '1000000001', '2014/10/28', '3', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '','HKD','', 'HKD'
		exec SetCounterBalV3 'GET', 10, '1000000001', '2014/10/28', '3', '1', '', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 'ZA','HKD','', 'HKD'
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
	@pShowType			VARCHAR(3)='',	-- ''=正常, B=B數, EAB/TAB=好E投(但Save到eCounterBal.wShowType='BE') 
	@pCounterChipCode	VARCHAR(10),		--Check in mRollCombo
	@pUpdBy				bigint
)
WITH RECOMPILE
AS

--DECLARE
--	@pType 		NVARCHAR(3) = 'GET',
--	@pCompNo	INT = 10,
--	@pCageCodeIn varchar(14) = '1000000001',
--	@pDate		DATETIME = '2015-10-05',
--	@pShift		VARCHAR(1) = '2',
--	@pCounter	VARCHAR(2) = '1',
--	@pTranNo	VARCHAR(14) = 0,
--	@pNNChip_Cur		NUMERIC (20,5) = 0, --本更餘泥碼
--	@pNNChip_Safes		NUMERIC (20,5) = 0, --夾萬泥碼
--	@pCChip_Cur			NUMERIC (20,5) = 0, --現金籌碼
--	@pCChip_Safes		NUMERIC (20,5) = 0, --夾萬現金碼
--	@pCompCapital		NUMERIC (20,5) = 0, --櫃面銀頭
--	@pCompCapital_Lend	NUMERIC (20,5) = 0, --對外借入銀頭
--	@pStoreChip_Lend	NUMERIC (20,5) = 0, --對外借入存碼
--	@pCash				NUMERIC (20,5) = 0, --現金
--	@pCheque			NUMERIC (20,5) = 0, --支票
--	@pIOU				NUMERIC (20,5) = 0,
--	@pLineGrp			NVARCHAR(10) = '',
--	@pShowType			VARCHAR(3)='',	-- ''=正常, B=B數, EAB/TAB=好E投(但Save到eCounterBal.wShowType='BE') 
--	@pCounterChipCode	VARCHAR(10) = 'POKER',		--Check in mRollCombo
--	@pUpdBy				BIGINT = 0

BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL  Read Uncommitted

	-----------------------
	DECLARE @sCompCapital				NUMERIC (20,5) = 0 --櫃面銀頭
	DECLARE @sCompCapital_Lend			NUMERIC (20,5) = 0 --對外借入銀頭
	DECLARE @sNNChip_Cur				NUMERIC (20,5) = 0 --本更餘泥碼
	DECLARE @sNNChip_Safes				NUMERIC (20,5) = 0 --夾萬泥碼
	DECLARE @sNNChip_BF					NUMERIC (20,5) = 0 --上更餘數
	DECLARE @sNNChipMth_BF				NUMERIC (20,5) = 0 --上月餘泥碼
	DECLARE @sNNChip_Buy				NUMERIC (20,5) = 0 --本日買泥碼
	DECLARE @sCChip_Cur					NUMERIC (20,5) = 0 --現金籌碼
	DECLARE @sCChip_BF					NUMERIC (20,5) = 0 --上更餘數
	DECLARE @sCChip_Safes				NUMERIC (20,5) = 0 --夾萬現金碼
	DECLARE @sCash						NUMERIC (20,5) = 0 --現金
	DECLARE @sCheque					NUMERIC (20,5) = 0 --支票
	DECLARE @sRolling_Cur				NUMERIC (20,5) = 0
	DECLARE @sIOU						NUMERIC (20,5) = 0 --本廳MARKER
	DECLARE @sStoreChip_CC				NUMERIC (20,5) = 0
	DECLARE @sStoreChip_NN				NUMERIC (20,5) = 0
	DECLARE @sStoreChip_Lend			NUMERIC (20,5) = 0 --對外借入存碼
	DECLARE @sRollingBalAmt				NUMERIC (20,5) = 0 --轉碼比對
	DECLARE @sCounterBalAmt				NUMERIC (22,5) = 0 --銀頭比對
	DECLARE @sCounterBalNoIOU			NUMERIC (20,5) = 0 --銀頭結算(包括借入)
	DECLARE @sCanUsedCompCapital		NUMERIC (20,5) = 0 --可動用銀頭(不包括借入)
	DECLARE @sMthBuyChipTot				NUMERIC (20,5) = 0 --本月買碼數
	DECLARE @sMthRollingTot				NUMERIC (20,5) = 0 --本月轉碼數
	DECLARE @sRollingShift				NUMERIC (20,5) = 0 --本更轉碼數
	DECLARE @sRollingDaily				NUMERIC (20,5) = 0 --本日轉碼數
	DECLARE @sEABRollingShift			NUMERIC (20,5) = 0 --好運來櫃數表的本更轉碼數，只參與計算轉碼對比，不顯示(好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100)
	DECLARE @sCount						INT
	DECLARE @sRowID						BIGINT
	DECLARE @sTranNoRowID				BIGINT
	DECLARE @sTranNo					VARCHAR(14)
	DECLARE @sStartDate					DATE
	DECLARE @sEndDate					DATE	
	DECLARE @sIsCounterExcludeLineGrp	INT
	DECLARE @sLineGrp					NVARCHAR(10)
	DECLARE @sSyncQ_Filter				NVARCHAR(MAX)
	DECLARE @sSyncQ_LastUpdDt			DATETIME2(7)
	DECLARE @sLineGrpCount				INT
	DECLARE @sPrvTranNo					VARCHAR(14)
	DECLARE @sPrvShift					VARCHAR(1)
	DECLARE @sPrvDate					DATE
	DECLARE @sCounterExcludeLineGrp		NVARCHAR(MAX)
	DECLARE @sPeriodCodeIn				VARCHAR(14)
	Declare @sYearMth					varchar(6)	
	DECLARE @sFxRate					NUMERIC(12,6)

	Declare @sCurrCode					VARCHAR(3)
	Declare @sChipCode					VARCHAR(10)

	DECLARE @sIsGroupCompSet			VARCHAR(1) = ''
	DECLARE @sGroupCount				INT
	DECLARE @sCounterBalShowType       VARCHAR(3)    --''=正常, B=B數, eCounterBal.wShowType='BE'  好E投

	/*
	--for edmx
	SELECT 
	ISNULL(CONVERT(NVARCHAR(20),@sRowID),0)		AS RowID,
	ISNULL(@sCompCapital,0) / 10000				AS rCompCapital,
	ISNULL(@sCompCapital_Lend,0)/ 10000			AS rCompCapital_Lend,
	ISNULL(@sNNChip_Cur,0) / 10000				AS rNNChip_Cur,
	ISNULL(@sNNChip_Safes,0)					AS rNNChip_Safes,
	ISNULL(@sNNChip_BF ,0)/10000				AS rNNChip_BF,
	ISNULL(@sNNChip_Buy,0)						AS rNNChip_Buy,
	ISNULL(@sCChip_Cur,0)/ 10000				AS rCChip_Cur,
	ISNULL(@sCChip_Safes,0)						AS rCChip_Safes,
	ISNULL(@sCash,0)/ 10000 					AS rCash,
	ISNULL(@sCheque,0) / 10000					AS rCheque,
	ISNULL(@sRolling_Cur,0)						AS rRolling_Cur,
	ISNULL(@sIOU,0)								AS rIOU,
	ISNULL(@sStoreChip_CC,0)					AS rStoreChip_CC,
	ISNULL(@sStoreChip_NN,0)					AS rStoreChip_NN,
	ISNULL(@sStoreChip_Lend,0) / 10000			AS rStoreChip_Lend,
	ISNULL(@sRollingBalAmt,0)					AS rRollingBalAmt,
	ISNULL(@sCounterBalAmt,0)					AS rCounterBalAmt,
	ISNULL(@sCounterBalNoIOU,0)					AS rCounterBalNoIOU,
	ISNULL(@sCanUsedCompCapital,0)				AS rCanUsedCompCapital,
	ISNULL(@sMthBuyChipTot,0)					AS rMthBuyChipTot,
	ISNULL(@sMthRollingTot,0)					AS rMthRollingTot,
	ISNULL(@sRollingShift,0)					AS rRollingShift,
	@sLineGrp									AS rLineGrp,
	@sTranNo 									AS rTranNo,
	ISNULL(@sRollingDaily,0)					AS rRollingDaily,
	ISNULL(@sNNChipMth_BF/10000,0)				AS rNNChipMth_BF,
	@sChipCode									AS rChipCode,
	@pCounterChipCode							AS rCounterChipCode

	return
	--*/

	SET @pDate = convert(date , @pDate)	-- fix bug sometime the parameter of pdate include time
	Select @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear + wMonth FROM mSettlePeriod 
		WHERE wCompNo =@pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
	IF @sPeriodCodeIn is null Or @sPeriodCodeIn = '' begin
		GOTO ExitGet
	END
	
	SELECT TOP 1 @sCurrCode = rc.wCurrCode,
	@sChipCode = rc.wChipCode
	FROM dbo.mRollCombo rc
	INNER JOIN dbo.mCompany mc ON mc.wLocationGrp = rc.wLocationGrp
	WHERE mc.wCompNo = @pCompNo
	AND rc.wCounterChipCode = @pCounterChipCode
	AND (rc.wShowType = @pShowType 
	     OR (@pShowType = 'EAB'  AND rc.wShowType IN('BE','E')) --2018-08-13 OP#20985 好E投櫃數表
		 OR (@pShowType = 'TAB'  AND rc.wShowType IN('BE','E')) --2019-01-13  電投投櫃數表
	) 
	ORDER BY rc.wCurrCode DESC
    
	-- Special Handling for POKER
	SELECT @sCurrCode = 'HKD', @sChipCode = 'POKER' WHERE @pCounterChipCode = 'POKER';
	
	SET @sCounterBalShowType = CASE WHEN @pShowType = 'EAB' OR @pShowType = 'TAB' THEN 'BE' ELSE @pShowType END; --''=正常, B=B數, eCounterBal.wShowType='BE'  好E投

	SELECT 
	wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode
	INTO #sRollCombo
	FROM mRollCombo
	GROUP BY wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode


	------------------------------------------------------------------------------------------------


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
		wRolling		NUMERIC (20,5),
		wEABRolling	    NUMERIC (20,5) --2020-03-12 好運來櫃數表的本更轉碼數，只參與計算轉碼對比，不顯示(好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100)
	)
	
	CREATE TABLE #TmpAgentLineGrp(
		rAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)
	
	SELECT @sStartDate= wStartDate,@sEndDate = wEndDate FROM mSettlePeriod 
	WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate

	DECLARE @sCurYearMth VARCHAR(6)
	SELECT @sCurYearMth = msp.wYear + msp.wMonth FROM dbo.mSettlePeriod AS msp WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND GETDATE() BETWEEN wStartDate AND wEndDate 
	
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
	END
	
	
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
	
	IF @pType = 'GET'
	BEGIN
		SELECT @sCount = COUNT(*) FROM eCounterBal 
						WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp 
								AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
								AND isnull(wShowType,'')= @sCounterBalShowType
		IF @sCount = 0 BEGIN
			SELECT @sCount = COUNT(*) FROM eCounterBal 
							WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn AND wLineGrp=@sLineGrp 
									AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
									AND isnull(wShowType,'')= @sCounterBalShowType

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

				SELECT @sCount = COUNT(*) FROM eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') AND isnull(wShowType,'')=@sCounterBalShowType
				
				IF @sCount > 0
				BEGIN
					SELECT @sPrvTranNo = wTranNo FROM eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') AND isnull(wShowType,'')=@sCounterBalShowType
					
					SELECT 
						@sNNChip_Cur = wNNChip_Cur,
						@sCChip_Cur = wCChip_Cur,
						@sCompCapital=wCompCapital,
						@sCompCapital_Lend =wCompCapital_Lend,
						@sStoreChip_Lend =wStoreChip_Lend,
						@sCash=wCash,
						@sCheque =wCheque ,
						@sNNChip_BF = wNNChip_Cur,
						@sCChip_BF = wCChip_Cur FROM eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
						AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') AND isnull(wShowType,'')=@sCounterBalShowType
						
				END
			END
		END	
		ELSE
		BEGIN				

			SET @sTranNo = (SELECT wTranNo FROM eCounterBal WHERE  wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
							AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') AND isnull(wShowType,'')=@sCounterBalShowType)

			SELECT 
				@sNNChip_Cur		= wNNchip_Cur,
				@sCChip_Cur			= wCChip_Cur,
				@sCompCapital		= wCompCapital,
				@sCompCapital_Lend	= wCompCapital_Lend,
				@sStoreChip_Lend	= wStoreChip_Lend,
				@sCash				= wCash,
				@sCheque			= wCheque,
				@sIOU				= wIOU 
			 FROM eCounterBal WHERE wTranNo=@sTranNo AND wCompNo=@pCompNo AND wCageCodeIn = @pCageCodeIn AND wLineGrp=@sLineGrp  
			 AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
									AND isnull(wShowType,'')=@sCounterBalShowType

			SELECT @sNNChip_BF = wNNChip_Cur,@sCChip_BF = wCChip_Cur 
			FROM eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
			AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp 
			AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
			AND isnull(wShowType,'')=@sCounterBalShowType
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
		FROM eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn 
		AND wShift = @sPrvShift AND wDate =@sPrvDate AND wLineGrp=@sLineGrp
		AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')  
		AND isnull(wShowType,'')=@sCounterBalShowType
	END


	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  26, ''	            -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  55, 'USD'	        -- 2021-11-08 OP#45443 [Cage] 越南會安場館美金碼籌碼代號更新 USB AB 共用


	SELECT @sGroupCount = COUNT(*) FROM #TmpGroupCompSet tgcs
	WHERE 
		tgcs.wCompNo = @pCompNo
		AND (tgcs.wCounterChipCode = @pCounterChipCode 
			OR tgcs.wCounterChipCode = '')

	-- @sIsGroupCompSet 空白就係分開AB數, 'Y' 就只入A數櫃
	IF (@sGroupCount > 0)
		SET @sIsGroupCompSet = 'Y'

	
	IF @sIsCounterExcludeLineGrp > 0 
	BEGIN
		IF @pShowType=''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 , 0
				FROM eRollTranDtl rd WITH (nolock)
					INNER JOIN eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo 
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--	2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
				AND ((ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
				-- AND		((ISNULL(rt.wShowType,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
	
				AND		(rc.wCounterChipCode = @pCounterChipCode OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB')  OR ISNULL(@pCounterChipCode,'') = '') -- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼
				group by rd.wDate, rd.wShift 
		END
		ELSE IF (@pShowType = 'EAB' OR @pShowType = 'TAB' )	--	2018-08-13 OP#20985 拆分出了好E投櫃數表 'BE','E'
		BEGIN
		  INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 , SUM(IIF(ISNULL(tc.ChipCode,'') = '',rd.wRolling, rd.wRolling * tc.FxRateChip)) /10000 --2020-03-12 好運來櫃數表的本更轉碼數，只參與計算轉碼對比，不顯示(好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100)
				FROM eRollTranDtl rd WITH (nolock)
					INNER JOIN eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN SUNERP.dbo.TelebetTran AS tt ON tt.AdmissionID = rt.wTelbSessionID
					LEFT JOIN SUNERP.dbo.TelebetRollCombo AS tc ON tc.ChipCode = rt.wChipCode 
						AND tc.CurrCode = rt.wCurrCode 
						AND tc.ShowType = rt.wShowType 
						AND tc.YearMth = IIF(rd.wYear + rd.wMonth = @sCurYearMth, '', rd.wYear + rd.wMonth)
						AND tc.CompNo = rt.wCompNo 
						AND tc.CageCodeIn = rt.wCageCodeIn
						AND tc.TelbTranVer = tt.TelbTranVer
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((@pShowType='EAB' OR @pShowType = 'TAB')  And isnull(rt.wShowType,'') IN ('BE','E') AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END	
		ELSE 
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000, 0  
				FROM eRollTranDtl rd WITH (nolock)
					INNER JOIN eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				--2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
				AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')  
				--AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')  
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END	
		
		--本更轉碼 
		SET @sRollingShift = ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)
		
		--本日轉碼 
		SET @sRollingDaily=  ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate ),0)
		
		--本月轉碼 
		SET @sMthRollingTot= ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd ),0)

		--Special Handling for 好運來櫃數表的本更轉碼數，只參與計算轉碼對比，不顯示(好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100) 
		SET @sEABRollingShift = ISNULL((SELECT SUM(rd.wEABRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)

		-- Special Handling for POKER
		IF (@pCounterChipCode = 'POKER')
		BEGIN
			SELECT @sRollingShift  = ISNULL(SUM(IIF(ptc.CageDate = @pDate AND ptc.CageShift = @pShift, ptc.ChipAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000,
				   @sRollingDaily  = ISNULL(SUM(IIF(ptc.CageDate = @pDate, ptc.ChipAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000,
				   @sMthRollingTot = ISNULL(SUM(ptc.ChipAmt * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000
			FROM SUNERP.dbo.PokerCentre AS ptc
			INNER JOIN dbo.mAgent           AS ma
				ON ma.wAgentCodeIn = ptc.AgentCodeIn
			WHERE ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' )
				  AND ptc.RecStatus = 'T'
				  AND ptc.CompNo = @pCompNo
				  AND ptc.CageCodeIn = @pCageCodeIn
				  AND
				  (
					  (
						  ptc.CageDate >= @sStartDate
						  AND ptc.CageDate < @pDate
					  )
					  OR
					  (
						  ptc.CageDate = @pDate
						  AND ptc.CageShift <= @pShift
					  )
				  )
				  AND
				  (
					  ma.wLineGrp = @sLineGrp
					  OR ma.wViewGrp = @sLineGrp
				  );
		END;
						
		IF @pType = 'ADD' and @pShowType=''
		BEGIN
			--- IOU
			SET @sIOU = ISNULL((
				SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','PO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
					FROM eIOUTran iou WITH (NOLOCK) 
					INNER join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
					INNER JOIN dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
					WHERE (wTranType in ('SO', 'SR', 'IO','PO', 'IR', 'CIO', 'CIR','PR'))
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
					AND iou.wCompNo=@pCompNo 
					AND iou.wCageCodeIn =@pCageCodeIn 
					AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				) ,0) 				
			--- 現金借貸
			SET @sIOU = @sIOU + ISNULL((
				SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','TSO','CWO') THEN 1 ELSE -1 END) * wAmountHKD),0) / 10000
					FROM eSpecialIOUTran iou WITH (NOLOCK) 
					INNER JOIN mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
					INNER JOIN dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
					WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR', 'TSO', 'TSR', 'CWO', 'CWR'))
					And iou.wType ='C'
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
					AND iou.wCompNo=@pCompNo 
					AND iou.wCageCodeIn =@pCageCodeIn
					AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				) ,0)
		END
	END
	ELSE
	BEGIN
		IF @pShowType =''
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000, 0 
				FROM dbo.eRollTranDtl rd WITH (nolock)
					INNER JOIN dbo.eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = ''
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--	2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
				AND	((ISNULL(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y')  
				--AND	((ISNULL(rt.wShowType,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y')  
				AND		(rc.wCounterChipCode = @pCounterChipCode OR (rt.wCompNo = 26 AND ISNULL(@pCounterChipCode,'') = 'HKDA' AND rc.wCounterChipCode = 'HKDB') OR ISNULL(@pCounterChipCode,'') = '')	-- 2019-11-20 OP#33389,利澳AB櫃數 Share用同一籌碼				
				group by rd.wDate, rd.wShift 
		END
		ELSE IF (@pShowType = 'EAB' OR @pShowType = 'TAB') --	2018-08-13 OP#20985 拆分出了好E投櫃數表 'BE','E'
		BEGIN
		    INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 , SUM(IIF(ISNULL(tc.ChipCode,'') = '',rd.wRolling, rd.wRolling * tc.FxRateChip)) /10000 --2020-03-12 好E投櫃數表的KRW的轉碼數需要除以100再去計算櫃數，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100
				FROM dbo.eRollTranDtl rd WITH (nolock)
					INNER JOIN dbo.eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
					LEFT JOIN SUNERP.dbo.TelebetTran AS tt ON tt.AdmissionID = rt.wTelbSessionID
					LEFT JOIN SUNERP.dbo.TelebetRollCombo AS tc ON tc.ChipCode = rt.wChipCode 
						AND tc.CurrCode = rt.wCurrCode 
						AND tc.ShowType = rt.wShowType 
						AND tc.YearMth = IIF(rd.wYear + rd.wMonth = @sCurYearMth, '', rd.wYear + rd.wMonth)
						AND tc.CompNo = rt.wCompNo 
						AND tc.CageCodeIn = rt.wCageCodeIn
						AND tc.TelbTranVer = tt.TelbTranVer
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = '' 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((@pShowType='EAB' OR @pShowType = 'TAB') And isnull(rt.wShowType,'') IN ('BE','E') AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END
		ELSE
		BEGIN
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling, wEABRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000, 0 
				FROM dbo.eRollTranDtl rd WITH (nolock)
					INNER JOIN dbo.eRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = '' 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				--2019-04-26 越南B數櫃數表需要特別HANDLE 越南(CompNo=51) E城 電投玩法的轉碼(ShowType=E) 因為都係HKDCNYB, 所以都需要跌入B數櫃數表
				AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(CASE WHEN (rt.wShowType = 'E' AND rt.wCompNo = 51) THEN 'BE' ELSE  rt.wShowType END,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')  
				--AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')  
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END
		--本更轉碼 
		SET @sRollingShift = ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)
		
		--本日轉碼 
		SET @sRollingDaily=  ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate ),0)
		
		--本月轉碼 
		SET @sMthRollingTot= ISNULL((SELECT SUM(rd.wRolling) FROM #tmpRollSum rd ),0)

		--Special Handling for 好運來櫃數表的本更轉碼數，只參與計算轉碼對比，不顯示(好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100)
		SET @sEABRollingShift = ISNULL((SELECT SUM(rd.wEABRolling) FROM #tmpRollSum rd WHERE rd.wDate=@pDate and rd.wShift = @pShift ),0)

		-- Special Handling for POKER
		IF (@pCounterChipCode = 'POKER')
		BEGIN
			SELECT @sRollingShift  = ISNULL(SUM(IIF(ptc.CageDate = @pDate AND ptc.CageShift = @pShift, ptc.ChipAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000,
				   @sRollingDaily  = ISNULL(SUM(IIF(ptc.CageDate = @pDate, ptc.ChipAmt, 0) * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000,
				   @sMthRollingTot = ISNULL(SUM(ptc.ChipAmt * IIF(ptc.RecType IN ( 'FUND_IN', 'FILL' ), 1, -1)), 0) / 10000
			FROM SUNERP.dbo.PokerCentre AS ptc
			--INNER JOIN dbo.mAgent           AS ma
			--	ON ma.wAgentCodeIn = ptc.AgentCodeIn
			WHERE ptc.RecType IN ( 'FUND_IN', 'FUND_OUT', 'FILL', 'CREDIT' )
				  AND ptc.RecStatus = 'T'
				  AND ptc.CompNo = @pCompNo
				  AND ptc.CageCodeIn = @pCageCodeIn
				  AND
				  (
					  (
						  ptc.CageDate >= @sStartDate
						  AND ptc.CageDate < @pDate
					  )
					  OR
					  (
						  ptc.CageDate = @pDate
						  AND ptc.CageShift <= @pShift
					  )
				  )
				  --AND
				  --(
				  -- ma.wLineGrp = @sLineGrp
				  -- OR ma.wViewGrp = @sLineGrp
				  --)
		END;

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
			SET @sIOU = ISNULL((
				SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','PO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
					FROM eIOUTran iou WITH (NOLOCK) 
					INNER JOIN mAgent ag WITH (NOLOCK) on iou.wAgentCodeIn = ag.wAgentCodeIn 
					INNER JOIN dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = iou.wAgentCodeIn
					WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR','PO','PR'))
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp OR ag.wViewGrp=@sLineGrp) AND iou.wCompNo=@pCompNo AND iou.wCageCodeIn =@pCageCodeIn 
					--AND iou.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
					AND ISNULL(tal.rAgentCodeIn,'') = ''
					AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				) ,0) 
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
	
	SET @sNNChipMth_BF  = (SELECT wNNChip_Cur FROM eCounterBal WITH (NOLOCK)
					WHERE wDate = DATEADD(DAY,-1,@sStartDate) AND wCompNo=@pCompNo AND wCageCodeIn = @pCageCodeIn AND wLineGrp=@pLineGrp AND wShift=3 
					AND	(wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
					AND isnull(wShowType,'')=@sCounterBalShowType)
	
	IF @pType = 'ADD'
	BEGIN
		SET @sNNChip_Buy = 0
	END
	ELSE
	BEGIN
		SET @sNNChip_Buy = ISNULL((SELECT SUM(cbd.wAmount)/10000 
		FROM eCounterBalDtl cbd WITH (NOLOCK) 
		INNER JOIN dbo.eCounterBal cb WITH (NOLOCK) 
		ON cbd.wTranNo = cb.wTranNo AND cb.wChipCode = cbd.wChipCode
		WHERE wItemCode IN ('BUYCHIP', 'EB_ROLLING') AND cbd.wTranNo = @sTranNo
		AND cbd.wCompNo=@pCompNo AND cbd.wCageCodeIn =@pCageCodeIn 
		AND	(cb.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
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
	--Special handle:好運來櫃數表的轉碼對比計算的時候KRW的轉碼數需要除以100再去計算轉碼對比，櫃數表才會平，原因是KRW現場的籌碼是1,轉碼數是100
	SET @sRollingBalAmt = ( ISNULL(@sNNChip_BF/10000,0) + ISNULL(@sNNChip_Buy ,0) - ISNULL(IIF(@pShowType = 'EAB' OR @pShowType = 'TAB',@sEABRollingShift,@sRollingShift),0)) - ( ISNULL(@sNNChip_Cur/10000,0))

--select @sNNChip_BF,@sNNChip_Buy,@sRollingShift,@sNNChip_Cur 

	;WITH cteTranNo AS (
		SELECT b.wTranNo, b.wChipCode
		FROM eCounterBal b WITH (NOLOCK) 
		WHERE b.wLineGrp=@sLineGrp AND b.wDate BETWEEN @sStartDate AND @sEndDate 
			AND	(wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
			AND isnull(wShowType,'')=@sCounterBalShowType
	)
	SELECT @sMthBuyChipTot = ISNULL(
			(SELECT SUM(wAmount)/10000 FROM eCounterBalDtl bd WITH (NOLOCK) 
				INNER JOIN cteTranNo ct
					ON ct.wTranNo = bd.wTranNo
					AND ct.wChipCode = bd.wChipCode
				WHERE wItemCode IN ('BUYCHIP', 'EB_ROLLING')
					AND wCompNo = @pCompNo 
					AND wCageCodeIn = @pCageCodeIn),0)

	SET @sCounterBalNoIOU		= (@sCompCapital-  @sCompCapital_Lend - @sStoreChip_Lend) /10000
	SET @sCanUsedCompCapital	= (@sCompCapital+  @sCompCapital_Lend + @sStoreChip_Lend) /10000

	IF @pType = 'ADD'
	BEGIN
		EXEC [spaGetRowID] @pCompNo,'eCounterBal',0,@sRowID OUTPUT

		SET @sTranNo = CONVERT(NVARCHAR,@sRowID)

		INSERT INTO eCounterBal(RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift,wCounter, wLineGrp, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, 
                      wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC, wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, 
                      wCounterBalAmt, wLastUpdateTime, wUpdBy, wUpdDt,wPeriodCodeIn,wCurrCode,wFxRate, wShowType, wChipCode, wCounterChipCode)
		SELECT @sRowID,@pCompNo,@pCageCodeIn,@sTranNo,@pDate ,GETDATE(),@pShift,'1',@sLineGrp,@sCompCapital ,@sCompCapital_Lend , @sNNChip_Cur, @sNNChip_Safes, 
                      @sNNChip_BF, @sNNChip_Buy, @sCChip_Cur, @sCChip_Safes, @sCash, @sCheque, @sRolling_Cur, @sIOU, @sStoreChip_CC, @sStoreChip_NN, @sStoreChip_Lend, @sRollingBalAmt, 
                      @sCounterBalAmt, GETDATE(), ISNULL(@pUpdBy,0), GETDATE(),@sPeriodCodeIn,@sCurrCode, null, @sCounterBalShowType, @sChipCode, @pCounterChipCode
		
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
			wIOU		= @sIOU,
			wLastUpdateTime = GETDATE(),
			wUpdDt = GETDATE(),
			wUpdBy = ISNULL(@pUpdBy,0)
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
		ISNULL(@sCompCapital,0) / 10000				AS rCompCapital,
		ISNULL(@sCompCapital_Lend,0)/ 10000			AS rCompCapital_Lend,
		ISNULL(@sNNChip_Cur,0) / 10000				AS rNNChip_Cur,
		ISNULL(@sNNChip_Safes,0)					AS rNNChip_Safes,
		ISNULL(@sNNChip_BF ,0)/10000				AS rNNChip_BF,
		ISNULL(@sNNChip_Buy,0)						AS rNNChip_Buy,
		ISNULL(@sCChip_Cur,0)/ 10000				AS rCChip_Cur,
		ISNULL(@sCChip_Safes,0)						AS rCChip_Safes,
		ISNULL(@sCash,0)/ 10000 					AS rCash,
		ISNULL(@sCheque,0) / 10000					AS rCheque,
		ISNULL(@sRolling_Cur,0)						AS rRolling_Cur,
		ISNULL(@sIOU,0)								AS rIOU,
		ISNULL(@sStoreChip_CC,0)					AS rStoreChip_CC,
		ISNULL(@sStoreChip_NN,0)					AS rStoreChip_NN,
		ISNULL(@sStoreChip_Lend,0) / 10000			AS rStoreChip_Lend,
		ISNULL(@sRollingBalAmt,0)					AS rRollingBalAmt,
		ISNULL(@sCounterBalAmt,0)					AS rCounterBalAmt,
		ISNULL(@sCounterBalNoIOU,0)					AS rCounterBalNoIOU,
		ISNULL(@sCanUsedCompCapital,0)				AS rCanUsedCompCapital,
		ISNULL(@sMthBuyChipTot,0)					AS rMthBuyChipTot,
		ISNULL(@sMthRollingTot,0)					AS rMthRollingTot,
		ISNULL(@sRollingShift,0)					AS rRollingShift,
		@sLineGrp									AS rLineGrp,
		@sTranNo 									AS rTranNo,
		ISNULL(@sRollingDaily,0)					AS rRollingDaily,
		ISNULL(@sNNChipMth_BF/10000,0)				AS rNNChipMth_BF,
		@sChipCode									AS rChipCode,
		@pCounterChipCode							AS rCounterChipCode


	IF OBJECT_ID('tempdb..#tmpRollSum') IS NOT NULL
		DROP TABLE #tmpRollSum
	IF OBJECT_ID('tempdb..#TmpAgentLineGrp') IS NOT NULL 
		DROP TABLE #TmpAgentLineGrp
	IF OBJECT_ID('tempdb..#sRollCombo') IS NOT NULL 
		DROP TABLE #sRollCombo
	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet
END





GO
