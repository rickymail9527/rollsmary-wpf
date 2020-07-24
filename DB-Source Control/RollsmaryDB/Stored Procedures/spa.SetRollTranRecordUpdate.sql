SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetRollTranRecordUpdate]
(
	@pSessionInfo	nvarchar(255),    
	@pRowCompNo		int,
	@pXML		    XML,
	@pRtnCode		int =-1 output,
	@pErrMessage	nvarchar(2000) OUTPUT
    
	/*
		Call from [spa].[SetProcessRollTranDtlUpd], 版面: 轉碼管理
	*/
)
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ 
	
BEGIN TRY
	DECLARE @vProc nvarchar(50) = 'spa.eRollTranRecordUpdate', @vKey bigint, @vCheck int, @vNow datetime = getdate(), @vAllowCreate int, @vAllowRead int, @vAllowUPDATE int
			,@vAllowDelete int, @wRecordState int, @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10), @key int
			,@vCount int, @RowID bigint, @wCompNo int,	@wCageCodeIn varchar(14), @wTranNo varchar(14),@wSeqNo int,@wDate datetime,@wShift char(1) ,@wRollDateTime datetime2
			,@wRolling decimal(22,4),@wDailyBal decimal(22,4),@wMthBal decimal(22,4), @wRemark nvarchar(100), @wSetType nvarchar(5), @wUpdBy bigint, @wUpdDt DATETIME2
            
			,@wRollInputCash decimal(18,4), @wRollInputCapital decimal(18,4),@wRollInputIOU decimal(18,4),@wRollInputCIOU decimal(18,4),@wRollInputMIOU decimal(18,4),@wIOURefNo nvarchar(15),@sRollTranRowNo bigint
			,@sRollTranRolling float, @sRollTranDtlRowNo bigint, @sLastRollTranDtlRowNo bigint, @sRollTranDtlRatioRowNo BIGINT

			,@sTotalCash float,@sTotalCapital float, @sTotalIOU float,@sTotalCIOU float,@sTotalMIO float, @sTotalAll FLOAT
			,@sRollRatioCash float, @sRollRatioCapital float, @sRollRatioIOU float, @sRollRatioCIOU float, @sRollRatioMIO float,@sRowRollTotal FLOAT
			,@sLastCashRatio float,@sLastCapitalRatio float,@sLastIOURatio float, @sLastCIOURatio float, @sLastMIORatio float, @wRollTranRolling FLOAT

			,@wAgentCodeIn varchar(14),@wCardCode nvarchar(5), @sOldRolling float, @sPeriodCodeIn varchar(14)
			,@sRollingKeyChange float,@wCashAmt float, @wCapitalAmt float, @wIOUAmt float, @wCIOUAmt float, @wMIOAmt float
			,@wCashRatioAmt float, @wCapitalRatioAmt float, @wIOURatioAmt FLOAT ,@wCIOURatioAmt FLOAT, @wMIORatioAmt FLOAT
			,@wCashRatio float, @wCapitalRatio FLOAT,@wIOURatio float, @wCIOURatio float, @wMIORatio FLOAT
			,@wStatus varchar(2), @wStatus_Place varchar(2), @wRollSource VARCHAR(15), @wSettleCurrCode VARCHAR(3)

	DECLARE @sDocHandle	INT,
			@sBeginTranCount INT = 0,
			@wAuthBy bigint,
			@wIsMthInterestRoll char(1),
			@wIsLocalCapital char(1),
			@wCustType char(1),
			@wCurrCode varchar(3),
			@wChipCode varchar(10),
			@wFxRate decimal(12,6),
			@wFxRateChip decimal(18, 6),
			@wPeriodCodeIn char(14),
			@wPlayType varchar(10);

	DECLARE @keyList table (wKeyCol bigint);
	SET @sBeginTranCount = @@trancount;

	DECLARE @tbl TABLE(
		RowID				BIGINT        NULL,		
		wCageCodeIn			VARCHAR(14)   NULL,
		wTranNo				VARCHAR(14)   NULL,
		wSeqNo				INT           NULL,		
		wShift				CHAR (1)  NULL,		
		wRolling			decimal(22,4) NULL,
		wDailyBal			decimal(22,4) NULL,
		wMthBal				decimal(22,4) NULL,
		wRemark				NVARCHAR (100) NULL,		
		wUpdBy				BIGINT        NULL,
		wUpdDt				datetime2     NULL,
		wRollInputCash      decimal(18,4) NULL,
		wRollInputCapital   decimal(18,4) NULL,
		wRollInputIOU       decimal(18,4) NULL,
		wRollInputCIOU      decimal(18,4) NULL,
		wRollInputMIOU      decimal(18,4) NULL,
		wIOURefNo           VARCHAR (15)  NULL,
		wAuthBy				BIGINT        NULL,
		wIsMthInterestRoll	char(1)		  NULL,
		wIsLocalCapital		char(1)		  NULL,
		wCustType			char(1)		  NULL,
		wCurrCode			varchar(3)	  NULL,
		wChipCode			VARCHAR (10)  NULL,
		wPeriodCodeIn		varchar (14)  NULL,
		wPlayType			varchar(10)	  NULL,
		wRecordState        INT           NULL,
		wRowNum				bigint		  NULL,
		wStatus				varchar(2)	  NULL,
		wStatus_Place		varchar(2)	  NULL,
		wRollSource			VARCHAR(15)	  NULL,
		wSettleCurrCode		VARCHAR(3)	  NULL
	);

	DECLARE @tRollTranYearMthLst TABLE
    (
		RowID int,
    	wYear VARCHAR(4),
		wMonth VARCHAR(2)
    );

	--SELECT @pXML

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	 
	INSERT INTO @tbl(wRowNum, RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU
		,wRollInputCIOU, wRollInputMIOU, wIOURefNo, wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource, wSettleCurrCode)
	SELECT ROW_NUMBER() OVER(ORDER BY RowID), 
	    RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU, wRollInputCIOU, wRollInputMIOU, wIOURefNo
		,wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource, wSettleCurrCode
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RowID bigint, wCageCodeIn varchar(14), wTranNo varchar(14), wSeqNo int, wShift char(1), wRolling decimal(22,4), wDailyBal decimal(22,4), wMthBal decimal(22,4)
		,wRemark nvarchar(100), wUpdBy bigint, wUpdDt datetime2, wRollInputCash decimal(18,4), wRollInputCapital decimal(18,4), wRollInputIOU decimal(18,4), wRollInputCIOU decimal(18,4), wRollInputMIOU decimal(18,4)
		,wIOURefNo VARCHAR (15), wAuthBy BIGINT, wIsMthInterestRoll char(1), wIsLocalCapital char(1), wCustType char(1), wCurrCode varchar(3), wChipCode VARCHAR (10),wPeriodCodeIn varchar (14)
		,wPlayType varchar(10), wRecordState INT, wStatus varchar(2), wStatus_Place	varchar(2), wRollSource VARCHAR(15), wSettleCurrCode VARCHAR(3)
	)

   	SELECT TOP 1 @RowID = RowID, @wCageCodeIn = wCageCodeIn, @wTranNo = wTranNo, @wSeqNo = wSeqNo, @wShift = wShift, @wRolling = ISNULL(wRolling, 0), @wDailyBal = wDailyBal
		,@wMthBal = wMthBal, @wRemark = wRemark, @wUpdBy = wUpdBy, @wUpdDt = wUpdDt
		,@wRollInputCash = ISNULL(wRollInputCash, 0), @wRollInputCapital = ISNULL(wRollInputCapital,0),@wRollInputIOU = ISNULL(wRollInputIOU, 0), @wRollInputCIOU = ISNULL(wRollInputCIOU, 0), @wRollInputMIOU = ISNULL(wRollInputMIOU, 0)
		,@wIOURefNo = wIOURefNo, @wAuthBy = wAuthBy, @wIsMthInterestRoll = wIsMthInterestRoll
		,@wIsLocalCapital= wIsLocalCapital, @wCustType = wCustType, @wCurrCode = wCurrCode, @wChipCode = wChipCode, @wPeriodCodeIn = wPeriodCodeIn, @wPlayType = wPlayType
		,@wRecordState = wRecordState, @wStatus = wStatus, @wStatus_Place = wStatus_Place, @wRollSource = wRollSource, @wSettleCurrCode = wSettleCurrCode
		FROM @tbl;
    
	DECLARE @sYearMth AS VARCHAR(6);
	SELECT @sYearMth = dbo.fnGetPeriodCodeInYearMth(@wPeriodCodeIn, 'N', 'N');
	SET @wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0);
    SELECT @wFxRateChip = wFxRate FROM mChipCurrencyPeriod WHERE wChipCode = @wChipCode AND wToCurrCode = @wCurrCode;

	SET @wFxRateChip = ISNULL(@wFxRateChip, 1);
	SET @sRollTranDtlRowNo = @RowID;
	SET @sPeriodCodeIn = NULL 

	SELECT @sPeriodCodeIn = wPeriodCodeIn, @wRollDateTime = wRollDateTime, @wTranNo=wTranNo, @wDate=wDate, @wSetType=wSetType, @sOldRolling = wRolling
		FROM eRollTranDtl WHERE RowID = @sRollTranDtlRowNo 
			
	IF @sPeriodCodeIn IS NULL OR @wTranNo IS NULL BEGIN
		SET @pErrMessage = 'eRollTranDtl not found'
		RAISERROR (@pErrMessage, 11, 1)
	END
		
	SELECT @wAgentCodeIn = wAgentCodeIn, @wCardCode = wCardCode, @wCompNo = wCompNo 
		FROM eRollTran WHERE wTranNo = @wTranNo 

	--SET @sOldRolling = (SELECT wRolling FROM eRollTranDtl WHERE RowID = @sRollTranDtlRowNo )
	SET @sRollingKeyChange = 0

	SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, CHAR(1) AS wActionType INTO #tmpRollTranDtlSourceRatio FROM eRollTranDtlSourceRatio WHERE 1 = 0

	IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END 

	IF @wSetType = 'KEY' BEGIN
		UPDATE eRollTranDtlRatio SET wRollInput = @wRollInputCash WHERE wReferRID = @sRollTranDtlRowNo AND wRollTypeCode='C'
		UPDATE eRollTranDtlRatio SET wRollInput = @wRollInputCapital WHERE wReferRID = @sRollTranDtlRowNo AND wRollTypeCode='S'
		UPDATE eRollTranDtlRatio SET wRollInput = @wRollInputIOU WHERE wReferRID = @sRollTranDtlRowNo AND wRollTypeCode='I'
		UPDATE eRollTranDtlRatio SET wRollInput = @wRollInputCIOU WHERE wReferRID = @sRollTranDtlRowNo AND wRollTypeCode='CI'
		UPDATE eRollTranDtlRatio SET wRollInput = ISNULL(@wRollInputMIOU,0) WHERE wReferRID = ISNULL(@sRollTranDtlRowNo,0) AND wRollTypeCode='MI'

		SET @wRolling = @wRollInputCash + @wRollInputCapital + @wRollInputIOU + @wRollInputCIOU + @wRollInputMIOU
		SET @sRollingKeyChange = @wRolling - @sOldRolling 
	END -- END of 加彩

