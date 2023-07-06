SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRolling_Offline]
	/*版面:轉碼管理,轉碼管理,即出*/

	@pMainCompNo			INT,
	@pXML					XML,
	@pOperateTranDtlXML		XML = NULL,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT,	
	@pRollTranRID			BIGINT = 0 OUTPUT,
	@pRollTranDtlRID        BIGINT = 0 OUTPUT,
	@pOfflineParamUpdateXML	XML OUTPUT,
	@pOfflineRIDMappingXML	XML OUTPUT

	/*
		Remark: #1 - 2017-07-20 - 現時Agent做任何轉碼時都會Gen佣金設定 (新SP: [spa].[SetSettleItemSetGenerate])
				#2 - 2018-06-04 - spa.SetSettleItemSetGenerate 搬入去eQueProcs
				--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
----------------------------------------------------------------------
-- !!! ONLY 1 RECORD IS ALLOWED --------------------------------------
----------------------------------------------------------------------

AS 
BEGIN
SET NOCOUNT ON

	--B = B數		----B碼
	--BG = 團M		----B碼
	--BX = 偷食		----A碼		
	--NULL = 正常	----A碼	

	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	--SELECT * FROM  @dbml
	--RETURN 

	DECLARE
	    @sThisTableName				VARCHAR(50) = 'eChipTran', -- For RowID
	    @sBeginTranCount			INT = 0,
	    @sRecCount					INT = 0,
	    @sRuningIndex				INT = 1,
	    @sRollTranRID				BIGINT = 0,
		@sRollTranDtlRID			BIGINT = 0,
	    @sDocHandle					INT,
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sPassShowTypeCheck			CHAR(1),
		@sIsTelebetV2RollingProcess CHAR(1),
		@sSendSMS					CHAR(1)

	SET @sBeginTranCount=@@trancount	
    SELECT @pErrCode = 0, @pErrMsg = '';
		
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

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	CREATE TABLE #sDataSet_SetRolling (
		wRollTranRID BIGINT, RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, wDate DATETIME, 
		wShift CHAR(1), wRollDateTime DATETIME2, wCashType VARCHAR(5), wRolling NUMERIC(22,4), wDailyBal NUMERIC(22,4), 
		wMthBal NUMERIC(22,4), wRemark NVARCHAR(100), wSetType VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME2, 
		wPrtPage INT, wPrtRow INT, wYear CHAR(4), wMonth CHAR(2), wIOURefNo VARCHAR(50), 
		wCardCode NVARCHAR(5), wPeriodCodeIn VARCHAR(14), wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wChipCode VARCHAR(10), wCounter VARCHAR(2), 
		wAgentStaffName NVARCHAR(50), wRollTranRolling NUMERIC(22,4), wAgentCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), 
		wAgentCode_Old NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wCName NVARCHAR(30), 
		wAgentCode_Display NVARCHAR(30), wLineGrp NVARCHAR(10), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), 
		wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), 

		wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), wCIOUAmt NUMERIC(18,4), wMIOUAmt NUMERIC(18,4),
		wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), wMIORatioAmt NUMERIC(18,4),
		wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wMIORatio NUMERIC(18,4),

		wUpdCName NVARCHAR(30), wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
		wSettleInstantTranNo VARCHAR(20), wIsMthInterestRoll char(1), wIsLocalCapital char(1), wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 4),
		wTelbSessionID BIGINT, wCustType char(1), wPlayType VARCHAR(50), wRollSource VARCHAR(15), wGuid VARCHAR(30),
		wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4), wShowType VARCHAR(3), wPassShowTypeCheck CHAR(1), 
		
		wIsTelebetV2RollingProcess CHAR(1), wSendSMS CHAR(1), wSettleCurrCode VARCHAR(3), wSettleInstantRefNo VARCHAR(20)
	)

	INSERT INTO #sDataSet_SetRolling
	SELECT *
	   	--INTO #sDataSet_SetRolling
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wRollTranRID BIGINT, RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, wDate DATETIME, 
		wShift CHAR(1), wRollDateTime DATETIME2, wCashType VARCHAR(5), wRolling NUMERIC(22,4), wDailyBal NUMERIC(22,4), 
		wMthBal NUMERIC(22,4), wRemark NVARCHAR(100), wSetType VARCHAR(5), wUpdBy BIGINT, wUpdDt DATETIME2, 
		wPrtPage INT, wPrtRow INT, wYear CHAR(4), wMonth CHAR(2), wIOURefNo VARCHAR(50), 
		wCardCode NVARCHAR(5), wPeriodCodeIn VARCHAR(14), wCurrCode VARCHAR(3),wFxRate NUMERIC(12,6), wChipCode VARCHAR(10), wCounter VARCHAR(2), 
		wAgentStaffName NVARCHAR(50), wRollTranRolling NUMERIC(22,4), wAgentCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), 
		wAgentCode_Old NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wCName NVARCHAR(30), 
		wAgentCode_Display NVARCHAR(30), wLineGrp NVARCHAR(10), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), 
		wSort3 NVARCHAR(20), wCageCName NVARCHAR(30), 

		wCashAmt NUMERIC(18,4), wCapitalAmt NUMERIC(18,4), wIOUAmt NUMERIC(18,4), wCIOUAmt NUMERIC(18,4), wMIOUAmt NUMERIC(18,4),
		wCashRatioAmt NUMERIC(18,4), wCapitalRatioAmt NUMERIC(18,4), wIOURatioAmt NUMERIC(18,4), wCIOURatioAmt NUMERIC(18,4), wMIORatioAmt NUMERIC(18,4),
		wCashRatio NUMERIC(18,4), wCapitalRatio NUMERIC(18,4), wIOURatio NUMERIC(18,4), wCIOURatio NUMERIC(18,4), wMIORatio NUMERIC(18,4),

		wUpdCName NVARCHAR(30), wRefNoOperate VARCHAR(200), wRefNoForeign VARCHAR(200), wRefNoBPlay VARCHAR(200),
		wSettleInstantTranNo VARCHAR(20), wIsMthInterestRoll char(1), wIsLocalCapital char(1), wFxRateChip NUMERIC(12, 6), wRollingHKD NUMERIC(22, 4),
		wTelbSessionID BIGINT, wCustType char(1), wPlayType VARCHAR(50), wRollSource VARCHAR(15), wGuid VARCHAR(30),
		wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4), wShowType VARCHAR(3), wPassShowTypeCheck CHAR(1), 
		
		wIsTelebetV2RollingProcess CHAR(1), wSendSMS CHAR(1), wSettleCurrCode VARCHAR(3), wSettleInstantRefNo VARCHAR(20)
	)
	
	SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt INTO #sSetRollTranDtlSourceRatio FROM RollsMary_Offline.dbo.eRollTranDtlSourceRatio WHERE 1 = 0
		
	BEGIN TRY

		-- Fix Null Value
		UPDATE ds SET 
			ds.wRollTranRID = wTranNo,
			ds.wRefNoOperate = ISNULL(wRefNoOperate, ''),
			ds.wRefNoForeign = ISNULL(wRefNoForeign, ''),
			ds.wRefNoBPlay = ISNULL(wRefNoBPlay, ''),
			ds.wShowType = ISNULL(wShowType, ''),
			ds.wPlayType = ISNULL(wPlayType, ''),
			ds.wCardCode =	ISNULL(wCardCode,''),
			ds.wSettleInstantTranNo = ISNULL(wSettleInstantTranNo,''),

			ds.wCashAmt = ISNULL(wCashAmt,0),
			ds.wCapitalAmt = ISNULL(wCapitalAmt,0),
			ds.wIOUAmt = ISNULL(wIOUAmt,0),
			ds.wCIOUAmt = ISNULL(wCIOUAmt,0),
			ds.wMIOUAmt = ISNULL(wMIOUAmt,0)
		FROM #sDataSet_SetRolling ds

		DECLARE @sIsNewTran	CHAR(1) = 'Y', --Y = New, N = Edit
				@sLastKeyDtlRowId BIGINT = 0,
				@sChipType varchar(1) = 'A', -- A | B
				@sGuid	VARCHAR(30),
				@sYearMth AS VARCHAR(6),
				@sTranNo varchar(14),
				@sShowType VARCHAR(3),
				@sAgentCodeIn VARCHAR(14),
				@sRefNoOperate VARCHAR(200),
				@sRefNoForeign VARCHAR(200),
				@sRefNoBPlay VARCHAR(200),
				@sTelbSessionID BIGINT,
				@sSettleInstantTranNo VARCHAR(20),
				@sSettleInstantRefNo VARCHAR(20),
				@sInBackDayInsert INT = 0,
				@sRollTranRolling NUMERIC(22,4) = 0,
				@sRollingKey NUMERIC(22,4) = 0,
				@sRolling NUMERIC(22,4) = 0,
				@sSetType VARCHAR(5),
				@sSeqNo	INT = 1,
				@sRollSource VARCHAR(15),
				@sTotalSource NUMERIC(18,4),

				@sFxRate NUMERIC(12,6),
				
				@sCompNo INT,
				@sCageCodeIn VARCHAR(14),
				@sPeriodCodeIn VARCHAR(14),
				@sShift VARCHAR(1),
				@sDate DATE,

				@sCardCode NVARCHAR(5),
				@sCurrCode VARCHAR(3),
				@sChipCode varchar(10),
				@sPlayType VARCHAR(10),
				@sUpdBy BIGINT,
				@sUpdDt DATETIME2,

				@sDailyBal NUMERIC(22,4),
				@sMthBal NUMERIC(22,4),
				@sCageDailyBal numeric(22,4),
				@sCageMthBal numeric(22,4)
                            

		--SetValue
		SELECT @sGuid = wGuid, 
			@sYearMth = RollsMary.dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N','N'),			
			@sTranNo = wTranNo, 
			@sShowType = wShowType,
			@sAgentCodeIn = wAgentCodeIn,
			@sRefNoOperate = wRefNoOperate,
			@sRefNoForeign = wRefNoForeign,
			@sRefNoBPlay = wRefNoBPlay,
			@sTelbSessionID = wTelbSessionID,
			--即出
			@sSettleInstantTranNo = wSettleInstantTranNo,
			@sSettleInstantRefNo = wSettleInstantRefNo,

			--Backday rolling
			@sInBackDayInsert = CASE WHEN wTranNo = '-1' THEN 1 ELSE 0 END,
			@sRollTranRolling = wRolling,
			@sRollingKey = wRolling, 
			@sRolling = wRolling, 
			@sSetType = wSetType,
			@sSeqNo = wSeqNo,
			@sRollSource = wRollSource,

			@sCompNo = wCompNo,
			@sCageCodeIn = wCageCodeIn,
			
			@sCardCode = wCardCode,
			@sCurrCode = wCurrCode,
			@sChipCode = wChipCode,
			@sPlayType = wPlayType,
			@sUpdBy = wUpdBy,
			@sUpdDt = wUpdDt, 

			@sPassShowTypeCheck = ISNULL(wPassShowTypeCheck,'N'),
			@sIsTelebetV2RollingProcess = ISNULL(wIsTelebetV2RollingProcess,'N'),
			@sSendSMS = ISNULL(wSendSMS, 'Y')
		FROM #sDataSet_SetRolling

		-- Set All Comp Shift
		;WITH cteAllWriteCompShift
		AS (
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt 
			FROM RollsMary_Offline.dbo.eCompShift AS ect WITH (nolock)
		), cteAllReadCompShift
		AS (
			SELECT ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wShift, ect.wStartDateTime, ect.wEndDateTime, ect.wComplete, ect.wUpdBy, ect.wUpdDt 
			FROM RollsMary.dbo.eCompShift AS ect WITH (nolock)
			LEFT JOIN cteAllWriteCompShift AS wct ON wct.wCompNo = ect.wCompNo 
			AND wct.wCageCodeIn = ect.wCageCodeIn 
			AND wct.wDate = ect.wDate 
			AND wct.wShift = ect.wShift
			WHERE wct.wCompNo IS NULL
			AND wct.wCageCodeIn IS NULL
			AND wct.wDate IS NULL
			AND wct.wShift IS NULL
		), cteAllCompShift
		AS (
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt 
			FROM cteAllWriteCompShift
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt  
			FROM cteAllReadCompShift
		)
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt INTO #sAllCompShift FROM cteAllCompShift;

		-- Set All Settle Period
		;WITH cteAllWriteSettlePeriod AS (
			SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
			FROM RollsMary_Offline.dbo.mSettlePeriod msp
		), cteAllReadSettlePeriod AS (
			SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
			FROM RollsMary.dbo.mSettlePeriod msp
			LEFT JOIN cteAllWriteSettlePeriod wsp
			ON wsp.wCompNo = msp.wCompNo
			AND wsp.wCageCodeIn = msp.wCageCodeIn
			AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
			WHERE wsp.wCompNo IS NULL
			AND wsp.wCageCodeIn IS NULL
			AND wsp.wPeriodCodeIn IS NULL
		), cteAllSettlePeriod AS (
			SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
		)
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

		--Check Double Insert
		IF ((ISNULL(@sIsTelebetV2RollingProcess,'N') = 'N') AND (SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtl ertd WHERE wGuid = @sGuid) > 0 AND ISNULL(@sGuid,'') != '')
		BEGIN
			set @pErrCode = 100
			set @pErrMsg = N'記錄已新增,請刷新介面後檢查'
			RAISERROR (@pErrMsg, 11, 1)
		END 
		
						
		-- 修正Client 端 Date, Shift, Period 不正確問題, wTranNo = -1 為 backday insert, 不在此限
		IF (ISNULL(@sIsTelebetV2RollingProcess,'N') = 'N') AND @sTranNo <> '-1' AND ISNULL(@sSettleInstantTranNo, '') = '' BEGIN
			UPDATE ds SET  
				wRollDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
				wPeriodCodeIn = sp.wPeriodCodeIn,
				wDate = cs.wDate,
				wShift = cs.wShift
			FROM
				#sDataSet_SetRolling ds
			INNER JOIN
				#sAllCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND cs.wCageCodeIn = ds.wCageCodeIn AND cs.wComplete = 0
			INNER JOIN
				#sAllSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo AND sp.wCageCodeIn = ds.wCageCodeIn
			WHERE
				ds.wShift <= 3
			AND
				(ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn)
		END

		--判定SHOWTYPE 即出,團M 除外-----------------------------------------------------------------
		IF ISNULL(@sIsTelebetV2RollingProcess,'N') = 'N' AND ISNULL(@sPassShowTypeCheck,'N') = 'N' AND (ISNULL(@sSettleInstantTranNo, '') != '' OR @sShowType NOT IN ('BG'))
		BEGIN
			UPDATE ds SET 
				ds.wShowType = CASE WHEN ISNULL(@sRefNoBPlay,'') != '' THEN 
								CASE WHEN (
									SELECT isnull(SUM(wRatio+wShareRatio),0) 
									FROM RollsMary.dbo.eBPlayTranAgent bta 
									INNER JOIN RollsMary.dbo.eBPLayTran bt 
									ON bt.RowID = bta.wBPlayTranRID
									WHERE bt.wRefNo IN (SELECT item FROM RollsMary.dbo.fnSplit_VARCHAR(@sRefNoBPlay, ','))
									AND bta.wAgentCodeIn = ds.wAgentCodeIn) > 0 
								THEN 'B' ELSE 'BX' END
							 ELSE '' END
			FROM #sDataSet_SetRolling ds
		END

		UPDATE ds SET
			ds.wShowType = ISNULL(@sShowType,''),
			@sChipType = CASE WHEN ISNULL(@sShowType,'') IN ('','BX') THEN 'A' ELSE 'B' END
		FROM #sDataSet_SetRolling ds		

		---------------------------------Checking------------------------------

		--- manila compno Rolling checking // Check all comp rolling combo
		IF (SELECT COUNT(1) FROM #sDataSet_SetRolling ds 
			INNER JOIN RollsMary.dbo.mCompany mc 
			ON ds.wCompNo = mc.wCompNo
			INNER JOIN RollsMary.dbo.vwManilaRollCombo vmrc
			ON vmrc.wPlayType=isnull(ds.wPlayType,'') 
			AND vmrc.wChipCode=ds.wChipCode 
			AND vmrc.wCurrCode=ds.wCurrCode 
			AND vmrc.wShowType=isnull(ds.wShowType,'')
			AND mc.wLocationGrp = vmrc.wLocationGrp) =0 BEGIN

			set @pErrCode = 107
			--set @pErrMsg = N'轉碼組合不存在 (' + CAST(@wAgentCodeIn AS varchar(14)) + N',' + CAST(isnull(@wPlayType,'') AS varchar(10)) + N','+ CAST(@wChipCode AS varchar(10)) + N','+ CAST(@wCurrCode AS varchar(3)) + N','+ CAST(isnull(@pShowType,'') AS varchar(3)) + N')'

			SELECT pErrMsg = N'轉碼組合不存在 (' + CAST(ds.wAgentCodeIn AS varchar(14)) + N',' + CAST(isnull(ds.wPlayType,'') AS varchar(10)) + N','+ CAST(ds.wChipCode AS varchar(10)) + N','+ CAST(ds.wCurrCode AS varchar(3)) + N','+ CAST(isnull(ds.wShowType,'') AS varchar(3)) + N')'
			FROM #sDataSet_SetRolling ds

			RAISERROR (@pErrMsg, 11, 1)
		END

		-- Operate Checking --------------------------------------------------------------------------------------
		IF ISNULL(@sRefNoOperate, '') != '' AND ISNULL(@sTranNo, '0') != '-1' BEGIN
    		DECLARE @sCntInvalidOperateRefNo INT = 0
			SELECT
        		@sCntInvalidOperateRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoOperate, ',') refno
			LEFT JOIN
        		RollsMary.dbo.vwOperateTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidOperateRefNo > 0 BEGIN
				set @pErrCode = 101
				set @pErrMsg = N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
				RAISERROR (@pErrMsg, 11, 1)
			END        
		END

		-- Foreign Checking --------------------------------------------------------------------------------------
		IF ISNULL(@sRefNoForeign, '') != '' AND ISNULL(@sTranNo, '0') != '-1' BEGIN
    		DECLARE @sCntInvalidForeignRefNo INT = 0
			SELECT
        		@sCntInvalidForeignRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoForeign, ',') refno
			LEFT JOIN
        		RollsMary.dbo.vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidForeignRefNo > 0 BEGIN
				set @pErrCode = 102
				set @pErrMsg = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
				RAISERROR (@pErrMsg, 11, 1)
			END


			 SELECT
        		@sCntInvalidForeignRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoForeign, ',') refno
			INNER JOIN
        		RollsMary.dbo.vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
			WHERE			
				otd.wAgentCodeIn != @sAgentCodeIn

			IF @sCntInvalidForeignRefNo > 0 BEGIN
				set @pErrCode = 103
				set @pErrMsg = N'Invalid Foreign Ref#. 該海外單不屬於此戶口'
				RAISERROR (@pErrMsg, 11, 1)
			END
		
			DECLARE @sSiteLocation VARCHAR(50)
			SELECT @sSiteLocation = UPPER(wLocation) FROM mCompany mc INNER JOIN #sDataSet_SetRolling ds ON mc.wCompNo = ds.wCompNo
			SELECT
        		@sCntInvalidForeignRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoForeign, ',') refno
			INNER JOIN
        		RollsMary.dbo.vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
			WHERE
				otd.wLocation !=@sSiteLocation

			IF @sCntInvalidForeignRefNo > 0 BEGIN
				set @pErrCode = 104
				set @pErrMsg = N'Invalid Foreign Ref#. 該海外單不屬於此地區'
				RAISERROR (@pErrMsg, 11, 1)
			END
		END
		
		-- BPlay Checking ----------------------------------------------------------------------------------------
		IF ISNULL(@sIsTelebetV2RollingProcess,'N') = 'N' AND ISNULL(@sRefNoBPlay, '') != '' AND ISNULL(@sTranNo, '0') != '-1' AND ISNULL(@sSettleInstantTranNo, '') = '' BEGIN
    		DECLARE @sCntInvalidBPlayRefNo INT = 0
			SELECT
        		@sCntInvalidBPlayRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoBPlay, ',') refno
			LEFT JOIN
        		RollsMary.dbo.vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
			WHERE
        		otd.RowID IS NULL

			IF @sCntInvalidBPlayRefNo > 0 BEGIN
				set @pErrCode = 105
				set @pErrMsg = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
				RAISERROR (@pErrMsg, 11, 1)
			END


			 SELECT
        		@sCntInvalidBPlayRefNo = COUNT(*)
			FROM
        		RollsMary.dbo.fnSplit_VARCHAR(@sRefNoBPlay, ',') refno
			INNER JOIN
        		RollsMary.dbo.vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item
			WHERE			
				otd.wAgentCodeIn != @sAgentCodeIn

			IF @sCntInvalidBPlayRefNo > 0 BEGIN
				set @pErrMsg = 106
				set @pErrMsg = N'Invalid BPlay Ref#. 該B數單不屬於此戶口'
				RAISERROR (@pErrMsg, 11, 1)
			END
	
		END
		-- Start BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------
		IF ((SELECT mc.wLocationGrp FROM RollsMary.dbo.mCompany mc WHERE mc.wCompNo = @sCompNo) <> 'mac01') AND @sRefNoBPlay <> '' AND @sRefNoOperate <> ''
				AND @sAgentCodeIn NOT IN (SELECT mac.wValue FROM RollsMary.dbo.mAgentCategory mac WHERE mac.wType = 'SPECIAL_OPERATE_BPLAY_ACC') 
		BEGIN
			set @pErrMsg = 115
			set @pErrMsg = N'海外廳不能同時進行B數及營運。'
			RAISERROR (@pErrMsg, 11, 1)
		END 

		-- END BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------

		-- Data Checking -----------------------------------------------------------------------------------------
		IF (ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'N')
		BEGIN 
			SELECT @pErrCode = CASE WHEN ds.wCompNo IS NULL THEN 108
				WHEN ds.wSetType = 'KEY' AND (ds.wRolling = 0 OR (ds.wCashAmt = 0 AND ds.wCapitalAmt = 0 AND ds.wIOUAmt = 0 AND ds.wCIOUAmt = 0 AND ds.wMIOUAmt = 0)) THEN 109
				WHEN ds.wRolling = 0 THEN 110
				ELSE 0	END,
				@pErrMsg = CASE WHEN ds.wCompNo IS NULL THEN N'No Input Record'
				WHEN ds.wSetType = 'KEY' AND (ds.wRolling = 0 OR (ds.wCashAmt = 0 AND ds.wCapitalAmt = 0 AND ds.wIOUAmt = 0 AND ds.wCIOUAmt = 0 AND ds.wMIOUAmt = 0)) THEN N'Key - Zero Rolling is not allowed. '
				WHEN ds.wRolling = 0 THEN N'Norm - Zero Rolling is not allowed. '
				ELSE 0	END 
			FROM #sDataSet_SetRolling ds
		END 
		
		IF @pErrCode != 0 BEGIN
			RAISERROR (@pErrMsg, 11, 1)
		END

		--Check CardCode
		IF	((ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'N') AND ISNULL(@sSettleInstantTranNo, '') = '' AND (ISNULL(@sRefNoBPlay,'') != '' OR ISNULL(@sTelbSessionID,-1) != -1)) BEGIN	
			IF (( SELECT COUNT(*)
				FROM #sDataSet_SetRolling ds 
				INNER JOIN RollsMary_Offline.dbo.eRollTran ert
				ON ds.wCompNo = ert.wCompNo
				AND ds.wAgentCodeIn = ert.wAgentCodeIn
				AND ds.wCardCode = ert.wCardCode
				AND ert.wStatus = 'O'
				AND ((ISNULL(ds.wRefNoBPlay,'') <> '' AND ISNULL(ert.wRefNoBPlay,'') <> ISNULL(ds.wRefNoBPlay,'')) OR (ISNULL(ds.wTelbSessionID,-1) <> -1 AND ISNULL(ert.wTelbSessionID,-1) <> ISNULL(ds.wTelbSessionID,-1)))) > 0)
				BEGIN
					SELECT @pErrCode = 111,
						@pErrMsg = N'此咭號已經使用，請使用新的咭號'
						FROM #sDataSet_SetRolling ds 
						INNER JOIN RollsMary_Offline.dbo.eRollTran ert
						ON ds.wCompNo = ert.wCompNo
						AND ds.wAgentCodeIn = ert.wAgentCodeIn
						AND ds.wCardCode = ert.wCardCode
						AND ert.wStatus = 'O'
						AND ((ISNULL(ds.wRefNoBPlay,'') <> '' AND ISNULL(ert.wRefNoBPlay,'') <> ISNULL(ds.wRefNoBPlay,'')) OR (ISNULL(ds.wTelbSessionID,-1) <> -1 AND ISNULL(ert.wTelbSessionID,-1) <> ISNULL(ds.wTelbSessionID,-1)))			    
				END
			ELSE
				BEGIN
					SELECT @pErrCode = 111,
						@pErrMsg = N'此咭號已經使用，請使用新的咭號'
						FROM #sDataSet_SetRolling ds 
						INNER JOIN RollsMary.dbo.eRollTran ert
						ON ds.wCompNo = ert.wCompNo
						AND ds.wAgentCodeIn = ert.wAgentCodeIn
						AND ds.wCardCode = ert.wCardCode
						AND ert.wStatus = 'O'
						AND ((ISNULL(ds.wRefNoBPlay,'') <> '' AND ISNULL(ert.wRefNoBPlay,'') <> ISNULL(ds.wRefNoBPlay,'')) OR (ISNULL(ds.wTelbSessionID,-1) <> -1 AND ISNULL(ert.wTelbSessionID,-1) <> ISNULL(ds.wTelbSessionID,-1)))                
				END
		END

		IF @pErrCode != 0 BEGIN
			RAISERROR (@pErrMsg, 11, 1)
		END
		
		
		------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		--Update PeriodCodeIn, Shift, Date, SeqNo when wTranNo is Given
		--Case 1 Edit 
		--Case 2 即出
		--Csae 3 BackDay
		-- if wTranNo is given, will try to use this rolltran record for rolling
		-- else use CardCode search TranNo
		IF @sTranNo IS NOT NULL AND @sTranNo <> '' AND @sTranNo <> '0' 
		BEGIN
			
			IF ((SELECT COUNT(*) FROM #sDataSet_SetRolling ds INNER JOIN RollsMary_Offline.dbo.eRollTran ert ON ds.wTranNo = ert.wTranNo) > 0)
				BEGIN
					SELECT @sRollTranRID = ert.RowID
						,@sIsNewTran = 'N'
					FROM #sDataSet_SetRolling ds INNER JOIN RollsMary_Offline.dbo.eRollTran ert ON ds.wTranNo = ert.wTranNo			    
				END
			ELSE
				BEGIN
					SELECT @sRollTranRID = ert.RowID
						,@sIsNewTran = 'N'
					FROM #sDataSet_SetRolling ds INNER JOIN RollsMary.dbo.eRollTran ert ON ds.wTranNo = ert.wTranNo                
				END
					
			-- Jay Edit FOR wPeriodCodeIn, wDate, wShift -------------------------------
			-- use for 轉碼管理 (backward adjustment), so need TranNo and get the last Date
        
			-- Lego 2016-06-26 (當執行 即出/取消即出 時, 被免相同TranNo, 使用對上同一樣 wDate, wShift and wRollDateTime)
			if (isnull(@sSettleInstantTranNo,'') <> '')
			BEGIN
				;WITH cteAllRollTranDtl AS (
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary_Offline.dbo.eRollTranDtl ert
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID               
					UNION ALL
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary.dbo.eRollTranDtl ert     
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID               
				), cte_update AS (
					SELECT TOP 1 ds.*, ert.wSeqNo + 1 AS wSeqNo_New  
					FROM #sDataSet_SetRolling ds INNER JOIN cteAllRollTranDtl ert ON ds.wTranNo = ert.wTranNo
					ORDER BY ert.wSeqNo DESC
				)
				UPDATE cte_update SET cte_update.wSeqNo = cte_update.wSeqNo_New
							
			END
			ELSE IF (ISNULL(@sIsTelebetV2RollingProcess,'N') = 'Y')
			BEGIN 
				-- 好E投轉碼交收, 時間由Caller 提供
				;WITH cteAllRollTranDtl AS (
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary_Offline.dbo.eRollTranDtl ert
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID           
					UNION ALL
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary.dbo.eRollTranDtl ert  
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID                             
				), cte_update AS (
					SELECT TOP 1 ds.*,
					ert.wSeqNo + 1 AS wSeqNo_New
					FROM #sDataSet_SetRolling ds INNER JOIN cteAllRollTranDtl ert ON ds.wTranNo = ert.wTranNo
					ORDER BY ert.wSeqNo DESC
				)

				UPDATE cte_update SET 
				cte_update.wSeqNo = cte_update.wSeqNo_New
			END 
			ELSE
			BEGIN
				;WITH cteAllRollTranDtl AS (
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary_Offline.dbo.eRollTranDtl ert
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID       
					UNION ALL
					SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                          ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                          ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                          ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
					FROM RollsMary.dbo.eRollTranDtl ert    
					LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID                       
				), cte_update AS (
					SELECT TOP 1 ds.*,
					ert.wPeriodCodeIn AS wPeriodCodeIn_New, 
					ert.wDate AS wDate_New,
					ert.wShift AS wShift_New,
					ert.wSeqNo + 1 AS wSeqNo_New,
					ert.wRollDateTime AS wRollDateTime_New
					FROM #sDataSet_SetRolling ds INNER JOIN cteAllRollTranDtl ert ON ds.wTranNo = ert.wTranNo
					ORDER BY ert.wSeqNo DESC
				)

				UPDATE cte_update SET 
				cte_update.wPeriodCodeIn = cte_update.wPeriodCodeIn_New, 
				cte_update.wDate = cte_update.wDate_New, 
				cte_update.wShift = cte_update.wShift_New, 
				cte_update.wSeqNo = cte_update.wSeqNo_New,
				cte_update.wRollDateTime = cte_update.wRollDateTime_New

			END
            
			-----------------------------------------------------------------------------------

			IF @sInBackDayInsert != 0 BEGIN --Back day Rolling, user provided date, find out the periodCodeIn
            
				UPDATE ds SET 
					ds.wPeriodCodeIn = sp.wPeriodCodeIn, 
					ds.wRollDateTime = DATEADD(SECOND, -1, cs.wEndDateTime), 
					ds.wShift = cs.wShift
				FROM
					#sDataSet_SetRolling ds	
				INNER JOIN 
					#sAllCompShift cs ON 
					cs.wCompNo = ds.wCompNo
					AND cs.wCageCodeIn = ds.wCageCodeIn
					AND cs.wDate = ds.wDate
					AND cs.wShift = ds.wShift
				INNER JOIN
					#sAllSettlePeriod sp ON 
					cs.wCompNo = sp.wCompNo 
					AND cs.wCageCodeIn = sp.wCageCodeIn 
					AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate			
					
    		END
		END
		ELSE IF (SELECT COUNT(1) FROM #sDataSet_SetRolling ds WHERE ISNULL(ds.wAgentCodeIn,'') <> '' AND ISNULL(ds.wCompNo,'') <> '' AND ISNULL(ds.wCardCode,'') <> '') > 0 
		BEGIN 
			;WITH cteAllWriteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
                       wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran,
                       wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType,
                       wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode 
				FROM RollsMary_Offline.dbo.eRollTran
			), cteAllReadRollTran AS (
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode, ert.wAgentCodeIn, ert.wCurrCode, ert.wCardCode,
                       ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn, ert.wUpdBy, ert.wUpdDt, ert.wAgentStaffName, ert.wSettleInstantTranNo, ert.wIsOperateTran,
                       ert.wIsGrpFirst, ert.wIsCageFirst, ert.wFxRate, ert.wIsPotentialAgent, ert.wPotentialFollowUpBy, ert.wPotentialFollowUpDt, ert.wTableType, ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay, ert.wShowType,
                       ert.wTelbSessionID, ert.wCustType, ert.wPlayType, ert.wIsSCGunner, ert.wPointSettleType, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss, ert.wGuid, ert.wArchive, ert.wIsSkipNation, ert.wSettleCurrCode 
				FROM RollsMary.dbo.eRollTran ert
				LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteAllRollTran AS (
				SELECT * FROM cteAllWriteRollTran
				UNION ALL
				SELECT * FROM cteAllReadRollTran
			)
			UPDATE ds SET 
			@sIsNewTran = 'N',
			@sTranNo = ert.wTranNo,
			@sRollTranRID = ert.wTranNo,
			ds.wTranNo = ert.wTranNo,
			ds.wRollTranRID = ert.wTranNo
			FROM cteAllRollTran ert INNER JOIN #sDataSet_SetRolling ds
			ON ert.wAgentCodeIn = ds.wAgentCodeIn 
			AND ert.wCompNo = ds.wCompNo 
			AND ert.wCardCode = ds.wCardCode
			AND ert.wSettleCurrCode = ds.wSettleCurrCode
			AND ert.wStatus = 'O'
		END
		
		--即出
		-- 補回資料
		IF ISNULL(@sSettleInstantTranNo, '') != '' BEGIN
			IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTran rt WHERE rt.wTranNo =@sTranNo) > 0)
				BEGIN
					SELECT 
						@sRefNoOperate = rt.wRefNoOperate 
						, @sRefNoForeign = rt.wRefNoForeign 
						, @sRefNoBplay = rt.wRefNoBPlay 
					FROM 
        				RollsMary_Offline.dbo.eRollTran rt
					WHERE 
						rt.wTranNo =@sTranNo				    
				END
			ELSE
				BEGIN
					SELECT 
						@sRefNoOperate = rt.wRefNoOperate 
						, @sRefNoForeign = rt.wRefNoForeign 
						, @sRefNoBplay = rt.wRefNoBPlay 
					FROM 
        				RollsMary.dbo.eRollTran rt
					WHERE 
						rt.wTranNo =@sTranNo	                
				END
		END
		
		-- Checking New Tran --------------------------------------------------------------------
		IF (ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'N')
		BEGIN
			SELECT @pErrCode = CASE WHEN @sIsNewTran = 'Y' AND ds.wSetType <> 'KEY' THEN 112
				WHEN @sIsNewTran = 'Y' AND round(ds.wCashAmt + ds.wCapitalAmt + ds.wIOUAmt + ds.wCIOUAmt + ds.wMIOUAmt, 6) = 0 THEN 113
				ELSE 0 END,
				@pErrMsg = CASE WHEN @sIsNewTran = 'Y' AND ds.wSetType <> 'KEY' THEN N'First Rolling for each agent & cardcode must be the case of SetType = KEY (加彩)'
				WHEN @sIsNewTran = 'Y' AND round(ds.wCashAmt + ds.wCapitalAmt + ds.wIOUAmt + ds.wCIOUAmt + ds.wMIOUAmt, 6) = 0 THEN N'First Rolling Amount for each agent & cardcode must not be zero'
				ELSE '' END 
			FROM #sDataSet_SetRolling ds 
		END	
						
		IF @pErrCode != 0 BEGIN
			RAISERROR (@pErrMsg, 11, 1)
		END

		--SELECT 'Checking EXISTS Tran'
		-- Checking EXISTS Tran		
		IF ((ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'N') AND @sIsNewTran = 'N' )
		BEGIN
			IF ((select COUNT(*) from RollsMary_Offline.dbo.eRollTranDtl where wTranNo = @sTranNo and wSetType = 'KEY') > 0)
				BEGIN
					SET @sLastKeyDtlRowId = IsNull((select Max(RowId) from RollsMary_Offline.dbo.eRollTranDtl where wTranNo = @sTranNo and wSetType = 'KEY'),0)			    
				END
			ELSE
				BEGIN
					SET @sLastKeyDtlRowId = IsNull((select Max(RowId) from RollsMary.dbo.eRollTranDtl where wTranNo = @sTranNo and wSetType = 'KEY'),0)                
				END

			DECLARE @sCnt INT = 0;

			SELECT @sCnt = COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtlRatio rr WHERE ROUND(rr.wRatio, 6) <> 0 AND rr.wReferRID = @sLastKeyDtlRowId;

			IF (@sCnt = 0)
			BEGIN
			    SELECT @sCnt = COUNT(*) FROM RollsMary.dbo.eRollTranDtlRatio rr WHERE ROUND(rr.wRatio, 6) <> 0 AND rr.wReferRID = @sLastKeyDtlRowId;
			END

			IF @sLastKeyDtlRowId = 0 OR ISNULL(@sCnt,0) = 0 
			BEGIN
				SET @pErrCode = 114
				SET @pErrMsg = N'Last 加彩 Ratio must not be zero'
				RAISERROR (@pErrMsg, 11, 1)
			END
		END
		------------------------------------------------------------------------------------------------------------------------------------------------------------------------
				
		DECLARE 
		@sTotalCash NUMERIC(18,4), @sTotalCapital NUMERIC(18,4), @sTotalIOU NUMERIC(18,4), @sTotalCIOU NUMERIC(18,4), @sTotalMIO NUMERIC(18,4), @sTotalAll NUMERIC(18,4),
		@sRollRatioCash NUMERIC(18,4), @sRollRatioCapital NUMERIC(18,4), @sRollRatioIOU NUMERIC(18,4), @sRollRatioCIOU NUMERIC(18,4), @sRollRatioMIO NUMERIC(18,4), 
		@sCashRatio NUMERIC(12,6), @sCapitalRatio NUMERIC(12,6), @sIOURatio NUMERIC(12,6), @sCIOURatio NUMERIC(12,6), @sMIORatio NUMERIC(12,6),
		@sRowRollTotal NUMERIC(22,4)
			
		IF @sIsNewTran = 'N'
        BEGIN
			IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtl dtl WHERE dtl.wTranNo = @sTranNo) > 0)
				BEGIN
					SELECT @sRollTranRolling = SUM(dtl.wRolling) + @sRolling,
					@sRollingKey = SUM(dtl.wRolling * CASE WHEN dtl.wSetType = 'KEY' THEN 1 ELSE 0 END) + CASE WHEN @sSetType = 'KEY' THEN @sRolling ELSE 0 END,
					@sSeqNo	= MAX(dtl.wSeqNo) + 1
					FROM  RollsMary_Offline.dbo.eRollTranDtl dtl
					WHERE dtl.wTranNo = @sTranNo			    
				END
			ELSE
				BEGIN
					SELECT @sRollTranRolling = SUM(dtl.wRolling) + @sRolling,
					@sRollingKey = SUM(dtl.wRolling * CASE WHEN dtl.wSetType = 'KEY' THEN 1 ELSE 0 END) + CASE WHEN @sSetType = 'KEY' THEN @sRolling ELSE 0 END,
					@sSeqNo	= MAX(dtl.wSeqNo) + 1
					FROM  RollsMary.dbo.eRollTranDtl dtl
					WHERE dtl.wTranNo = @sTranNo			    
				END
		END			
		
		--SELECT N'加彩/新入場'
		--加彩/新入場
		IF @sSetType = 'KEY' 
		BEGIN

			SET @sTotalCash = 0; set @sTotalCapital = 0; set @sTotalIOU=0; set @sTotalCIOU=0; SET @sTotalMIO = 0;

			IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtl rd INNER JOIN RollsMary_Offline.dbo.eRollTranDtlRatio rr ON rd.RowID = rr.wReferRID WHERE rd.wTranNo = @sTranNo AND rd.wSetType = 'KEY') > 0)
				BEGIN
					SELECT @sTotalCash = isnull(sum(CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalCapital = isnull(sum(CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalIOU = isnull(sum(CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalCIOU = isnull(sum(CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalMIO = isnull(sum(CASE WHEN rr.wRollTypeCode = 'MI' THEN rr.wRollInput ELSE 0 END), 0)
						FROM RollsMary_Offline.dbo.eRollTranDtl rd
						INNER JOIN RollsMary_Offline.dbo.eRollTranDtlRatio rr
							ON rd.RowID = rr.wReferRID
						WHERE rd.wTranNo = @sTranNo
							AND rd.wSetType = 'KEY'			    
				END
			ELSE
				BEGIN
					SELECT @sTotalCash = isnull(sum(CASE WHEN rr.wRollTypeCode = 'C' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalCapital = isnull(sum(CASE WHEN rr.wRollTypeCode = 'S' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalIOU = isnull(sum(CASE WHEN rr.wRollTypeCode = 'I' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalCIOU = isnull(sum(CASE WHEN rr.wRollTypeCode = 'CI' THEN rr.wRollInput ELSE 0 END), 0),
						@sTotalMIO = isnull(sum(CASE WHEN rr.wRollTypeCode = 'MI' THEN rr.wRollInput ELSE 0 END), 0)
						FROM RollsMary.dbo.eRollTranDtl rd
						INNER JOIN RollsMary.dbo.eRollTranDtlRatio rr
							ON rd.RowID = rr.wReferRID
						WHERE rd.wTranNo = @sTranNo
							AND rd.wSetType = 'KEY'			                    
				END
 
			--select @sTotalCash as sTotalCash, @sTotalCapital, @sTotalIOU, @sTotalCIOU, @sTranNo as wTranNo

			SELECT 
				@sTotalCash = ISNULL(@sTotalCash,0) + wCashAmt 		
				,@sTotalCapital	= ISNULL(@sTotalCapital,0) + wCapitalAmt 
				,@sTotalIOU	= ISNULL(@sTotalIOU,0) + wIOUAmt 
				,@sTotalCIOU = ISNULL(@sTotalCIOU,0) + wCIOUAmt  
				,@sTotalMIO	= ISNULL(@sTotalMIO,0) + wMIOUAmt 
				,@sRowRollTotal = ABS(wCashAmt) + ABS(wCapitalAmt) + ABS(wIOUAmt) + ABS(wCIOUAmt) + ABS(wMIOUAmt)
				FROM #sDataSet_SetRolling ds

			set @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU + @sTotalMIO
				
			UPDATE ds SET
				ds.wCashRatio = CASE WHEN ROUND(@sTotalAll,6) = 0 THEN CASE WHEN  ROUND(@sRowRollTotal,6) = 0 THEN 0 ELSE ABS(ds.wCashAmt) / @sRowRollTotal END ELSE ROUND((@sTotalCash / @sTotalAll), 4) END
				,ds.wCapitalRatio = CASE WHEN ROUND(@sTotalAll,6) = 0 THEN CASE WHEN  ROUND(@sRowRollTotal,6) = 0 THEN 0 ELSE ABS(ds.wCapitalAmt) / @sRowRollTotal END ELSE ROUND((@sTotalCapital / @sTotalAll), 4) END
				,ds.wIOURatio = CASE WHEN ROUND(@sTotalAll,6) = 0 THEN CASE WHEN  ROUND(@sRowRollTotal,6) = 0 THEN 0 ELSE ABS(ds.wIOUAmt) / @sRowRollTotal END ELSE ROUND((@sTotalIOU / @sTotalAll), 4) END
				,ds.wCIOURatio = CASE WHEN ROUND(@sTotalAll,6) = 0 THEN CASE WHEN  ROUND(@sRowRollTotal,6) = 0 THEN 0 ELSE ABS(ds.wCIOUAmt) / @sRowRollTotal END ELSE ROUND((@sTotalCIOU / @sTotalAll), 4) END
				,ds.wMIORatio = CASE WHEN ROUND(@sTotalAll,6) = 0 THEN CASE WHEN  ROUND(@sRowRollTotal,6) = 0 THEN 0 ELSE ABS(ds.wMIOUAmt) / @sRowRollTotal END ELSE ROUND((@sTotalMIO / @sTotalAll), 4) END
			FROM #sDataSet_SetRolling ds
					
			-- double check the sum of ratio is 100%
			-- if not balance, allocate more to IOU to pay less commission to agent
					
			SELECT @sCashRatio = ds.wCashRatio, 
				@sCapitalRatio = ds.wCapitalRatio,
				@sIOURatio = ds.wIOURatio,
				@sCIOURatio = ds.wCIOURatio,
				@sMIORatio = ds.wMIORatio
				FROM #sDataSet_SetRolling ds

			IF round(@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio, 4) > 1
			BEGIN
				IF @sCashRatio > 0.1
				BEGIN
					SET @sCashRatio = 1 - (@sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sCapitalRatio > 0.1
				BEGIN
					SET @sCapitalRatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sIOURatio > 0.1
				BEGIN
					SET @sIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sCIOURatio > 0.1
				BEGIN
					SET @sCIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sMIORatio)
				END
				ELSE IF @sMIORatio > 0.1
				BEGIN
					SET @sMIORatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio)
				END
			END
			ELSE IF ROUND(@sCashRatio + @sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio, 4) < 1
			BEGIN
				IF @sIOURatio > 0.1
				BEGIN
					SET @sIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sCIOURatio > 0.1
				BEGIN
					SET @sCIOURatio = 1 - (@sCashRatio + @sCapitalRatio + @sIOURatio + @sMIORatio)
				END
				ELSE IF @sCashRatio > 0.1
				BEGIN
					SET @sCashRatio = 1 - (@sCapitalRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sCapitalRatio > 0.1
				BEGIN
					SET @sCapitalRatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sMIORatio)
				END
				ELSE IF @sMIORatio > 0.1
				BEGIN
					SET @sMIORatio = 1 - (@sCashRatio + @sIOURatio + @sCIOURatio + @sCapitalRatio)
				END
			END
							 					
			--------------------------------------------------------------------------------------------------------------------------------------

			BEGIN--Source Ratio----------------------------------------------------------------------------------------------------
				
				IF ((SELECT COUNT(*)
					FROM #sDataSet_SetRolling ds
					INNER JOIN RollsMary_Offline.dbo.eRollTranDtl rd
						ON ds.wTranNo = rd.wTranNo
					INNER JOIN RollsMary_Offline.dbo.eRollTranDtlSourceRatio rr
						ON rd.RowID = rr.wReferRID
					WHERE rd.wSetType = 'KEY'
					) > 0)
					BEGIN
						INSERT INTO #sSetRollTranDtlSourceRatio
						SELECT - 1000, - 1000, rr.wSourceTypeCode, SUM(rr.wRollInput), SUM(rr.wRollRatio),	0, ds.wUpdBy, ds.wUpdDt
						FROM #sDataSet_SetRolling ds
						INNER JOIN RollsMary_Offline.dbo.eRollTranDtl rd
							ON ds.wTranNo = rd.wTranNo
						INNER JOIN RollsMary_Offline.dbo.eRollTranDtlSourceRatio rr
							ON rd.RowID = rr.wReferRID
						WHERE rd.wSetType = 'KEY'
						GROUP BY rr.wSourceTypeCode,ds.wUpdBy, ds.wUpdDt				    
					END
				ELSE
					BEGIN
						INSERT INTO #sSetRollTranDtlSourceRatio
						SELECT - 1000, - 1000, rr.wSourceTypeCode, SUM(rr.wRollInput), SUM(rr.wRollRatio),	0, ds.wUpdBy, ds.wUpdDt
						FROM #sDataSet_SetRolling ds
						INNER JOIN RollsMary.dbo.eRollTranDtl rd
							ON ds.wTranNo = rd.wTranNo
						INNER JOIN RollsMary.dbo.eRollTranDtlSourceRatio rr
							ON rd.RowID = rr.wReferRID
						WHERE rd.wSetType = 'KEY'
						GROUP BY rr.wSourceTypeCode,ds.wUpdBy, ds.wUpdDt				    
					END
			
				-- Add Rolling	
				IF ((SELECT COUNT(*) FROM #sSetRollTranDtlSourceRatio WHERE wSourceTypeCode = ISNULL(@sRollSource,'')) > 0)
				BEGIN
					UPDATE rr SET RowID = -1, wReferRID = -1, wRollInput = wRollInput + @sRolling, wRollRatio = wRollRatio + @sRolling
					FROM #sSetRollTranDtlSourceRatio rr
					WHERE rr.wSourceTypeCode = ISNULL(@sRollSource,'')
				END
				ELSE
				BEGIN
					INSERT INTO #sSetRollTranDtlSourceRatio (RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
					SELECT -1,-1, ISNULL(ds.wRollSource,''), ds.wRolling, ds.wRolling, 0, ds.wUpdBy, ds.wUpdDt
					FROM #sDataSet_SetRolling ds
				END

				-- Cal Ratio
				SELECT @sTotalSource = SUM(ISNULL(wRollInput,0))
				FROM #sSetRollTranDtlSourceRatio

				IF @sTotalSource = 0 BEGIN
					UPDATE #sSetRollTranDtlSourceRatio SET wRatio = 0
				END
				ELSE 
				BEGIN
					UPDATE #sSetRollTranDtlSourceRatio SET wRatio = (wRollInput / @sTotalSource)
				END

				-- Update Data
				UPDATE rr SET wRollInput = @sRolling, wRollRatio = @sRolling
				FROM #sSetRollTranDtlSourceRatio rr
				WHERE RowID = -1

				UPDATE rr SET RowID = -1, wReferRID = -1, wRollInput = 0, wRollRatio = 0
				FROM #sSetRollTranDtlSourceRatio rr
				WHERE RowID = -1000

			END

			--------------------------------------------------------------------------------------------------------------------------------------
				
		END -- end of setType = 'Key'

		-- setType <> 'Key'
		-- Normal type : don't have to calc new ratio, just follow the previous one
		ELSE BEGIN 

			-- use the last Tran Ratio
			IF (ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'N')
			BEGIN
				IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtlRatio where wReferRID = @sLastKeyDtlRowId) > 0)
					BEGIN
						SELECT @sCashRatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'C' THEN 1 ELSE 0 END ),0)		
							,@sIOURatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'S' THEN 1 ELSE 0 END ),0)
							,@sCIOURatio  = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'I' THEN 1 ELSE 0 END ),0)
							,@sCapitalRatio	 = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'CI' THEN 1 ELSE 0 END ),0)
							,@sMIORatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'MI' THEN 1 ELSE 0 END ),0)
						FROM RollsMary_Offline.dbo.eRollTranDtlRatio where wReferRID = @sLastKeyDtlRowId				    
					END
				ELSE
					BEGIN
						SELECT @sCashRatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'C' THEN 1 ELSE 0 END ),0)		
							,@sIOURatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'S' THEN 1 ELSE 0 END ),0)
							,@sCIOURatio  = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'I' THEN 1 ELSE 0 END ),0)
							,@sCapitalRatio	 = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'CI' THEN 1 ELSE 0 END ),0)
							,@sMIORatio = ISNULL(SUM(wRatio * CASE WHEN wRollTypeCode = 'MI' THEN 1 ELSE 0 END ),0)
						FROM RollsMary.dbo.eRollTranDtlRatio where wReferRID = @sLastKeyDtlRowId                    
					END
			END
			ELSE
			BEGIN 
				SELECT @sCashRatio = dssr.wCashRatio		
					,@sIOURatio = dssr.wIOURatio
					,@sCIOURatio  = dssr.wCIOURatio
					,@sCapitalRatio	 = dssr.wCapitalRatio
					,@sMIORatio = dssr.wMIORatio
				FROM #sDataSet_SetRolling dssr

			END
								
			IF ISNULL(@sLastKeyDtlRowId,0) <> 0 BEGIN
				
				IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtl dtl INNER JOIN #sDataSet_SetRolling ds ON dtl.wTranNo = ds.wTranNo WHERE dtl.RowID = @sLastKeyDtlRowId) > 0)
					BEGIN
						UPDATE ds
						SET ds.wIsMthInterestRoll = dtl.wIsMthInterestRoll,
							ds.wIsLocalCapital = dtl.wIsLocalCapital,
							ds.wIOURefNo = ertdi.wIOURefNo
						FROM RollsMary_Offline.dbo.eRollTranDtl dtl
						LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=dtl.RowID
						INNER JOIN #sDataSet_SetRolling ds
							ON dtl.wTranNo = ds.wTranNo
						WHERE dtl.RowID = @sLastKeyDtlRowId				    
					END
				ELSE
					BEGIN
						UPDATE ds
						SET ds.wIsMthInterestRoll = dtl.wIsMthInterestRoll,
							ds.wIsLocalCapital = dtl.wIsLocalCapital,
							ds.wIOURefNo = ertdi.wIOURefNo
						FROM RollsMary.dbo.eRollTranDtl dtl
					    LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=dtl.RowID
						INNER JOIN #sDataSet_SetRolling ds
							ON dtl.wTranNo = ds.wTranNo
						WHERE dtl.RowID = @sLastKeyDtlRowId                    
					END
			END
				
			--Source Ratio----------------------------------------------------------------------------------------------------

			IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eRollTranDtlSourceRatio rr where rr.wReferRID = @sLastKeyDtlRowId) > 0)
				BEGIN
					INSERT INTO #sSetRollTranDtlSourceRatio
					select -1, -1, rr.wSourceTypeCode, 0, 0, wRatio, @sUpdBy, @sUpdDt
					from RollsMary_Offline.dbo.eRollTranDtlSourceRatio rr 
					where rr.wReferRID = @sLastKeyDtlRowId			    
				END
			ELSE
				BEGIN
					INSERT INTO #sSetRollTranDtlSourceRatio
					select -1, -1, rr.wSourceTypeCode, 0, 0, wRatio, @sUpdBy, @sUpdDt
					from RollsMary.dbo.eRollTranDtlSourceRatio rr 
					where rr.wReferRID = @sLastKeyDtlRowId			    
				END
		
			-- Cal wRollRatio
			UPDATE #sSetRollTranDtlSourceRatio SET wRollRatio = @sRolling * wRatio

			------------------------------------------------------------------------------------------------------
				
		END
            
		SET @sRollRatioCash = ROUND(@sRolling * @sCashRatio, -4)
		SET @sRollRatioCapital = ROUND(@sRolling * @sCapitalRatio, -4)
		SET @sRollRatioIOU = ROUND(@sRolling * @sIOURatio, -4)
		SET @sRollRatioCIOU = ROUND(@sRolling * @sCIOURatio, -4)
		SET @sRollRatioMIO = ROUND(@sRolling * @sMIORatio, -4)				

		-- double check ratio amount
		-- if not balance, allocate more to IOU to pay less commission to agent
		if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @sRolling, 0) > 0 begin
			if @sCashRatio > 0.1 begin
				set @sRollRatioCash = @sRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @sCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @sRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @sIOURatio > 0.1 begin
				set @sRollRatioIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @sCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			END
			ELSE IF @sMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			END
		END
		ELSE IF ROUND(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @sRolling, 0) < 0 BEGIN
			IF @sIOURatio > 0.1 begin
				set @sRollRatioIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @sCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			end
			ELSE IF @sCashRatio > 0.1 begin
				set @sRollRatioCash = @sRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @sCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @sRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
			ELSE IF @sMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @sRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			END
		END

		UPDATE ds SET 
			@sPeriodCodeIn = ds.wPeriodCodeIn,
			@sShift = ds.wShift,
			@sDate = ds.wDate,
			ds.wCashRatio = @sCashRatio,
			ds.wCapitalRatio = @sCapitalRatio,
			ds.wIOURatio = @sIOURatio,
			ds.wCIOURatio = @sCIOURatio,
			ds.wMIORatio = @sMIORatio,

			ds.wCashRatioAmt = @sRollRatioCash,
			ds.wCapitalRatioAmt = @sRollRatioCapital,
			ds.wIOURatioAmt = @sRollRatioIOU,
			ds.wCIOURatioAmt = @sRollRatioCIOU,
			ds.wMIORatioAmt = @sRollRatioMIO			 
		FROM #sDataSet_SetRolling ds
        
		------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

		--Update FxRate------------------------
		IF (ISNULL(@sSettleInstantTranNo, '') = ''AND isnull(@sFxRate, 0) <> 0
		OR (isnull(@sFxRate, 0) = 0))
		BEGIN
			SET @sFxRate = isnull((SELECT TOP 1 wFxRate	FROM RollsMary.dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)
		END

		UPDATE ds SET 
			ds.wFxRate = @sFxRate,
			ds.wFxRateChip = ccp.wFxRate,
			ds.wRollingHKD = wRolling * ccp.wFxRate * @sFxRate
		FROM #sDataSet_SetRolling ds
		INNER JOIN RollsMary.dbo.mChipCurrencyPeriod ccp
		ON ds.wChipCode = ccp.wChipCode
		AND ccp.wToCurrCode = ds.wCurrCode

		--SELECT * FROM #sDataSet_SetRolling

		------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
	END TRY
	BEGIN CATCH		
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 888;
	    END

	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', ERROR_NUMBER(), ') ', ERROR_MESSAGE());

	END CATCH

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
		END
			IF @pErrCode != 0 BEGIN
				RAISERROR (@pErrMsg, 11, 1)
			END

			DECLARE @sRollTranXML XML

			IF @sIsNewTran = 'Y' BEGIN
	
				-- SetRollTran ------------------------------------------------------------------------------
				                
				SELECT @sRollTranXML = 
				(SELECT RowId = 0,
					wCompNo,
					wCageCodeIn,
					wTranNo,
					wCardCode,
					wChipCode,
					wDate = isnull(ds.wDate, @sNow),
					wShift,
					wInDateTime = ds.wUpdDt,
					wOutDateTime = NULL,
					wCounter,
					wRollCount = 1,
					wAgentCodeIn,
					wCurrCode,
					wFxRate,
					wRolling = @sRollTranRolling,
					wRollingKey = @sRollingKey,
					wCustWinLoss = NULL,
					wStatus = CASE WHEN @sInBackDayInsert = 0 THEN 'O' ELSE 'C' END,
					wStatus_Place = CASE WHEN @sInBackDayInsert = 0 THEN (CASE WHEN (@sSendSMS = 'N') THEN 'C' ELSE NULL END) ELSE 'C' END,
					wStatus_SMS = CASE WHEN @sInBackDayInsert = 0 THEN (CASE WHEN (@sSendSMS = 'N') THEN 'C' ELSE NULL END) ELSE 'C' END,
					wIsPotentialAgent = 'N',
					wPeriodCodeIn,
					wUpdBy,
					wUpdDt,
					wAgentStaffName,
					wTableType = '',
					wIsOperateTran = CASE WHEN ds.wCardCode LIKE '%Y%' THEN 'Y' ELSE 'N' END,
					wSettleInstantTranNo = @sSettleInstantTranNo,
					wIsGrpFirst = 'N',
					wIsCageFirst = 'N',
					wRefNoOperate = @sRefNoOperate,
					wRefNoForeign = @sRefNoForeign,
					wRefNoBPlay = @sRefNoBPlay,
					wShowType,
					wTelbSessionID,
					wCustType,
					wPlayType,
					wTableCheckOutAmt,
					wTips,
					wWinLoss,
					wIsSkipNation = 'N',
					wSettleCurrCode
				FROM #sDataSet_SetRolling ds

				FOR XML RAW('Record'), ROOT('DataSet'))
            
				--SELECT @sRollTranXML

				EXEC [spa].[SetRollTran_Offline]
					@pXML = @sRollTranXML,
					@pActionType = 'I',
					@pMainCompNo = @pMainCompNo,
					@pNonceToken = '', 
					@pRtnTable = 'N',
					@pRtnRowID = @sRollTranRID OUTPUT,
	    			@pErrCode = @pErrCode OUTPUT,	
					@pErrMsg = @pErrMsg OUTPUT
                
				SELECT @pRollTranRID = @sRollTranRID, @sTranNo = @sRollTranRID

				UPDATE ds SET 
					ds.wRollTranRID = @sRollTranRID,
					ds.wTranNo = @sRollTranRID
				FROM #sDataSet_SetRolling ds

				--Offline Tran Dtl Row Mapping
				INSERT INTO #sDataSet_OfflineRIDMapping
						( RowID ,
						  wHeadTranDtlRID ,
						  wTailTranDtlRID ,
						  wTableName ,
						  wOfflineRID ,
						  wMappingStr ,
						  wOnlineRID ,
						  wIsDeleted
						)
				VALUES  ( 0 , -- RowID - bigint
						  0 , -- wHeadTranDtlRID - bigint
						  0 , -- wTailTranDtlRID - bigint
						  'eRollTran' , -- wTableName - varchar(50)
						  @sRollTranRID , -- wOfflineRID - bigint
						  @sGuid , -- wMappingStr - varchar(50)
						  0 ,  -- wOnlineRID - bigint
						  'Y' -- wIsDeleted - char(1)
						);
				--End Offline Tran Dtl Row Mapping

				IF @pErrCode != 0 BEGIN
					RAISERROR (@pErrMsg, 11, 1)
				END
				---------------------------------------------------------------------------------------------------
				
			END
			ELSE BEGIN

				SELECT @sRollTranXML = 
				(SELECT ds.wRollTranRID AS RowID,
					ert.wCompNo,
					ert.wCageCodeIn,
					ert.wTranNo,
					ert.wCardCode,
					ert.wChipCode,
					ert.wDate,
					ert.wShift,
					ert.wInDateTime,
					ert.wOutDateTime,
					ert.wCounter,
					ert.wRollCount,
					ert.wAgentCodeIn,
					ert.wCurrCode,
					ert.wFxRate,
					wRolling = @sRollTranRolling,
					wRollingKey = @sRollingKey,
					ert.wCustWinLoss,
					ert.wStatus,
					ert.wStatus_Place,
					ert.wStatus_SMS,
					ert.wIsPotentialAgent,
					ert.wPeriodCodeIn,
					ds.wUpdBy,
					ds.wUpdDt,
					ert.wAgentStaffName,
					ert.wTableType,
					ert.wIsOperateTran,
					ert.wSettleInstantTranNo,
					ert.wIsGrpFirst,
					ert.wIsCageFirst,
					ert.wRefNoOperate,
					ert.wRefNoForeign,
					ert.wRefNoBPlay,
					ert.wShowType,
					ert.wTelbSessionID,
					ert.wCustType,
					ert.wPlayType,
					ert.wTableCheckOutAmt,
					ert.wTips,
					ert.wWinLoss,
					ert.wGuid,
					ert.wIsSkipNation,
					ert.wSettleCurrCode
				FROM #sDataSet_SetRolling ds
				INNER JOIN dbo.eRollTran ert
				ON ert.RowID = ds.wRollTranRID

				FOR XML RAW('Record'), ROOT('DataSet'))
            
				--SELECT @sRollTranXML

				EXEC [spa].[SetRollTran_Offline]
					@pXML = @sRollTranXML,
					@pActionType = 'U',
					@pMainCompNo = @pMainCompNo,
					@pNonceToken = '', 
					@pRtnTable = 'N',
					@pRtnRowID = @sRollTranRID OUTPUT,
	    			@pErrCode = @pErrCode OUTPUT,	
					@pErrMsg = @pErrMsg OUTPUT

				IF @pErrCode != 0 BEGIN
					RAISERROR (@pErrMsg, 11, 1)
				END
							
			END

			------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
					
			DECLARE @sPeriodCodeIn_YearMth varchar(6)
			SET @sPeriodCodeIn_YearMth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N','N')
			
			;WITH cteAllWriteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
                       wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran,
                       wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType,
                       wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode 
				FROM RollsMary_Offline.dbo.eRollTran
			), cteAllReadRollTran AS (
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode, ert.wAgentCodeIn, ert.wCurrCode, ert.wCardCode,
                       ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn, ert.wUpdBy, ert.wUpdDt, ert.wAgentStaffName, ert.wSettleInstantTranNo, ert.wIsOperateTran,
                       ert.wIsGrpFirst, ert.wIsCageFirst, ert.wFxRate, ert.wIsPotentialAgent, ert.wPotentialFollowUpBy, ert.wPotentialFollowUpDt, ert.wTableType, ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay, ert.wShowType,
                       ert.wTelbSessionID, ert.wCustType, ert.wPlayType, ert.wIsSCGunner, ert.wPointSettleType, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss, ert.wGuid, ert.wArchive, ert.wIsSkipNation, ert.wSettleCurrCode 
				FROM RollsMary.dbo.eRollTran ert
				LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteAllRollTran AS (
				SELECT * FROM cteAllWriteRollTran
				UNION ALL
				SELECT * FROM cteAllReadRollTran
			), cteAllRollTranDtl AS (
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                        ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                        ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                        ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
				FROM RollsMary_Offline.dbo.eRollTranDtl ert
				LEFT JOIN eRollTranDtlIOU ertdi ON ert.RowID=ertdi.wReferRID
				UNION ALL
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                        ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                        ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                        ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
				FROM RollsMary.dbo.eRollTranDtl ert              
				LEFT JOIN eRollTranDtlIOU ertdi ON ert.RowID=ertdi.wReferRID      
			), cte_Rollingbal AS (
				SELECT 	wDailyBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wDate = @sDate 
								AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode
								AND ((@sChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (@sChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END ),0)

						,wMthBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN 
								ertd.wCurrCode = @sCurrCode
								--AND ert.wCardCode = @sCardCode
								AND ((@sChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (@sChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END),0)

						,wCageDailyBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wCompNo = @sCompNo 
								AND ertd.wDate = @sDate
								AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode 
								AND ((@sChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (@sChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END),0)

						,wCageMthBal  = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wCompNo = @sCompNo
								--AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode
								AND ((@sChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX','E')) OR (@sChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG','BE'))) THEN 1 ELSE 0 END),0)
				FROM cteAllRollTran ert
				INNER JOIN cteAllRollTranDtl ertd
				ON ert.wTranNo = ertd.wTranNo
				WHERE ert.wAgentCodeIn = @sAgentCodeIn
					AND ertd.wYear + ertd.wMonth = @sPeriodCodeIn_YearMth
			)

			SELECT @sDailyBal = wDailyBal + @sRolling
				,@sMthBal = wMthBal + @sRolling
				,@sCageDailyBal = wCageDailyBal + @sRolling
				,@sCageMthBal = wCageMthBal + @sRolling
			FROM cte_Rollingbal


			---- calc data for eRollTranDtl
			--set @wDailyBal = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			--					where m.wAgentCodeIn = @wAgentCodeIn 
			--					and m.wCardCode = @wCardCode 
			--					and d.wDate = @sDate
			--					--如果不等於B數 SELECT '' 加 BX = 偷食
			--					AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX')) OR
			--					(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG'))))
			--					,0) 
			--					+ @wRolling 

			--set @wMthBal  = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			--					where m.wAgentCodeIn = @wAgentCodeIn 
			--					and m.wCardCode = @wCardCode 
			--					and d.wYear+d.wMonth = @sPeriodCodeIn_YearMth
			--					AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX')) OR
			--					(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG'))))
			--					,0) 
			--					+ @wRolling 

			--set @wCageDailyBal = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			--					where m.wAgentCodeIn = @wAgentCodeIn 
			--					and m.wCompNo = @wCompNo 
			--					AND d.wCageCodeIn = @wCageCodeIn
			--					and m.wCardCode = @wCardCode 
			--					and d.wDate = @sDate
			--					AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX')) OR
			--					(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG'))))
			--					,0) 
			--					+ @wRolling 

			--set @wCageMthBal  = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
			--					where m.wAgentCodeIn = @wAgentCodeIn 
			--					and m.wCompNo = @wCompNo 
			--					AND d.wCageCodeIn = @wCageCodeIn
			--					and m.wCardCode = @wCardCode 
			--					and d.wYear+d.wMonth = @sPeriodCodeIn_YearMth
			--					AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX')) OR
			--					(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG'))))
			--					,0) 
			--					+ @wRolling 



			-- SetRollTranDtl ------------------------------------------------------------------------------
			DECLARE @sRollTranDtlXML XML
		
			--IF @sIsNewTran = 'N' BEGIN
			--	SELECT TOP 1 @sCurrCode = wCurrCode, @sChipCode = ert.wChipCode FROM dbo.eRollTran ert WHERE ert.wTranNo = @sTranNo
			
			--	if ((ISNULL(@sSettleInstantTranNo,'')='' AND ISNULL(@sFxRate,0) <> 0) OR (ISNULL(@sFxRate,0) = 0))	
			--	BEGIN	
			--		SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@sCurrCode, 'HKD', @sYearMth, '', '')), 0)
			--	END

			--	UPDATE ds SET 
			--		ds.wCurrCode = @sCurrCode,
			--		ds.wFxRate = @sFxRate,
			--		ds.wFxRateChip = ccp.wFxRate,
			--		ds.wRollingHKD = wRolling * ccp.wFxRate * @sFxRate
			--	FROM #sDataSet_SetRolling ds
			--	INNER JOIN mChipCurrencyPeriod ccp
			--	ON ds.wChipCode = ccp.wChipCode
			--	AND ccp.wToCurrCode = ds.wCurrCode
			--END
			
			SELECT @sRollTranDtlXML = 
			(SELECT 
				RowID = 0,
				wCompNo,
				wCageCodeIn,
				wTranNo,
				wSeqNo = @sSeqNo,
				wDate,
				wShift,
				wPeriodCodeIn,
				wRollDateTime,
				wCashType,
				wRolling = @sRolling,
				wRollTranBal = @sRollTranRolling,
				wDailyBal = @sDailyBal,
				wMthBal = @sMthBal,
				wCageDailyBal = @sCageDailyBal,
				wCageMthBal = @sCageMthBal,
				wRemark,
				wSetType,
				wUpdBy,
				wUpdDt,
				wPrtPage,
				wPrtRow,
				wIOURefNo,
				wAgentCodeIn,
				wYear = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'Y', 'N'),
				wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N', 'Y'),
				wSettleInstantTranNo = @sSettleInstantTranNo,
				wSettleInstantRefNo,
				wCurrCode,
				wFxRate,
				wIsMthInterestRoll,
				wIsLocalCapital,
				wFxRateChip,
				wRollingHKD,
				wTelbSessionID = '',
				wRollSource,
				wGuid,
				wSettleCurrCode
			FROM #sDataSet_SetRolling ds

			FOR XML RAW('Record'), ROOT('DataSet'))		

			--SELECT @sRollTranDtlXML

			EXEC [spa].[SetRollTranDtl_Offline]
				@pXML = @sRollTranDtlXML,
				@pActionType = 'I',
				@pMainCompNo = @pMainCompNo,
				@pNonceToken = '', 
				@pRtnTable = 'N',
				@pRtnRowID = @sRollTranDtlRID OUTPUT,
				@pErrCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT

			--Offline Tran Dtl Row Mapping
			INSERT INTO #sDataSet_OfflineRIDMapping
					( RowID ,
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
						'eRollTranDtl' , -- wTableName - varchar(50)
						@sRollTranDtlRID , -- wOfflineRID - bigint
						@sGuid , -- wMappingStr - varchar(50)
						0 ,  -- wOnlineRID - bigint
						'Y' -- wIsDeleted - char(1)
					);
			--End Offline Tran Dtl Row Mapping
        
			IF @pErrCode != 0 BEGIN
				RAISERROR (@pErrMsg, 11, 1)
			END

			---------------------------------------------------------------------------------------------------            

			--Insert 營運單
			If ISNULL(@sRefNoOperate, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        		-- Check Any Changes
				DECLARE @sOriginalOperateRefNo		AS	NVARCHAR(MAX) = ''
				Select @sOriginalOperateRefNo = Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1)
				From(Select distinct ST2.wTranNo, 
    				   (Select ST1.wOperateTranRefNo + ',' AS [text()]
            			From (SELECT DISTINCT wTranNo, wOperateTranRefNo FROM RollsMary.dbo.eRollTranDtlOperate) ST1
						Where ST1.wTranNo = ST2.wTranNo
						ORDER BY ST1.wTranNo
            		For XML PATH ('')) [wOperateRefNo]
				From 
            		RollsMary.dbo.eRollTranDtlOperate ST2) Main where wTranNo = @sTranNo
            
        		IF @sOriginalOperateRefNo != @sRefNoOperate BEGIN
            		-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        			SELECT
        				@sCntInvalidOperateRefNo = COUNT(*)
        			FROM
        				RollsMary.dbo.fnSplit_VARCHAR(@sRefNoOperate, ',') refno
        			INNER JOIN
        				RollsMary.dbo.vwOperateTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
					INNER JOIN
                		RollsMary.dbo.eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @sTranNo AND rtdo.wOperateTranDtlRID = otd.RowID
                    
					IF @sCntInvalidOperateRefNo > 0 BEGIN
						set @pErrCode = 6
						set @pErrMsg = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
						RAISERROR (@pErrMsg, 11, 1)
            		END
            
            		DELETE eRollTranDtlOperate WHERE wTranNo = @sTranNo
            
	        		INSERT INTO 
    	        		dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
            			@sTranNo, @sRollTranDtlRID, ot.wRefNo, otd.RowID, @sUpdBy, @sUpdDt
            		FROM 
	            		RollsMary.dbo.eOperateTran ot
    				INNER JOIN
        	    		(SELECT DISTINCT item FROM RollsMary.dbo.fnSplit_VARCHAR(@sRefNoOperate, ',')) AS refNo ON ot.wRefNo = refNo.item
            		INNER JOIN
            			RollsMary.dbo.eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
					WHERE
    	        		otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')

					--  更新場面相關的客人上下數的wOperateType = 'OP'
					/*
					IF (ISNULL(@wRefNoOperate, '') != '') BEGIN
                		UPDATE eCustWinLossTran SET wOperateType = 'OP' WHERE wRollTranNo = @sTranNo AND wOperateType != 'OP'
					END
					*/
				END
			END

			--Insert 海外單
			If ISNULL(@sRefNoForeign, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        		-- Check Any Changes
				DECLARE @sOriginalForeignRefNo		AS	NVARCHAR(MAX) = ''
				Select @sOriginalForeignRefNo = Left(Main.[wForeignTranRefNo],Len(Main.[wForeignTranRefNo])-1)
				From(Select distinct ST2.wTranNo, 
    				   (Select ST1.wForeignTranRefNo + ',' AS [text()]
            			From (SELECT DISTINCT wTranNo, wForeignTranRefNo FROM RollsMary.dbo.eRollTranDtlForeign) ST1
						Where ST1.wTranNo = ST2.wTranNo
						ORDER BY ST1.wTranNo
            		For XML PATH ('')) [wForeignTranRefNo]
				From 
            		RollsMary.dbo.eRollTranDtlForeign ST2) Main where wTranNo = @sTranNo
            
        		IF @sOriginalForeignRefNo != @sRefNoForeign BEGIN
            		-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        			SELECT
        				@sCntInvalidForeignRefNo = COUNT(*)
        			FROM
        				RollsMary.dbo.fnSplit_VARCHAR(@sRefNoForeign, ',') refno
        			INNER JOIN
        				RollsMary.dbo.vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
					INNER JOIN
                		RollsMary.dbo.eRollTranDtlForeign AS rtdo ON rtdo.wTranNo != @sTranNo AND rtdo.wForeignTranDtlRID = otd.RowID
                    
					IF @sCntInvalidForeignRefNo > 0 BEGIN
						set @pErrCode = 6
						set @pErrMsg = N'Invalid Foreign Ref#. 海外編號已綁定過, 不允許重覆綁定'
						RAISERROR (@pErrMsg, 11, 1)
            		END
				
            		DELETE eRollTranDtlForeign WHERE wTranNo = @sTranNo
            
	        		INSERT INTO 
    	        		dbo.eRollTranDtlForeign (wTranNo, wReferRID, wForeignTranRefNo, wForeignTourNo,wForeignTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
            			@sTranNo, @sRollTranDtlRID, ot.wRefNo, ot.wForeignTourNo,otd.RowID, @sUpdBy, @sUpdDt
            		FROM 
	            		RollsMary.dbo.eForeignTran ot
    				INNER JOIN
        	    		(SELECT DISTINCT item FROM RollsMary.dbo.fnSplit_VARCHAR(@sRefNoForeign, ',')) AS refNo ON ot.wRefNo = refNo.item
            		INNER JOIN
            			RollsMary.dbo.eForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
					WHERE
    	        		otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
				END
			END

			--Insert B數單 to RollTranDtlBPlay & Update wRollTranNo of eBPlayTran
			If ((ISNULL(@sIsTelebetV2RollingProcess, 'N') = 'Y') OR (ISNULL(@sRefNoBPlay, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0)) BEGIN
        		-- Check Any Changes
				DECLARE @sOriginalBPlayRefNo		AS	NVARCHAR(MAX) = ''
				Select @sOriginalBPlayRefNo = Left(Main.[wBPlayTranRefNo],Len(Main.[wBPlayTranRefNo])-1)
				From(Select distinct ST2.wTranNo, 
    				   (Select ST1.wBPlayTranRefNo + ',' AS [text()]
            			From (SELECT DISTINCT wTranNo, wBPlayTranRefNo FROM RollsMary.dbo.eRollTranDtlBPlay) ST1
						Where ST1.wTranNo = ST2.wTranNo
						ORDER BY ST1.wTranNo
            		For XML PATH ('')) [wBPlayTranRefNo]
				From 
            		dbo.eRollTranDtlBPlay ST2) Main where wTranNo = @sTranNo
            
				--Insert B數單 to RollTranDtlBPlay
        		IF @sOriginalBPlayRefNo != @sRefNoBPlay BEGIN
            		-- CHECK BPlay: 同一場次不能綁多於一張Rolling卡
        			SELECT
        				@sCntInvalidBPlayRefNo = COUNT(*)
        			FROM
        				RollsMary.dbo.fnSplit_VARCHAR(@sRefNoBPlay, ',') refno
        			INNER JOIN
        				RollsMary.dbo.vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
					INNER JOIN
                		RollsMary.dbo.eRollTranDtlBPlay AS rtdo ON rtdo.wTranNo != @sTranNo AND rtdo.wBPlayTranDtlRID = otd.RowID
                    
					IF @sCntInvalidBPlayRefNo > 0 BEGIN
						set @pErrCode = 6
						set @pErrMsg = N'Invalid BPlay Ref#. B數編號已綁定過, 不允許重覆綁定'
						RAISERROR (@pErrMsg, 11, 1)
            		END
				
            		DELETE eRollTranDtlBPlay WHERE wTranNo = @sTranNo
            
	        		INSERT INTO 
    	        		dbo.eRollTranDtlBPlay (wTranNo, wReferRID, wBPlayTranRefNo, wBPlayTranDtlRID, wUpdBy, wUpdDt)
					SELECT 
            			@sTranNo, @sRollTranDtlRID, ot.wRefNo, otd.RowID, @sUpdBy, @sUpdDt
            		FROM 
	            		RollsMary.dbo.eBPlayTran ot
    				INNER JOIN
        	    		(SELECT DISTINCT item FROM RollsMary.dbo.fnSplit_VARCHAR(@sRefNoBPlay, ',')) AS refNo ON ot.wRefNo = refNo.item
            		INNER JOIN
            			RollsMary.dbo.eBPlayTranDtl otd ON ot.RowID = otd.wBPlayTranRID
					WHERE
    	        		otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')

					-- Update wRollTranNo of eBPlayTran
					UPDATE bd SET wRollTranNo = rb.wTranNo
							FROM eRollTranDtlBPlay rb
								INNER JOIN eBPlayTranDtl bd ON bd.RowID = rb.wBPlayTranDtlRID
							WHERE rb.wTranNo = @sTranNo
				END
			END
        
        
			-- add records to eRollTranDtlRatio		
			SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt INTO #tmpRollTranDtlRatio FROM RollsMary_Offline.dbo.eRollTranDtlRatio WHERE 1 = 0

			DECLARE @sSeqNoRollTranDtlRatio BIGINT,
			@sRollTranDtlRatioRowNo BIGINT

			--EXEC dbo.spaGetRowID @pMainCompNo, 'eRollTranDtlRatio', 5, @sSeqNoRollTranDtlRatio OUTPUT
			EXEC spa.GetRowID_Mut @pMainCompNo, 'eRollTranDtlRatio',5, @pReturnRID = @sSeqNoRollTranDtlRatio output;
			SET @sSeqNoRollTranDtlRatio -= 4

			SET @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio 
			INSERT INTO #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			select @sRollTranDtlRatioRowNo,@sRollTranDtlRID, 'C', wCashAmt, case when wSetType = 'KEY' then wCashAmt else @sRollRatioCash end, @sCashRatio, wUpdBy, wUpdDt
			FROM #sDataSet_SetRolling ds
		
			SET @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 1
			INSERT INTO #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			SELECT @sRollTranDtlRatioRowNo,@sRollTranDtlRID, 'S', wCapitalAmt, case when wSetType = 'KEY' then wCapitalAmt else @sRollRatioCapital end, @sCapitalRatio, wUpdBy, wUpdDt
			FROM #sDataSet_SetRolling ds

			SET @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 2
			INSERT INTO #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			SELECT @sRollTranDtlRatioRowNo,@sRollTranDtlRID, 'I', wIOUAmt,case when wSetType = 'KEY' then wIOUAmt else @sRollRatioIOU end, @sIOURatio, wUpdBy, wUpdDt
			FROM #sDataSet_SetRolling ds

			SET @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 3
			INSERT INTO #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			SELECT @sRollTranDtlRatioRowNo,@sRollTranDtlRID, 'CI', wCIOUAmt, case when wSetType = 'KEY' then wCIOUAmt else @sRollRatioCIOU end, @sCIOURatio, wUpdBy, wUpdDt
			FROM #sDataSet_SetRolling ds

			SET @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 4
			INSERT INTO #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			SELECT @sRollTranDtlRatioRowNo,@sRollTranDtlRID, 'MI', ISNULL(wMIOUAmt,0), ISNULL(case when wSetType = 'KEY' then wMIOUAmt else @sRollRatioMIO END,0), ISNULL(@sMIORatio,0), wUpdBy, wUpdDt
			FROM #sDataSet_SetRolling ds
			---------------------------------------------------------------------------------------------------------------------
			--INSERT ONCE
			INSERT INTO eRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt FROM #tmpRollTranDtlRatio 

			----------------------------------------------------------------------------------------------------------------------

			--2018-08-29 OP#21412,月結特批Marker佣金顯示，更新 RollTranDtlIOURatio記錄
			DECLARE @sRollTranDtlIOURatioXML			XML,
					@sRollTranDtlIOURatioErrorCode		INT = 0,
					@sRollTranDtlIOURatioErrorMsg		NVARCHAR(200) = ''

			DECLARE @sTempRollTranDtlRID TABLE(
				wRollTranDtlRID   BIGINT
			)

			--需要有IOU單的轉碼才需要計算
			;WITH cteRollTranDtl AS(
				SELECT ertd.RowID,ertd.wTranNo,ertd.wSeqNo
				FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
				WHERE ertd.RowID = @sRollTranDtlRID
			)
			INSERT INTO @sTempRollTranDtlRID (wRollTranDtlRID)
			SELECT crtd.RowID
			FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
			INNER JOIN dbo.eRollTranDtlIOU ertdi WITH(NOLOCK) ON ertdi.wTranNo = ertd.wTranNo AND ertdi.wReferRID = ertd.RowID
			INNER JOIN cteRollTranDtl crtd WITH(NOLOCK) ON crtd.wTranNo = ertd.wTranNo AND crtd.wSeqNo >= ertd.wSeqNo
			GROUP BY crtd.RowID

			IF EXISTS(SELECT 1 FROM @sTempRollTranDtlRID)
			BEGIN
				--插入新的記錄
				SELECT @sRollTranDtlIOURatioXML = (SELECT wRollTranDtlRID
													FROM @sTempRollTranDtlRID
													FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = NULL, -- xml
					@pRollTranDtlRIDXML = @sRollTranDtlIOURatioXML,
					@pMainCompNo = @pMainCompNo, -- int
					@pErrCode = @sRollTranDtlIOURatioErrorCode OUTPUT, -- int
					@pErrMsg = @sRollTranDtlIOURatioErrorMsg OUTPUT -- nvarchar(200)

				IF @sRollTranDtlIOURatioErrorCode <> 0
				BEGIN
					RAISERROR (@sRollTranDtlIOURatioErrorMsg, 11, 1)
				END
			END

			----------------------------------------------------------------------------------------------------------------------
		
			--Offline Tran Dtl Row Mapping
			INSERT INTO #sDataSet_OfflineRIDMapping
					( RowID ,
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
					'eRollTranDtlRatio',
					RowID,
					@sGuid + wRollTypeCode,
					0 ,  -- wOnlineRID - bigint
					'Y' -- wIsDeleted - char(1)
			FROM #tmpRollTranDtlRatio
			--End Offline Tran Dtl Row Mapping			

			----------------------------------------------------------------------------------------------------------------------
			--Insert eRollTranDtlSourceRatio

			UPDATE #sSetRollTranDtlSourceRatio SET wReferRID = @sRollTranDtlRID
		
			DECLARE 
				@sRollTranDtlSourceRatioXML				XML = '',
				@sRollTranDtlSourceRatioErrorCode		INT = 0,
				@sRollTranDtlSourceRatioErrorMsg		NVARCHAR(100) = '',
				@sRtnXML								XML = '',
				@sDocHandleForRtnXML					INT
		
			SELECT @sRollTranDtlSourceRatioXML = 
			(SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, 'I' AS wActionType
			FROM #sSetRollTranDtlSourceRatio
			FOR XML RAW('Record'), ROOT('DataSet'))

			--SELECT @sRollTranDtlSourceRatioXML

			EXEC [spa].[SetRollTranDtlSourceRatio_Offline]
				@pXML = @sRollTranDtlSourceRatioXML,
				@pMainCompNo = @pMainCompNo,
				@pNonceToken = '', 
				@pOfflineRIDMappingXML = @sRtnXML OUTPUT,
				@pErrCode = @sRollTranDtlSourceRatioErrorCode OUTPUT,
				@pErrMsg = @sRollTranDtlSourceRatioErrorMsg OUTPUT

			IF	@sRollTranDtlSourceRatioErrorCode <> 0
			BEGIN
				raiserror (@sRollTranDtlSourceRatioErrorMsg, 11, 1)
			END

			--Offline Tran Dtl Row Mapping
			EXEC sp_xml_preparedocument @sDocHandleForRtnXML OUTPUT, @sRtnXML

			INSERT INTO #sDataSet_OfflineRIDMapping
					( RowID ,
						wHeadTranDtlRID ,
						wTailTranDtlRID ,
						wTableName ,
						wOfflineRID ,
						wMappingStr ,
						wOnlineRID ,
						wIsDeleted
					)
			SELECT	RowID,
					wHeadTranDtlRID,
					wTailTranDtlRID,
					wTableName,
					wOfflineRID,
					@sGuid + wMappingStr,
					wOnlineRID,
					wIsDeleted
			FROM	OPENXML(@sDocHandleForRtnXML, 'DataSet/Record',1)
			WITH	( RowID BIGINT ,
				wHeadTranDtlRID BIGINT ,
				wTailTranDtlRID BIGINT ,
				wTableName VARCHAR(50) ,
				wOfflineRID BIGINT ,
				wMappingStr VARCHAR(50) ,
				wOnlineRID BIGINT,
				wIsDeleted CHAR(1)
			);

			EXEC sp_xml_removedocument @sDocHandleForRtnXML;
			--End Offline Tran Dtl Row Mapping

			----------------------------------------------------------------------------------------------------------------------

			----IF Manila Company is 晨麗1,晨麗2,COD1,COD2  CompNo 33,34,36,37 會Check 一次佣金設定表有無該 Chip Code,CurrCode,PlayType 的設定,如果沒有會加番落去佣金設定
			---- ShowType ='BX' and 'B' 都要, 不過會係佣金設定表 hidden, 因為月結要用來join 番果 wLvlAgentCodeIn (20150605 marco)
			--IF (SELECT COUNT(1) FROM #sDataSet_SetRolling ds INNER JOIN dbo.fnGetCompRollMode() crm ON ds.wCompNo = crm.wCompNo AND ISNULL(ds.wPlayType,'') != '') > 0
			--BEGIN
			--	IF NOT EXISTS (SELECT * FROM dbo.eSettleItemSet esis 
			--						INNER JOIN #sDataSet_SetRolling ds
			--						ON esis.wAgentCodeIn = ds.wAgentCodeIn
			--							AND ISNULL(esis.wPlayType,'') = ISNULL(ds.wPlayType,'') 
			--							AND esis.wChipCode = ds.wChipCode 																		
			--							AND esis.wCurrCode = ds.wCurrCode 
			--							AND esis.wCompNo = ds.wCompNo 
			--							AND esis.wCageCodeIn = ds.wCageCodeIn 
			--						WHERE 
			--							esis.wType = 'I' 
			--							AND esis.wEffectYearMth <= @sYearMth 
			--							AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			--	) BEGIN
			--		--PRINT @wCompNo + ',' + @wAgentCodeIn + ',' + @wPeriodCodeIn + ',' + @wCurrCode + ',' + @wFxRate + ',' + @wChipCode + ',' + @wPlayType + ',' + @sYearMth + ',' + @wUpdBy + ',' + @wUpdDt
			--		EXEC spa.SetManilaSettleItemSet @sCompNo,@sAgentCodeIn,@sPeriodCodeIn,@sCurrCode,@sFxRate,@sChipCode,@sPlayType,@sYearMth,@sUpdBy,@sUpdDt
			--	END
			--END

			-- New Generate佣金設定方法(2017-07-20 nick) #1
			DECLARE @sRollTypeCount INT = 0, @sCurrSettleItemSetCount INT = 0, @sCurrLineGrpSettleItemSetCount INT = 0, @sCurrShareGrpSettleItemSetCount INT = 0, @sIsExternalLineGrp CHAR(1), @sIsExternalShareGrp CHAR(1), @sLineGrp NVARCHAR(10), @sShareGrp NVARCHAR(10);

			SELECT @sLineGrp = wLineGrp, @sShareGrp = wShareGrp FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn
			SET @sIsExternalLineGrp = CASE WHEN EXISTS(SELECT 1
                                FROM  RollsMary.dbo.mCompanyLineGrp mclg
                                WHERE mclg.wLineGrp = @sLineGrp
								AND mclg.wEffectYearMth <= @sYearMth 
								AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
								AND mclg.wIsExternalLineGrp = 'Y')
							THEN 'Y' ELSE 'N'
							END
			SET @sIsExternalShareGrp = CASE WHEN EXISTS(SELECT 1
											FROM  RollsMary.dbo.mCompanyLineGrp mclg
											WHERE mclg.wLineGrp = @sShareGrp
											AND mclg.wEffectYearMth <= @sYearMth 
											AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
											AND mclg.wIsExternalLineGrp = 'Y')
										THEN 'Y' ELSE 'N'
									   END
			SELECT @sRollTypeCount = COUNT(DISTINCT mrt.wRollTypeCode) FROM RollsMary.dbo.mRollType mrt WHERE mrt.wCompNo = @sCompNo AND mrt.wStatus = 'A'

			DECLARE @CheckChipCode VARCHAR(10), @sLocationGrp varchar(15);
			SELECT @sLocationGrp = mc.wLocationGrp FROM RollsMary.dbo.mCompany mc WHERE mc.wCompNo = @sCompNo
			IF (@sShowType = 'BX') BEGIN
				SELECT @CheckChipCode = wChipCode FROM RollsMary.dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @sPlayType AND mrc.wCurrCode = @sCurrCode AND mrc.wShowType = ''
			END

			IF (ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N')
			BEGIN
				SELECT @sCurrSettleItemSetCount = COUNT(*) FROM RollsMary.dbo.eSettleItemSetV2 esis 
				WHERE 
					esis.wAgentCodeIn = @sAgentCodeIn 
					--AND ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					--AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'I' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			END
			ELSE
			BEGIN
				SELECT @sCurrLineGrpSettleItemSetCount = COUNT(*) FROM RollsMary.dbo.eSettleItemSetV2 esis 
				WHERE 
					--ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					--AND esis.wChipCode = @CheckChipCode
					--AND 
					esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sLineGrp

				SELECT @sCurrShareGrpSettleItemSetCount = COUNT(*) FROM RollsMary.dbo.eSettleItemSetV2 esis 
				WHERE 
					--ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
					--AND esis.wChipCode = @CheckChipCode
					--AND 
					esis.wCurrCode = @sCurrCode
					AND esis.wCompNo = @sCompNo
					AND esis.wCageCodeIn = @sCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sShareGrp
			END

			IF ((ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N' AND @sRollTypeCount != @sCurrSettleItemSetCount) OR
				(@sRollTypeCount != @sCurrLineGrpSettleItemSetCount OR @sRollTypeCount != @sCurrShareGrpSettleItemSetCount))
			BEGIN
				--EXEC spa.SetSettleItemSetGenerate 
				--	@pCompNo = @sCompNo,
				--	@pCageCodeIn = @sCageCodeIn,
				--	@pAgentCodeIn = @sAgentCodeIn,
				--	@pYearMth = @sYearMth,
				--	@pCurrCode = @sCurrCode,
				--	@pFxRate = @sFxRate,
				--	@pChipCode = @sChipCode,
				--	@pPlayType = @sPlayType,
				--	@pShowType = @sShowType,
				--	@pUpdBy	= @sUpdBy,
				--	@pUpdDt = @sUpdDt

				-- #2 Nick 2018-06-04, spa.SetSettleItemSetGenerate 搬入去eQueProcs
				DECLARE @vXML XML;
				SELECT @vXML=
					(SELECT 
							@sCompNo as pCompNo,
							@sCageCodeIn AS pCageCodeIn,
							@sAgentCodeIn AS pAgentCodeIn,
							@sYearMth AS pYearMth,
							@sCurrCode AS pCurrCode,
							@sFxRate AS pFxRate,
							--@sChipCode AS pChipCode,
							--@sPlayType AS pPlayType,
							@sShowType AS pShowType,
							@sUpdBy AS pUpdBy,
							@sUpdDt AS pUpdDt
					FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END
						
		BEGIN--Carey 20160420 PlaceNotify 
			DECLARE @sInsertEPlaceNotify XML
			DECLARE @sUpdateEPlaceNotify XML
			DECLARE @sAddInMinRoll numeric(18,4)

			Select  @sAddInMinRoll =cast(wValue as NUMERIC(18,4))  from RollsMary.dbo.mSysTable where wItemCode ='PLACE_NOTIFY_CASHROLL'

			CREATE TABLE #tmpEPlaceNotifyTran(
				RowID bigint,
				wRollTranRID bigint,
				wCompNo int,
				wType char(1),
				wAgentCodeIn varchar(14),
				wDescrption nvarchar(100),
				wAmount numeric(22, 4),
				wCurDateTime datetime2(7),
				wCreateBy bigint,
				wUpdDt datetime2(7),
				wConfirmBy bigint,
				wConfirmDt datetime2(7))

			;WITH cteAllWriteRollTran AS (
				SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
                       wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wSettleInstantTranNo, wIsOperateTran,
                       wIsGrpFirst, wIsCageFirst, wFxRate, wIsPotentialAgent, wPotentialFollowUpBy, wPotentialFollowUpDt, wTableType, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wShowType,
                       wTelbSessionID, wCustType, wPlayType, wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss, wGuid, wArchive, wIsSkipNation, wSettleCurrCode 
				FROM RollsMary_Offline.dbo.eRollTran
			), cteAllReadRollTran AS (
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode, ert.wAgentCodeIn, ert.wCurrCode, ert.wCardCode,
                       ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn, ert.wUpdBy, ert.wUpdDt, ert.wAgentStaffName, ert.wSettleInstantTranNo, ert.wIsOperateTran,
                       ert.wIsGrpFirst, ert.wIsCageFirst, ert.wFxRate, ert.wIsPotentialAgent, ert.wPotentialFollowUpBy, ert.wPotentialFollowUpDt, ert.wTableType, ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay, ert.wShowType,
                       ert.wTelbSessionID, ert.wCustType, ert.wPlayType, ert.wIsSCGunner, ert.wPointSettleType, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss, ert.wGuid, ert.wArchive, ert.wIsSkipNation, ert.wSettleCurrCode 
				FROM RollsMary.dbo.eRollTran ert
				LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
				WHERE wrt.wTranNo IS NULL
			), cteAllRollTran AS (
				SELECT * FROM cteAllWriteRollTran
				UNION ALL
				SELECT * FROM cteAllReadRollTran
			), cteAllRollTranDtl AS (
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                        ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                        ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                        ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
				FROM RollsMary_Offline.dbo.eRollTranDtl ert
				LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID
				UNION ALL
				SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wSeqNo, ert.wDate, ert.wShift, ert.wPeriodCodeIn, ert.wRollDateTime, ert.wCashType, ert.wRolling,
                        ert.wDailyBal, ert.wMthBal, ert.wRemark, ert.wSetType, ert.wUpdBy, ert.wUpdDt, ert.wPrtPage, ert.wPrtRow, ert.wRollTranBal, ertdi.wIOURefNo, ert.wSettleInstantTranNo,
                        ert.wYear, ert.wMonth, ert.wAgentCodeIn, ert.wCageDailyBal, ert.wCageMthBal, ert.wCurrCode, ert.wFxRate, ert.wIsMthInterestRoll, ert.wIsLocalCapital, ert.wAuthBy,ert.wFxRateChip,
                        ert.wRollingHKD, ert.wTelbSessionID, ert.wRollSource, ert.wGuid, ert.wArchive 
				FROM RollsMary.dbo.eRollTranDtl ert     
				LEFT JOIN dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ert.RowID               
			), cteAllRollTranDtlRatio AS (
				SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive FROM RollsMary_Offline.dbo.eRollTranDtlRatio
				UNION ALL
				SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive FROM RollsMary.dbo.eRollTranDtlRatio
			)
			INSERT INTO #tmpEPlaceNotifyTran
			(
				RowID,wRollTranRID,wCompNo,wType,wAgentCodeIn,wDescrption,wAmount,wCurDateTime,wCreateBy,wUpdDt,wConfirmBy,wConfirmDt
			)
			SELECT 0, @sRollTranRID, @sCompNo, 'P',@sAgentCodeIn,'',SUM(ertdr.wRollRatio),@sUpdDt,@sUpdBy,@sUpdDt,0, NULL
			FROM cteAllRollTranDtl ertd
			LEFT JOIN cteAllRollTran ert ON ert.wTranNo = ertd.wTranNo
			LEFT JOIN cteAllRollTranDtlRatio ertdr ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollTypeCode = 'C'
			LEFT JOIN RollsMary.dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ertd.wTranNo = @sTranNo 
			AND ert.wStatus = 'O'
			AND ertd.wSetType = 'KEY'
			AND ma.wAccountType IN ('1','2') AND ma.wLineGrp IN ('A', 'E', 'O', 'I', 'J', 'H', 'X', 'Z')
			HAVING SUM(ertdr.wRollRatio) >= @sAddInMinRoll


			SET @sInsertEPlaceNotify = (SELECT sxt.RowID AS RowID,sxt.wRollTranRID AS wRollTranRID,sxt.wCompNo AS wCompNo,sxt.wType AS wType,sxt.wAgentCodeIn AS wAgentCodeIn,
								sxt.wDescrption AS wDescrption, sxt.wAmount AS wAmount, sxt.wCurDateTime AS wCurDateTime, sxt.wCreateBy AS wCreateBy,
								sxt.wUpdDt AS wUpdDt, sxt.wConfirmBy AS wConfirmBy
								FROM #tmpEPlaceNotifyTran sxt
								LEFT JOIN RollsMary.dbo.ePlaceNotifyTran pnt ON sxt.wRollTranRID = pnt.wRollTranRID 
								WHERE isnull(pnt.RowID,0) = 0
								FOR XML RAW('Record'), ROOT('DataSet'))

			SET @sUpdateEPlaceNotify = (SELECT pnt.RowID AS RowID,sxt.wRollTranRID AS wRollTranRID,sxt.wCompNo AS wCompNo,sxt.wType AS wType,sxt.wAgentCodeIn AS wAgentCodeIn,
								sxt.wDescrption AS wDescrption, sxt.wAmount AS wAmount, pnt.wCurDateTime AS wCurDateTime, pnt.wCreateBy AS wCreateBy,
								pnt.wUpdDt AS wUpdDt, pnt.wConfirmBy AS wConfirmBy, pnt.wConfirmDt AS wConfirmDt
								FROM #tmpEPlaceNotifyTran sxt
								LEFT JOIN RollsMary.dbo.ePlaceNotifyTran pnt ON sxt.wRollTranRID = pnt.wRollTranRID 
								WHERE isnull(pnt.RowID,0) <> 0
								FOR XML RAW('Record'), ROOT('DataSet'))

			DECLARE @sPlaceNotifyTranRowID bigint
			DECLARE @sPlaceNotifyTranErrCode int
			DECLARE @sPlaceNotifyTranErrMsg nvarchar(200)

			EXEC spa.SetPlaceNotifyTran @sInsertEPlaceNotify,'I',@pMainCompNo,'',@sPlaceNotifyTranRowID output,@sPlaceNotifyTranErrCode output,@sPlaceNotifyTranErrMsg OUTPUT
			EXEC spa.SetPlaceNotifyTran @sUpdateEPlaceNotify,'U',@pMainCompNo,'',@sPlaceNotifyTranRowID OUTPUT,@sPlaceNotifyTranErrCode OUTPUT,@sPlaceNotifyTranErrMsg OUTPUT
		END
		--End Carey 20160420 PlaceNotify 

		-- Recal Day staging table
		--EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
		--    @pFmDate = @sDate, -- date
		--    @pToDate = @sDate, -- date
		--    @pCompNo = @sCompNo, -- int
		--    @pCageCodeIn = @sCageCodeIn, -- varchar(14)
		--    @pPreview = 'N', -- varchar(1)
		--    @pUpdate = 'Y' -- varchar(1)

		  EXEC spa.SetQueProcsRecalRollDay
			 @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
			 @pFmDate = @sDate,			-- date
			 @pToDate = @sDate,			-- date
			 @pCompNo = @sCompNo,			-- int
			 @pCageCodeIn = @sCageCodeIn; -- varchar(14)
		

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
    
		BEGIN
			IF @sShift <> 4 AND @sSeqNo = 1 AND @pErrCode = 0 BEGIN	
				/************************************************/
				-- send Email when member card is not received yet
				DECLARE 
        			@sMemberCardNo 			NVARCHAR(MAX)
				SELECT 
        			@sMemberCardNo = COALESCE(@sMemberCardNo + ', ' + CHAR(13) +CHAR(10), '') + ac.wCardNo + 
					CASE WHEN 
            			(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            			(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
					THEN N'(未取新卡)' ELSE N'(未換舊卡)' END
				FROM 
        			RollsMary.dbo.mAgentCard ac 
				WHERE 
        			ac.wStatus = 'A' AND wAgentCodeIn = @sAgentCodeIn AND ac.wType IN (3, 6)
				AND
        			NOT (
						-- 新卡
            				((wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            				(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000'))
						AND
						-- 已取
                			ac.wIsReceive = 'Y'
						)
				ORDER BY
        			-- 先新卡, 後舊卡
					CASE WHEN 
            			(wCardNo LIKE '1680268800______' AND wCardNo > '1680268800150000') OR 
            			(wCardNo LIKE '1680268803______' AND wCardNo > '1680268803020000')
					THEN 0 ELSE 1 END,
        			ac.wType
            
    			IF @sMemberCardNo != '' BEGIN
					DECLARE @sRecipients VARCHAR(MAX) = ''
					DECLARE @sSubject NVARCHAR(100)
					DECLARE @sMessage NVARCHAR(MAX)
					BEGIN TRY
						SELECT @sRecipients = wValue FROM mSysTable WHERE wItemCode = 'NOTIFY_MEMBERCARD' AND wType='EMAIL'
						IF @sRecipients != '' BEGIN
							--Set @sSubject = N'戶口' + @wAgentCode + ' ' + @wCName + N' 於 ' + @wCageCName + N' 進場'
							--Set @sMessage = N'相關卡號碼#: ' + CHAR(13) + CHAR(10) + @sMemberCardNo

							SELECT @sSubject = N'戶口' + wAgentCode + ' ' + wCName + N' 於 ' + wCageCName + N' 進場'
								,@sMessage = N'相關卡號碼#: ' + CHAR(13) + CHAR(10) + @sMemberCardNo
							FROM #sDataSet_SetRolling ds

							EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
									@subject = @sSubject,
									@body = @sMessage,
									@body_format = 'TEXT';
						END
					END TRY
					BEGIN CATCH    
					END CATCH
    			END

				BEGIN --Send email if 加彩 Rolling Amount >= 1000萬
					IF @sRolling >= (1000 * 10000) BEGIN
						DECLARE @sALRecipients VARCHAR(MAX) = ''
						DECLARE @sALSubject NVARCHAR(100)
						DECLARE @sALMessage NVARCHAR(MAX)
						BEGIN TRY
							SELECT @sALRecipients = wValue
								FROM RollsMary.dbo.mSysTable
								Where wItemCode = 'NOTIFY_AL' and wType = 'EMAIL'

							IF @sALRecipients != '' BEGIN
								--Set @sALSubject = N'大額進場戶口' + @sAgentCode + N' ' + @sCName + N' 於 ' + @wCageCName + N' 進場'
								--Set @sALMessage = N'戶口：(' + @sAgentCode + N') ' + @sCName + N' 在' + convert(varchar, @wUpdDt, 121) + N' 於 ' + @wCageCName + 
								--				  N' 進場 金額' + convert(nvarchar(10), convert(float, @wRolling/ 10000)) + '萬'

								SELECT @sALSubject = N'大額進場戶口' + wAgentCode + N' ' + wCName + N' 於 ' + wCageCName + N' 進場'
									,@sALMessage = N'戶口：(' + wAgentCode + N') ' + wCName + N' 在' + convert(varchar, wUpdDt, 121) + N' 於 ' + wCageCName + 
												  N' 進場 金額' + convert(nvarchar(10), convert(float, wRolling/ 10000)) + '萬'
								 FROM #sDataSet_SetRolling ds
					
								EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sALRecipients,
										@subject = @sALSubject,
										@body = @sALMessage,
										@body_format = 'TEXT';
							END
						END TRY
						BEGIN CATCH    
						END CATCH
    				END
				END

				BEGIN --SEND Email to 會籍部
					DECLARE @sMemRecipients VARCHAR(MAX) = ''
					DECLARE @sMemSubject NVARCHAR(100)
					DECLARE @sMemMessage NVARCHAR(MAX)
					DECLARE @CRLF char(2) = CHAR(13)+CHAR(10)
					DECLARE @sPostData NVARCHAR(2000) = ''
					BEGIN TRY
						SELECT @sMemRecipients = wEmailMemberDept
							FROM RollsMary.dbo.mCompany
							Where wCompNo = @sCompNo

						IF ISNULL(@sMemRecipients, '') != '' 
						BEGIN
							--Set @sMemSubject = @wCageCName + N' - ' + @wAgentCode + N' - ' + N'入場提示'
							--Set @sMemMessage = N'進場： ' + @wCageCName + @CRLF +
							--				   N'戶口： (' + @wAgentCode + N') ' + @wCName + @CRLF +
							--				   N'時間： ' + convert(varchar, @wRollDateTime, 120)
							
							SELECT @sMemSubject = wCageCName + N' - ' + wAgentCode + N' - ' + N'入場提示'
								,@sMemMessage = N'進場： ' + wCageCName + @CRLF +
											   N'戶口： (' + wAgentCode + N') ' + wCName + @CRLF +
											   N'時間： ' + convert(varchar, wRollDateTime, 120)
							FROM #sDataSet_SetRolling ds
				
							EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sMemRecipients,
									@subject = @sMemSubject,
									@body = @sMemMessage,
									@body_format = 'TEXT';

						END
					END TRY
					BEGIN CATCH    
					END CATCH
				END
			END			
		END

		/************************************************************************************************************************************************/
		
		SELECT @sRollTranDtlRID

		SET @pRollTranRID = @sRollTranRID
		SET @pRollTranDtlRID = @sRollTranDtlRID

	    -- Start Alfred Offline Output 20180314	
	    SET @pOfflineParamUpdateXML = ( 
	    SELECT *
	    FROM ( 
	    SELECT CAST('eRollTran' AS VARCHAR(50)) AS wTableName,
	    @sIsNewTran AS wNewTran,
	    CAST(ISNULL(ds.wDate, @sNow) AS DATETIME) AS wDate,
	    ds.wUpdDt AS wInDateTime,
	    ds.wShift AS wShift,
	    ds.wPeriodCodeIn AS wPeriodCodeIn,
	    CAST(NULL AS DATETIME) AS wRollDateTime,	    
	    CAST(NULL AS VARCHAR(14)) AS wAgentCodeIn,
	    CAST(NULL AS INT) AS wCompNo,
	    CAST(NULL AS NVARCHAR(5)) AS wCardCode,
	    CAST(NULL AS VARCHAR(3)) AS wCurrCode,
	    CAST(NULL AS NUMERIC(22,4)) AS wRolling,
		CAST(NULL AS VARCHAR(1)) AS wChipType,
		@sGuid AS wGuid
	    FROM #sDataSet_SetRolling ds
	    UNION ALL
	    SELECT 'eRollTranDtl' AS wTableName,
	    @sIsNewTran AS wNewTran,
	    ds.wDate AS wDate,
	    null AS wInDateTime,
	    ds.wShift AS wShift,
	    ds.wPeriodCodeIn AS wPeriodCodeIn,
	    ds.wRollDateTime AS wRollDateTime,
	    @sAgentCodeIn AS wAgentCodeIn,
	    @sCompNo AS wCompNo,
	    @sCardCode AS wCardCode,
	    @sCurrCode AS wCurrCode,
	    @sRolling AS wRolling,
		@sChipType AS wChipType,
		@sGuid AS wGuid
	    FROM #sDataSet_SetRolling ds
	    ) cteData
	    FOR XML RAW('Record'), ROOT('DataSet'));
	    -- End Alfred Offline Output 20180314

		-- Start Offline Tran Dtl Row Mapping Output 20180424
		SET @pOfflineRIDMappingXML = (
			SELECT sdsorm.RowID ,
					sdsorm.wHeadTranDtlRID ,
					sdsorm.wTailTranDtlRID ,
					sdsorm.wTableName ,
					sdsorm.wOfflineRID ,
					sdsorm.wMappingStr ,
					sdsorm.wOnlineRID
			FROM #sDataSet_OfflineRIDMapping sdsorm
			FOR XML RAW('Record'), ROOT('DataSet')
		);
		-- End Offline Tran Dtl Row Mapping Output 20180424
        
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSet_SetRolling') IS NOT NULL
		DROP TABLE #sDataSet_SetRolling

	IF OBJECT_ID('tempdb..#sSetRollTranDtlSourceRatio') IS NOT NULL
		DROP TABLE #sSetRollTranDtlSourceRatio

	IF OBJECT_ID('tempdb..#sAllCompShift') IS NOT NULL
		DROP TABLE #sAllCompShift	

	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod	

	IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
		DROP TABLE #sDataSet_OfflineRIDMapping	
END






GO
