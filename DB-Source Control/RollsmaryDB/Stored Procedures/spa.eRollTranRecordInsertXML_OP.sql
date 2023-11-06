SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spa].[eRollTranRecordInsertXML_OP]
    /*版面:轉碼管理,轉碼管理,即出 
	    For 營運New Flow時的sp  Sample ，與之對應的是非營運New flow時的sp [spa].[eRollTranRecordInsertXML]
		注意：這個ap用於場面管理現金確認,因為現金確認 後面 會改為客戶接觸,但現金確認的sp還要保留,如果這個sp有修改，記得看相關的sp:eRollTranRecordInsertXML是否需要修改
			  用現金確認 還是 用客戶接觸 用mSysTable裡面IS_ENABLE_PLACENOTIFYTRAN_MD控制,當wValue = 'Y'的時候用客戶接觸

	   --2019-03-31 因柴戶口(JJ88889:9500031230)在賬房轉碼時會報Error，說轉碼組合不存在，原因是因爲改了ShowType  
	   ---So作出以下修改：Save時Check到是柴戶口，並且ChipCode爲'TB'或'NEB','EC'時，ShowType變改爲E
	   ---2019-04-01 Save時Check到是柴戶口， 加上越南場館(51)的籌碼需要使用HKDCNYB，ShowType變改爲E
	   --2019-12-25 R#67491,OP#35492 [新會籍] 客人入場提示會籍部SMS
	*/
	@pSessionInfo			NVARCHAR(255),
    @pRtnCode				INT =-1 OUTPUT,
	@pErrMessage			NVARCHAR(2000) OUTPUT,
    @pIsReturnUpdatedData	VARCHAR(1) = 'Y',
	@pRowCompNo				INT,
	@pVwRollTranDtlXML		XML,
	@pOperateTranDtlXML		XML = NULL,
	@pRollTranDtlRID        BIGINT = 0 OUTPUT,
	@pRollTranRID			BIGINT = 0 OUTPUT,
	@pNewTran				INT = 0 OUTPUT

	/*
		Remark: #1 - 2017-07-20 - 現時Agent做任何轉碼時都會Gen佣金設定 (新SP: [spa].[SetSettleItemSetGenerate])
				#2 - 2018-06-04 - spa.SetSettleItemSetGenerate 搬入去eQueProcs
	*/
AS 
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ 
DECLARE @sProcessStartTime DATETIME2 = GETDATE(), @vLogInfo_flow NVARCHAR(MAX) = '';
DECLARE @sBeginTranCount BIGINT
SET @sBeginTranCount=@@trancount	

IF @sBeginTranCount=0
BEGIN
	SET XACT_ABORT ON  
END
----------------------------------------------------------------------
-- !!! ONLY 1 RECORD IS ALLOWED --------------------------------------
----------------------------------------------------------------------