/* -- Replaced By using setRollTran, SetRollTranDtl
	UPDATE eRollTran 
		SET wRolling += @wRolling - @sOldRolling, 
			wRollingKey += @sRollingKeyChange,
			wUpdBy = @wUpdBy,
			wUpdDt = @wUpdDt,
			wCustType = @wCustType,
			wCurrCode = @wCurrCode,
			wChipCode = @wChipCode,
			wFxRate = @wFxRate,
			wPlayType = @wPlayType,			
			wStatus = @wStatus,
			wOutDateTime = case when @wStatus = 'O' then null else (case when wOutDateTime is not null then wOutDateTime else GetDate() end) end,
			wStatus_Place = case when @wStatus_Place = 'O' then null else @wStatus_Place end
		WHERE wTranNo = @wTranNo;

	UPDATE eRollTranDtl 
		SET wDailyBal += @wRolling - @sOldRolling,
			wMthBal += @wRolling - @sOldRolling,
			wCageDailyBal += @wRolling - @sOldRolling,
			wCageMthBal += @wRolling - @sOldRolling,
			wRollTranBal += @wRolling - @sOldRolling,
			wRolling = @wRolling,
			wRemark = @wRemark,
			wIOURefNo = @wIOURefNo,
			wUpdBy = @wUpdBy,
			wUpdDt = @wUpdDt,
			wAuthBy = @wAuthBy,
			wIsMthInterestRoll = @wIsMthInterestRoll,
			wIsLocalCapital = @wIsLocalCapital	
		WHERE RowID = @sRollTranDtlRowNo;
*/


      -- SetRollTran ----------------------------------------------------------------------------
      SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode,
			 wAgentCodeIn, wCurrCode, wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
			 wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran, wIsGrpFirst, wIsCageFirst,
			 wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign,
			 wRefNoBPlay, wShowType, wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt,
			 wTips, wWinLoss, wGuid, wIsSkipNation, wSettleCurrCode INTO #sUpdRollTran FROM eRollTran WHERE wTranNo = @wTranNo
      UPDATE #sUpdRollTran
          SET wRolling += @wRolling - @sOldRolling, 
              wRollingKey += @sRollingKeyChange,
              wUpdBy = @wUpdBy,
              wUpdDt = @wUpdDt,
              wCustType = @wCustType,
              wCurrCode = @wCurrCode,
              wChipCode = @wChipCode,
              wFxRate = @wFxRate,
              wPlayType = @wPlayType,
              wStatus = @wStatus,
              wOutDateTime = case when @wStatus = 'O' then null else (case when wOutDateTime is not null then wOutDateTime else GetDate() end) end,
              wStatus_Place = case when @wStatus_Place = 'O' then null else @wStatus_Place END,
			  wSettleCurrCode = @wSettleCurrCode
		
      DECLARE
          @sXMLRollTran XML
			
      SET @sXMLRollTran = (SELECT * FROM #sUpdRollTran FOR XML RAW('Record'), ROOT('DataSet')) 
      EXEC spa.SetRollTran 
          @pXML = @sXMLRollTran, -- xml
          @pActionType = 'U', -- char(1)
          @pMainCompNo = @pRowCompNo, -- int
          @pNonceToken = '', -- varchar(64)
          @pRtnTable = 'N', -- char(1)
          @pRtnRowID = 0, -- bigint
          @pErrCode = 0, -- int
          @pErrMsg = N'' -- nvarchar(200)
      -- END SetRollTran ----------------------------------------------------------------------------
      -- SetRollTranDtl ----------------------------------------------------------------------------
      SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn, wRollDateTime, wCashType, wRolling,
			 wDailyBal, wMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wRollTranBal, wIOURefNo,
			 wSettleInstantTranNo, wYear, wMonth, wAgentCodeIn, wCageDailyBal, wCageMthBal, wCurrCode, wFxRate,
			 wIsMthInterestRoll, wIsLocalCapital, wAuthBy, wFxRateChip, wRollingHKD, wTelbSessionID, wRollSource, wGuid, wSettleCurrCode
			 INTO #sUpdRollTranDtl FROM eRollTranDtl WHERE RowID = @sRollTranDtlRowNo 
      update #sUpdRollTranDtl 
          set wDailyBal += @wRolling - @sOldRolling,
              wMthBal += @wRolling - @sOldRolling,
              wCageDailyBal += @wRolling - @sOldRolling,
              wCageMthBal += @wRolling - @sOldRolling,
              wRollTranBal += @wRolling - @sOldRolling,
              wRolling = @wRolling,
			  wCurrCode = @wCurrCode,
              wFxRate = @wFxRate,
			  wRollingHKD = @wRolling * @wFxRateChip * @wFxRate,
              wRemark = @wRemark,
              wIOURefNo = @wIOURefNo,
			  wRollSource =ISNULL( @wRollSource,''),
              wUpdBy = @wUpdBy,
              wUpdDt = @wUpdDt,
              wAuthBy = @wAuthBy,
              wIsMthInterestRoll = @wIsMthInterestRoll,
              wIsLocalCapital = @wIsLocalCapital,
			  wFxRateChip = @wFxRateChip, --wFxRateChip賦值以便Set RollTranDtl 中的 wFxRateChip  Fix R#23340 轉碼細數列表折算港幣時顯示錯誤 (OP#4364)
			  wSettleCurrCode = @wSettleCurrCode  
      DECLARE
          @sXMLRollTranDtl XML
			
      SET @sXMLRollTranDtl = (SELECT * FROM #sUpdRollTranDtl FOR XML RAW('Record'), ROOT('DataSet')) 
      EXEC spa.SetRollTranDtl 
          @pXML = @sXMLRollTranDtl, -- xml
          @pActionType = 'U', -- char(1)
          @pMainCompNo = @pRowCompNo, -- int
          @pNonceToken = '', -- varchar(64)
          @pRtnTable = 'N', -- char(1)
          @pRtnRowID = 0, -- bigint
          @pErrCode = 0, -- int
          @pErrMsg = N'' -- nvarchar(200)
      -- END SetRollTranDtl ----------------------------------------------------------------------------

	-- For update CurrCode, Rate and reCal RollingHKD by Year and month
	;WITH cteRollTranYearMth AS (
		SELECT 
			wYear, 
			wMonth
		FROM dbo.eRollTranDtl
		WHERE wTranNo = @wTranNo
		GROUP BY 
			wYear,
			wMonth)
	INSERT INTO @tRollTranYearMthLst
	SELECT 
		ROW_NUMBER() OVER (order by wYear + wMonth ) AS RowID,
		wYear,
		wMonth
	FROM cteRollTranYearMth
		
	declare 
			@sYear VARCHAR(4),
			@sMonth VARCHAR(2),
			@sFxRate decimal(12,6),
			@sLoopStart int = 0,
			@sLoopCount INT = (SELECT COUNT(*)	FROM @tRollTranYearMthLst)

	WHILE (@sLoopStart < @sLoopCount)
	BEGIN
		
		SELECT 
			@sYear = wYear,
			@sMonth = wMonth
		FROM @tRollTranYearMthLst WHERE RowID = @sLoopStart+1;

		-- Get New FxRate by record yearMth
		SET @sFxRate = ISNULL((SELECT TOP 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYear + @sMonth, '', '')), 0);

		UPDATE eRollTranDtl 
		SET wUpdBy = @wUpdBy,
			wUpdDt = @wUpdDt,
			wAuthBy = @wAuthBy,				
			wCurrCode = @wCurrCode,
			wFxRate = @sFxRate,
			wFxRateChip = @wFxRateChip,
			wRollingHKD = wRolling * @wFxRateChip * @sFxRate,
			wIsLocalCapital = @wIsLocalCapital,
			wSettleCurrCode = @wSettleCurrCode			
		WHERE 
			wTranNo = @wTranNo
			AND wYear = @sYear
			AND wMonth = @sMonth
			AND RowID != @sRollTranDtlRowNo

		SET @sLoopStart = @sLoopStart + 1
	end
	
	-- UPDATE all affect RollTranDtl records for wRollDateTime > @wRollDateTime 

	UPDATE eRollTranDtl 
		SET wRollTranBal += @wRolling - @sOldRolling
		WHERE wTranNo = @wTranNo AND wRollDateTime > @wRollDateTime 

	UPDATE eRollTranDtl 
		SET wDailyBal += @wRolling - @sOldRolling
		FROM eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
		WHERE 
			rt.wAgentCodeIn=@wAgentCodeIn
		AND rt.wCardCode = @wCardCode AND rd.wDate = @wDate AND rd.wRollDateTime > @wRollDateTime 

	UPDATE eRollTranDtl 
		SET wMthBal += @wRolling - @sOldRolling,
			wUpdBy = @wUpdBy,
			wUpdDt = @wUpdDt 
		FROM eRollTranDtl rd inner join eRollTran rt on rd.wTranNo = rt.wTranNo 
		WHERE 
			rt.wAgentCodeIn=@wAgentCodeIn
		AND rt.wCardCode = @wCardCode 
		--AND dbo.fnGetPeriodCodeInYearMth(rd.wPeriodCodeIn, 'N' ,'N') = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
		AND rd.wYear + rd.wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
		AND rd.wRollDateTime > @wRollDateTime
			
	UPDATE eRollTranDtl 
		SET wCageDailyBal += @wRolling - @sOldRolling
		FROM eRollTranDtl rd INNER JOIN eRollTran rt on rd.wTranNo = rt.wTranNo 
		WHERE 
			rt.wAgentCodeIn=@wAgentCodeIn AND rd.wCompNo = @wCompNo 
		AND rt.wCardCode = @wCardCode AND rd.wDate = @wDate AND rd.wRollDateTime > @wRollDateTime 

	UPDATE eRollTranDtl 
		SET wCageMthBal += @wRolling - @sOldRolling,
			wUpdBy = @wUpdBy,
			wUpdDt = @wUpdDt 
		FROM eRollTranDtl rd INNER JOIN eRollTran rt on rd.wTranNo = rt.wTranNo 
		WHERE 
			rt.wAgentCodeIn=@wAgentCodeIn AND rd.wCompNo = @wCompNo 
		AND rt.wCardCode = @wCardCode 
		--AND dbo.fnGetPeriodCodeInYearMth(rd.wPeriodCodeIn, 'N', 'N') = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
		AND rd.wYear + rd.wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn,'N','N') 
		AND rd.wRollDateTime > @wRollDateTime  
				
	-- loop to recalc all records eRollTranDtlRatio WHERE wRollDateTime >= @wRollDateTime 

	DECLARE @cRowId bigint, @cSetType nvarchar(5), @cRolling float, @cRollDateTime DATETIME, @cIOUSource VARCHAR(10)
	DECLARE cuRollTranDtl cursor for
		SELECT RowId, wSetType, wRolling, wRollDateTime, wRollSource FROM eRollTranDtl 
			WHERE wTranNo = @wTranNo AND wRollDateTime >= @wRollDateTime 
			order by wRollDateTime 

	OPEN cuRollTranDtl
	FETCH NEXT FROM cuRollTranDtl INTO @cRowId, @cSetType, @cRolling, @cRollDateTime, @cIOUSource
	WHILE @@FETCH_STATUS = 0 BEGIN 

		SELECT @wCashAmt=wRollInput, @wCashRatioAmt=wRollRatio, @wCashRatio=wRatio
			FROM eRollTranDtlRatio WHERE wReferRID = @cRowId AND wRollTypeCode = 'C'

		SELECT @wCapitalAmt=wRollInput, @wCapitalRatioAmt=wRollRatio, @wCapitalRatio=wRatio
			FROM eRollTranDtlRatio WHERE wReferRID = @cRowId AND wRollTypeCode = 'S'

		SELECT @wIOUAmt=wRollInput, @wIOURatioAmt=wRollRatio, @wIOURatio=wRatio
			FROM eRollTranDtlRatio WHERE wReferRID = @cRowId AND wRollTypeCode = 'I'

		SELECT @wCIOUAmt=wRollInput, @wCIOURatioAmt=wRollRatio, @wCIOURatio=wRatio
			FROM eRollTranDtlRatio WHERE wReferRID = @cRowId AND wRollTypeCode = 'CI'

		SELECT @wMIOAmt=ISNULL(wRollInput,0), @wMIORatioAmt=ISNULL(wRollRatio,0), @wMIORatio=ISNULL(wRatio,0)
			FROM eRollTranDtlRatio WHERE wReferRID = @cRowId AND wRollTypeCode = 'MI'

		-- Handle case of 加彩

		IF @cSetType = 'KEY' BEGIN

			-- New ratio rule, remove this case
			-- New $$ but only marker, assure the client lose everything AND so pure 100% marker rate
			--IF @wCashAmt = 0 AND @wCapitalAmt = 0 AND (@wIOUAmt + @wCIOUAmt) > 0 BEGIN
			--	SET @wCashRatio = 0
			--	SET @wCapitalRatio = 0
			--	SET @wIOURatio = round((@wIOUAmt / (@wIOUAmt + @wCIOUAmt)),2)
			--	SET @wCIOURatio = 1 - @wIOURatio
			--END
			--ELSE BEGIN

				SET @sTotalCash = 0; SET @sTotalCapital = 0; SET @sTotalIOU=0; SET @sTotalCIOU=0;

				SELECT @sTotalCash = ISNULL(sum(case when rr.wRollTypeCode='C' then rr.wRollInput ELSE 0 END),0) ,
						@sTotalCapital = ISNULL(sum(case when rr.wRollTypeCode='S' then rr.wRollInput ELSE 0 END),0) ,
						@sTotalIOU = ISNULL(sum(case when rr.wRollTypeCode='I' then rr.wRollInput ELSE 0 END),0) ,
						@sTotalCIOU  = ISNULL(sum(case when rr.wRollTypeCode='CI' then rr.wRollInput ELSE 0 END),0),
						@sTotalMIO  = ISNULL(sum(case when rr.wRollTypeCode='MI' then rr.wRollInput ELSE 0 END),0)
				FROM eRollTranDtl rd inner join eRollTranDtlRatio rr on rd.RowID=rr.wReferRID 
					WHERE rd.wTranNo =@wTranNo AND rd.wSetType='KEY' AND rd.wRollDateTime <= @cRollDateTime 

				--SELECT @sTotalCash as sTotalCash, @sTotalCapital, @sTotalIOU, @sTotalCIOU, @wTranNo as wTranNo

				--SET @sTotalCash = ISNULL(@sTotalCash,0) + @wCashAmt 
				--SET @sTotalCapital = ISNULL(@sTotalCapital,0) + @wCapitalAmt 
				--SET @sTotalIOU = ISNULL(@sTotalIOU,0) + @wIOUAmt 
				--SET @sTotalCIOU = ISNULL(@sTotalCIOU,0) + @wCIOUAmt 
				SET @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU + @sTotalMIO
				
				IF round(@sTotalAll,6) = 0 BEGIN
					SET @sRowRollTotal = abs(@wCashAmt) + abs(@wCapitalAmt) + abs(@wIOUAmt) + abs(@wCIOUAmt) + ABS(@wMIOAmt)
					IF round(@sRowRollTotal,6) = 0 BEGIN
						SET @wCashRatio = 0
						SET @wCapitalRatio = 0
						SET @wIOURatio = 0
						SET @wCIOURatio = 0
						SET @wMIORatio = 0
					END
					ELSE BEGIN
						SET @wCashRatio = abs(@wCashAmt) / @sRowRollTotal 
						SET @wCapitalRatio = abs(@wCapitalAmt) / @sRowRollTotal 
						SET @wIOURatio = abs(@wIOUAmt) / @sRowRollTotal 
						SET @wCIOURatio = abs(@wCIOUAmt) / @sRowRollTotal
						SET @wMIORatio = abs(@wMIOAmt) / @sRowRollTotal 					
					END
				END
				ELSE BEGIN
					SET @wCashRatio = round((@sTotalCash / @sTotalAll), 2)
					SET @wCapitalRatio = round((@sTotalCapital / @sTotalAll), 2)
					SET @wIOURatio = round((@sTotalIOU / @sTotalAll), 2)
					SET @wCIOURatio = round((@sTotalCIOU / @sTotalAll), 2)
					SET @wMIORatio = round((@sTotalMIO / @sTotalAll), 2)
				END
				-- double check the sum of ratio is 100%
				-- IF not balance, allocate more to IOU to pay less commission to agent
				IF round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio, 2) > 1 BEGIN
					IF @wCashRatio > 0.1 BEGIN
						SET @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wCapitalRatio > 0.1 BEGIN
						SET @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wIOURatio > 0.1 BEGIN
						SET @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wCIOURatio > 0.1 BEGIN
						SET @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wMIORatio)
					END
					ELSE IF @wMIORatio > 0.1 BEGIN
						SET @wMIORatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio)
					END
				END
				ELSE IF round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio, 2) < 1 BEGIN
					IF @wIOURatio > 0.1 BEGIN
						SET @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wCIOURatio > 0.1 BEGIN
						SET @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wMIORatio)
					END
					ELSE IF @wCashRatio > 0.1 BEGIN
						SET @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wCapitalRatio > 0.1 BEGIN
						SET @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					END
					ELSE IF @wMIORatio > 0.1 BEGIN
						SET @wMIORatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio)
					END
				END

			--END
			--SET @sRowRollTotal = @wCashAmt + @wCapitalAmt + @wIOUAmt + @wCIOUAmt 

			SET @sRollRatioCash = round(@cRolling * @wCashRatio , -4)
			SET @sRollRatioCapital = round(@cRolling * @wCapitalRatio , -4)
			SET @sRollRatioIOU = round(@cRolling * @wIOURatio , -4)
			SET @sRollRatioCIOU = round(@cRolling * @wCIOURatio , -4)
			SET @sRollRatioMIO = round(@cRolling * @wMIORatio , -4)
		END -- END of setType = 'Key'

		-- setType <> 'Key'
		-- Normal type : don't have to calc new ratio, just follow the previous one
		ELSE BEGIN 
			SET @sLastRollTranDtlRowNo = (
				SELECT Max(RowId) FROM eRollTranDtl 
					WHERE wTranNo = @wTranNo AND wSetType = 'KEY' AND wRollDateTime<@cRollDateTime )

			-- use the last Tran Ratio
			SET @wCashRatio = (SELECT wRatio FROM eRollTranDtlRatio WHERE wReferRID = @sLastRollTranDtlRowNo AND wRollTypeCode='C')
			SET @wCapitalRatio = (SELECT wRatio FROM eRollTranDtlRatio WHERE wReferRID = @sLastRollTranDtlRowNo AND wRollTypeCode='S')
			SET @wIOURatio = (SELECT wRatio FROM eRollTranDtlRatio WHERE wReferRID = @sLastRollTranDtlRowNo AND wRollTypeCode='I')
			SET @wCIOURatio = (SELECT wRatio FROM eRollTranDtlRatio WHERE wReferRID = @sLastRollTranDtlRowNo AND wRollTypeCode='CI')
			SET @wMIORatio = ISNULL((SELECT wRatio FROM eRollTranDtlRatio WHERE wReferRID = @sLastRollTranDtlRowNo AND wRollTypeCode='MI'),0)

			SET @sRollRatioCash = round(@cRolling * @wCashRatio , -4)
			SET @sRollRatioCapital = round(@cRolling * @wCapitalRatio, -4)
			SET @sRollRatioIOU = round(@cRolling * @wIOURatio, -4)
			SET @sRollRatioCIOU = round(@cRolling * @wCIOURatio, -4)
			SET @sRollRatioMIO = round(@cRolling * @wMIORatio, -4)
		END
		--SELECT @sRollRatioCash, @sRollRatioCapital, @sRollRatioIOU, @sRollRatioCIOU, @cRolling 
		--SELECT @wCashRatio, @wCapitalRatio, @wIOURatio, @wCIOURatio 
		--SELECT * FROM @eRollTranRecordTT 

		-- double check ratio amount
		-- IF not balance, allocate more to IOU to pay less commission to agent
		IF round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @cRolling, 0) > 0 BEGIN
			IF @wCashRatio > 0.1 BEGIN
				SET @sRollRatioCash = @cRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wCapitalRatio > 0.1 BEGIN
				SET @sRollRatioCapital = @cRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wIOURatio > 0.1 BEGIN
				SET @sRollRatioIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wCIOURatio > 0.1 BEGIN
				SET @sRollRatioCIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			END
			ELSE IF @wMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			END
		END
		ELSE IF round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @cRolling, 0) < 0 BEGIN
			IF @wIOURatio > 0.1 BEGIN
				SET @sRollRatioIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wCIOURatio > 0.1 BEGIN
				SET @sRollRatioCIOU = @cRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			END
			ELSE IF @wCashRatio > 0.1 BEGIN
				SET @sRollRatioCash = @cRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wCapitalRatio > 0.1 BEGIN
				SET @sRollRatioCapital = @cRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @wMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @cRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioCapital)
			END
		END
            
		--IF @cSetType = 'KEY' BEGIN
		--	UPDATE eRollTranDtlRatio 
		--		SET wRollRatio = case when @cSetType = 'KEY' then @wCashAmt ELSE @sRollRatioCash END, wRatio = @wCashRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
		--		WHERE wReferRID = @cRowId AND wRollTypeCode='C'

		--	UPDATE eRollTranDtlRatio 
		--		SET wRollRatio = case when @cSetType = 'KEY' then @wCapitalAmt ELSE @sRollRatioCapital END, wRatio = @wCapitalRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
		--		WHERE wReferRID = @cRowId AND wRollTypeCode='S'

		--	UPDATE eRollTranDtlRatio 
		--		SET wRollRatio = case when @cSetType = 'KEY' then @wIOUAmt ELSE @sRollRatioIOU END, wRatio = @wIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
		--		WHERE wReferRID = @cRowId AND wRollTypeCode='I'

		--	UPDATE eRollTranDtlRatio 
		--		SET wRollRatio = case when @cSetType = 'KEY' then @wCIOUAmt ELSE @sRollRatioCIOU END, wRatio = @wCIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
		--		WHERE wReferRID = @cRowId AND wRollTypeCode='CI'

		--	UPDATE eRollTranDtlRatio 
		--		SET wRollRatio = case when @cSetType = 'KEY' then @wMIOAmt ELSE ISNULL(@sRollRatioMIO,0) END, wRatio = ISNULL(@wMIORatio,0), wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
		--		WHERE wReferRID = @cRowId AND wRollTypeCode='MI'
		--END
		/*
		UPDATE eRollTranDtlRatio 
			SET wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCash ELSE wRollRatio END) ELSE @sRollRatioCash END, wRatio = @wCashRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
			WHERE wReferRID = @cRowId AND wRollTypeCode='C'

		UPDATE eRollTranDtlRatio 
			SET wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCapital ELSE wRollRatio END) ELSE @sRollRatioCapital END, wRatio = @wCapitalRatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
			WHERE wReferRID = @cRowId AND wRollTypeCode='S'

		UPDATE eRollTranDtlRatio 
			SET wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputIOU ELSE wRollRatio END) ELSE @sRollRatioIOU END, wRatio = @wIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
			WHERE wReferRID = @cRowId AND wRollTypeCode='I'

		UPDATE eRollTranDtlRatio 
			SET wRollRatio = case when @cSetType = 'KEY' then (case when wReferRID = @cRowId then @wRollInputCIOU ELSE wRollRatio END) ELSE @sRollRatioCIOU END, wRatio = @wCIOURatio, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt 
			WHERE wReferRID = @cRowId AND wRollTypeCode='CI'
		*/


		--Source Ratio----------------------------------------------------------------------------------------------------

		TRUNCATE TABLE #tmpRollTranDtlSourceRatio
		DECLARE @sTotalSource NUMERIC(18,4)

		IF @cSetType = 'KEY' BEGIN					
				
			INSERT INTO #tmpRollTranDtlSourceRatio
			select -1000, @cRowId, rr.wSourceTypeCode, SUM(CASE WHEN  rd.wRollDateTime = @cRollDateTime THEN 0 ELSE rr.wRollInput END), SUM(CASE WHEN  rd.wRollDateTime = @cRollDateTime THEN 0 ELSE rr.wRollRatio END), 0, @wUpdBy, @wUpdDt, 'U'
			from eRollTranDtl rd inner join eRollTranDtlSourceRatio rr on rd.RowID=rr.wReferRID 
			where rd.wTranNo = @wTranNo and rd.wSetType='KEY' AND rd.wRollDateTime <= @cRollDateTime 
			GROUP BY rr.wSourceTypeCode
			
			-- Add Rolling	
			IF ((SELECT COUNT(*) FROM #tmpRollTranDtlSourceRatio WHERE wSourceTypeCode = @wRollSource) > 0)
			BEGIN
				UPDATE rr SET RowID = -1, wReferRID = @cRowId, wRollInput = wRollInput + @wRolling, wRollRatio = wRollRatio + @wRolling
				FROM #tmpRollTranDtlSourceRatio rr
				WHERE rr.wSourceTypeCode = @wRollSource
			END
			ELSE
			BEGIN
				INSERT INTO #tmpRollTranDtlSourceRatio (RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wActionType)
				VALUES (-1, @cRowId, @wRollSource, @wRolling, @wRolling, 0, @wUpdBy, @wUpdDt, 'I')
			END

			-- Cal Ratio
			SELECT @sTotalSource = SUM(wRollInput)
			FROM #tmpRollTranDtlSourceRatio

			UPDATE #tmpRollTranDtlSourceRatio SET wRatio = CASE WHEN @sTotalSource = 0 THEN 0 ELSE (wRollInput / @sTotalSource) END

			--SELECT '#1',* FROM #tmpRollTranDtlSourceRatio

			-- Update Data
			UPDATE rr SET RowID = sr.RowID, wReferRID = @cRowId, wRollInput = 0, wRollRatio = 0, wActionType = 'U'
			FROM #tmpRollTranDtlSourceRatio rr
			INNER JOIN dbo.eRollTranDtlSourceRatio sr 
			ON rr.wReferRID = sr.wReferRID AND rr.wSourceTypeCode = sr.wSourceTypeCode
			WHERE rr.RowID = -1000

			--SELECT '#2',* FROM #tmpRollTranDtlSourceRatio

			UPDATE rr SET RowID = sr.RowID, wActionType = 'U'
			FROM #tmpRollTranDtlSourceRatio rr
			INNER JOIN dbo.eRollTranDtlSourceRatio sr 
			ON rr.wReferRID = sr.wReferRID AND rr.wSourceTypeCode = sr.wSourceTypeCode
			WHERE rr.RowID = -1

			--SELECT '#3',* FROM #tmpRollTranDtlSourceRatio
			--SELECT '#3',* FROM #tmpRollTranDtlSourceRatio

			UPDATE rr SET rr.wActionType = 'D'
			FROM #tmpRollTranDtlSourceRatio rr
			WHERE wRatio = 0

		END
		ELSE BEGIN
		
			INSERT INTO #tmpRollTranDtlSourceRatio
			select rr.RowID, rr.wReferRID, rr.wSourceTypeCode, 0, 0, wRatio, @wUpdBy, @wUpdDt , 'U'
			from eRollTranDtlSourceRatio rr 
			where rr.wReferRID = @cRowId

			-- Del NUll and Update Ratio
			UPDATE sr SET wRatio = rr.wRatio, sr.wActionType = CASE WHEN rr.RowID IS NULL THEN 'D' ELSE wActionType END 
			FROM #tmpRollTranDtlSourceRatio sr
			LEFT JOIN (SELECT * FROM eRollTranDtlSourceRatio WHERE wReferRID = @sLastRollTranDtlRowNo) rr 
			ON rr.wSourceTypeCode = sr.wSourceTypeCode

			-- Add New
			INSERT INTO #tmpRollTranDtlSourceRatio
			select -1, @cRowId, rr.wSourceTypeCode, 0, 0, rr.wRatio, @wUpdBy, @wUpdDt , 'I' 
			FROM #tmpRollTranDtlSourceRatio sr
			RIGHT JOIN 
			(SELECT * FROM eRollTranDtlSourceRatio WHERE wReferRID = @sLastRollTranDtlRowNo) rr
			ON rr.wSourceTypeCode = sr.wSourceTypeCode			 
			WHERE sr.RowID IS NULL            
		
			-- Cal wRollRatio
			UPDATE #tmpRollTranDtlSourceRatio SET  wRollRatio = @cRolling * wRatio

		END

		----------------------------------------------------------------------------------------------------------------------
		--Insert eRollTranDtlSourceRatio
	
		DECLARE 
			@sRollTranDtlSourceRatioXML				XML = '',
			@sRollTranDtlSourceRatioErrorCode		INT = 0,
			@sRollTranDtlSourceRatioErrorMsg		NVARCHAR(100) = ''
		
		SELECT @sRollTranDtlSourceRatioXML = 
		(SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wActionType
		FROM #tmpRollTranDtlSourceRatio
		FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetRollTranDtlSourceRatio]
			@pXML = @sRollTranDtlSourceRatioXML,
			@pMainCompNo = @pRowCompNo,
			@pNonceToken = '', 
			@pErrCode = @sRollTranDtlSourceRatioErrorCode OUTPUT,
			@pErrMsg = @sRollTranDtlSourceRatioErrorMsg OUTPUT

		IF	@sRollTranDtlSourceRatioErrorCode <> 0
		BEGIN
			raiserror (@sRollTranDtlSourceRatioErrorMsg, 11, 1)
		END

		------------------------------------------------------------------------------------------------------
						


		FETCH NEXT FROM cuRollTranDtl INTO @cRowId, @cSetType, @cRolling, @cRollDateTime, @cIOUSource
	END
	CLOSE cuRollTranDtl
	DEALLOCATE cuRollTranDtl

	----------------------------------------------------------------------------------------------------------------------

	--2018-08-29 OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
	DECLARE @sRollTranDtlIOURatioXML XML

	DECLARE @sTempRollTranNo TABLE(
		wTranNo VARCHAR(14)
	)

	--需要有IOU單的轉碼才需要計算
	INSERT INTO @sTempRollTranNo (wTranNo)
	SELECT ertdi.wTranNo
	FROM dbo.eRollTranDtlIOU ertdi WITH(NOLOCK)
	WHERE ertdi.wTranNo = @wTranNo
	GROUP BY ertdi.wTranNo

	IF EXISTS(SELECT 1 FROM @sTempRollTranNo)
	BEGIN
		--插入新的記錄
		SELECT @sRollTranDtlIOURatioXML = (SELECT wTranNo
											FROM @sTempRollTranNo
											FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = @sRollTranDtlIOURatioXML, -- xml
			@pRollTranDtlRIDXML = NULL,
			@pMainCompNo = @pRowCompNo, -- int
			@pErrCode = @pRtnCode OUTPUT, -- int
			@pErrMsg = @pErrMessage OUTPUT -- nvarchar(200)

		IF @pRtnCode <> 0
		BEGIN
			RAISERROR (@pErrMessage, 11, 1)
		END
	END
	
	----------------------------------------------------------------------------------------------------------------------

	--DECLARE @vXML XML, @dYearMth varchar(6);
	--set @dYearMth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N', 'N');
	----EXEC spa.SetSettleTranGenUpdate
	----(
	--	/*
	--	@pAgentCodeIn	varchar(14),
	--	@pYearMth		varchar(6),
	--	@pCompNo		int,
	--	@pMainCompNo    int,
	--	@pErrCode		int = 0 OUTPUT,
	--	@pErrMsg		nvarchar(200) OUTPUT
	--	*/
	----)
	--SELECT @vXML=
	--	(SELECT 
	--			@wAgentCodeIn		as pAgentCodeIn,
	--			@dYearMth			as pYearMth,
	--			@wCompNo			as pCompNo,
	--			@pRowCompNo			AS pMainCompNo									
	--	FOR XML RAW('Record'), ROOT('DataSet'))

	--SELECT @vXML, @dYearMth
	--EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
	--IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);

	
	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END

    SET @pRtnCode = 0
    SET @pErrMessage = 'OK';
    EXEC sp_xml_removedocument @sDocHandle;
    RETURN 0        
END TRY
BEGIN CATCH

    IF @@trancount <> 0 ROLLBACK TRAN
    DECLARE @vLogInfo nvarchar(max)
    SET @vLogInfo = 
        '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
        + '<RowID:' + fns.ToString(@RowID) + '>'
		+ '<wCompNo:' + fns.ToString(@wCompNo) + '>'
		+ '<wCageCodeIn:' + fns.ToString(@wCageCodeIn) + '>'
		+ '<wTranNo:' + fns.ToString(@wTranNo) + '>'
		+ '<wSeqNo:' + fns.ToString(@wSeqNo) + '>'
		+ '<wDate:' + fns.ToString(@wDate) + '>'
		+ '<wShift:' + fns.ToString(@wShift) + '>'
		+ '<wRollDateTime:' + fns.ToString(@wRollDateTime) + '>'
		+ '<wRolling:' + fns.ToString(@wRolling) + '>'
		+ '<wDailyBal:' + fns.ToString(@wDailyBal) + '>'
		+ '<wMthBal:' + fns.ToString(@wMthBal) + '>'
		+ '<wRemark:' + fns.ToString(@wRemark) + '>'
		+ '<wSetType:' + fns.ToString(@wSetType) + '>'
		+ '<wUpdBy:' + fns.ToString(@wUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@wUpdDt) + '>'
		+ '<wRollInputCash:' + fns.ToString(@wRollInputCash) + '>'
		+ '<wRollInputCapital:' + fns.ToString(@wRollInputCapital) + '>'
		+ '<wRollInputIOU:' + fns.ToString(@wRollInputIOU) + '>'
		+ '<wRollInputCIOU:' + fns.ToString(@wRollInputCIOU) + '>'
 
    SET @pRtnCode = -1;
	EXEC spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode OUTPUT, @pErrMessage OUTPUT;
    RETURN -1;
END CATCH

IF object_id('tempdb..#tmpRollTranDtlSourceRatio') IS NOT NULL
	DROP TABLE #tmpRollTranDtlSourceRatio	


GO
