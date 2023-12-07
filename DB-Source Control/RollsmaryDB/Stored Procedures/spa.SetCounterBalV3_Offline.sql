SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCounterBalV3_Offline] 
(
	/*
	 2018-08-13 OP#20985 好E投櫃數表  1. A,B櫃 的籌碼 不用FILTER 走E, BE 的SHOWTYPE  2.好E投 EB 籌碼 一定要包 E+BE 的SHOWTYPE(Save到eCounterBal.wShowType='BE')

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
	@pUpdBy				bigint,
	@pOfflineParamUpdateXML	XML OUTPUT,
	@pOfflineRIDMappingXML	XML OUTPUT
)
WITH RECOMPILE
AS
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
	ISNULL(@sNNChip_BF,0)/10000				AS rNNChip_BF,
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
	
	--Offline Tran Dtl Row Mapping
	CREATE TABLE #sDataSet_OfflineRIDMapping (
		RowID BIGINT ,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
		wTableName VARCHAR(50) ,
		wOfflineRID BIGINT ,
		wMappingStr VARCHAR(50) ,
		wOnlineRID BIGINT ,
		wIsDeleted CHAR(1)
	);

	SET @pDate = convert(date, @pDate)	-- fix bug sometime the parameter of pdate include time	
	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate) > 0)
		BEGIN
			SELECT @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear + wMonth, @sStartDate= wStartDate, @sEndDate = wEndDate FROM RollsMary_Offline.dbo.mSettlePeriod 
				WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
		END
	ELSE
		BEGIN
			SELECT @sPeriodCodeIn = wPeriodCodeIn, @sYearMth = wYear + wMonth, @sStartDate= wStartDate, @sEndDate = wEndDate FROM RollsMary.dbo.mSettlePeriod 
				WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate
        END
	IF @sPeriodCodeIn is null Or @sPeriodCodeIn = '' begin
		GOTO ExitGet
	END
	
	SELECT TOP 1 @sCurrCode = rc.wCurrCode,
	@sChipCode = rc.wChipCode
	FROM RollsMary.dbo.mRollCombo rc
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wLocationGrp = rc.wLocationGrp
	WHERE mc.wCompNo = @pCompNo
	AND rc.wCounterChipCode = @pCounterChipCode
	AND (rc.wShowType = @pShowType OR ((@pShowType = 'EAB' OR @pShowType = 'TAB')  AND rc.wShowType IN('BE','E'))) --2018-08-13 OP#20985 好E投櫃數表
	ORDER BY rc.wCurrCode desc
	
	SET @sCounterBalShowType = CASE WHEN @pShowType = 'EAB' OR @pShowType = 'TAB' THEN 'BE' ELSE @pShowType END; --''=正常, B=B數, eCounterBal.wShowType='BE'  好E投

	SELECT 
	wLocationGrp
	,wChipCode
	,wCurrCode
	,wShowType
	,wCounterChipCode
	INTO #sRollCombo
	FROM RollsMary.dbo.mRollCombo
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
		wRolling		NUMERIC (20,5)
	)
	
	CREATE TABLE #TmpAgentLineGrp(
		rAgentCodeIn	VARCHAR(14)
	)

	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)
	
	SET @sCounterExcludeLineGrp = ''
    SELECT 
    	@sCounterExcludeLineGrp = wCounterExcludeLineGrp 
    FROM 
    	RollsMary.dbo.mCompanyLineGrp g 
    WHERE 
    	g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn
    AND
		 (g.wEffectYearMth <= @sYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @sYearMth))
	
	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO #TmpAgentLineGrp(rAgentCodeIn)
			SELECT wAgentCodeIn 
				FROM RollsMary.dbo.mAgent ag
				INNER JOIN (SELECT item as wLineGrp FROM RollsMary.dbo.fnSplit(@sCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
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

	SELECT * INTO #sCounterBal FROM RollsMary_Offline.dbo.eCounterBal WHERE 1=0;
	
	IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eCounterBal WHERE wCompNo=@pCompNo AND wCageCodeIn=@pCageCodeIn AND wShift = @pShift AND wDate =@pDate AND wLineGrp=@sLineGrp AND (wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') AND isnull(wShowType,'')= @pShowType) > 0)
		BEGIN
			INSERT INTO #sCounterBal
				    ( RowID,
				        wCompNo,
				        wCageCodeIn,
				        wTranNo,
				        wDate,
				        wCurDateTime,
				        wShift,
				        wCounter,
				        wCompCapital,
				        wCompCapital_Lend,
				        wNNChip_Cur,
				        wNNChip_Safes,
				        wNNChip_BF,
				        wNNChip_Buy,
				        wCChip_Cur,
				        wCChip_Safes,
				        wCChip_BF,
				        wCash,
				        wCheque,
				        wRolling_Cur,
				        wIOU,
				        wStoreChip_CC,
				        wStoreChip_NN,
				        wStoreChip_Lend,
				        wRollingBalAmt,
				        wCounterBalAmt,
				        wLineGrp,
				        wLastUpdateTime,
				        wUpdBy,
				        wUpdDt,
				        wPeriodCodeIn,
				        wCurrCode,
				        wFxRate,
				        wShowType,
				        wChipCode,
				        wCounterChipCode
				    )
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur,
				wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC, wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime,
				wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode, wFxRate, wShowType, wChipCode, wCounterChipCode 
			FROM RollsMary_Offline.dbo.eCounterBal 
			WHERE wCompNo=@pCompNo 
			AND wCageCodeIn=@pCageCodeIn 
			AND wShift = @pShift 
			AND wDate =@pDate 
			AND wLineGrp=@sLineGrp 
			AND (wCounterChipCode = @pCounterChipCode 
			OR ISNULL(@pCounterChipCode,'') = '');
		END
	ELSE
		BEGIN
			INSERT INTO #sCounterBal
				    ( RowID,
				        wCompNo,
				        wCageCodeIn,
				        wTranNo,
				        wDate,
				        wCurDateTime,
				        wShift,
				        wCounter,
				        wCompCapital,
				        wCompCapital_Lend,
				        wNNChip_Cur,
				        wNNChip_Safes,
				        wNNChip_BF,
				        wNNChip_Buy,
				        wCChip_Cur,
				        wCChip_Safes,
				        wCChip_BF,
				        wCash,
				        wCheque,
				        wRolling_Cur,
				        wIOU,
				        wStoreChip_CC,
				        wStoreChip_NN,
				        wStoreChip_Lend,
				        wRollingBalAmt,
				        wCounterBalAmt,
				        wLineGrp,
				        wLastUpdateTime,
				        wUpdBy,
				        wUpdDt,
				        wPeriodCodeIn,
				        wCurrCode,
				        wFxRate,
				        wShowType,
				        wChipCode,
				        wCounterChipCode
				    )
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur,
				wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC, wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime,
				wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode, wFxRate, wShowType, wChipCode, wCounterChipCode  
			FROM RollsMary.dbo.eCounterBal 
			WHERE wCompNo=@pCompNo 
			AND wCageCodeIn=@pCageCodeIn 
			AND wLineGrp=@sLineGrp 
			AND (wCounterChipCode = @pCounterChipCode 
			OR ISNULL(@pCounterChipCode,'') = '');
		END

	IF @pType = 'GET'
	BEGIN
		SELECT @sCount = COUNT(*) 
		FROM #sCounterBal 
		WHERE wShift = @pShift 
		AND wDate = @pDate 
		AND isnull(wShowType,'')= @sCounterBalShowType

		IF @sCount = 0 BEGIN
			SELECT @sCount = COUNT(*) 
			FROM #sCounterBal 
			WHERE isnull(wShowType,'')= @sCounterBalShowType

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

				SELECT @sCount = COUNT(*) 
				FROM #sCounterBal 
				WHERE wShift = @sPrvShift 
				AND wDate =@sPrvDate 
				AND isnull(wShowType,'')= @sCounterBalShowType
				
				IF @sCount > 0
				BEGIN
					SELECT @sPrvTranNo = wTranNo 
					FROM #sCounterBal 
					WHERE wShift = @sPrvShift 
					AND wDate = @sPrvDate 
					AND isnull(wShowType,'')= @sCounterBalShowType
					
					SELECT 
						@sNNChip_Cur = wNNChip_Cur,
						@sCChip_Cur = wCChip_Cur,
						@sCompCapital=wCompCapital,
						@sCompCapital_Lend =wCompCapital_Lend,
						@sStoreChip_Lend =wStoreChip_Lend,
						@sCash=wCash,
						@sCheque =wCheque,
						@sNNChip_BF = wNNChip_Cur,
						@sCChip_BF = wCChip_Cur FROM #sCounterBal 
						WHERE wShift = @sPrvShift 
						AND wDate =@sPrvDate 
						AND isnull(wShowType,'')=@sCounterBalShowType
						
				END
			END
		END	
		ELSE
		BEGIN				

			SET @sTranNo = (SELECT wTranNo FROM #sCounterBal WHERE wShift = @pShift AND wDate = @pDate AND isnull(wShowType,'')= @sCounterBalShowType)

			SELECT 
				@sNNChip_Cur		= wNNchip_Cur,
				@sCChip_Cur			= wCChip_Cur,
				@sCompCapital		= wCompCapital,
				@sCompCapital_Lend	= wCompCapital_Lend,
				@sStoreChip_Lend	= wStoreChip_Lend,
				@sCash				= wCash,
				@sCheque			= wCheque,
				@sIOU				= wIOU 
			 FROM #sCounterBal WHERE wTranNo=@sTranNo
			 AND isnull(wShowType,'')= @sCounterBalShowType

			SELECT @sNNChip_BF = wNNChip_Cur,@sCChip_BF = wCChip_Cur 
			FROM #sCounterBal WHERE wShift = @sPrvShift 
			AND wDate = @sPrvDate
			AND isnull(wShowType,'')= @sCounterBalShowType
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
		FROM #sCounterBal WHERE wShift = @sPrvShift AND wDate = @sPrvDate
		AND isnull(wShowType,'')=@sCounterBalShowType
	END


	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城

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
			WITH cteRollTranDtl AS (
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary_Offline.dbo.eRollTranDtl rd
				UNION ALL
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive 
				FROM RollsMary.dbo.eRollTranDtl rd
			), cteWriteRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary_Offline.dbo.eRollTran rt
			), cteReadRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary.dbo.eRollTran rt
				LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteWriteRollTran
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteReadRollTran
			)
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN RollsMary.dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo 
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				AND		((ISNULL(rt.wShowType,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y') 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				group by rd.wDate, rd.wShift 
		END
		ELSE IF (@pShowType = 'EAB'  OR @pShowType = 'TAB')	--	2018-08-13 OP#20985 拆分出了好E投櫃數表 'BE','E'
		BEGIN
		WITH cteRollTranDtl AS (
			SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
               rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
               rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
               rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
			FROM RollsMary_Offline.dbo.eRollTranDtl rd
			UNION ALL
			SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
               rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
               rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
               rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive 
			FROM RollsMary.dbo.eRollTranDtl rd
		), cteWriteRollTran AS (
			SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
               rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
               rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
               rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
               rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
			FROM RollsMary_Offline.dbo.eRollTran rt
		), cteReadRollTran AS (
			SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
               rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
               rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
               rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
               rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
			FROM RollsMary.dbo.eRollTran rt
			LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
			WHERE wrt.wTranNo IS NULL
		), cteRollTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
               wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
               wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
               wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
               wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
			FROM cteWriteRollTran
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
               wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
               wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
               wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
               wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
			FROM cteReadRollTran
		)		
		  INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((@pShowType='EAB'  OR @pShowType = 'TAB') And isnull(rt.wShowType,'') IN ('BE','E') AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END	
		ELSE
		BEGIN
			WITH cteRollTranDtl AS (
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary_Offline.dbo.eRollTranDtl rd
				UNION ALL
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary.dbo.eRollTranDtl rd
			), cteWriteRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary_Offline.dbo.eRollTran rt
			), cteReadRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary.dbo.eRollTran rt
				LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteWriteRollTran
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteReadRollTran
			)
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mAgent ag on rt.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				AND		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				AND		(ag.wLineGrp=@sLineGrp or ag.wViewGrp=@sLineGrp)
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '') 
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
						
		IF @pType = 'ADD' and @pShowType=''
		BEGIN
			
			SELECT @sIOU = ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','PO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
				FROM RollsMary.dbo.eIOUTran iou WITH (NOLOCK) 
				INNER join RollsMary.dbo.mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
				INNER JOIN RollsMary.dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
				INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
				WHERE (wTranType in ('SO', 'SR', 'IO','PO', 'IR', 'CIO', 'CIR','PR'))
				And (wDate<@pDate Or 
					(wDate=@pDate And wShift<=@pShift))
				And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
				AND iou.wCompNo=@pCompNo 
				AND iou.wCageCodeIn =@pCageCodeIn 
				AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')

			SET @sIOU = ISNULL(@sIOU, 0)
			
			--- IOU
			--SET @sIOU = ISNULL((
			--	SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO') THEN 1 ELSE -1 END) * wAmount),0) / 10000
			--		FROM eIOUTran iou WITH (NOLOCK) 
			--		INNER join mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
			--		INNER JOIN dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
			--		INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
			--		WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR'))
			--		And (wDate<@pDate Or 
			--			(wDate=@pDate And wShift<=@pShift))
			--		And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
			--		AND iou.wCompNo=@pCompNo 
			--		AND iou.wCageCodeIn =@pCageCodeIn 
			--		AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
			--	),0) 				
			--- 現金借貸
			SET @sIOU = @sIOU + ISNULL((
				SELECT ISNULL(SUM((CASE WHEN wTranType in ('SO','IO','CIO','TSO','CWO') THEN 1 ELSE -1 END) * wAmountHKD),0) / 10000
					FROM RollsMary.dbo.eSpecialIOUTran iou WITH (NOLOCK) 
					INNER JOIN RollsMary.dbo.mAgent ag on iou.wAgentCodeIn = ag.wAgentCodeIn 
					INNER JOIN RollsMary.dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
					WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR', 'TSO', 'TSR', 'CWO', 'CWR'))
					And iou.wType ='C'
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp Or ag.wViewGrp=@sLineGrp) 
					AND iou.wCompNo=@pCompNo 
					AND iou.wCageCodeIn =@pCageCodeIn
					AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				),0)
		END
	END
	ELSE
	BEGIN
		IF @pShowType =''
		BEGIN
			WITH cteRollTranDtl AS (
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary_Offline.dbo.eRollTranDtl rd
				UNION ALL
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary.dbo.eRollTranDtl rd
			), cteWriteRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary_Offline.dbo.eRollTran rt
			), cteReadRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary.dbo.eRollTran rt
				LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteWriteRollTran
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteReadRollTran
			)
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN RollsMary.dbo.mChip mc ON rt.wChipCode = mc.wChipCode AND mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wStatus = 'A'
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = ''
				--AND		((ISNULL(rt.wShowType,'') IN ('', 'E')) OR (@pCounterChipCode = 'HKDCNYT' AND @pCompNo = 52) OR (@pCompNo = 53)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				AND		((ISNULL(rt.wShowType,'') IN ('', 'E') AND @sIsGroupCompSet = '') OR @sIsGroupCompSet = 'Y')  
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')					
				group by rd.wDate, rd.wShift 
		END
		ELSE IF @pShowType = 'EAB'  OR @pShowType = 'TAB' --	2018-08-13 OP#20985 拆分出了好E投櫃數表 'BE','E'
		BEGIN
			WITH cteRollTranDtl AS (
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
	               rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
	               rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
	               rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary_Offline.dbo.eRollTranDtl rd
				UNION ALL
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
	               rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
	               rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
	               rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary.dbo.eRollTranDtl rd
			), cteWriteRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
	               rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
	               rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
	               rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
	               rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary_Offline.dbo.eRollTran rt
			), cteReadRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
	               rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
	               rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
	               rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
	               rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary.dbo.eRollTran rt
				LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
	               wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
	               wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
	               wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
	               wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteWriteRollTran
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
	               wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
	               wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
	               wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
	               wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteReadRollTran
			)
		    INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = '' 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((@pShowType='EAB'  OR @pShowType = 'TAB') And isnull(rt.wShowType,'') IN ('BE','E') AND @sIsGroupCompSet = '')
				--AND		((rc.wCounterChipCode != 'HKDCNYT' AND rt.wCompNo != 52)) --柬埔寨櫃數表電AB數合併，B數櫃不會出電B
				--AND		(rt.wCompNo != 53) --星城全部貨幣都歸A數櫃
				group by rd.wDate, rd.wShift 
		END
		ELSE
		BEGIN
			WITH cteRollTranDtl AS (
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary_Offline.dbo.eRollTranDtl rd
				UNION ALL
				SELECT rd.RowID, rd.wCompNo, rd.wCageCodeIn, rd.wTranNo, rd.wSeqNo, rd.wDate, rd.wShift, rd.wPeriodCodeIn, rd.wRollDateTime, rd.wCashType, rd.wRolling, rd.wDailyBal,
                       rd.wMthBal, rd.wRemark, rd.wSetType, rd.wUpdBy, rd.wUpdDt, rd.wPrtPage, rd.wPrtRow, rd.wRollTranBal, rd.wIOURefNo, rd.wSettleInstantTranNo, rd.wYear, rd.wMonth,
                       rd.wAgentCodeIn, rd.wCageDailyBal, rd.wCageMthBal, rd.wCurrCode, rd.wFxRate, rd.wIsMthInterestRoll, rd.wIsLocalCapital, rd.wAuthBy, rd.wFxRateChip, rd.wRollingHKD,
                       rd.wTelbSessionID, rd.wRollSource, rd.wGuid, rd.wArchive
				FROM RollsMary.dbo.eRollTranDtl rd
			), cteWriteRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary_Offline.dbo.eRollTran rt
			), cteReadRollTran AS (
				SELECT rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn,
                       rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,
                       rt.wAgentStaffName, rt.wSettleInstantTranNo, rt.wIsOperateTran, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wFxRate, rt.wIsPotentialAgent, rt.wPotentialFollowUpBy, rt.wPotentialFollowUpDt,
                       rt.wTableType, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, rt.wShowType, rt.wTelbSessionID, rt.wCustType, rt.wPlayType, rt.wIsSCGunner, rt.wPointSettleType,
                       rt.wTableCheckOutAmt, rt.wTips, rt.wWinLoss, rt.wGuid, rt.wArchive, rt.wIsSkipNation, rt.wSettleCurrCode
				FROM RollsMary.dbo.eRollTran rt
				LEFT JOIN cteWriteRollTran wrt ON wrt.wTranNo = rt.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteWriteRollTran
				UNION ALL
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn,
                       wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt,
                       wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt,
                       wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType,
                       wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode
				FROM cteReadRollTran
			)
			INSERT INTO #tmpRollSum (wDate, wShift, wRolling)
			SELECT rd.wDate, rd.wShift, SUM(rd.wRolling) /10000 
				FROM cteRollTranDtl rd WITH (nolock)
					INNER JOIN cteRollTran rt WITH (nolock) on rd.wTranNo = rt.wTranNo 
					INNER JOIN RollsMary.dbo.mCompany mcamp ON rt.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wChipCode = rt.wChipCode AND rc.wCurrCode = rt.wCurrCode AND rc.wShowType = ISNULL(rt.wShowType,'')
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = rt.wAgentCodeIn
				WHERE	((rd.wDate >= @sStartDate and rd.wDate < @pDate) or
						(rd.wDate = @pDate and rd.wShift <= @pShift) )
				and		rt.wCompNo = @pCompNo
				AND		rd.wCageCodeIn = @pCageCodeIn
				--AND		rt.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
				AND		ISNULL(tal.rAgentCodeIn,'') = '' 
				AND		(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				AND		((isnull(rt.wShowType,'')=@pShowType Or (@pShowType='B' And isnull(rt.wShowType,'') IN ('BX','BG','BE'))) AND @sIsGroupCompSet = '')  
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
					FROM RollsMary.dbo.eIOUTran iou WITH (NOLOCK) 
					INNER JOIN RollsMary.dbo.mAgent ag WITH (NOLOCK) on iou.wAgentCodeIn = ag.wAgentCodeIn 
					INNER JOIN RollsMary.dbo.mCompany mcamp ON iou.wCompNo = mcamp.wCompNo
					INNER JOIN #sRollCombo rc ON rc.wLocationGrp = mcamp.wLocationGrp AND rc.wCurrCode = iou.wCurrCode
					LEFT JOIN #TmpAgentLineGrp tal ON tal.rAgentCodeIn = iou.wAgentCodeIn
					WHERE (wTranType in ('SO', 'SR', 'IO', 'IR', 'CIO', 'CIR','PO','PR'))
					And (wDate<@pDate Or 
						(wDate=@pDate And wShift<=@pShift))
					And (@sLineGrp='' OR ag.wLineGrp=@sLineGrp OR ag.wViewGrp=@sLineGrp) AND iou.wCompNo=@pCompNo AND iou.wCageCodeIn =@pCageCodeIn 
					--AND iou.wAgentCodeIn NOT IN (SELECT b.rAgentCodeIn FROM #TmpAgentLineGrp b)
					AND ISNULL(tal.rAgentCodeIn,'') = ''
					AND	(rc.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
				),0) 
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
			--	),0)
		END

	END
	
	SET @sNNChipMth_BF  = (SELECT wNNChip_Cur FROM #sCounterBal WITH (NOLOCK)
					WHERE wDate = DATEADD(DAY,-1,@sStartDate) AND wShift=3 AND isnull(wShowType,'')=@sCounterBalShowType)
	
	IF @pType = 'ADD'
	BEGIN
		SET @sNNChip_Buy = 0
	END
	ELSE
	BEGIN
		WITH cteCounterBalDtl AS (
			SELECT cbd.RowID, cbd.wCompNo, cbd.wCageCodeIn, cbd.wTranNo, cbd.wCurDateTime, cbd.wItemCode, cbd.wChipCode, cbd.wAmount, cbd.wUpdBy, cbd.wUpdDt, cbd.wPeriodCodeIn,
				cbd.wRemark, cbd.wCurrCode, cbd.wFxRate 
			FROM RollsMary_Offline.dbo.eCounterBalDtl cbd
			UNION ALL
			SELECT cbd.RowID, cbd.wCompNo, cbd.wCageCodeIn, cbd.wTranNo, cbd.wCurDateTime, cbd.wItemCode, cbd.wChipCode, cbd.wAmount, cbd.wUpdBy, cbd.wUpdDt, cbd.wPeriodCodeIn,
				cbd.wRemark, cbd.wCurrCode, cbd.wFxRate
			FROM RollsMary.dbo.eCounterBalDtl cbd
		), cteWriteCounterBal AS (
			SELECT cb.RowID, cb.wCompNo, cb.wCageCodeIn, cb.wTranNo, cb.wDate, cb.wCurDateTime, cb.wShift, cb.wCounter, cb.wCompCapital, cb.wCompCapital_Lend, cb.wNNChip_Cur,
                   cb.wNNChip_Safes, cb.wNNChip_BF, cb.wNNChip_Buy, cb.wCChip_Cur, cb.wCChip_Safes, cb.wCChip_BF, cb.wCash, cb.wCheque, cb.wRolling_Cur, cb.wIOU, cb.wStoreChip_CC,
                   cb.wStoreChip_NN, cb.wStoreChip_Lend, cb.wRollingBalAmt, cb.wCounterBalAmt, cb.wLineGrp, cb.wLastUpdateTime, cb.wUpdBy, cb.wUpdDt, cb.wPeriodCodeIn, cb.wCurrCode,
                   cb.wFxRate, cb.wShowType, cb.wChipCode, cb.wCounterChipCode 
			FROM RollsMary_Offline.dbo.eCounterBal cb
		), cteReadCounterBal AS (
			SELECT cb.RowID, cb.wCompNo, cb.wCageCodeIn, cb.wTranNo, cb.wDate, cb.wCurDateTime, cb.wShift, cb.wCounter, cb.wCompCapital, cb.wCompCapital_Lend, cb.wNNChip_Cur,
                   cb.wNNChip_Safes, cb.wNNChip_BF, cb.wNNChip_Buy, cb.wCChip_Cur, cb.wCChip_Safes, cb.wCChip_BF, cb.wCash, cb.wCheque, cb.wRolling_Cur, cb.wIOU, cb.wStoreChip_CC,
                   cb.wStoreChip_NN, cb.wStoreChip_Lend, cb.wRollingBalAmt, cb.wCounterBalAmt, cb.wLineGrp, cb.wLastUpdateTime, cb.wUpdBy, cb.wUpdDt, cb.wPeriodCodeIn, cb.wCurrCode,
                   cb.wFxRate, cb.wShowType, cb.wChipCode, cb.wCounterChipCode 
			FROM RollsMary.dbo.eCounterBal cb
			LEFT JOIN cteWriteCounterBal wcb ON wcb.RowID = cb.RowID
			WHERE wcb.RowID IS NULL
		), cteCounterBal AS (
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
                   wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
                   wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
                   wFxRate, wShowType, wChipCode, wCounterChipCode 
			FROM cteWriteCounterBal
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
                   wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
                   wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
                   wFxRate, wShowType, wChipCode, wCounterChipCode 
			FROM cteReadCounterBal
		)
		SELECT @sNNChip_Buy = SUM(cbd.wAmount)/10000
		FROM cteCounterBalDtl cbd WITH (NOLOCK) 
		INNER JOIN cteCounterBal cb WITH (NOLOCK) 
		ON cbd.wTranNo = cb.wTranNo AND cb.wChipCode = cbd.wChipCode
		WHERE wItemCode IN ('BUYCHIP', 'EB_ROLLING') AND cbd.wTranNo = @sTranNo
		AND cbd.wCompNo=@pCompNo AND cbd.wCageCodeIn =@pCageCodeIn 
		AND	(cb.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')

		SET @sNNChip_Buy = ISNULL(@sNNChip_Buy, 0)

		--SET @sNNChip_Buy = ISNULL((SELECT SUM(cbd.wAmount)/10000 
		--FROM eCounterBalDtl cbd WITH (NOLOCK) 
		--INNER JOIN dbo.eCounterBal cb WITH (NOLOCK) 
		--ON cbd.wTranNo = cb.wTranNo AND cb.wChipCode = cbd.wChipCode
		--WHERE wItemCode = 'BUYCHIP' AND cbd.wTranNo = @sTranNo
		--AND cbd.wCompNo=@pCompNo AND cbd.wCageCodeIn =@pCageCodeIn 
		--AND	(cb.wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '')
		--),0)
	END
	

	----銀頭比對
	--SET @sCounterBalAmt = 	( @sNNChip_Cur +  ISNULL(@sNNChip_Safes,0) + @sCChip_Cur + @sIOU +  @sCChip_Safes + @sCash) - 
	--						(@sCompCapital_Lend + @sCompCapital + @sStoreChip_Lend)
	
	----轉碼比對
	--SET @sRollingBalAmt = (ISNULL(@sCChip_BF,0) + ISNULL(@sNNChip_BF,0) + ISNULL(@sNNChip_Buy,0) - ISNULL(@sRollingShift,0)) - ( ISNULL(@sNNChip_Cur,0) + ISNULL(@sNNChip_Safes,0))
	--銀頭比對
	--select  @sNNChip_Cur,@sCChip_Cur,@sIOU * 10000,@sCash
	SET @sCounterBalAmt = 	CONVERT(NUMERIC (22,5),(( 
							CAST(@sNNChip_Cur/10000 AS NUMERIC(20,5)) + 
							CAST(@sCChip_Cur/10000 AS NUMERIC(20,5)) + 
							CAST(@sIOU  AS NUMERIC(20,5)) + 
							CAST(@sCash/10000 AS NUMERIC(20,5))) - 
							(
							CAST(@sCompCapital_Lend/10000 AS NUMERIC(20,5)) + 
							CAST(@sCompCapital/10000 AS NUMERIC(20,5)) + 
							CAST(@sStoreChip_Lend/10000 AS NUMERIC(20,5)))) )
	
	--select @sNNChip_Cur,@sCChip_Cur,(@sIOU * 10000), @sCash,@sCompCapital_Lend, @sCompCapital, @sStoreChip_Lend
	
	--select ISNULL(@sNNChip_BF/10000,0),ISNULL(@sNNChip_Buy,0),ISNULL(@sRollingShift,0),  ISNULL(@sNNChip_Cur/10000,0)
	
	--轉碼比對
	SET @sRollingBalAmt = ( ISNULL(@sNNChip_BF/10000,0) + ISNULL(@sNNChip_Buy,0) - ISNULL(@sRollingShift,0)) - ( ISNULL(@sNNChip_Cur/10000,0));

--select @sNNChip_BF,@sNNChip_Buy,@sRollingShift,@sNNChip_Cur 

	WITH cteCounterBalDtl AS (
		SELECT cbd.RowID, cbd.wCompNo, cbd.wCageCodeIn, cbd.wTranNo, cbd.wCurDateTime, cbd.wItemCode, cbd.wChipCode, cbd.wAmount, cbd.wUpdBy, cbd.wUpdDt, cbd.wPeriodCodeIn,
			cbd.wRemark, cbd.wCurrCode, cbd.wFxRate 
		FROM RollsMary_Offline.dbo.eCounterBalDtl cbd
		UNION ALL
		SELECT cbd.RowID, cbd.wCompNo, cbd.wCageCodeIn, cbd.wTranNo, cbd.wCurDateTime, cbd.wItemCode, cbd.wChipCode, cbd.wAmount, cbd.wUpdBy, cbd.wUpdDt, cbd.wPeriodCodeIn,
			cbd.wRemark, cbd.wCurrCode, cbd.wFxRate
		FROM RollsMary.dbo.eCounterBalDtl cbd
	), cteWriteCounterBal AS (
		SELECT cb.RowID, cb.wCompNo, cb.wCageCodeIn, cb.wTranNo, cb.wDate, cb.wCurDateTime, cb.wShift, cb.wCounter, cb.wCompCapital, cb.wCompCapital_Lend, cb.wNNChip_Cur,
                cb.wNNChip_Safes, cb.wNNChip_BF, cb.wNNChip_Buy, cb.wCChip_Cur, cb.wCChip_Safes, cb.wCChip_BF, cb.wCash, cb.wCheque, cb.wRolling_Cur, cb.wIOU, cb.wStoreChip_CC,
                cb.wStoreChip_NN, cb.wStoreChip_Lend, cb.wRollingBalAmt, cb.wCounterBalAmt, cb.wLineGrp, cb.wLastUpdateTime, cb.wUpdBy, cb.wUpdDt, cb.wPeriodCodeIn, cb.wCurrCode,
                cb.wFxRate, cb.wShowType, cb.wChipCode, cb.wCounterChipCode 
		FROM RollsMary_Offline.dbo.eCounterBal cb
	), cteReadCounterBal AS (
		SELECT cb.RowID, cb.wCompNo, cb.wCageCodeIn, cb.wTranNo, cb.wDate, cb.wCurDateTime, cb.wShift, cb.wCounter, cb.wCompCapital, cb.wCompCapital_Lend, cb.wNNChip_Cur,
                cb.wNNChip_Safes, cb.wNNChip_BF, cb.wNNChip_Buy, cb.wCChip_Cur, cb.wCChip_Safes, cb.wCChip_BF, cb.wCash, cb.wCheque, cb.wRolling_Cur, cb.wIOU, cb.wStoreChip_CC,
                cb.wStoreChip_NN, cb.wStoreChip_Lend, cb.wRollingBalAmt, cb.wCounterBalAmt, cb.wLineGrp, cb.wLastUpdateTime, cb.wUpdBy, cb.wUpdDt, cb.wPeriodCodeIn, cb.wCurrCode,
                cb.wFxRate, cb.wShowType, cb.wChipCode, cb.wCounterChipCode 
		FROM RollsMary.dbo.eCounterBal cb
		LEFT JOIN cteWriteCounterBal wcb ON wcb.RowID = cb.RowID
		WHERE wcb.RowID IS NULL
	), cteCounterBal AS (
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
                wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
                wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
                wFxRate, wShowType, wChipCode, wCounterChipCode 
		FROM cteWriteCounterBal
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift, wCounter, wCompCapital, wCompCapital_Lend, wNNChip_Cur,
                wNNChip_Safes, wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCChip_BF, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC,
                wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, wCounterBalAmt, wLineGrp, wLastUpdateTime, wUpdBy, wUpdDt, wPeriodCodeIn, wCurrCode,
                wFxRate, wShowType, wChipCode, wCounterChipCode 
		FROM cteReadCounterBal
	), cteTranNoLst AS (
		SELECT b.wTranNo, b.wChipCode FROM cteCounterBal b WITH (NOLOCK) WHERE b.wLineGrp=@sLineGrp AND b.wDate BETWEEN @sStartDate AND @sEndDate 
		AND	(wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
		AND isnull(wShowType,'')=@sCounterBalShowType 
	)
	SELECT @sMthBuyChipTot = SUM(wAmount)/10000
	FROM cteCounterBalDtl bd WITH (NOLOCK) 
	INNER JOIN cteTranNoLst ctn ON ctn.wChipCode = bd.wChipCode AND ctn.wTranNo = bd.wTranNo
	WHERE wItemCode IN ('BUYCHIP', 'EB_ROLLING')
		AND wCompNo=@pCompNo 
		AND wCageCodeIn =@pCageCodeIn;

	SET @sMthBuyChipTot = ISNULL(@sMthBuyChipTot, 0);

	--SET @sMthBuyChipTot = ISNULL(
	--		(SELECT SUM(wAmount)/10000 FROM eCounterBalDtl bd WITH (NOLOCK) 
	--			WHERE wItemCode = 'BUYCHIP' AND 
	--				wTranNo IN (SELECT b.wTranNo FROM eCounterBal b WITH (NOLOCK) WHERE b.wLineGrp=@sLineGrp AND b.wDate BETWEEN @sStartDate AND @sEndDate 
	--					AND	(wCounterChipCode = @pCounterChipCode OR ISNULL(@pCounterChipCode,'') = '') 
	--					AND isnull(wShowType,'')=@pShowType 
	--					AND b.wChipCode = bd.wChipCode ) 
	--				AND wCompNo=@pCompNo AND wCageCodeIn =@pCageCodeIn),0)

	SET @sCounterBalNoIOU		= (@sCompCapital-  @sCompCapital_Lend - @sStoreChip_Lend) /10000
	SET @sCanUsedCompCapital	= (@sCompCapital+  @sCompCapital_Lend + @sStoreChip_Lend) /10000

	IF @pType = 'ADD'
	BEGIN
		EXEC [dbo].[spaGetRowID] @pCompNo,'eCounterBal',0,@sRowID OUTPUT

		SET @sTranNo = CONVERT(NVARCHAR,@sRowID)

		INSERT INTO RollsMary_Offline.dbo.eCounterBal(RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift,wCounter, wLineGrp, wCompCapital, wCompCapital_Lend, wNNChip_Cur, wNNChip_Safes, 
                      wNNChip_BF, wNNChip_Buy, wCChip_Cur, wCChip_Safes, wCash, wCheque, wRolling_Cur, wIOU, wStoreChip_CC, wStoreChip_NN, wStoreChip_Lend, wRollingBalAmt, 
                      wCounterBalAmt, wLastUpdateTime, wUpdBy, wUpdDt,wPeriodCodeIn,wCurrCode,wFxRate, wShowType, wChipCode, wCounterChipCode)
		SELECT @sRowID,@pCompNo,@pCageCodeIn,@sTranNo,@pDate,GETDATE(),@pShift,'1',@sLineGrp,@sCompCapital,@sCompCapital_Lend, @sNNChip_Cur, @sNNChip_Safes, 
                      @sNNChip_BF, @sNNChip_Buy, @sCChip_Cur, @sCChip_Safes, @sCash, @sCheque, @sRolling_Cur, @sIOU, @sStoreChip_CC, @sStoreChip_NN, @sStoreChip_Lend, @sRollingBalAmt, 
                      @sCounterBalAmt, GETDATE(), ISNULL(@pUpdBy,0), GETDATE(),@sPeriodCodeIn,@sCurrCode, null, @sCounterBalShowType, @sChipCode, @pCounterChipCode
		
		--Add SyncQ, not in used anymore
		--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
		--+ ' wTranNo=' + CONVERT(NVARCHAR,@sTranNo) 
		--SET @sSyncQ_LastUpdDt = getdate();
		--EXEC spaInsertSyncQ @pCompNo, 'eCounterBal', @sSyncQ_Filter, 0, 0, @sSyncQ_LastUpdDt;

		--Offline Tran Dtl Row Mapping
		INSERT INTO #sDataSet_OfflineRIDMapping
				(	RowID ,
			        wHeadTranDtlRID ,
					wTailTranDtlRID ,
				    wTableName ,
				    wOfflineRID ,
				    wMappingStr ,
				    wOnlineRID ,
					wIsDeleted
				)
		VALUES  (	0 , -- RowID - bigint
				    0 , -- wHeadTranDtlRID - bigint
			        0 , -- wTailTranDtlRID - bigint
				    'eCounterBal' , -- wTableName - varchar(50)
				    @sRowID , -- wOfflineRID - bigint
				    CAST(@sRowID AS VARCHAR(50)) , -- wMappingStr - varchar(50)
				    0 ,  -- wOnlineRID - bigint
					'Y' -- wIsDeleted - char(1)
				);

	END
	ELSE IF @pType = 'UPD'
	BEGIN
		IF (((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eCounterBal ecb WHERE wCompNo=@pCompNo AND wTranNo=@pTranNo AND wCageCodeIn=@pCageCodeIn) = 0) AND
		((SELECT COUNT(*) FROM RollsMary.dbo.eCounterBal ecb WHERE wCompNo=@pCompNo AND wTranNo=@pTranNo AND wCageCodeIn=@pCageCodeIn) > 0))
			BEGIN
				INSERT INTO RollsMary_Offline.dbo.eCounterBal
				        ( RowID ,
				          wCompNo ,
				          wCageCodeIn ,
				          wTranNo ,
				          wDate ,
				          wCurDateTime ,
				          wShift ,
				          wCounter ,
				          wCompCapital ,
				          wCompCapital_Lend ,
				          wNNChip_Cur ,
				          wNNChip_Safes ,
				          wNNChip_BF ,
				          wNNChip_Buy ,
				          wCChip_Cur ,
				          wCChip_Safes ,
				          wCChip_BF ,
				          wCash ,
				          wCheque ,
				          wRolling_Cur ,
				          wIOU ,
				          wStoreChip_CC ,
				          wStoreChip_NN ,
				          wStoreChip_Lend ,
				          wRollingBalAmt ,
				          wCounterBalAmt ,
				          wLineGrp ,
				          wLastUpdateTime ,
				          wUpdBy ,
				          wUpdDt ,
				          wPeriodCodeIn ,
				          wCurrCode ,
				          wFxRate ,
				          wShowType ,
				          wChipCode ,
				          wCounterChipCode
				        )
				SELECT ecb.RowID ,
                       ecb.wCompNo ,
                       ecb.wCageCodeIn ,
                       ecb.wTranNo ,
                       ecb.wDate ,
                       ecb.wCurDateTime ,
                       ecb.wShift ,
                       ecb.wCounter ,
                       ecb.wCompCapital ,
                       ecb.wCompCapital_Lend ,
                       ecb.wNNChip_Cur ,
                       ecb.wNNChip_Safes ,
                       ecb.wNNChip_BF ,
                       ecb.wNNChip_Buy ,
                       ecb.wCChip_Cur ,
                       ecb.wCChip_Safes ,
                       ecb.wCChip_BF ,
                       ecb.wCash ,
                       ecb.wCheque ,
                       ecb.wRolling_Cur ,
                       ecb.wIOU ,
                       ecb.wStoreChip_CC ,
                       ecb.wStoreChip_NN ,
                       ecb.wStoreChip_Lend ,
                       ecb.wRollingBalAmt ,
                       ecb.wCounterBalAmt ,
                       ecb.wLineGrp ,
                       ecb.wLastUpdateTime ,
                       ecb.wUpdBy ,
                       ecb.wUpdDt ,
                       ecb.wPeriodCodeIn ,
                       ecb.wCurrCode ,
                       ecb.wFxRate ,
                       ecb.wShowType ,
                       ecb.wChipCode ,
                       ecb.wCounterChipCode
				FROM RollsMary.dbo.eCounterBal ecb
				WHERE wCompNo=@pCompNo AND wTranNo=@pTranNo AND wCageCodeIn=@pCageCodeIn;

				--Offline Tran Dtl Row Mapping
				INSERT INTO #sDataSet_OfflineRIDMapping
						(	RowID ,
							wHeadTranDtlRID ,
							wTailTranDtlRID ,
							wTableName ,
							wOfflineRID ,
							wMappingStr ,
							wOnlineRID ,
							wIsDeleted
						)
				SELECT	0,
						0,
						0,
						'eCounterBal',
						ecb.RowID,
						CAST(@sRowID AS VARCHAR(50)) , -- wMappingStr - varchar(50)
						0 ,
						'Y'
				FROM RollsMary.dbo.eCounterBal ecb
				WHERE wCompNo=@pCompNo AND wTranNo=@pTranNo AND wCageCodeIn=@pCageCodeIn;
			END;
		
		UPDATE RollsMary_Offline.dbo.eCounterBal SET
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
		--EXEC spaInsertSyncQ @pCompNo, 'eCounterBal', @sSyncQ_Filter, 0, 0, @sSyncQ_LastUpdDt;
	END	

	IF @pType = 'ADD' OR @pType = 'UPD'
	BEGIN
		-- Start Alfred Offline Output 20180314
		IF @pType = 'ADD'
		BEGIN
			SET @pOfflineParamUpdateXML = (
				SELECT @sRowID AS RowID FOR XML RAW('Record'), ROOT('DataSet')
			);
		END
		-- End Alfred Offline Output 20180314

		-- Start Offline Tran Dtl Row Mapping Output 20180424
		SET @pOfflineRIDMappingXML = (
			SELECT sdsorm.RowID ,
					sdsorm.wHeadTranDtlRID ,
					sdsorm.wTailTranDtlRID ,
					sdsorm.wTableName ,
					sdsorm.wOfflineRID ,
					sdsorm.wMappingStr ,
					sdsorm.wOnlineRID ,
					sdsorm.wIsDeleted
			FROM #sDataSet_OfflineRIDMapping sdsorm
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		-- End Offline Tran Dtl Row Mapping Output 20180424
	END;

ExitGet:
	SELECT 
		ISNULL(CONVERT(NVARCHAR(20),@sRowID),0)		AS RowID,
		ISNULL(@sCompCapital,0) / 10000				AS rCompCapital,
		ISNULL(@sCompCapital_Lend,0)/ 10000			AS rCompCapital_Lend,
		ISNULL(@sNNChip_Cur,0) / 10000				AS rNNChip_Cur,
		ISNULL(@sNNChip_Safes,0)					AS rNNChip_Safes,
		ISNULL(@sNNChip_BF,0)/10000				AS rNNChip_BF,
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
	IF OBJECT_ID('tempdb..#sCounterBal') IS NOT NULL
		DROP TABLE #sCounterBal
	IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
		DROP TABLE #sDataSet_OfflineRIDMapping
END

GO