BEGIN TRY
	--DECLARE @sContext_info varbinary(128)
	--SET @sContext_info = cast('eRollTranRecordInsertXML' as varbinary(128))
	--SET Context_info @sContext_info

	SET @vLogInfo_flow = '#01:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	--SELECT * FROM  @dbml
	--RETURN 
	declare @vProc nvarchar(50) = 'spa.eRollTranRecordInsertXML'
    declare @vKey bigint, @vCheck int, @vNow datetime = getdate()
    declare @vAllowCreate int, @vAllowRead int, @vAllowUpdate int, @vAllowDelete int
	declare @vToken varchar(50), @vServerId varchar(50), @vSessionUserId int, @vSessionTime datetime, @vSessionCulture varchar(10)	
    declare @key int, @vCount int
    declare @keyList table (wKeyCol bigint)
    declare @RowID bigint,
			@wCompNo int,
			@wCageCodeIn varchar(14),
			@wTranNo varchar(14),
			@wSeqNo int,
			@wDate datetime,
			@wShift char(1),
			@wRollDateTime datetime,
			@wCashType varchar(5),
			@wRolling NUMERIC(22,4),
			@wDailyBal NUMERIC(22,4),
			@wMthBal NUMERIC(22,4),
			@wCageDailyBal numeric(22,4),
			@wCageMthBal numeric(22,4),
			@wRemark nvarchar(100),
			@wSetType varchar(5),
			@wUpdBy bigint,
			@wUpdDt datetime,
			@wPrtPage int,
			@wPrtRow int,
			@wCardCode nvarchar(5),
			@wPeriodCodeIn varchar(14),
			@wYear VARCHAR(4),
            @wMonth VARCHAR(2),
			@wCurrCode varchar(3),
			@wFxRate	NUMERIC(12,6),
			@wChipCode varchar(10),
			@wCounter varchar(2),
			@wRollTranRolling NUMERIC(22,4),
			@wAgentCodeIn varchar(14),
			@wAgentCode nvarchar(20),
			@wCName nvarchar(30),
			@wCageCName nvarchar(30),
			@wCashAmt NUMERIC(18,4),
			@wCapitalAmt NUMERIC(18,4),
			@wIOUAmt NUMERIC(18,4),
			@wCIOUAmt NUMERIC(18,4),
			@wMIOUAmt NUMERIC(18,4),
			@wCashRatioAmt NUMERIC(18,4),
			@wCapitalRatioAmt NUMERIC(18,4),
			@wIOURatioAmt NUMERIC(18,4),
			@wCIOURatioAmt NUMERIC(18,4),
			@wMIORatioAmt NUMERIC(18,4),
			@wCashRatio NUMERIC(18,4),
			@wCapitalRatio NUMERIC(18,4),
			@wIOURatio NUMERIC(18,4),
			@wCIOURatio NUMERIC(18,4),
			@wMIORatio NUMERIC(18,4),
			@wUpdCName nvarchar(30),
			@wIOURefNo varchar(15),
			@wAgentStaffName nvarchar(15),
            @wRefNoOperate VARCHAR(200),
			@wRefNoForeign VARCHAR(200),
            @wRefNoBPlay VARCHAR(200),
			@wSettleInstantTranNo varchar(20),
			@wIsMthInterestRoll char(1),
			@wIsLocalCapital char(1),
            @wFxRateChip NUMERIC(12, 6),
            @wRollingHKD NUMERIC(22, 4),
			@wTelbSessionID BIGINT,
			@wCustType char(1),
			@wPlayType varchar(10),
			@wRollSource VARCHAR(15),
			@wGuid VARCHAR(30),
			@wTableCheckOutAmt NUMERIC(22,4),
			@wTips NUMERIC(22,4),
			@wWinLoss NUMERIC(22,4),
			@wPlaceUpdBy BIGINT,
			@wIsExistProgramCentreRID VARCHAR(1) = 'N';

	DECLARE @pShowType varchar(3), @pChipType varchar(3), @pPassShowTypeCheck CHAR(1), @wIsSkipNation CHAR(1), @wSettleCurrCode VARCHAR(3)
    declare @sRollTranRowNo bigint, @sRollTranRolling NUMERIC(22,4), @sRollTranDtlRowNo bigint, @sLastRollTranDtlRowNo bigint, @sRollTranDtlRatioRowNo bigint
	declare @sTotalCash NUMERIC(18,4), @sTotalCapital NUMERIC(18,4), @sTotalIOU NUMERIC(18,4), @sTotalCIOU NUMERIC(18,4), @sTotalMIO NUMERIC(18,4), @sTotalAll NUMERIC(18,4)
	declare @sTotalSource NUMERIC(18,4)
	declare @sRollRatioCash NUMERIC(18,4), @sRollRatioCapital NUMERIC(18,4), @sRollRatioIOU NUMERIC(18,4), @sRollRatioCIOU NUMERIC(18,4), @sRollRatioMIO NUMERIC(18,4), @sRowRollTotal NUMERIC(22,4)
	declare @sLastCashRatio NUMERIC(18,4), @sLastCapitalRatio NUMERIC(18,4), @sLastIOURatio NUMERIC(18,4), @sLastCIOURatio NUMERIC(18,4), @sLastMIORatio NUMERIC(18,4)
	declare @sRollingKey decimal(18,6), @sNewTran int, @sApiLogRowNo bigint, @sApiLogRowNoVLine bigint, @sLineGrp nvarchar(10), @sShareGrp nvarchar(10)
	declare @sSeqNoRollTran bigint, @sSeqNoRollTranDtl bigint, @sSeqNoRollTranDtlRatio bigint, @sLastKeyDtlRowId bigint
	declare @sSettleInstantTranNo varchar(20)
    DECLARE @sIsGrpFirst VARCHAR(1) = 'Y', @sIsCageFirst VARCHAR(1) = 'Y';

	declare @sCompNo int, @sCardCode nvarchar(5), @sAgentCodeIn varchar(14), @sPeriodCodeIn varchar(14), @sDate datetime, @sShift char(1), @sSeqNo int
	DECLARE	@sInBackDayInsert AS BIT  = 0
    declare @sCurrCode varchar(3), @sPlayType varchar(10), @sChipCode varchar(10), @sSettleCurrCode VARCHAR(3)

    DECLARE @sIsOperateTran		VARCHAR(1) = 'N'
	DECLARE @sPropsChipAgentCodeIn VARCHAR(14),
			@sPropsChipSCMv3AgentCodeIn VARCHAR(14)
    DECLARE @sIsSendToSunPeople	VARCHAR(1) = 'N'

	SELECT @sPropsChipAgentCodeIn = mst.wValue 
	FROM dbo.mSysTable mst
	WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'

	--PROPS_CHIP_ACCT_SCMV3
	SELECT @sPropsChipSCMv3AgentCodeIn = mst.wValue 
	FROM dbo.mSysTable mst
	WHERE mst.wItemCode = 'PROPS_CHIP_ACCT_SCMV3'

	set @pErrMessage = '(INCOMPLETE)'

    DECLARE 
    	@sDocHandleRollTranDtl			INT
	DECLARE 
    	@sDocHandleOperateTranDtl			INT

    EXEC sp_xml_preparedocument @sDocHandleRollTranDtl OUTPUT, @pVwRollTranDtlXML

    set @pErrMessage = '(Prepare XML)'
    SELECT
    	*
    INTO
    	#sVwRollTranDtl
    FROM OPENXML (@sDocHandleRollTranDtl, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wTranNo VARCHAR(14), wSeqNo INT, wDate DATETIME, 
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
		wTableCheckOutAmt NUMERIC(22,4), wTips NUMERIC(22,4), wWinLoss NUMERIC(22,4), wShowType VARCHAR(3), wPassShowTypeCheck CHAR(1), wIsSkipNation CHAR(1),
		wSettleCurrCode VARCHAR(3), wPlaceUpdBy BIGINT
    )
    set @pErrMessage = '(XML Done)'


	SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt INTO #tmpRollTranDtlSourceRatio FROM eRollTranDtlSourceRatio WHERE 1 = 0

	---- 修正Client 端 Date, Shift, Period 不正確問題, wTranNo = -1 為 backday insert, 不在此限
 --   IF @wTranNo != -1 BEGIN
	--	UPDATE
	--		ds
	--	SET
	--		wRollDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
	--		wPeriodCodeIn = sp.wPeriodCodeIn,
	--		wDate = cs.wDate,
	--		wShift = cs.wShift
	--	FROM
	--		#sVwRollTranDtl ds
	--	INNER JOIN
	--		eCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND cs.wComplete = 0
	--	INNER JOIN
	--		mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo
	--	WHERE
	--		ds.wShift <= 3
	--	AND
	--		(ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn)
 --   END

	-- Assume only 1 record to be insert each
   	declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
		SELECT RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, 
			wSetType, wYear, wMonth, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wCardCode, wPeriodCodeIn, wCurrCode, wChipCode, wCounter, wRollTranRolling, wAgentCodeIn, wAgentCode, wCName, wCageCName, 
			wCashAmt, wCapitalAmt, wIOUAmt, wCIOUAmt, ISNULL(wMIOUAmt,0),
			wCashRatioAmt, wCapitalRatioAmt, wIOURatioAmt, wCIOURatioAmt, ISNULL(wMIORatioAmt,0),
			wCashRatio, wCapitalRatio, wIOURatio, wCIOURatio, ISNULL(wMIORatio,0),
			wUpdCName, wIOURefNo,wAgentStaffName, wRefNoOperate, wRefNoForeign, wRefNoBPlay, wSettleInstantTranNo, 
			wIsMthInterestRoll, wIsLocalCapital, wFxRateChip, wRollingHKD,wTelbSessionID, wCustType, wPlayType, wRollSource, wFxRate, ISNULL(wGuid,''),
			ISNULL(wTableCheckOutAmt,0),ISNULL(wTips,0),ISNULL(wWinLoss,0),ISNULL(wShowType,''),ISNULL(wPassShowTypeCheck,'N'), wIsSkipNation, wSettleCurrCode,
			wPlaceUpdBy
		from #sVwRollTranDtl Order by wRollDateTime;

    open vRecCursor
    fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wTranNo,@wSeqNo,@wDate,@wShift,@wRollDateTime,@wCashType,@wRolling,@wDailyBal,@wMthBal,@wRemark,
		@wSetType, @wYear, @wMonth,@wUpdBy,@wUpdDt,@wPrtPage,@wPrtRow,@wCardCode,@wPeriodCodeIn,@wCurrCode,@wChipCode, @wCounter,@wRollTranRolling,@wAgentCodeIn,@wAgentCode,@wCName,@wCageCName,
		@wCashAmt,@wCapitalAmt,@wIOUAmt,@wCIOUAmt,@wMIOUAmt,
		@wCashRatioAmt,@wCapitalRatioAmt,@wIOURatioAmt,@wCIOURatioAmt,@wMIORatioAmt,
		@wCashRatio,@wCapitalRatio,@wIOURatio,@wCIOURatio,@wMIORatio,
		@wUpdCName, @wIOURefNo,@wAgentStaffName,@wRefNoOperate,@wRefNoForeign, @wRefNoBPlay, @wSettleInstantTranNo,@wIsMthInterestRoll,
		@wIsLocalCapital, @wFxRateChip, @wRollingHKD,@wTelbSessionID,@wCustType, @wPlayType, @wRollSource, @wFxRate, @wGuid, 
		@wTableCheckOutAmt, @wTips, @wWinLoss, @pShowType, @pPassShowTypeCheck, @wIsSkipNation, @wSettleCurrCode, @wPlaceUpdBy
	close vRecCursor
	deallocate vRecCursor
	-- PRINT(@wGuid)

	--Check Double Insert
	IF ((SELECT COUNT(*) FROM dbo.eRollTranDtl ertd WHERE wGuid = @wGuid) > 0 AND ISNULL(@wGuid,'') != '')
	BEGIN
		set @pRtnCode = 9999
		set @pErrMessage = N'記錄已新增,請刷新介面後檢查'
		raiserror (@pErrMessage, 11, 1)
	END 

	set @pErrMessage = '(SET VALUE)'
	--PRINT @wRollDateTime 

	SET @vLogInfo_flow += ', (' + @wAgentCodeIn + ',' +  CAST(convert(varchar(30), @wDate, 121) AS varchar(100)) + ') , #02:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	DECLARE @OperateTranDtl TABLE
	(
		RowID BIGINT,
		wRefNo VARCHAR(20)
	)
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	IF ISNULL(@sOpNewDbFlow,'') != 'Y'
	BEGIN
		INSERT INTO @OperateTranDtl
		SELECT otd.RowID, refno.item
		FROM
        	dbo.fnSplit_VARCHAR(@wRefNoOperate, ',') refno
        LEFT JOIN
        	vwOperateTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
	END
	ELSE
	BEGIN
		EXEC sp_xml_preparedocument @sDocHandleOperateTranDtl OUTPUT, @pOperateTranDtlXML
		INSERT INTO @OperateTranDtl
		SELECT 
			RowID,wRefNo
		FROM OPENXML(@sDocHandleOperateTranDtl, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wRefNo VARCHAR(20)
		)
		EXEC sp_xml_removedocument @sDocHandleOperateTranDtl
	END
	set @pErrMessage = '(OPDB Data Loaded)'

    -- Set Default value

	-- 修正Client 端 Date, Shift, Period 不正確問題, wTranNo = -1 為 backday insert, 不在此限
    IF @wTranNo <> '-1' BEGIN
		SELECT 
			@wRollDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
			@wPeriodCodeIn = sp.wPeriodCodeIn,
			@wDate = cs.wDate,
			@wShift = cs.wShift
		FROM
			#sVwRollTranDtl ds
		INNER JOIN
			eCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND ds.wCageCodeIn = cs.wCageCodeIn AND cs.wComplete = 0
		INNER JOIN
			mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo AND sp.wCageCodeIn = ds.wCageCodeIn
		WHERE
			ds.wShift <= 3
		AND
			(ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn)
    END


	SET @vLogInfo_flow += ', #03:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

    SELECT
    	 @wRefNoOperate = ISNULL(@wRefNoOperate, ''),
         @wRefNoForeign = ISNULL(@wRefNoForeign, ''),
         @wRefNoBPlay = ISNULL(@wRefNoBPlay, ''),
         @pShowType = ISNULL(@pShowType, ''),
         @wPlayType = ISNULL(@wPlayType, '')


	SET @wCardCode=isnull(@wCardCode,'')	--- Prevent CardCode is null (add by marco 20151205)
	-------------------------------------------------------------------
	-- Handle PropsChip account can not BPlayRefNo rolling B chip

	IF (@sPropsChipAgentCodeIn = @wAgentCodeIn AND @pShowType = 'BE' AND @wRefNoBPlay = '')
	BEGIN
		SET @pPassShowTypeCheck = 'Y'
	END 
	-------------------------------------------------------------------

	--檢查B數是否偷食
	--B = B數----B碼
	--BX = 偷食----A碼
	--NULL = 正常----A碼
	-------------------------------------------------------------------
	-- Special(做手腳) for 即出 B 數, Call from dbo].spqGetSettleInstantInfo 借用 @wRefNoBPlay pass 去 @pShowType
	IF ISNULL(@wRefNoBPlay,'') != '' and isnull(@wSettleInstantTranNo ,'')!=''			
	begin
		--print  @wRefNoBPlay
		set @pShowType = ISNULL(@wRefNoBPlay, '')
		SET @wRefNoBPlay=''
        -- Lego input xml 用左個wRefNoBplay來儲wShowType
        -- wRefNoBPLay 應該跟番加入去果一場, 如果 set empty 會變左無綁B數單號
        -- 但來到呢一步仲搵 wTranNo, 所以留待下面再 set 番入 @wRefNoBplay
	END
	ELSE
	BEGIN
		IF ISNULL(@pPassShowTypeCheck,'N') = 'N'
		BEGIN
			SET @pShowType = CASE WHEN ISNULL(@wRefNoBPlay,'') != '' THEN 
								CASE WHEN (
									SELECT ISNULL(SUM(wRatio+wShareRatio),0) 
									FROM eBPlayTranAgent bta 
									INNER JOIN eBPLayTran bt 
									ON bt.RowID = bta.wBPlayTranRID
									WHERE bt.wRefNo IN (SELECT item FROM dbo.fnSplit_VARCHAR(@wRefNoBPlay, ','))
									AND bta.wAgentCodeIn = @wAgentCodeIn) > 0 
								THEN 'B' ELSE 'BX' END
							 ELSE '' END
		END
	END
	--2019-03-31 因柴戶口(JJ88889:9500031230)在賬房轉碼時會報Error，說轉碼組合不存在，原因是因爲改了ShowType  
	 ---So作出以下修改：Save時Check到是柴戶口，並且ChipCode爲'TB'或'NEB'，'EC'時，ShowType變改爲E
	IF (@wAgentCodeIn IN(@sPropsChipAgentCodeIn,@sPropsChipSCMv3AgentCodeIn))
	BEGIN
		IF @wChipCode IN('TB','NEB','EC') AND @pShowType NOT IN('E','BE')
		BEGIN
			SET @pShowType = 'E';
		END

		---2019-04-01 Save時Check到是柴戶口， 加上越南場館(51)的籌碼需要使用HKDCNYB，ShowType變改爲E
		IF @wCompNo = 51 AND @wChipCode = 'HKDCNYB' AND @pShowType NOT IN('E','BE')
		BEGIN
			SET @pShowType = 'BE';
		END

	END
	--End 2019-03-31 修改

	SET @pChipType = CASE WHEN ISNULL(@pShowType,'') IN ('','BX') THEN 'A' ELSE 'B' END

	--------------------------------------------------------------------

	-- Mainly for record wFxRate use    
	Declare @sYearMth AS VARCHAR(6)
	SELECT @sYearMth = dbo.fnGetNowPeriodYearMonth(@wCompNo);
	--PRINT CONCAT('@wCompNo: ', @wCompNo, ', @sYearMth: ', @sYearMth);

	--- manila compno Rolling checking // Check all comp rolling combo
	IF (Select count(*) from vwManilaRollCombo vmrc LEFT JOIN dbo.mCompany mc ON vmrc.wLocationGrp = mc.wLocationGrp WHERE mc.wCompNo = @wCompNo
		and vmrc.wPlayType=isnull(@wPlayType,'') And vmrc.wChipCode=@wChipCode And vmrc.wCurrCode=@wCurrCode And vmrc.wShowType=isnull(@pShowType,'')) =0 BEGIN
		set @pRtnCode = 7
		set @pErrMessage = N'轉碼組合不存在 (' + CAST(@wAgentCodeIn AS varchar(14)) + N',' + CAST(isnull(@wPlayType,'') AS varchar(10)) + N','+ CAST(@wChipCode AS varchar(10)) + N','+ CAST(@wCurrCode AS varchar(3)) + N','+ CAST(isnull(@pShowType,'') AS varchar(3)) + N')'
		raiserror (@pErrMessage, 11, 1)
	END

	SET @vLogInfo_flow += ', #04:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- Operate Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@wRefNoOperate, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
    	DECLARE @sCntInvalidOperateRefNo INT = 0
        SELECT
        	@sCntInvalidOperateRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoOperate, ',') refno
        LEFT JOIN
        	@OperateTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidOperateRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Operate Ref#. 營運編號不存在/已取消/已離場/已結算'
			RAISERROR (@pErrMessage, 11, 1)
		END


	END
    set @pErrMessage = '(OPERATE Check)'

	SET @vLogInfo_flow += ', #05:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- END Operate Checking ----------------------------------------------------------------------------------------
	-- Foreign Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@wRefNoForeign, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
    	DECLARE @sCntInvalidForeignRefNo INT = 0
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoForeign, ',') refno
        LEFT JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 海外編號不存在/已取消/已離場/已結算'
			RAISERROR (@pErrMessage, 11, 1)
		END


		 SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoForeign, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE

			otd.wAgentCodeIn != @wAgentCodeIn

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 該海外單不屬於此戶口'
			RAISERROR (@pErrMessage, 11, 1)
		END

		DECLARE @sSiteLocation VARCHAR(50)
		SELECT @sSiteLocation = UPPER(wLocation) FROM mCompany WHERE wCompNo = @wCompNo 
        SELECT
        	@sCntInvalidForeignRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoForeign, ',') refno
        INNER JOIN
        	vwForeignTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE
			otd.wLocation !=@sSiteLocation

		IF @sCntInvalidForeignRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid Foreign Ref#. 該海外單不屬於此地區'
			RAISERROR (@pErrMessage, 11, 1)
		END
	END
	set @pErrMessage = '(Foreign Check)'

	SET @vLogInfo_flow += ', #06:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- END Foreign Checking ----------------------------------------------------------------------------------------
	-- BPlay Checking ----------------------------------------------------------------------------------------
	IF ISNULL(@wRefNoBPlay, '') != '' AND ISNULL(@wTranNo, '0') != '-1' BEGIN
    	DECLARE @sCntInvalidBPlayRefNo INT = 0
        SELECT
        	@sCntInvalidBPlayRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoBPlay, ',') refno
        LEFT JOIN
        	vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
        WHERE
        	otd.RowID IS NULL

		IF @sCntInvalidBPlayRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid BPlay Ref#. B數編號不存在/已取消/已離場/已結算'
			RAISERROR (@pErrMessage, 11, 1)
		END


		 SELECT
        	@sCntInvalidBPlayRefNo = COUNT(*)
        FROM
        	dbo.fnSplit_VARCHAR(@wRefNoBPlay, ',') refno
        INNER JOIN
        	vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item
        WHERE

			otd.wAgentCodeIn != @wAgentCodeIn

		IF @sCntInvalidBPlayRefNo > 0 BEGIN
			set @pRtnCode = 5
			set @pErrMessage = N'Invalid BPlay Ref#. 該B數單不屬於此戶口'
			RAISERROR (@pErrMessage, 11, 1)
		END

	END
	set @pErrMessage = N'(BPlay Check)'

	SET @vLogInfo_flow += ', #07:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- END BPlay Checking ----------------------------------------------------------------------------------------

	-- Start BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------
	IF ((SELECT mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @wCompNo) <> 'mac01') AND @wRefNoBPlay <> '' AND @wRefNoOperate <> ''
			AND @wAgentCodeIn NOT IN (SELECT mac.wValue FROM dbo.mAgentCategory mac WHERE mac.wType = 'SPECIAL_OPERATE_BPLAY_ACC')
	BEGIN
		SET @pRtnCode = 5
		SET @pErrMessage = N'海外廳不能同時進行B數及營運。'
		RAISERROR (@pErrMessage, 11, 1)
	END 

	-- END BPlay and Operate foreign Checking ----------------------------------------------------------------------------------------

	set @wUpdDt = getdate()
	set @wRollDateTime = @wUpdDt 

	set @wCashAmt = isnull(@wCashAmt,0)
	set @wCapitalAmt = isnull(@wCapitalAmt,0)
	set @wIOUAmt = isnull(@wIOUAmt,0)
	set @wCIOUAmt = isnull(@wCIOUAmt,0)
	set @wMIOUAmt = isnull(@wMIOUAmt,0)

	if @wCompNo is null begin
		set @pRtnCode = 1
		set @pErrMessage = N'No Input Record'
		RAISERROR (@pErrMessage, 11, 1)
	END
	DECLARE @contextInfo varchar(128)
	SELECT @contextInfo = CAST(CONTEXT_INFO() AS VARCHAR(128))
	if @wSetType = 'KEY' begin
		if @wRolling = 0 or (@wCashAmt = 0 and @wCapitalAmt = 0 and @wIOUAmt = 0 and @wCIOUAmt = 0 AND @wMIOUAmt = 0) begin
			set @pRtnCode = 1
			set @pErrMessage = (N'Zero Rolling for Key record is not allowed. ' + ISNULL(@contextInfo,''))
			RAISERROR (@pErrMessage, 11, 1)
		END
	END
	ELSE BEGIN
		IF @wRolling = 0 BEGIN
			set @pRtnCode = 1
			set @pErrMessage = (N'Zero Rolling for Norm record is not allowed. ' + ISNULL(@contextInfo,''))
			RAISERROR (@pErrMessage, 11, 1)
		END	
	END

	SET @vLogInfo_flow += ', #08:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	set @sRollTranRowNo = null;
	set @sCompNo = null;

    SELECT @sPeriodCodeIn = @wPeriodCodeIn, @sDate = @wDate, @sShift = @wShift, @sSeqNo = @wSeqNo
	-- if wTranNo is given, will try to use this rolltran record for rolling
	if @wTranNo is not null and @wTranNo <> '' and @wTranNo <> '0' begin
		select @sAgentCodeIn=wAgentCodeIn, @sCardCode = wCardCode, @sCompNo = wCompNo, @sRollTranRowNo = RowID, @sSettleCurrCode = wSettleCurrCode
			from eRollTran --WITH(INDEX ())
			where wTranNo = @wTranNo 
        -- Jay Edit FOR wPeriodCodeIn, wDate, wShift -------------------------------
		-- use for 轉碼管理 (backward adjustment), so need TranNo and get the last Date

		-- Lego 2016-06-26 (當執行 即出/取消即出 時, 被免相同TranNo, 使用對上同一樣 wDate, wShift and wRollDateTime)
		if (isnull(@wSettleInstantTranNo ,'') <> '')
		begin
			SELECT 
        		TOP 1
        		--@sPeriodCodeIn = wPeriodCodeIn, 
				--@sDate = wDate, @sShift = wShift, 
				@sSeqNo = wSeqNo+1 
				--@wRollDateTime = DATEADD(SECOND, 1, wRollDateTime)
			FROM 
        		eRollTranDtl
			WHERE 
        		wTranNo = @wTranNo
			ORDER BY
        		wSeqNo DESC
		end
		ELSE
		BEGIN
			SELECT 
        		TOP 1
        		@sPeriodCodeIn = wPeriodCodeIn, @sDate = wDate, @sShift = wShift, @sSeqNo = wSeqNo+1, 
				@wRollDateTime = DATEADD(SECOND, 1, wRollDateTime)
			FROM 
        		eRollTranDtl
			WHERE 
        		wTranNo = @wTranNo
			ORDER BY
        		wSeqNo DESC
		END

		IF @wTranNo = '-1' BEGIN --Back day Rolling, user provided date, find out the periodCodeIn
        	SET @sInBackDayInsert = 1

			SELECT
				@sPeriodCodeIn = sp.wPeriodCodeIn, @wRollDateTime = DATEADD(SECOND, -1, cs.wEndDateTime), @sShift = cs.wShift
			FROM
				eCompShift cs 
			INNER JOIN
				mSettlePeriod sp ON cs.wCompNo = sp.wCompNo AND cs.wCageCodeIn = sp.wCageCodeIn AND cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
			WHERE
				cs.wCompNo = @wCompNo
			AND
				cs.wCageCodeIn = @wCageCodeIn
			AND
				cs.wDate = @wDate
			AND
				cs.wShift = @wShift
    	END
	END

	SET @vLogInfo_flow += ', #09:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- PRINT @wRollDateTime
	IF (ISNULL(@wRefNoBPlay,'') != '' OR ISNULL(@wTelbSessionID, -1) != -1)
	BEGIN
		DECLARE @sRefNoPlay AS varchar(200)
		DECLARE @sTelbSessionID AS BIGINT
		DECLARE @sCount AS int = 0
	   SELECT 
			@sRefNoPlay = rt.wRefNoBPlay,
			@sTelbSessionID = rt.wTelbSessionID
	   FROM 
        	eRollTran rt
	   WHERE 
        	wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode and wStatus = 'O'


	   SELECT 
			@sCount = COUNT(*)
	   FROM 
        	eRollTran rt
		WHERE 
        	wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode and wStatus = 'O'


		IF (@sCount > 0) BEGIN
			IF (ISNULL(@wRefNoBPlay,'') != '') BEGIN
				IF (ISNULL(@wRefNoBPlay,'') <> isnull(@sRefNoPlay,'') and ISNULL(@wSettleInstantTranNo, '') = '' ) BEGIN
					set @pRtnCode = 1
					set @pErrMessage = N'此咭號已經使用，請使用新的咭號'
					RAISERROR (@pErrMessage, 11, 1)
				END
			END 
			ELSE IF (ISNULL(@sTelbSessionID, -1) != -1) BEGIN
				IF (ISNULL(@wTelbSessionID,-1) <> isnull(@sTelbSessionID,-1) and ISNULL(@wSettleInstantTranNo, '') = '')
				BEGIN
					set @pRtnCode = 1
					set @pErrMessage = N'此咭號已經使用，請使用新的咭號'
					RAISERROR (@pErrMessage, 11, 1)
				END
			END
		END

	END

	SET @vLogInfo_flow += ', #10:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))


	-- 判斷係咪用新既Rolling 卡
	if @sCompNo is null or @sCompNo <> @wCompNo or @sAgentCodeIn <> @wAgentCodeIn or @sCardCode <> @wCardCode 
				or ((@sCurrCode<>@wCurrCode or @sPlayType=@wPlayType or @sChipCode<>@wChipCode OR @sSettleCurrCode <> @wSettleCurrCode) and ISNULL(@wSettleInstantTranNo, '') != '') begin
		set @sRollTranRowNo = null
		IF ISNULL(@wSettleInstantTranNo, '') != '' AND @pShowType IN ('B', 'BX','BG') AND ISNULL(@wTranNo,'')<>''
		begin
			SELECT
        		@sRollTranRowNo = rt.RowId
				-- 當即出時, 要拎番哂所有綁卡的資料
				, @wRefNoOperate = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoOperate ELSE @wRefNoOperate END
				, @wRefNoForeign = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoForeign ELSE @wRefNoForeign END
				, @wRefNoBplay = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoBPlay ELSE @wRefNoBplay END
			FROM 
        		eRollTran rt
			WHERE 
				rt.wTranNo =@wTranNo			
		end
		ELSE
		BEGIN
			SELECT TOP 1
        		@sRollTranRowNo = rt.RowId, @wTranNo = rt.wTranNo
				-- 當即出時, 要拎番哂所有綁卡的資料
				, @wRefNoOperate = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoOperate ELSE @wRefNoOperate END
				, @wRefNoForeign = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoForeign ELSE @wRefNoForeign END
				, @wRefNoBplay = CASE WHEN ISNULL(@wSettleInstantTranNo ,'') != '' THEN rt.wRefNoBPlay ELSE @wRefNoBplay END
			FROM 
        		eRollTran rt
			LEFT JOIN
        		eRollTranDtlForeign rtdf ON rt.wTranNo = rtdf.wReferRID
			WHERE 
        		wCompNo = @wCompNo and wAgentCodeIn = @wAgentCodeIn and wCardCode = @wCardCode 
				and (ISNULL(@wSettleInstantTranNo, '') = '' or 
						(ISNULL(@wSettleInstantTranNo, '') != '' and wCurrCode =@wCurrCode 
																 and wChipCode=@wChipCode 
																 and wPlayType=@wPlayType 
																 -- Added: Lego 2016-11-21
																 and (case when isnull(wTelbSessionID,0)<=0 then 0 else wTelbSessionID end) =isnull(@wTelbSessionID,0)) )
																 AND wSettleCurrCode=@wSettleCurrCode
				and wStatus = 'O'

			AND
        		(ISNULL(@wSettleInstantTranNo, '') = '' OR rtdf.RowID IS NULL)
		END
	END

	IF ISNULL(@wTranNo,'') <> '' BEGIN
		IF (SELECT COUNT(1) FROM dbo.eRollingCentreDtl AS ercd WHERE ercd.wType = 'R_SUSPEND' AND ercd.wStatus = 'O' AND ercd.wRefNo = @wTranNo) > 0 BEGIN
			set @pRtnCode = 6
			set @pErrMessage = N'轉碼卡已暫離'
			raiserror (@pErrMessage, 11, 1)
		END
	END	

	SET @vLogInfo_flow += ', #11:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
--print 's001:' + convert(varchar, getdate(), 121)

	set @sNewTran = 0
	if @sRollTranRowNo is null begin	
		set @sNewTran = 1
		IF @wSetType <> 'KEY' begin
			set @pRtnCode = 2
			set @pErrMessage = N'First Rolling for each agent & cardcode must be the case of SetType = KEY (加彩)'
			RAISERROR (@pErrMessage, 11, 1)
		END
		ELSE IF ROUND(@wCashAmt + @wCapitalAmt + @wIOUAmt + @wCIOUAmt + @wMIOUAmt, 6) = 0 BEGIN
			set @pRtnCode = 3
			set @pErrMessage = N'First Rolling Amount for each agent & cardcode must not be zero'
			RAISERROR (@pErrMessage, 11, 1)
		END
	END

	ELSE IF @wSetType <> 'KEY' BEGIN
--print 's002:' + convert(varchar, getdate(), 121)
		set @sLastKeyDtlRowId = IsNull((select Max(RowId) from eRollTranDtl where wTranNo = convert(varchar(14),@sRollTranRowNo) /*and wSetType = 'KEY'*/),0)
		if @sLastKeyDtlRowId = 0 or 
			isnull((select count(*) from eRollTranDtlRatio rr where round(rr.wRatio, 6) <> 0 and rr.wReferRID = @sLastKeyDtlRowId 
				--and  rr.wReferRID = (select Max(RowId) from eRollTranDtl where wTranNo = @sRollTranRowNo and wSetType = 'KEY')
					),0) = 0 
		begin
			set @pRtnCode = 4
			set @pErrMessage = N'Last 加彩 Ratio must not be zero'
			RAISERROR (@pErrMessage, 11, 1)
		END
		SET @wIOURefNo = (SELECT wIOURefNo FROM eRollTranDtl WHERE RowID = @sLastKeyDtlRowId)
				--where RowID = (select Max(RowId) from eRollTranDtl where wTranNo = @sRollTranRowNo and wSetType = 'KEY'))
	END
--print 's005:' + convert(varchar, getdate(), 121)

	SET @vLogInfo_flow += ', #12:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	-- get the agent information
	select @wAgentCode = wAgentCode, @sLineGrp = wLineGrp, @sShareGrp = wShareGrp
		from mAgent where wAgentCodeIn = @wAgentCodeIn and wType='agent'

	-- get the rowid first for the records insert later
	if @sNewTran = 1 begin
    	-- useless for rollsmary
		-- exec dbo.spaGetRowID @pRowCompNo, 'eRollTran', 1, @sSeqNoRollTran output
		set @sRollTranRowNo = @sSeqNoRollTran 
		set @wTranNo = @sRollTranRowNo
        SET @sIsSendToSunPeople = 'Y'
		EXEC spaGetRowID @pRowCompNo, 'eApiLog', 1, @sApiLogRowNo OUTPUT
	END
	-- exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtl', 1, @sSeqNoRollTranDtl output
    -- exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 5, @sSeqNoRollTranDtlRatio output
	EXEC spa.GetRowID_Mut @pRowCompNo, 'eRollTranDtlRatio',5, @pReturnRID = @sSeqNoRollTranDtlRatio output;
	set @sSeqNoRollTranDtlRatio -= 4

	--if @sLineGrp = 'V' begin
	--	exec dbo.spaGetRowID @pRowCompNo, 'eApiLog', 1, @sApiLogRowNoVLine output
	--end
--print 's010:' + convert(varchar, getdate(), 121)

        if @sBeginTranCount = 0
            begin transaction
--        else
--            save transaction tranRolling;
		--WAITFOR DELAY '00:00:25'

		-- calc data for eRollTran
		if @sNewTran = 1 begin
			set @wRollTranRolling = @wRolling
			set @sRollingKey = @wRolling 
			SET @sSeqNo = 1

		END
		ELSE BEGIN
			set @wRollTranRolling = isnull((select sum(rtd.wRolling) from eRollTranDtl rtd where rtd.wTranNo = @wTranNo),0) + @wRolling 
			set @sRollingKey = isnull((select sum(wRolling) from eRollTranDtl where wTranNo = @wTranNo and wSetType='KEY'),0) 
			if @wSetType = 'KEY' begin
				set @sRollingKey += @wRolling
			end
			SET @sSeqNo = ISNULL((SELECT MAX(wSeqNo) FROM eRollTranDtl WHERE wTranNo = @wTranNo),0) + 1

		END

	SET @vLogInfo_flow += ', #13:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

		--SELECT @wDailyBal, @wMthBal, @wCageDailyBal, @wCageMthBal, @wYear, @wMonth
		-- add record to eRollTranDtl

		-- get prepare for add records to eRollTranDtlRatio

		-- Handle case of 加彩
--print 's015:' + convert(varchar, getdate(), 121)

		if @wSetType = 'KEY' begin
			--New ratio rule, remove IOU/CIOU cases
			-- New $$ but only marker, assure the client lose everything and so pure 100% marker rate
			--if @wCashAmt = 0 and @wCapitalAmt = 0 and (@wIOUAmt + @wCIOUAmt) > 0 begin
			--	set @wCashRatio = 0
			--	set @wCapitalRatio = 0
			--	set @wIOURatio = round((@wIOUAmt / (@wIOUAmt + @wCIOUAmt)),2)
			--	set @wCIOURatio = 1 - @wIOURatio
			--end
			--else begin
				set @sTotalCash = 0; set @sTotalCapital = 0; set @sTotalIOU=0; set @sTotalCIOU=0; SET @sTotalMIO = 0;

				select @sTotalCash = isnull(sum(case when rr.wRollTypeCode='C' then rr.wRollInput else 0 end),0) ,
						@sTotalCapital = isnull(sum(case when rr.wRollTypeCode='S' then rr.wRollInput else 0 end),0) ,
						@sTotalIOU = isnull(sum(case when rr.wRollTypeCode='I' then rr.wRollInput else 0 end),0) ,
						@sTotalCIOU  = isnull(sum(case when rr.wRollTypeCode='CI' then rr.wRollInput else 0 end),0),
						@sTotalMIO  = isnull(sum(case when rr.wRollTypeCode='MI' then rr.wRollInput else 0 end),0)
				from eRollTranDtl rd inner join eRollTranDtlRatio rr on rd.RowID=rr.wReferRID 
					where rd.wTranNo =@wTranNo and rd.wSetType='KEY' 

				--select @sTotalCash as sTotalCash, @sTotalCapital, @sTotalIOU, @sTotalCIOU, @wTranNo as wTranNo

				set @sTotalCash = isnull(@sTotalCash,0) + @wCashAmt 
				set @sTotalCapital = ISNULL(@sTotalCapital,0) + @wCapitalAmt 
				set @sTotalIOU = isnull(@sTotalIOU,0) + @wIOUAmt 
				set @sTotalCIOU = isnull(@sTotalCIOU,0) + @wCIOUAmt 
				set @sTotalMIO = isnull(@sTotalMIO,0) + @wMIOUAmt 
				set @sTotalAll = @sTotalCash + @sTotalCapital + @sTotalIOU + @sTotalCIOU + @sTotalMIO

				if round(@sTotalAll,6) = 0 BEGIN
					set @sRowRollTotal = abs(@wCashAmt) + abs(@wCapitalAmt) + abs(@wIOUAmt) + abs(@wCIOUAmt) + ABS(@wMIOUAmt)
					IF ROUND(@sRowRollTotal,6) = 0 begin
						set @wCashRatio = 0
						set @wCapitalRatio = 0
						set @wIOURatio = 0
						set @wCIOURatio = 0
						SET @wMIORatio = 0
					END
					ELSE BEGIN
						set @wCashRatio = abs(@wCashAmt) / @sRowRollTotal 
						set @wCapitalRatio = abs(@wCapitalAmt) / @sRowRollTotal 
						set @wIOURatio = abs(@wIOUAmt) / @sRowRollTotal 
						set @wCIOURatio = abs(@wCIOUAmt) / @sRowRollTotal 					
						SET @wMIORatio = ABS(@wMIOUAmt) / @sRowRollTotal
					END
				END
				ELSE BEGIN
					set @wCashRatio = round((@sTotalCash / @sTotalAll), 4)
					set @wCapitalRatio = round((@sTotalCapital / @sTotalAll), 4)
					set @wIOURatio = round((@sTotalIOU / @sTotalAll), 4)
					set @wCIOURatio = round((@sTotalCIOU / @sTotalAll), 4)
					SET @wMIORatio = ROUND((@sTotalMIO / @sTotalAll), 4)
				END

				-- double check the sum of ratio is 100%
				-- if not balance, allocate more to IOU to pay less commission to agent
				if round(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio, 4) > 1 begin
					if @wCashRatio > 0.1 begin
						set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					end
					ELSE IF @wCapitalRatio > 0.1 begin
						set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					end
					ELSE IF @wIOURatio > 0.1 begin
						set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio + @wMIORatio)
					end
					ELSE IF @wCIOURatio > 0.1 begin
						set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wMIORatio)
					END
                    ELSE IF @wMIORatio > 0.1 BEGIN
						SET @wMIORatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio )
					END
				END
				ELSE IF ROUND(@wCashRatio + @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio, 4) < 1 BEGIN
					IF @wIOURatio > 0.1 begin
						set @wIOURatio = 1 - (@wCashRatio + @wCapitalRatio +  @wCIOURatio + @wMIORatio)
					end
					ELSE IF @wCIOURatio > 0.1 begin
						set @wCIOURatio = 1 - (@wCashRatio + @wCapitalRatio + @wIOURatio + @wMIORatio)
					end
					ELSE IF @wCashRatio > 0.1 begin
						set @wCashRatio = 1 - ( @wCapitalRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					end
					ELSE IF @wCapitalRatio > 0.1 begin
						set @wCapitalRatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio + @wMIORatio)
					END
                    ELSE IF @wMIORatio > 0.1 BEGIN
						SET @wMIORatio = 1 - (@wCashRatio + @wIOURatio + @wCIOURatio + @wCapitalRatio)
					END
				END

			--end

			set @sRollRatioCash = round(@wRolling * @wCashRatio , -4)
			set @sRollRatioCapital = round(@wRolling * @wCapitalRatio , -4)
			set @sRollRatioIOU = round(@wRolling * @wIOURatio , -4)
			set @sRollRatioCIOU = round(@wRolling * @wCIOURatio , -4)
			set @sRollRatioMIO = round(@wRolling * @wMIORatio , -4)

			SET @vLogInfo_flow += ', #14:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			--Source Ratio----------------------------------------------------------------------------------------------------


			INSERT INTO #tmpRollTranDtlSourceRatio
			select -1000, -1000, rr.wSourceTypeCode, SUM(rr.wRollInput), SUM(rr.wRollRatio), 0, @wUpdBy, @wUpdDt
			from eRollTranDtl rd inner join eRollTranDtlSourceRatio rr on rd.RowID=rr.wReferRID 
			where rd.wTranNo = @wTranNo and rd.wSetType='KEY' 
			GROUP BY rr.wSourceTypeCode

			-- Add Rolling	
			IF ((SELECT COUNT(*) FROM #tmpRollTranDtlSourceRatio WHERE wSourceTypeCode = ISNULL(@wRollSource,'')) > 0)
			BEGIN
				UPDATE rr SET RowID = -1, wReferRID = -1, wRollInput = wRollInput + @wRolling, wRollRatio = wRollRatio + @wRolling
				FROM #tmpRollTranDtlSourceRatio rr
				WHERE rr.wSourceTypeCode = ISNULL(@wRollSource,'')
			END
			ELSE
			BEGIN
				INSERT INTO #tmpRollTranDtlSourceRatio (RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
				VALUES (-1,-1, ISNULL(@wRollSource,''), @wRolling, @wRolling, 0, @wUpdBy, @wUpdDt)
			END

			SET @vLogInfo_flow += ', #15:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			-- Cal Ratio
			SELECT @sTotalSource = SUM(ISNULL(wRollInput,0))
			FROM #tmpRollTranDtlSourceRatio

			IF @sTotalSource = 0 BEGIN
				UPDATE #tmpRollTranDtlSourceRatio SET wRatio = 0
			END
			ELSE 
			BEGIN
				UPDATE #tmpRollTranDtlSourceRatio SET wRatio = (wRollInput / @sTotalSource)
			END

			-- Update Data
			UPDATE rr SET wRollInput = @wRolling, wRollRatio = @wRolling
			FROM #tmpRollTranDtlSourceRatio rr
			WHERE RowID = -1

			UPDATE rr SET RowID = -1, wReferRID = -1, wRollInput = 0, wRollRatio = 0
			FROM #tmpRollTranDtlSourceRatio rr
			WHERE RowID = -1000

			SET @vLogInfo_flow += ', #16:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
			------------------------------------------------------------------------------------------------------


		END -- end of setType = 'Key'

		-- setType <> 'Key'
		-- Normal type : don't have to calc new ratio, just follow the previous one
		ELSE BEGIN 
--print 's020:' + convert(varchar, getdate(), 121)
			IF (SELECT COUNT(1) from eRollTranDtl WHERE wTranNo = @wTranNo and wSetType = 'KEY') > 0 BEGIN
				set @sLastRollTranDtlRowNo = (select Max(RowId) from eRollTranDtl where wTranNo = @wTranNo and wSetType = 'KEY')
			END
			ELSE BEGIN
				SET @sLastRollTranDtlRowNo = (select Max(RowId) from eRollTranDtl where wTranNo = @wTranNo)
			END
			-- use the last Tran Ratio
			set @wCashRatio = ISNULL((select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='C'),0)
			set @wCapitalRatio = ISNULL((select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='S'),0)
			set @wIOURatio = ISNULL((select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='I'),0)
			set @wCIOURatio = ISNULL((select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='CI'),0)
			set @wMIORatio = ISNULL((select wRatio from eRollTranDtlRatio where wReferRID = @sLastRollTranDtlRowNo and wRollTypeCode='MI'),0)
			IF isnull(@sLastRollTranDtlRowNo,0) <> 0 BEGIN
				Select 	@wIsMthInterestRoll = wIsMthInterestRoll,
						@wIsLocalCapital = wIsLocalCapital
					From eRollTranDtl Where RowID=@sLastRollTranDtlRowNo
			END

			set @sRollRatioCash = round(@wRolling * @wCashRatio , -4)
			set @sRollRatioCapital = round(@wRolling * @wCapitalRatio, -4)
			set @sRollRatioIOU = round(@wRolling * @wIOURatio, -4)
			set @sRollRatioCIOU = round(@wRolling * @wCIOURatio, -4)
			set @sRollRatioMIO = round(@wRolling * @wMIORatio, -4)


			--Source Ratio----------------------------------------------------------------------------------------------------

			INSERT INTO #tmpRollTranDtlSourceRatio
			select -1, -1, rr.wSourceTypeCode, 0, 0, wRatio, @wUpdBy, @wUpdDt
			from eRollTranDtlSourceRatio rr 
			where rr.wReferRID = @sLastRollTranDtlRowNo

			-- Cal wRollRatio
			UPDATE #tmpRollTranDtlSourceRatio SET  wRollRatio = @wRolling * wRatio

			------------------------------------------------------------------------------------------------------
			SET @vLogInfo_flow += ', #17:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

		END
		-- test time
--print 's030:' + convert(varchar, getdate(), 121)
		--select @sRollRatioCash, @sRollRatioCapital, @sRollRatioIOU, @sRollRatioCIOU, @wRolling 
		--select @wCashRatio, @wCapitalRatio, @wIOURatio, @wCIOURatio 
		--select * from @eRollTranRecordTT 

		-- double check ratio amount
		-- if not balance, allocate more to IOU to pay less commission to agent
		if round(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @wRolling, 0) > 0 begin
			if @wCashRatio > 0.1 begin
				set @sRollRatioCash = @wRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @wCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @wRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @wIOURatio > 0.1 begin
				set @sRollRatioIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @wCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			END
            ELSE IF @wMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			END
		END
		ELSE IF ROUND(@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO - @wRolling, 0) < 0 BEGIN
			IF @wIOURatio > 0.1 begin
				set @sRollRatioIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @wCIOURatio > 0.1 begin
				set @sRollRatioCIOU = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioMIO)
			end
			ELSE IF @wCashRatio > 0.1 begin
				set @sRollRatioCash = @wRolling - (@sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			end
			ELSE IF @wCapitalRatio > 0.1 begin
				set @sRollRatioCapital = @wRolling - (@sRollRatioCash + @sRollRatioIOU + @sRollRatioCIOU + @sRollRatioMIO)
			END
            ELSE IF @wMIORatio > 0.1 BEGIN
				SET @sRollRatioMIO = @wRolling - (@sRollRatioCash + @sRollRatioCapital + @sRollRatioIOU + @sRollRatioCIOU)
			END
		END





		-- add record to eRollTran
		if isnull(@wSettleInstantTranNo,'')='' and isnull(@wFxRate,0)<>0		
			SET @wFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)
		ELSE IF ISNULL(@wFxRate,0) = 0
			SET @wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)

        SELECT @wFxRateChip = wFxRate FROM mChipCurrencyPeriod WHERE wChipCode = @wChipCode AND wToCurrCode = @wCurrCode
        SET @wRollingHKD = @wRolling * @wFxRateChip * @wFxRate;

		SET @vLogInfo_flow += ', #18:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

        --PRINT CONCAT('@wCurrCode: ', @wCurrCode, ', @sYearMth: ', @sYearMth, ', @wFxRate: ', @wFxRate);
		if @sNewTran = 1 begin
			SELECT @sIsOperateTran = CASE WHEN @wCardCode LIKE '%Y%' THEN 'Y' ELSE 'N' END
            SELECT TOP 1 @sIsGrpFirst = 'N' FROM eRollTran WHERE wAgentCodeIn = @wAgentCodeIn
            SELECT TOP 1 @sIsCageFirst = 'N' FROM eRollTran WHERE wAgentCodeIn = @wAgentCodeIn AND wCompNo = @wCompNo
			--DECLARE @sChipCode nvarchar(5) = 'HKD'

			--SELECT @sChipCode = wChipCode FROM dbo.mChip mc WHERE mc.wCompNo = @wCompNo AND mc.wCurrCodeRelate LIKE '%' + @wCurrCode + '%' AND mc.wStatus = 'A'
			/*
			insert into dbo.eRollTran (RowId, wCompNo,[wCageCodeIn],wTranNo ,[wCardCode],[wChipCode],[wDate],[wShift],[wInDateTime],[wOutDateTime]
			   ,[wCounter],[wRollCount],[wAgentCodeIn],[wCurrCode],[wFxRate],[wRolling],wRollingKey, [wCustWinLoss],
               [wStatus],[wStatus_Place],[wStatus_SMS],
               [wPeriodCodeIn],[wUpdBy],[wUpdDt], wAgentStaffName, wTableType,
			   wIsOperateTran, wSettleInstantTranNo, wIsGrpFirst, wIsCageFirst,
               wRefNoOperate, wRefNoForeign, wRefNoBPlay,wShowType,wTelbSessionID,wCustType, wPlayType)
			values (@sRollTranRowNo, @wCompNo, @wCageCodeIn, @wTranNo, @wCardCode, @wChipCode, isnull(@sDate, @vNow), @wShift, @wUpdDt, null
				,@wCounter, 1, @wAgentCodeIn, @wCurrCode,@wFxRate, @wRollTranRolling, @sRollingKey, null, 
                CASE WHEN @sInBackDayInsert = 0 THEN 'O' ELSE 'C' END, 
                CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END,  
                CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END, 
                @sPeriodCodeIn, @wUpdBy, @wUpdDt, @wAgentStaffName, '',
				@sIsOperateTran, @sSettleInstantTranNo, @sIsGrpFirst, @sIsCageFirst,
                @wRefNoOperate, @wRefNoForeign, @wRefNoBPlay,@pShowType,@wTelbSessionID,@wCustType, @wPlayType)
			*/
			-- USING SetRollTran ------------------------------------------------------------------------------
			DECLARE 
            	@sRollTranXML			XML,
                @sRollTranRID			BIGINT,
                @sRollTranErrorCode		INT,
                @sRollTranErrorMsg		NVARCHAR(100)

			SELECT @sRollTranXML = 
			(SELECT 
				RowId = @sRollTranRowNo, wCompNo = @wCompNo, wCageCodeIn = @wCageCodeIn, wTranNo = @wTranNo, 
                wCardCode = @wCardCode, wChipCode = @wChipCode, wDate = isnull(@sDate, @vNow), wShift = @wShift, 
                wInDateTime = @wUpdDt, wOutDateTime = null, wCounter = @wCounter, wRollCount = 1, 
                wAgentCodeIn = @wAgentCodeIn, wCurrCode = @wCurrCode, wFxRate = @wFxRate, wRolling = @wRollTranRolling, 
                wRollingKey = @sRollingKey, wCustWinLoss = null, 
                wStatus = CASE WHEN @sInBackDayInsert = 0 THEN 'O' ELSE 'C' END, 
                wStatus_Place = CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END,  
                wStatus_SMS = CASE WHEN @sInBackDayInsert = 0 THEN NULL ELSE 'C' END, 
                wIsPotentialAgent = 'N',
                wPeriodCodeIn = @sPeriodCodeIn, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt, wAgentStaffName = @wAgentStaffName, 
                wTableType = '', wIsOperateTran = @sIsOperateTran, wSettleInstantTranNo = @sSettleInstantTranNo, wIsGrpFirst = @sIsGrpFirst, 
                wIsCageFirst = @sIsCageFirst, wRefNoOperate = @wRefNoOperate, wRefNoForeign = @wRefNoForeign, wRefNoBPlay = @wRefNoBPlay,
                wShowType = ISNULL(@pShowType, ''), wTelbSessionID = @wTelbSessionID, wCustType = @wCustType, wPlayType = ISNULL(@wPlayType, ''),
				wTableCheckOutAmt = ISNULL(@wTableCheckOutAmt,0),wTips = ISNULL(@wTips,0),wWinLoss = ISNULL(@wWinLoss,0), wIsSkipNation = ISNULL(@wIsSkipNation,''),
				wSettleCurrCode = ISNULL(@wSettleCurrCode,'')
            FOR XML RAW('Record'), ROOT('DataSet'))

			SET @vLogInfo_flow += ', #19:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

            EXEC [spa].[SetRollTran]
				@pXML = @sRollTranXML,
			    @pActionType = 'I',
			    @pMainCompNo = @pRowCompNo,
			    @pNonceToken = '', 
				@pRtnTable = 'N',
			    @pRtnRowID = @sRollTranRID OUTPUT,
	    		@pErrCode = @sRollTranErrorCode OUTPUT,	
			    @pErrMsg = @sRollTranErrorMsg OUTPUT

			SELECT @sRollTranRowNo = @sRollTranRID, @wTranNo = @sRollTranRID
            set @pErrMessage = '(spa.SetRollTran)'
            ---------------------------------------------------------------------------------------------------

			SET @vLogInfo_flow += ', #20:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			--IF Manila Company is 晨麗1,晨麗2,COD1,COD2  CompNo 33,34,36,37 會Check 一次佣金設定表有無該 Chip Code,CurrCode,PlayType 的設定,如果沒有會加番落去佣金設定
			-- ShowType ='BX' and 'B' 都要, 不過會係佣金設定表 hidden, 因為月結要用來join 番果 wLvlAgentCodeIn (20150605 marco)
			--IF  EXISTS(Select 1 FROM  dbo.fnGetCompRollMode() WHERE wCompNo =  @wCompNo AND wCreateSettleSetWhenRoll='1') AND ISNULL(@wPlayType,'') != '' BEGIN
			--	IF NOT EXISTS (SELECT * FROM dbo.eSettleItemSet esis WHERE 
			--															esis.wAgentCodeIn = @wAgentCodeIn 
			--															AND ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
			--															AND esis.wChipCode = @wChipCode 																		
			--															AND esis.wCurrCode = @wCurrCode 
			--															AND esis.wCompNo = @wCompNo 
			--															AND esis.wCageCodeIn = @wCageCodeIn
			--															AND esis.wType = 'I' 
			--															AND esis.wEffectYearMth <= @sYearMth 
			--															AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			--	) BEGIN
			--		--PRINT @wCompNo + ',' + @wAgentCodeIn + ',' + @wPeriodCodeIn + ',' + @wCurrCode + ',' + @wFxRate + ',' + @wChipCode + ',' + @wPlayType + ',' + @sYearMth + ',' + @wUpdBy + ',' + @wUpdDt
			--		--EXEC dbo.spaManilaSettleItemSet @wCompNo,@wAgentCodeIn,@wPeriodCodeIn,@wCurrCode,@wFxRate,@wChipCode,@wPlayType,@sYearMth,@wUpdBy,@wUpdDt
			--		EXEC spa.SetManilaSettleItemSet @wCompNo,@wAgentCodeIn,@wPeriodCodeIn,@wCurrCode,@wFxRate,@wChipCode,@wPlayType,@sYearMth,@wUpdBy,@wUpdDt
			--	END
			--END

			-- New Generate佣金設定方法(2017-07-20 nick) #1
			DECLARE @sRollTypeCount INT = 0, @sCurrSettleItemSetCount INT = 0, @sCurrLineGrpSettleItemSetCount INT = 0, @sCurrShareGrpSettleItemSetCount INT = 0, @sIsExternalLineGrp CHAR(1), @sIsExternalShareGrp CHAR(1);

			SET @sIsExternalLineGrp = CASE WHEN EXISTS(SELECT 1
                                FROM  dbo.mCompanyLineGrp mclg
                                WHERE mclg.wLineGrp = @sLineGrp
								AND mclg.wEffectYearMth <= @sYearMth 
								AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
								AND mclg.wIsExternalLineGrp = 'Y')
							THEN 'Y' ELSE 'N'
							END
			SET @sIsExternalShareGrp = CASE WHEN EXISTS(SELECT 1
											FROM  dbo.mCompanyLineGrp mclg
											WHERE mclg.wLineGrp = @sShareGrp
											AND mclg.wEffectYearMth <= @sYearMth 
											AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth) 
											AND mclg.wIsExternalLineGrp = 'Y')
										THEN 'Y' ELSE 'N'
									   END
			SELECT @sRollTypeCount = COUNT(DISTINCT mrt.wRollTypeCode) FROM dbo.mRollType mrt WHERE mrt.wCompNo = @wCompNo AND mrt.wStatus = 'A'

			DECLARE @CheckChipCode VARCHAR(10), @sLocationGrp varchar(15);
			SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @wCompNo
			IF (@pShowType = 'BX') BEGIN
				SELECT @CheckChipCode = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @wPlayType AND mrc.wCurrCode = @wCurrCode AND mrc.wShowType = ''
			END

			IF (ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N')
			BEGIN
				SELECT @sCurrSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					esis.wAgentCodeIn = @wAgentCodeIn 
					AND ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @wCurrCode
					AND esis.wCompNo = @wCompNo
					AND esis.wCageCodeIn = @wCageCodeIn
					AND esis.wType = 'I' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			END
			ELSE
			BEGIN
				SELECT @sCurrLineGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @wCurrCode
					AND esis.wCompNo = @wCompNo
					AND esis.wCageCodeIn = @wCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sLineGrp

				SELECT @sCurrShareGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
				WHERE 
					ISNULL(esis.wPlayType,'') = ISNULL(@wPlayType,'') 
					AND esis.wChipCode = @CheckChipCode
					AND esis.wCurrCode = @wCurrCode
					AND esis.wCompNo = @wCompNo
					AND esis.wCageCodeIn = @wCageCodeIn
					AND esis.wType = 'OD' 
					AND esis.wEffectYearMth <= @sYearMth 
					AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
					AND esis.wLineGrp = @sShareGrp
			END

			IF ((ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N' AND @sRollTypeCount != @sCurrSettleItemSetCount) OR
				(@sRollTypeCount != @sCurrLineGrpSettleItemSetCount OR @sRollTypeCount != @sCurrShareGrpSettleItemSetCount))
			BEGIN
				--EXEC spa.SetSettleItemSetGenerate 
				--	@pCompNo = @wCompNo,
				--	@pCageCodeIn = @wCageCodeIn,
				--	@pAgentCodeIn = @wAgentCodeIn,
				--	@pYearMth = @sYearMth,
				--	@pCurrCode = @wCurrCode,
				--	@pFxRate = @wFxRate,
				--	@pChipCode = @wChipCode,
				--	@pPlayType = @wPlayType,
				--	@pShowType = @pShowType,
				--	@pUpdBy	= @wUpdBy,
				--	@pUpdDt = @wUpdDt

				-- #2 Nick 2018-06-04, spa.SetSettleItemSetGenerate 搬入去eQueProcs
				DECLARE @vXML XML;
				SELECT @vXML=
					(SELECT 
							@wCompNo as pCompNo,
							@wCageCodeIn AS pCageCodeIn,
							@wAgentCodeIn AS pAgentCodeIn,
							@sYearMth AS pYearMth,
							@wCurrCode AS pCurrCode,
							@wFxRate AS pFxRate,
							@wChipCode AS pChipCode,
							@wPlayType AS pPlayType,
							@pShowType AS pShowType,
							@wUpdBy AS pUpdBy,
							@wUpdDt AS pUpdDt
					FOR XML RAW('Record'), ROOT('DataSet'))

				EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
				IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
			END

			SET @vLogInfo_flow += ', #21:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			/* Cancel CRM2011 Old API 20160323
			--- Send to CRM API if VIP or Share CheckIn
			DECLARE @sIsVIPOrShareHolder AS		INT = 0;
			SELECT 
            	@sIsVIPOrShareHolder = COUNT(*)
			FROM
				mAgent a
			LEFT JOIN
				eCreditTran ct ON a.wAgentCodeIn=ct.wAgentCodeIn AND ct.wStatus='O'
			WHERE
				a.wAgentCodeIn=@wAgentCodeIn
			AND
			(
				a.wAccountType IN ('3','4','5','6','7')
			OR
				ISNULL(ct.wCapitalAmt,0) > 0
			)

			---
			IF (ISNULL(@sIsVIPOrShareHolder,0) > 0) BEGIN
				EXEC spa.WriteApiLog @wCompNo, N'RollTranInOut', N'1', N'', 'O', 'DBJOB', N'', 0, @sRollTranRowNo, 'O', NULL,'', @pRtnCode output, @pErrMessage output
            END
			ELSE BEGIN
				-- Send to CRM API IF upper line have Assistant And is ShareHolder
				DECLARE @sIsShareHolderAndHaveAssistant AS INT = 0
				Select 
					@sIsShareHolderAndHaveAssistant = Count(*) FROM mAgentLevel v
				LEFT JOIN 
					eCreditTran ct ON v.wLvlAgentCodeIn=ct.wAgentCodeIn AND ct.wStatus='O'
				WHERE 
					v.wExpireYearMth='' And v.wAgentCodeIn<>v.wLvlAgentCodeIn 
				And 
					ISNULL(ct.wCapitalAmt,0) > 0
				And 
					v.wLvlAgentCodeIn In (Select wAgentCodeIn from mAgentAssistance)	
				And 
					v.wAgentCodeIn=@wAgentCodeIn

				---	
				IF (ISNULL(@sIsShareHolderAndHaveAssistant,0) > 0) BEGIN
					EXEC spa.WriteApiLog @wCompNo, N'RollTranInOut_Assist', N'1', N'', 'O', 'DBJOB', N'', 0, @sRollTranRowNo, 'O', NULL,'', @pRtnCode output, @pErrMessage output
				END
			END
			*/
		END
		ELSE BEGIN
			UPDATE 
				r
			SET 
            	wRolling = @wRollTranRolling, wRollingKey=@sRollingKey, wIsSkipNation = ISNULL(@wIsSkipNation, r.wIsSkipNation),
                --wRefNoOperate = @wRefNoOperate, wRefNoForeign = @wRefNoForeign, wRefNoBPlay = @wRefNoBPlay,
                wUpdDt=@wUpdDt, wUpdBy=@wUpdBy 
			FROM eRollTran r WITH (ROWLOCK)
            WHERE
				 r.RowID = @sRollTranRowNo 

			SET @vLogInfo_flow += ', #22:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
		END
--print 's040:' + convert(varchar, getdate(), 121)

		DECLARE @sPeriodCodeIn_YearMth varchar(6)
		SET @sPeriodCodeIn_YearMth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N','N')

		-- add record to eRollTranDtl
		set @sRollTranDtlRowNo = @sSeqNoRollTranDtl 		
		/*
		-- calc data for eRollTranDtl
		;WITH cte_Rollingbal AS (
				SELECT 	wDailyBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wDate = @sDate 
								AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode
								AND ((@pChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (@pChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END ) ,0)

						,wMthBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN 
								ertd.wCurrCode = @sCurrCode
								--AND ert.wCardCode = @sCardCode
								AND ((@pChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (@pChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)

						,wCageDailyBal = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wCompNo = @sCompNo 
								AND ertd.wDate = @sDate
								AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode 
								AND ((@pChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (@pChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)

						,wCageMthBal  = ISNULL(SUM(ertd.wRolling * 
							CASE WHEN ertd.wCompNo = @sCompNo
								--AND ert.wCardCode = @sCardCode
								AND ertd.wCurrCode = @sCurrCode
								AND ((@pChipType = 'A' AND ISNULL(ert.wShowType,'') IN ('','BX')) OR (@pChipType = 'B' AND ISNULL(ert.wShowType,'') IN ('B','BG'))) THEN 1 ELSE 0 END) ,0)
				FROM dbo.eRollTran ert
				INNER JOIN dbo.eRollTranDtl ertd
				ON ert.wTranNo = ertd.wTranNo
				WHERE ert.wAgentCodeIn = @sAgentCodeIn
					AND ertd.wYear + ertd.wMonth = @sPeriodCodeIn_YearMth
		)
		SELECT @wDailyBal = wDailyBal + @wRolling
			,@wMthBal = wMthBal + @wRolling
			,@wCageDailyBal = wCageDailyBal + @wRolling
			,@wCageMthBal = wCageMthBal + @wRolling
		FROM cte_Rollingbal
		*/
		set @wDailyBal = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							AND m.wCardCode = @wCardCode
							AND m.wCurrCode = @wCurrCode 
							and d.wDate = @sDate
							--如果不等於B數 SELECT '' 加 BX = 偷食
							AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG','BE'))))
							,0) 
							+ @wRolling 

		set @wMthBal  = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							--AND m.wCardCode = @wCardCode 
							AND m.wCurrCode = @wCurrCode
							and d.wYear+d.wMonth = @sPeriodCodeIn_YearMth
							AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG','BE'))))
							,0) 
							+ @wRolling 

		set @wCageDailyBal = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							and m.wCompNo = @wCompNo 
							--AND d.wCageCodeIn = @wCageCodeIn
							AND m.wCardCode = @wCardCode 
							AND m.wCurrCode = @wCurrCode
							and d.wDate = @sDate
							AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG','BE'))))
							,0) 
							+ @wRolling 

		set @wCageMthBal  = IsNull((select sum(d.wRolling) from eRollTran m inner join eRollTranDtl d on m.wTranNo = d.wTranNo 
							where m.wAgentCodeIn = @wAgentCodeIn 
							and m.wCompNo = @wCompNo 
							--AND d.wCageCodeIn = @wCageCodeIn
							--AND m.wCardCode = @wCardCode 
							AND m.wCurrCode = @wCurrCode
							and d.wYear+d.wMonth = @sPeriodCodeIn_YearMth
							AND ((@pChipType = 'A' AND ISNULL(m.wShowType,'') in ('','BX','E')) OR
							(@pChipType = 'B' AND ISNULL(m.wShowType,'') in ('B','BG','BE'))))
							,0) 
							+ @wRolling 

		/*
		Insert into dbo.eRollTranDtl (RowID,wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn , wRollDateTime, 
			wCashType, wRolling, wRollTranBal, wDailyBal, wMthBal, wCageDailyBal, wCageMthBal, wRemark, wSetType, wUpdBy, wUpdDt, wPrtPage, wPrtRow, wIOURefNo, 
            wAgentCodeIn, wYear, wMonth, wSettleInstantTranNo,wCurrCode,wFxRate,wIsMthInterestRoll,wIsLocalCapital, wFxRateChip, wRollingHKD)
		values (@sRollTranDtlRowNo,@wCompNo, @wCageCodeIn, @wTranNo, @sSeqNo, @sDate, @wShift, @sPeriodCodeIn , @wRollDateTime, 
			@wCashType, @wRolling,@wRollTranRolling, @wDailyBal, @wMthBal, @wCageDailyBal, @wCageMthBal, @wRemark, @wSetType, @wUpdBy, @wUpdDt, @wPrtPage, @wPrtRow, @wIOURefNo, 
            @wAgentCodeIn, dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'Y', 'N'), dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N', 'Y'), @wSettleInstantTranNo,@wCurrCode,@wFxRate,@wIsMthInterestRoll,@wIsLocalCapital,
            @wFxRateChip, @wRollingHKD
            )
        */

		SET @vLogInfo_flow += ', #23:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

		-- USING SetRollTranDtl ------------------------------------------------------------------------------
        SET @pErrMessage = '(Before spa.SetRollTranDtl)'
		DECLARE 
			@sRollTranDtlXML			XML,
			@sRollTranDtlRID			BIGINT,
			@sRollTranDtlErrorCode		INT,
			@sRollTranDtlErrorMsg		NVARCHAR(100)

		IF @sNewTran != 1 BEGIN
			SELECT TOP 1 @wCurrCode = wCurrCode, @sChipCode = ert.wChipCode FROM dbo.eRollTran ert WHERE ert.wTranNo = @wTranNo

			if isnull(@wSettleInstantTranNo,'')='' and isnull(@wFxRate,0)<>0		
				SET @wFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)
			ELSE IF ISNULL(@wFxRate,0) = 0
				SET @wFxRate = ISNULL((SELECT TOP 1 wFxRate FROM dbo.fnGetCurrList(@wCurrCode, 'HKD', @sYearMth, '', '')), 0)

			SELECT @wFxRateChip = wFxRate FROM mChipCurrencyPeriod WHERE wChipCode = @wChipCode AND wToCurrCode = @wCurrCode
			SET @wRollingHKD = @wRolling * @wFxRateChip * @wFxRate;
		END

		DECLARE @sSection INT = 0
		DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
		SELECT @sSection = MAX(wSection) FROM dbo.eRollTranDtlSection AS ertds WHERE ertds.wTranNo = @wTranNo 
		DECLARE @sRollTranDtlSectionXML XML

		IF(ISNULL(@sSection,0) <= 0) BEGIN

			SET @sSection = 1;

			SET @sRollTranDtlSectionXML = (
				SELECT -1 AS RowID,
					@wTranNo AS wTranNo,
					dbo.fnUTC8Now() AS wCurDateTime,
					ISNULL(@wGuid,'') AS wGuid,
					1 AS wSection
			FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC spa.SetRollTranDtlSection @pXML = @sRollTranDtlSectionXML,                 
		             @pActionType = 'I',            -- char(1)
		             @pMainCompNo = @pRowCompNo,             -- int
		             @pNonceToken = '',            -- varchar(64)
		             @pErrCode = @pErrCode OUTPUT, -- int
		             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		END

		
		IF EXISTS(SELECT 1 FROM RollsMary.dbo.eRollTran WHERE wTranNo = @wTranNo AND ISNULL(wProgramCentreRID,0)<>0)
		BEGIN
		SET @wIsExistProgramCentreRID = 'Y'
		end
        
		SELECT @sRollTranDtlXML = 
		(SELECT 
			RowID = 0, wCompNo = @wCompNo, wCageCodeIn = @wCageCodeIn, wTranNo = @wTranNo, 
            wSeqNo = @sSeqNo, wDate = @sDate, wShift = @wShift, wPeriodCodeIn = @sPeriodCodeIn, 
            wRollDateTime = @wRollDateTime, wCashType = @wCashType, wRolling = @wRolling, wRollTranBal = @wRollTranRolling, 
            wDailyBal = @wDailyBal, wMthBal = @wMthBal, wCageDailyBal = @wCageDailyBal, wCageMthBal = @wCageMthBal, 
            wRemark = IIF(@wIsExistProgramCentreRID = 'Y',@wRemark + N'(Program 生成轉碼)',@wRemark), 
			wSetType = @wSetType, wUpdBy = @wUpdBy, wUpdDt = @wUpdDt, 
            wPrtPage = @wPrtPage, wPrtRow = @wPrtRow, wIOURefNo = @wIOURefNo, wAgentCodeIn = @wAgentCodeIn, 
            wYear = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'Y', 'N'), wMonth = dbo.fnGetPeriodCodeInYearMth(@sPeriodCodeIn, 'N', 'Y'), 
            wSettleInstantTranNo = @wSettleInstantTranNo, wCurrCode = @wCurrCode, wFxRate = @wFxRate, wIsMthInterestRoll = @wIsMthInterestRoll,
            wIsLocalCapital = @wIsLocalCapital, wFxRateChip = @wFxRateChip, wRollingHKD = @wRollingHKD, wTelbSessionID= '', wRollSource = ISNULL(@wRollSource,''), wGuid = ISNULL(@wGuid,''),
			wSettleCurrCode = @wSettleCurrCode, wPlaceUpdBy = @wPlaceUpdBy, wSection = @sSection
		FOR XML RAW('Record'), ROOT('DataSet'))
       -- PRINT CAST ( @sRollTranDtlXML AS NVARCHAR(MAX)) + 'ABC'
       -- PRINT @wRollDateTime

		SET @vLogInfo_flow += ', #24:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

		EXEC [spa].[SetRollTranDtl]
			@pXML = @sRollTranDtlXML,
			@pActionType = 'I',
			@pMainCompNo = @pRowCompNo,
			@pNonceToken = '', 
            @pRtnTable = 'N',
			@pRtnRowID = @sRollTranDtlRID OUTPUT,
			@pErrCode = @sRollTranDtlErrorCode OUTPUT,
			@pErrMsg = @sRollTranDtlErrorMsg OUTPUT

        SET @sRollTranDtlRowNo = @sRollTranDtlRID
        SET @pErrMessage = CONCAT('(spa.SetRollTranDtl)', @sRollTranDtlRID)
		---------------------------------------------------------------------------------------------------      

		SET @vLogInfo_flow += ', #25:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      

		--Insert 營運單
		If ISNULL(@wRefNoOperate, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        	-- Check Any Changes
            DECLARE @sOriginalOperateRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalOperateRefNo = Left(Main.[wOperateRefNo],Len(Main.[wOperateRefNo])-1)
			From(Select distinct ST2.wTranNo, 
    		       (Select ST1.wOperateTranRefNo + ',' AS [text()]
            		From (SELECT DISTINCT wTranNo, wOperateTranRefNo FROM dbo.eRollTranDtlOperate) ST1
					Where ST1.wTranNo = ST2.wTranNo
		            ORDER BY ST1.wTranNo
            	For XML PATH ('')) [wOperateRefNo]
            From 
            	dbo.eRollTranDtlOperate ST2) Main where wTranNo = @wTranNo

        	IF @sOriginalOperateRefNo != @wRefNoOperate BEGIN
            	-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        		SELECT
        			@sCntInvalidOperateRefNo = COUNT(*)
        		FROM
        			dbo.fnSplit_VARCHAR(@wRefNoOperate, ',') refno
        		INNER JOIN
        			@OperateTranDtl AS otd ON otd.wRefNo = refno.item --AND (otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
                	eRollTranDtlOperate AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wOperateTranDtlRID = otd.RowID

                IF @sCntInvalidOperateRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Operate Ref#. 營運編號已綁定過, 不允許重覆綁定'
					RAISERROR (@pErrMessage, 11, 1)
            	END

            	DELETE eRollTranDtlOperate WHERE wTranNo = @wTranNo

	        	INSERT INTO 
    	        	dbo.eRollTranDtlOperate (wTranNo, wReferRID, wOperateTranRefNo, wOperateTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
            		@wTranNo, @sRollTranDtlRowNo, ot.wRefNo, ot.RowID, @wUpdBy, @wUpdDt
            	FROM 
	            	@OperateTranDtl ot
    	        INNER JOIN
        	    	(SELECT DISTINCT item FROM dbo.fnSplit_VARCHAR(@wRefNoOperate, ',')) AS refNo ON ot.wRefNo = refNo.item
            	--INNER JOIN
            	--	eOperateTranDtl otd ON ot.RowID = otd.wOperateTranRID
	            --WHERE
    	        --	otd.wStatusOperate IN ('1','2','3','4','5') OR (otd.wStatusOperate = '6' AND otd.wStatusPlace = '1')

				--  更新場面相關的客人上下數的wOperateType = 'OP'
                /*
                IF (ISNULL(@wRefNoOperate, '') != '') BEGIN
                	UPDATE eCustWinLossTran SET wOperateType = 'OP' WHERE wRollTranNo = @wTranNo AND wOperateType != 'OP'
                END
                */
            END
			SET @vLogInfo_flow += ', #26:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      
        END
		--Insert 海外單
		If ISNULL(@wRefNoForeign, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        	-- Check Any Changes
            DECLARE @sOriginalForeignRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalForeignRefNo = Left(Main.[wForeignTranRefNo],Len(Main.[wForeignTranRefNo])-1)
			From(Select distinct ST2.wTranNo, 
    		       (Select ST1.wForeignTranRefNo + ',' AS [text()]
            		From (SELECT DISTINCT wTranNo, wForeignTranRefNo FROM dbo.eRollTranDtlForeign) ST1
					Where ST1.wTranNo = ST2.wTranNo
		            ORDER BY ST1.wTranNo
            	For XML PATH ('')) [wForeignTranRefNo]
            From 
            	dbo.eRollTranDtlForeign ST2) Main where wTranNo = @wTranNo

        	IF @sOriginalForeignRefNo != @wRefNoForeign BEGIN
            	-- CHECK OPERATE: 同一場次不能綁多於一張Rolling卡
        		SELECT
        			@sCntInvalidForeignRefNo = COUNT(*)
        		FROM
        			dbo.fnSplit_VARCHAR(@wRefNoForeign, ',') refno
        		INNER JOIN
        			vwForeignTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
                	eRollTranDtlForeign AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wForeignTranDtlRID = otd.RowID

                IF @sCntInvalidForeignRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid Foreign Ref#. 海外編號已綁定過, 不允許重覆綁定'
					RAISERROR (@pErrMessage, 11, 1)
            	END

            	DELETE eRollTranDtlForeign WHERE wTranNo = @wTranNo

	        	INSERT INTO 
    	        	dbo.eRollTranDtlForeign (wTranNo, wReferRID, wForeignTranRefNo, wForeignTourNo,wForeignTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
            		@wTranNo, @sRollTranDtlRowNo, ot.wRefNo, ot.wForeignTourNo,otd.RowID, @wUpdBy, @wUpdDt
            	FROM 
	            	eForeignTran ot
    	        INNER JOIN
        	    	(SELECT DISTINCT item FROM dbo.fnSplit_VARCHAR(@wRefNoForeign, ',')) AS refNo ON ot.wRefNo = refNo.item
            	INNER JOIN
            		eForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
	            WHERE
    	        	otd.wStatusForeign IN ('1','2','3','4','5') OR (otd.wStatusForeign = '6' AND otd.wStatusPlace = '1')
            END
			SET @vLogInfo_flow += ', #27:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      
        END

		--Insert B數單 to RollTranDtlBPlay & Update wRollTranNo of eBPlayTran
		If ISNULL(@wRefNoBPlay, '') != '' AND @sSeqNo = 1 AND @sInBackDayInsert = 0 BEGIN
        	-- Check Any Changes
            DECLARE @sOriginalBPlayRefNo		AS	NVARCHAR(MAX) = ''
			Select @sOriginalBPlayRefNo = Left(Main.[wBPlayTranRefNo],Len(Main.[wBPlayTranRefNo])-1)
			From(Select distinct ST2.wTranNo, 
    		       (Select ST1.wBPlayTranRefNo + ',' AS [text()]
            		From (SELECT DISTINCT wTranNo, wBPlayTranRefNo FROM dbo.eRollTranDtlBPlay) ST1
					Where ST1.wTranNo = ST2.wTranNo
		            ORDER BY ST1.wTranNo
            	For XML PATH ('')) [wBPlayTranRefNo]
            From 
            	dbo.eRollTranDtlBPlay ST2) Main where wTranNo = @wTranNo

			--Insert B數單 to RollTranDtlBPlay
        	IF @sOriginalBPlayRefNo != @wRefNoBPlay BEGIN
            	-- CHECK BPlay: 同一場次不能綁多於一張Rolling卡
        		SELECT
        			@sCntInvalidBPlayRefNo = COUNT(*)
        		FROM
        			dbo.fnSplit_VARCHAR(@wRefNoBPlay, ',') refno
        		INNER JOIN
        			vwBPlayTranDtl AS otd ON otd.wRefNo = refno.item AND (otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1'))
				INNER JOIN
                	eRollTranDtlBPlay AS rtdo ON rtdo.wTranNo != @wTranNo AND rtdo.wBPlayTranDtlRID = otd.RowID

                IF @sCntInvalidBPlayRefNo > 0 BEGIN
					set @pRtnCode = 6
					set @pErrMessage = N'Invalid BPlay Ref#. B數編號已綁定過, 不允許重覆綁定'
					RAISERROR (@pErrMessage, 11, 1)
            	END

            	DELETE eRollTranDtlBPlay WHERE wTranNo = @wTranNo

	        	INSERT INTO 
    	        	dbo.eRollTranDtlBPlay (wTranNo, wReferRID, wBPlayTranRefNo, wBPlayTranDtlRID, wUpdBy, wUpdDt)
				SELECT 
            		@wTranNo, @sRollTranDtlRowNo, ot.wRefNo, otd.RowID, @wUpdBy, @wUpdDt
            	FROM 
	            	eBPlayTran ot
    	        INNER JOIN
        	    	(SELECT DISTINCT item FROM dbo.fnSplit_VARCHAR(@wRefNoBPlay, ',')) AS refNo ON ot.wRefNo = refNo.item
            	INNER JOIN
            		eBPlayTranDtl otd ON ot.RowID = otd.wBPlayTranRID
	            WHERE
    	        	otd.wStatusBPlay IN ('1','2','3','4','5') OR (otd.wStatusBPlay = '6' AND otd.wStatusPlace = '1')

				-- Update wRollTranNo of eBPlayTran
				UPDATE bd SET wRollTranNo = rb.wTranNo
						FROM eRollTranDtlBPlay rb
							INNER JOIN eBPlayTranDtl bd ON bd.RowID = rb.wBPlayTranDtlRID
						WHERE rb.wTranNo = @wTranNo
            END
        END

		SET @vLogInfo_flow += ', #28:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      

        SET @pErrMessage = '(Before insert eRollTranDtlRatio)'
		-- add records to eRollTranDtlRatio
        -- exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output

		SELECT RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt INTO #tmpRollTranDtlRatio FROM eRollTranDtlRatio WHERE 1 = 0

		SELECT @pErrMessage = CONCAT('CASH, ', @sSeqNoRollTranDtlRatio, ',', @sRollTranDtlRowNo, ', ', @wCashAmt)
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio 
		insert into #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'C', @wCashAmt, case when @wSetType = 'KEY' then @wCashAmt else @sRollRatioCash end, @wCashRatio, @wUpdBy, @wUpdDt)

		SELECT @pErrMessage = CONCAT('CAPITAL', @sRollTranDtlRatioRowNo, ',', @sRollTranDtlRowNo, ', ', @wCashAmt)
        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 1
		insert into #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'S', @wCapitalAmt, case when @wSetType = 'KEY' then @wCapitalAmt else @sRollRatioCapital end, @wCapitalRatio, @wUpdBy, @wUpdDt)

        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 2
		insert into #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'I', @wIOUAmt ,case when @wSetType = 'KEY' then @wIOUAmt else @sRollRatioIOU end, @wIOURatio, @wUpdBy, @wUpdDt)

        --exec dbo.spaGetRowID @pRowCompNo, 'eRollTranDtlRatio', 1, @sRollTranDtlRatioRowNo output
		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 3
		insert into #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'CI', @wCIOUAmt, case when @wSetType = 'KEY' then @wCIOUAmt else @sRollRatioCIOU end, @wCIOURatio, @wUpdBy, @wUpdDt)


		set @sRollTranDtlRatioRowNo = @sSeqNoRollTranDtlRatio + 4
		insert into #tmpRollTranDtlRatio (RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt)
			values (@sRollTranDtlRatioRowNo,@sRollTranDtlRowNo, 'MI', ISNULL(@wMIOUAmt,0), ISNULL(case when @wSetType = 'KEY' then @wMIOUAmt else @sRollRatioMIO END,0), ISNULL(@wMIORatio,0), @wUpdBy, @wUpdDt)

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

		--因為這裡的eRollTran和eRollTranDtl都是全新插入的，所以速度不會慢
		--需要有IOU單的轉碼才需要計算
		;WITH cteRollTranDtl AS(
			SELECT ertd.RowID,ertd.wTranNo,ertd.wSeqNo
			FROM dbo.eRollTranDtl ertd WITH(NOLOCK)
			WHERE ertd.RowID = @sRollTranDtlRowNo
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
			--插入新的記錄
			EXEC spa.SetProcessRollTranDtlIOURatio @pTranNoXML = NULL, -- xml
				@pRollTranDtlRIDXML = @sRollTranDtlIOURatioXML,
				@pMainCompNo = @pRowCompNo, -- int
				@pErrCode = @sRollTranDtlIOURatioErrorCode OUTPUT, -- int
				@pErrMsg = @sRollTranDtlIOURatioErrorMsg OUTPUT -- nvarchar(200)

			IF @sRollTranDtlIOURatioErrorCode <> 0
			BEGIN
				RAISERROR (@sRollTranDtlIOURatioErrorMsg, 11, 1)
			END
		END

		----------------------------------------------------------------------------------------------------------------------
		--Insert eRollTranDtlSourceRatio

		UPDATE #tmpRollTranDtlSourceRatio SET wReferRID = @sRollTranDtlRowNo

		DECLARE 
			@sRollTranDtlSourceRatioXML				XML = '',
			@sRollTranDtlSourceRatioErrorCode		INT = 0,
			@sRollTranDtlSourceRatioErrorMsg		NVARCHAR(100) = ''

		SELECT @sRollTranDtlSourceRatioXML = 
		(SELECT RowID, wReferRID, wSourceTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, 'I' AS wActionType
		FROM #tmpRollTranDtlSourceRatio
		FOR XML RAW('Record'), ROOT('DataSet'))

		SET @vLogInfo_flow += ', #29:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      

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

		SET @vLogInfo_flow += ', #30:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      



		--=================** Insert PitTran==================================
		IF ISNULL(@wRefNoBPlay, '') != '' AND ISNULL(@wTranNo, '0') != '-1' AND @sNewTran = 1 BEGIN
			DECLARE @sptTranNo varchar(14), @sptAgentStaffName nvarchar(50), @sptCurrCode varchar(3), @sptChipCode varchar(10), @sptPlayType varchar(10), @sptFxRate decimal(12,6), @sptwRefNoOperate VARCHAR(200), @sptwInDateTime DATETIME2(7)
			
			SELECT TOP 1 @sptTranNo = @wTranNo
			,@sptAgentStaffName = @wAgentStaffName
			,@sptCurrCode = @wCurrCode
			,@sptChipCode = @wChipCode
			,@sptPlayType = ISNULL(@wPlayType, '')
			,@sptFxRate = @wFxRate
			,@sptwRefNoOperate = @wRefNoOperate 
			,@sptwInDateTime = @wUpdDt 
									
			DECLARE @PitTranRowId TABLE ( PitTranRowID BIGINT )
			DECLARE @sRollTranSection INT;
			SET @sRollTranSection = 1;
			DECLARE @sXML_Tran XML ;

			SET @sXML_Tran = '';					
			SELECT @sXML_Tran = (
			SELECT  TOP 1 
					spt.RowID ,
					spt.CompNo ,
					spt.CageCodeIn ,
					spt.CrtTimestamp ,
					spt.PitDate ,
					@sptwInDateTime AS CheckInDT,
					spt.CheckOutDT ,
					spt.AgentCodeIn ,
					spt.PitAuthType ,
					spt.AgentType ,
					spt.MDAgentType ,
					@sptTranNo AS RollTranNo ,
					@sRollTranSection AS RollTranSection,
					@sptAgentStaffName AS AgentStaffName ,
					@sptCurrCode AS CurrCode ,
					@sptChipCode AS ChipCode ,
					@sptPlayType AS PlayType ,
					@sptFxRate AS FxRate ,
					CASE WHEN ISNULL(@sptwRefNoOperate,'') = '' THEN '' ELSE 'OP' END  AS OperateType ,
					spt.RouteUsrID ,
					spt.Remark ,
					spt.SMSRemark ,
					spt.AdmissionID,
					spt.RecStatus ,
					spt.UpdBy ,
					@wUpdDt AS UpdDT
			FROM SUNERP.dbo.PitTranRequestDtl ptrd
			INNER JOIN SUNERP.dbo.PitTranRequest ptr
			ON ptrd.PitTranRequestRID = ptr.RowID
			INNER JOIN SUNERP.dbo.PitTran spt
			ON ptr.ReferRID = spt.RowID
			WHERE ptrd.RollType = 'BPLAY'
			AND ptrd.ReferNo = @wRefNoBPlay
			ORDER BY ptrd.UpdDT desc

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);

			INSERT INTO @PitTranRowId (PitTranRowID)
			EXEC SUNERP.spa.SetPitTran @pXML = @sXML_Tran ,                 -- xml
				@pActionType = 'U', --char
				@pMainCompNo = @pRowCompNo,             -- int
				@pTestMode = 0, --int
				@pNonceToken = '',            -- varchar(64)
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

			DECLARE @PitRequestRowId TABLE ( PitRequestRowID BIGINT )

			DECLARE @sXML_PitRequest XML ;

			DECLARE @sTotalRollingHKD NUMERIC(18,4) = (SELECT SUM(vrtd.wRolling) FROM #sVwRollTranDtl vrtd 
			                                          INNER JOIN dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') gcl on gcl.wCurr = vrtd.wCurrCode)

			DECLARE @sPitRequestRID BIGINT,  @sTotalAmtPitRequestHKD NUMERIC(18,4), @sPitRequestShowType VARCHAR(MAX)

			SELECT @sTotalAmtPitRequestHKD = SUM(ISNULL(ptrd2.Amt,0)* gcl.wFxRate), @sPitRequestShowType = MAX(ptrd2.ShowType), @sPitRequestRID = MAX(ptr.RowID)
			                                          FROM SUNERP.dbo.PitTranRequestDtl ptrd
			                                          INNER JOIN SUNERP.dbo.PitTranRequest ptr ON ptrd.PitTranRequestRID = ptr.RowID AND ptrd.RollType = 'BPLAY' AND ptrd.ReferNo = @wRefNoBPlay
													  INNER JOIN SUNERP.dbo.PitTranRequestDtl ptrd2 ON ptrd2.PitTranRequestRID = ptr.RowID AND ptrd2.RollType <> 'BPLAY'
			                                          INNER JOIN dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') gcl ON ptrd2.CurrCode = gcl.wCurr
			                                           

			--DECLARE @sPitRequestShowType VARCHAR(MAX) = (SELECT TOP 1 (ptrd2.ShowType)
			--                                          FROM SUNERP.dbo.PitTranRequestDtl ptrd
			--                                          INNER JOIN SUNERP.dbo.PitTranRequest ptr ON ptrd.PitTranRequestRID = ptr.RowID AND ptrd.RollType = 'BPLAY' AND ptrd.ReferNo = @wRefNoBPlay
			--										  INNER JOIN SUNERP.dbo.PitTranRequestDtl ptrd2 ON ptrd2.PitTranRequestRID = ptr.RowID AND ptrd2.RollType <> 'BPLAY')

			DECLARE @sTotalAmtPitRequestHKD_ChipI NUMERIC(18,4), @sPitRequestShowType_ChipI VARCHAR(10)
			SELECT @sTotalAmtPitRequestHKD_ChipI = SUM(ISNULL(ptrd2.Amt,0)* gcl.wFxRate), @sPitRequestRID = MAX(ptrd.PitTranRequestRID)
			FROM dbo.eBPlayTran AS ebpt 
			INNER JOIN eChipTranMapping ectm ON ebpt.wRefNo=ectm.wRefNo AND ectm.wType='BPLAY_B'
			INNER JOIN eChipTran ect ON ectm.wChipTranRid=ect.RowID 
			INNER JOIN SUNERP.dbo.PitTranRequestDtl AS ptrd ON ptrd.ReferNo = ect.wRefNo
			INNER JOIN SUNERP.dbo.PitTranRequestDtl ptrd2 ON ptrd2.PitTranRequestRID = ptrd.PitTranRequestRID AND ptrd2.RollType <> 'BPLAY'
			INNER JOIN dbo.fnGetCurrList('', 'HKD', @sYearMth, '', '') gcl ON ptrd2.CurrCode = gcl.wCurr
			WHERE ebpt.wRefNo = @wRefNoBPlay


            IF (@sTotalRollingHKD = @sTotalAmtPitRequestHKD AND @sPitRequestShowType='B') OR (@sTotalRollingHKD = @sTotalAmtPitRequestHKD_ChipI)
			BEGIN
			SET @sXML_PitRequest = '';					
			SELECT @sXML_PitRequest = (
			SELECT  TOP 1 
					ptr.RowID,
					ptr.CompNo,
					ptr.CageCodeIn,
					ptr.TicketNumber,
					ptr.CrtTimestamp,
					ptr.AgentCodeIn,
					ptr.CustType,
					ptr.CustReferRID,
					ptr.CustName,
					ptr.CustTel,
					ptr.TranType,
					'C' AS RecStatus,
					ptr.RequestRemark,
					ptr.ResponseRemark,
					ptr.UUID,
					ptr.SettleUUID,
					ptr.IsIVR,
					ptr.SeqNo,
					ptr.FollowBy,
					ptr.UpdBy,
					@wUpdDt AS UpdDT,
					ptr.ReferTable,
					ptr.ReferRID,
					ptr.TickType,
					ptr.IVRPwd,
					ptr.AuthAgentCodeIn,		
		            ptr.IVRType,
		            ptr.TableTranRID,
		            ptr.AppointmentCode,
					'U' as RecordState
			FROM SUNERP.dbo.PitTranRequest ptr
			WHERE ptr.RowID = @sPitRequestRID
			--SELECT  TOP 1 
			--		ptr.RowID,
			--		ptr.CompNo,
			--		ptr.CageCodeIn,
			--		ptr.TicketNumber,
			--		ptr.CrtTimestamp,
			--		ptr.AgentCodeIn,
			--		ptr.CustType,
			--		ptr.CustReferRID,
			--		ptr.CustName,
			--		ptr.CustTel,
			--		ptr.TranType,
			--		'C' AS RecStatus,
			--		ptr.RequestRemark,
			--		ptr.ResponseRemark,
			--		ptr.UUID,
			--		ptr.SettleUUID,
			--		ptr.IsIVR,
			--		ptr.SeqNo,
			--		ptr.FollowBy,
			--		ptr.UpdBy,
			--		@wUpdDt AS UpdDT,
			--		ptr.ReferTable,
			--		ptr.ReferRID,
			--		ptr.TickType,
			--		ptr.IVRPwd,
			--		ptr.AuthAgentCodeIn,		
		 --           ptr.IVRType,
		 --           ptr.TableTranRID,
		 --           ptr.AppointmentCode,
			--		'U' as RecordState
			--FROM SUNERP.dbo.PitTranRequestDtl ptrd
			--INNER JOIN SUNERP.dbo.PitTranRequest ptr
			--ON ptrd.PitTranRequestRID = ptr.RowID
			--WHERE ptrd.RollType = 'BPLAY'
			--AND ptrd.ReferNo = @wRefNoBPlay
			--ORDER BY ptrd.UpdDT desc

			FOR XML RAW('Record'),
				ROOT('DataSet')
			);

			--INSERT INTO @PitRequestRowId (PitRequestRowID)
			EXEC SUNERP.spa.SetPitTranRequest @pXML = @sXML_PitRequest,                 -- xml
			                                  @pMainCompNo = @pRowCompNo,             -- int
			                                  @pTestMode = 0,               -- int
			                                  @pIsReturnRID = 'N',           -- char(1)
			                                  @pNonceToken = '',            -- varchar(64)
			                                  @pErrCode = @pErrCode OUTPUT, -- int
			                                  @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			END

		END

		--=================** END PitTran==================================


		if (@sBeginTranCount = 0)
		    COMMIT
			
		----------------------------------------------------------------------------------------------------------------------

		
		


		--Carey 20160420 PlaceNotify 
		DECLARE @sInsertEPlaceNotify XML
		DECLARE @sUpdateEPlaceNotify XML
		DECLARE @sAddInMinRoll numeric(18,4)

		Select  @sAddInMinRoll =cast(wValue as NUMERIC(18,4))  from mSysTable where wItemCode ='PLACE_NOTIFY_CASHROLL'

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

		--獲取市場部的戶口
		  CREATE TABLE #sMDAgentLst (
			 wAgentCodeIn VARCHAR(14),
			 wUpdDt	  DATETIME2(7)
		  );

		  INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) SELECT * FROM dbo.fnGetMDAgentLst() AS fgmal;

		/*
			2017-07-17 原先現金確認的還是暫時是需要的，通過mSysTable的wItemCode = 'IS_ENABLE_PLACENOTIFYTRAN_MD'來判斷，wValue = 'Y'表示用客戶確認，否則用現金確認
		*/
		IF ISNULL(@wSettleInstantTranNo, '') = '' BEGIN
			IF (SELECT TOP 1 wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_PLACENOTIFYTRAN_MD') <>'Y'
			BEGIN
				INSERT INTO #tmpEPlaceNotifyTran
				(
					RowID,wRollTranRID,wCompNo,wType,wAgentCodeIn,wDescrption,wAmount,wCurDateTime,wCreateBy,wUpdDt,wConfirmBy,wConfirmDt
				)
				SELECT 0, @sRollTranRowNo, @wCompNo, 'P',@wAgentCodeIn,'',SUM(ertdr.wRollRatio) ,@wUpdDt,@wUpdBy,@wUpdDt,0, NULL
				FROM dbo.eRollTranDtl ertd
				LEFT JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo
				LEFT JOIN dbo.eRollTranDtlRatio ertdr ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollTypeCode = 'C'
				LEFT JOIN dbo.mAgent ma ON ert.wAgentCodeIn = ma.wAgentCodeIn
				WHERE ertd.wTranNo = @wTranNo 
				AND ert.wStatus = 'O'
				AND ertd.wSetType = 'KEY'
				AND ma.wAccountType IN ('1','2') AND ma.wLineGrp IN ('A', 'E', 'O', 'I', 'J', 'H', 'X', 'Z')
				HAVING SUM(ertdr.wRollRatio) >= @sAddInMinRoll
			END
			ELSE
			BEGIN

				/*
				2017-07-04 R#34189,OP#7293 現金條件改用市場部條件輸入，
				注意：1.現金條件暫時不需要了,市場部客人才需要添加,並且wType = 'M'
					  2.當前時間要 在開始入場時間和離場后兩個小時內才插入數據到ePlaceNotifyTran
					  3.mAgent的wAccountType已經不需要判斷了
					  4.改這個sp的時候記得同時改sp：eRollTranRecordInsertXML,因為營運部分分db了
					  5.轉碼數不需要大於20萬
				*/
				INSERT INTO #tmpEPlaceNotifyTran
				(
					RowID,wRollTranRID,wCompNo,wType,wAgentCodeIn,wDescrption,wAmount,wCurDateTime,wCreateBy,wUpdDt,wConfirmBy,wConfirmDt
				)
				SELECT 0, @sRollTranRowNo, @wCompNo, 'M',@wAgentCodeIn,'',SUM(ertdr.wRollRatio) ,@wUpdDt,@wUpdBy,@wUpdDt,0, NULL
				FROM dbo.eRollTranDtl ertd
				LEFT JOIN dbo.eRollTran ert ON ert.wTranNo = ertd.wTranNo
				LEFT JOIN dbo.eRollTranDtlRatio ertdr ON ertdr.wReferRID = ertd.RowID AND ertdr.wRollTypeCode = 'C'
				INNER JOIN #sMDAgentLst ma ON ert.wAgentCodeIn = ma.wAgentCodeIn --必須是市場部的戶口
				WHERE ertd.wTranNo = @wTranNo 
				AND ert.wStatus = 'O'
				AND ertd.wSetType = 'KEY'
				AND ert.wInDateTime <= @wUpdDt
				AND (ert.wOutDateTime IS NULL OR DATEADD(HOUR,2,ert.wOutDateTime)>= @wUpdDt) --在開始入場時間和離場后兩個小時內才插入數據到ePlaceNotifyTran
				HAVING SUM(ertdr.wRollRatio) >= @sAddInMinRoll --轉碼數不需要大于20萬
			END

			SET @sInsertEPlaceNotify = (SELECT sxt.RowID AS RowID,sxt.wRollTranRID AS wRollTranRID,sxt.wCompNo AS wCompNo,sxt.wType AS wType,sxt.wAgentCodeIn AS wAgentCodeIn,
								sxt.wDescrption AS wDescrption, sxt.wAmount AS wAmount, sxt.wCurDateTime AS wCurDateTime, sxt.wCreateBy AS wCreateBy,
								sxt.wUpdDt AS wUpdDt, sxt.wConfirmBy AS wConfirmBy
								FROM #tmpEPlaceNotifyTran sxt
								LEFT JOIN ePlaceNotifyTran pnt ON sxt.wRollTranRID = pnt.wRollTranRID 
								WHERE isnull(pnt.RowID,0) = 0
								FOR XML RAW('Record'), ROOT('DataSet'))

			SET @sUpdateEPlaceNotify = (SELECT pnt.RowID AS RowID,sxt.wRollTranRID AS wRollTranRID,sxt.wCompNo AS wCompNo,sxt.wType AS wType,sxt.wAgentCodeIn AS wAgentCodeIn,
								sxt.wDescrption AS wDescrption, sxt.wAmount AS wAmount, pnt.wCurDateTime AS wCurDateTime, pnt.wCreateBy AS wCreateBy,
								pnt.wUpdDt AS wUpdDt, pnt.wConfirmBy AS wConfirmBy, pnt.wConfirmDt AS wConfirmDt
								FROM #tmpEPlaceNotifyTran sxt
								LEFT JOIN ePlaceNotifyTran pnt ON sxt.wRollTranRID = pnt.wRollTranRID 
								WHERE isnull(pnt.RowID,0) <> 0
								FOR XML RAW('Record'), ROOT('DataSet'))

			DECLARE @sPlaceNotifyTranRowID bigint
			DECLARE @sPlaceNotifyTranErrCode int
			DECLARE @sPlaceNotifyTranErrMsg nvarchar(200)

			EXEC spa.SetPlaceNotifyTran @sInsertEPlaceNotify,'I',@pRowCompNo,'',@sPlaceNotifyTranRowID output,@sPlaceNotifyTranErrCode output,@sPlaceNotifyTranErrMsg OUTPUT

			EXEC spa.SetPlaceNotifyTran @sUpdateEPlaceNotify,'U',@pRowCompNo,'',@sPlaceNotifyTranRowID output,@sPlaceNotifyTranErrCode output,@sPlaceNotifyTranErrMsg OUTPUT
		END
		--End Carey 20160420 PlaceNotify 
		--exec spa.eRollTranDtlRatioDM @pSessionInfo, @pRtnCode, @pErrMessage output, @sRollTranDtlRatioRowNo output, @pRowCompNo, @eRollTranDtlRatioTT
		SET @pErrMessage = '(done insert eRollTranDtlRatio)'

		--場面客人入場才需要發SMS,轉碼卡入場不需要 2017-10-27
		--轉碼卡入場的時候，市場部的戶口需要綁定行程eTrip,即插入數據到eTripDtl 2017-08-29
		--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @wAgentCodeIn) > 0
		--BEGIN
		--	DECLARE @sTripXMLStr NVARCHAR(MAX)

		--	SELECT @sTripXMLStr =
		--	(SELECT @wAgentCodeIn AS wAgentCodeIn,'MARY' AS wFromType,@wUpdDt AS wStartDateTime, @pRowCompNo AS wCompNo,'PlaceIn' AS wExtSMSType,
		--		'' AS wExtInfoType, @wUpdBy AS wUpdBy, @wUpdDt AS wUpdDt, 'OnlyUpdateTripSMSTrace' AS wExtFlowAction
		--	FOR XML RAW('Record'),ROOT('DataSet'));

		--	EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr, @pRowCompNo, 0,'','N',@pRtnCode OUTPUT,@pErrMessage OUTPUT
		--	IF ISNULL(@pErrMessage,'') <> ''
		--	BEGIN
		--		RAISERROR(@pErrMessage, 11, 1);
  --          END

		--END
		--ELSE
		--BEGIN
		--	PRINT('@sAgentCodeIn')
		--	PRINT(@sAgentCodeIn)
		--END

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

		----SELECT @vXML, @dYearMth
		--EXEC [spa].[SetQueProcs] 'SETTLEGENUPDATE', @vXML,@pRtnCode OUTPUT, @pErrMessage OUTPUT
		--IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);

		SET @vLogInfo_flow += ', #31:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      

     -- Recal Day staging table
	--EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @wAgentCodeIn, -- varchar(14)
	--	    @pFmDate = @wDate, -- date
	--	    @pToDate = @wDate, -- date
	--	    @pCompNo = @wCompNo, -- int
	--	    @pCageCodeIn = @wCageCodeIn, -- varchar(14)
	--	    @pPreview = 'N', -- varchar(1)
	--	    @pUpdate = 'Y' -- varchar(1)

	-------------------------------------------------------------------------------------------------------------
	-- 柴戶口轉碼需要隔離櫃數借CHIPS
	/*
	IF (@sPropsChipAgentCodeIn = @wAgentCodeIn AND @wChipCode = 'EB' AND @pShowType = 'B')
	BEGIN
		DECLARE @sCounterBalDtlRowID BIGINT, @sFmCounterBalRid BIGINT, @sToCounterBalRid BIGINT
		DECLARE @sPropsChipCode VARCHAR(10)

		SELECT @sPropsChipCode = mst.wValue 
		FROM dbo.mSysTable mst
		WHERE mst.wItemCode = 'EASYBET_CHIP'
			AND mst.wCompNo = @wCompNo

		SELECT TOP 1 @sFmCounterBalRid = ecbd.RowID 
		FROM dbo.eCounterBal ecbd
		WHERE ecbd.wCompNo = @wCompNo
			AND ecbd.wCageCodeIn = @wCageCodeIn
			AND ecbd.wDate = @wDate
			AND ecbd.wShift = @wShift
			AND ecbd.wChipCode = @sPropsChipCode
			AND ecbd.wShowType = @pShowType

		IF (@sFmCounterBalRid IS NULL)
		BEGIN
			EXEC [spaGetRowID] @wCompNo,'eCounterBal',0,@sFmCounterBalRid OUTPUT		
			INSERT INTO dbo.eCounterBal
					( RowID , wCompNo , wCageCodeIn , wTranNo , wDate ,
					  wCurDateTime , wShift , wCounter , wCompCapital , wCompCapital_Lend ,
					  wNNChip_Cur ,wNNChip_Safes ,wNNChip_BF ,wNNChip_Buy ,wCChip_Cur ,
					  wCChip_Safes ,wCChip_BF ,wCash ,wCheque ,wRolling_Cur ,
					  wIOU ,wStoreChip_CC ,wStoreChip_NN ,wStoreChip_Lend ,wRollingBalAmt ,
					  wCounterBalAmt ,wLineGrp ,wLastUpdateTime ,wUpdBy ,wUpdDt ,
					  wPeriodCodeIn ,wCurrCode ,wFxRate ,wShowType ,wChipCode ,wCounterChipCode
					)
			SELECT TOP 1 @sFmCounterBalRid, @wCompNo, @wCageCodeIn , CAST(@sFmCounterBalRid AS VARCHAR(14)) , @wDate ,
					  @wUpdDt , @wShift , '1' , 0 , 0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 , N'' , @wUpdDt , 1000000000 , 
					  @wUpdDt , @wPeriodCodeIn, rc.wCurrCode , NULL, @pShowType , @sPropsChipCode , @sPropsChipCode 
			FROM dbo.mRollCombo rc
			INNER JOIN dbo.mCompany mc
				ON mc.wLocationGrp = rc.wLocationGrp
			WHERE mc.wCompNo = @wCompNo
				AND rc.wCounterChipCode = @sPropsChipCode
				AND rc.wShowType = @pShowType
		END
		IF (@sFmCounterBalRid IS NOT NULL)
		BEGIN
			SET @sCounterBalDtlRowID = 0
			EXEC spa.GetRowId @wCompNo, 'eCounterBalDtl', @sCounterBalDtlRowID OUTPUT

			INSERT INTO dbo.eCounterBalDtl
			        ( RowID , wCompNo , wCageCodeIn , wTranNo , wCurDateTime ,
			          wItemCode , wChipCode , wAmount , wUpdBy , wUpdDt , 
					  wPeriodCodeIn , wRemark , wCurrCode , wFxRate
			        )
			VALUES  ( @sCounterBalDtlRowID, @wCompNo, @wCageCodeIn, @sFmCounterBalRid, @wUpdDt, -- wCurDateTime - datetime2
			          'EB_ROLLING', @sPropsChipCode, @wRolling * -1, 1000000000, @wUpdDt,
					  @wPeriodCodeIn , N'' , NULL , NULL
			        )
		END

		SELECT TOP 1 @sToCounterBalRid = ecbd.RowID 
		FROM dbo.eCounterBal ecbd
		WHERE ecbd.wCompNo = @wCompNo
			AND ecbd.wCageCodeIn = @wCageCodeIn
			AND ecbd.wDate = @wDate
			AND ecbd.wShift = @wShift
			AND ecbd.wChipCode = @wChipCode
			AND ecbd.wShowType = @pShowType

		IF (@sToCounterBalRid IS NULL)
		BEGIN
			EXEC [spaGetRowID] @wCompNo,'eCounterBal',0,@sToCounterBalRid OUTPUT		
			INSERT INTO dbo.eCounterBal
					( RowID , wCompNo , wCageCodeIn , wTranNo , wDate ,
					  wCurDateTime , wShift , wCounter , wCompCapital , wCompCapital_Lend ,
					  wNNChip_Cur ,wNNChip_Safes ,wNNChip_BF ,wNNChip_Buy ,wCChip_Cur ,
					  wCChip_Safes ,wCChip_BF ,wCash ,wCheque ,wRolling_Cur ,
					  wIOU ,wStoreChip_CC ,wStoreChip_NN ,wStoreChip_Lend ,wRollingBalAmt ,
					  wCounterBalAmt ,wLineGrp ,wLastUpdateTime ,wUpdBy ,wUpdDt ,
					  wPeriodCodeIn ,wCurrCode ,wFxRate ,wShowType ,wChipCode ,wCounterChipCode
					)
			SELECT TOP 1 @sToCounterBalRid, @wCompNo, @wCageCodeIn , CAST(@sToCounterBalRid AS VARCHAR(14)) , @wDate ,
					  @wUpdDt , @wShift , '1' , 0 , 0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 ,0 ,0 ,0 ,0 ,
					  0 , N'' , @wUpdDt , 1000000000 , 
					  @wUpdDt , @wPeriodCodeIn, rc.wCurrCode , NULL, @pShowType , @wChipCode , @wChipCode 
			FROM dbo.mRollCombo rc
			INNER JOIN dbo.mCompany mc
				ON mc.wLocationGrp = rc.wLocationGrp
			WHERE mc.wCompNo = @wCompNo
				AND rc.wCounterChipCode = @sPropsChipCode
				AND rc.wShowType = @pShowType

		END

		IF (@sToCounterBalRid IS NOT NULL)
		BEGIN
			SET @sCounterBalDtlRowID = 0
			EXEC spa.GetRowId @wCompNo, 'eCounterBalDtl', @sCounterBalDtlRowID OUTPUT

			INSERT INTO dbo.eCounterBalDtl
			        ( RowID , wCompNo , wCageCodeIn , wTranNo , wCurDateTime ,
			          wItemCode , wChipCode , wAmount , wUpdBy , wUpdDt , 
					  wPeriodCodeIn , wRemark , wCurrCode , wFxRate
			        )
			VALUES  ( @sCounterBalDtlRowID, @wCompNo, @wCageCodeIn, @sToCounterBalRid, @wUpdDt, -- wCurDateTime - datetime2
			          'EB_ROLLING', @wChipCode, @wRolling, 1000000000, @wUpdDt,
					  @wPeriodCodeIn , N'' , NULL , NULL
			        )
		END
	END
	*/
	-------------------------------------------------------------------------------------------------------------

    EXEC spa.SetQueProcsRecalRollDay
	   @pAgentCodeIn = @wAgentCodeIn, -- varchar(14)
	   @pFmDate = @wDate,			-- date
	   @pToDate = @wDate,			-- date
	   @pCompNo = @wCompNo,			-- int
	   @pCageCodeIn = @wCageCodeIn; -- varchar(14)
	/*
    IF @sIsSendToSunPeople = 'Y'
        BEGIN
             EXEC spa.SetQueProcsCustwinlossOpenSMSCRM @pRollTranRowID = @sRollTranRowNo

			 --2019-12-25 R#67491,OP#35492 [新會籍] 客人入場提示會籍部SMS
			 DECLARE @sCheckIfNeedRemindCompErrCode INT = 0,
					 @sCheckIfNeedRemindCompErrMsg NVARCHAR(200)

			 EXEC spa.SetQueProcsCheckIfNeedRemindComp @wTranNo, @sCheckIfNeedRemindCompErrCode OUTPUT, @sCheckIfNeedRemindCompErrMsg OUTPUT

			 IF	@sCheckIfNeedRemindCompErrCode <> 0
			 BEGIN
				 RAISERROR(@sCheckIfNeedRemindCompErrMsg, 11, 1)
			 END
        END;
		*/
	SET @vLogInfo_flow += ', #32:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))      

	----------------------------------------------------
	-- set sqlDependency Notice
	EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRowNo, @wUpdDt;
	----------------------------------------------------        

	if @wShift <> 4 and @sSeqNo = 1 begin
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
        	mAgentCard ac 
        WHERE 
        	ac.wStatus = 'A' AND wAgentCodeIn = @wAgentCodeIn AND ac.wType IN (3, 6)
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
					Set @sSubject = N'戶口' + @wAgentCode + ' ' + @wCName + N' 於 ' + @wCageCName + N' 進場'
					Set @sMessage = N'相關卡號碼#: ' + CHAR(13) + CHAR(10) + @sMemberCardNo
					EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sRecipients,
							@subject = @sSubject,
							@body = @sMessage,
							@body_format = 'TEXT';
				END
			END TRY
			BEGIN CATCH    
			END CATCH
    	END

		-- Send email if 加彩 Rolling Amount >= 1000萬
		IF @wRolling >= (1000 * 10000) BEGIN
			DECLARE @sALRecipients VARCHAR(MAX) = ''
			DECLARE @sALSubject NVARCHAR(100)
			DECLARE @sALMessage NVARCHAR(MAX)
			BEGIN TRY
				SELECT @sALRecipients = wValue
					FROM mSysTable
					Where wItemCode = 'NOTIFY_AL' and wType = 'EMAIL'

				IF @sALRecipients != '' BEGIN
					Set @sALSubject = N'大額進場戶口' + @wAgentCode + N' ' + @wCName + N' 於 ' + @wCageCName + N' 進場'
					Set @sALMessage = N'戶口：(' + @wAgentCode + N') ' + @wCName + N' 在' + convert(varchar, @wUpdDt, 121) + N' 於 ' + @wCageCName + 
									  N' 進場 金額' + convert(nvarchar(10), convert(float, @wRolling/ 10000)) + '萬'

					EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sALRecipients,
							@subject = @sALSubject,
							@body = @sALMessage,
							@body_format = 'TEXT';
				END
			END TRY
			BEGIN CATCH    
			END CATCH
    	END

		-- Send Email to 會籍部
		DECLARE @sMemRecipients VARCHAR(MAX) = ''
		DECLARE @sMemSubject NVARCHAR(100)
		DECLARE @sMemMessage NVARCHAR(MAX)
		DECLARE @CRLF char(2) = CHAR(13)+CHAR(10)
		DECLARE @sPostData NVARCHAR(2000) = ''
		BEGIN TRY
			SELECT @sMemRecipients = wEmailMemberDept
				FROM mCompany
				Where wCompNo = @wCompNo
			--SELECT @sMemRecipients = wValue
			--	FROM mSysTable
			--	Where wType = 'EMAIL' AND wItemCode = CASE WHEN @wCompNo = 10 THEN 'NOTIFY_CHECKIN_SW'  
			--											   WHEN @wCompNo = 15 THEN 'NOTIFY_CHECKIN_LKF'
			--											   WHEN @wCompNo = 16 THEN 'NOTIFY_CHECKIN_MGM'
			--											   WHEN @wCompNo = 40 THEN 'NOTIFY_CHECKIN_GL'
			--											   WHEN @wCompNo = 80 THEN 'NOTIFY_CHECKIN_SAND'
			--											   WHEN @wCompNo = 21 THEN 'NOTIFY_CHECKIN_GALAXY'
			--											   WHEN @wCompNo = 50 THEN 'NOTIFY_CHECKIN_VEN'
			--											   WHEN @wCompNo = 27 THEN 'NOTIFY_CHECKIN_COD30'
			--											   WHEN @wCompNo = 23 THEN 'NOTIFY_CHECKIN_FS'
			--											   WHEN @wCompNo = 28 THEN 'NOTIFY_CHECKIN_SC'
			--											   WHEN @wCompNo = 85 THEN 'NOTIFY_CHECKIN_ALTRIA'
			--											   WHEN @wCompNo = 26 THEN 'NOTIFY_CHECKIN_LARC'
			--											   WHEN @wCompNo = 60 THEN 'NOTIFY_CHECKIN_WYNN' END

			IF ISNULL(@sMemRecipients, '') != '' 
			BEGIN
				Set @sMemSubject = @wCageCName + N' - ' + @wAgentCode + N' - ' + N'入場提示'
				Set @sMemMessage = N'進場： ' + @wCageCName + @CRLF +
								   N'戶口： (' + @wAgentCode + N') ' + @wCName + @CRLF +
								   N'時間： ' + convert(varchar, @wRollDateTime, 120)

				EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sMemRecipients,
						@subject = @sMemSubject,
						@body = @sMemMessage,
						@body_format = 'TEXT';

				-- SET @sPostData = N'Recipient=' + @sMemRecipients + N'&Subject=' + @sMemSubject + N'&Message=' + @sMemMessage
				-- EXEC spa.WriteApiLog @wCompNo, 'SendMembershipEmail', '1', @sPostData, 'I', 'DBJOB', '', 0, @sRollTranRowNo, 'O', NULL,'', @pRtnCode output, @pErrMessage output
			END
		END TRY
		BEGIN CATCH    
		END CATCH


        /************************************************/
	END

	SET @vLogInfo_flow += ', #33:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

--print 's050:' + convert(varchar, getdate(), 121)

    /* RESULT */
    IF @pIsReturnUpdatedData = 'Y' BEGIN
		SELECT @sRollTranDtlRowNo as RowID
			  , [wCompNo] ,[wCageCodeIn]
			  , @wTranNo as wTranNo
			  , @sSeqNo as [wSeqNo] ,@sDate as [wDate] ,@sShift as [wShift], @wRollDateTime AS [wRollDateTime]
			  ,[wCashType] ,[wRolling] 
			  , @wDailyBal AS wDailyBal  , @wMthBal as wMthBal
	          , @wCageDailyBal AS wCageDailyBal  , @wCageMthBal as wCageMthBal
    	      ,[wRemark]
			  ,[wSetType],[wUpdBy]  ,[wUpdDt]  ,[wPrtPage] ,[wPrtRow]
			  ,[wCardCode] ,@wTelbSessionID AS [wTelbSessionID],@sPeriodCodeIn as [wPeriodCodeIn] ,wYearMth = wYear + wMonth ,[wCurrCode] , [wChipCode], [wCounter]
			  ,@wRollTranRolling as wRollTranRolling, [wCustType]
			  ,[wAgentCodeIn] ,@wAgentCode AS [wAgentCode] ,[wCName]
			  ,[wCageCName] ,@wCashAmt ,@wCapitalAmt,@wIOUAmt  ,@wCIOUAmt,@wMIOUAmt
			  ,@sRollRatioCash AS wCashRatioAmt, @sRollRatioCapital AS wCapitalRatioAmt, @sRollRatioIOU AS wIOURatioAmt, @sRollRatioCIOU AS wCIOURatioAmt ,@sRollRatioMIO AS wMIORatioAmt
			  ,@wCashRatio  ,@wCapitalRatio  ,@wIOURatio   ,@wCIOURatio ,@wMIORatio,[wUpdCName], wRollSource, @wGuid
		from #sVwRollTranDtl 
	END
    SET @pRtnCode = 0
    SET @pErrMessage = 'OK'

	EXEC sp_xml_removedocument @sDocHandleRollTranDtl

--print 's060:' + convert(varchar, getdate(), 121)
    --SELECT @sRollTranDtlRowNo;
	INSERT INTO @dbml
	(
	    RowID
	)
	VALUES
	(
	    @sRollTranDtlRowNo -- RowID - bigint
	)
	--SELECT * FROM @dbml
	set @pRollTranDtlRID = @sRollTranDtlRowNo
	Set @pRollTranRID = @sRollTranRowNo
	Set @pNewTran = @sNewTran

	SET @vLogInfo_flow += ', #34:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

	IF datediff(s, @sProcessStartTime, GETDATE())>1 BEGIN
		DECLARE 
    	@vApiRtnCode_s		INT,
        @vApiLogRtnErrMsg_s	NVARCHAR(MAX)

		--SET @vLogInfo_flow = '';

		EXEC spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo_flow, @vApiRtnCode_s OUTPUT, @vApiLogRtnErrMsg_s OUTPUT
	END

	RETURN 0

END TRY
BEGIN CATCH
	declare @error int, @message nvarchar(4000), @xstate int;
	select @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();

	SET @message = @message +' '+ @pErrMessage;
	set @pErrMessage = @message;

	---- send error log from mail before rollback
	DECLARE @sCatchRecipients VARCHAR(MAX) = ''
	DECLARE @sCatchSubject NVARCHAR(100)
	DECLARE @sCatchMessage NVARCHAR(MAX)
	BEGIN TRY
		IF (@pErrMessage LIKE '%Zero Rolling%') BEGIN
			SET @sCatchRecipients = 'lego@alliance.hk;marco@alliance.hk'
			SET @sCatchSubject = N'spa.eRollTranRecordInsertXML Error-Zero Rolling'
			SET @sCatchMessage = N'Error :' + CHAR(13) + CHAR(10) + @pErrMessage + CHAR(13) + CHAR(10) + CONVERT(VARCHAR(100), GETDATE(), 121)
											+ CHAR(13) + CHAR(10) + 'XML Source: '+ convert(nvarchar(3000), @pVwRollTranDtlXML)
			EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients=@sCatchRecipients,
					@Subject = @sCatchSubject,
					@body = @sCatchMessage,
					@body_format = 'TEXT';
		END
	END TRY
	BEGIN CATCH    
	END CATCH

	IF @sBeginTranCount = 0 BEGIN
        IF @xstate = 1 OR @xstate = -1 BEGIN
            -- CREATED Tran but cannot commit
            ROLLBACK;
        END
        ELSE BEGIN
            -- NO tran at all
            RAISERROR (@message, 11, 1);
        END
    END
    ELSE BEGIN
        -- Using outer layer tran
--        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
--        		ROLLBACK TRANSACTION tranRolling;
--          END
        RAISERROR (@message, 11, 1);
    END

    DECLARE 
    	@vLogInfo 			NVARCHAR(MAX),
    	@vApiRtnCode		INT,
        @vApiLogRtnErrMsg	NVARCHAR(MAX)

    SET @vLogInfo = CAST(@pVwRollTranDtlXML AS NVARCHAR(MAX));
    SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), CAST(@sRollTranXML AS NVARCHAR(MAX)))
    SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), CAST(@sRollTranDtlXML AS NVARCHAR(MAX)))
    SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), '@sNewTran: ', @sNewTran);

    SET @pRtnCode = ISNULL(@pRtnCode, -1);
	EXEC spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @vApiRtnCode OUTPUT, @vApiLogRtnErrMsg OUTPUT

	--IF object_id('tempdb..#sVwRollTranDtl') IS NOT NULL
	--	DROP TABLE #sVwRollTranDtl

	--IF object_id('tempdb..#tmpRollTranDtlRatio') IS NOT NULL
	--	DROP TABLE #tmpRollTranDtlRatio	

	--IF object_id('tempdb..#tmpRollTranDtlSourceRatio') IS NOT NULL
	--	DROP TABLE #tmpRollTranDtlSourceRatio	

	RETURN -1

END CATCH

IF OBJECT_ID('tempdb..#sVwRollTranDtl') IS NOT NULL
	DROP TABLE #sVwRollTranDtl

IF OBJECT_ID('tempdb..#tmpRollTranDtlRatio') IS NOT NULL
	DROP TABLE #tmpRollTranDtlRatio	

IF OBJECT_ID('tempdb..#tmpRollTranDtlSourceRatio') IS NOT NULL
	DROP TABLE #tmpRollTranDtlSourceRatio	

IF object_id('tempdb..#sMDAgentLst') IS NOT NULL
	DROP TABLE #sMDAgentLst	
/*ENDREGION*/











GO
