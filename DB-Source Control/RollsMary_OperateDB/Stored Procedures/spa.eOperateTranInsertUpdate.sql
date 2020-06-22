SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROCEDURE [spa].[eOperateTranInsertUpdate](
/*
版面:	運營管理Dtl
Remark: 用於SaveData  		@ActionOperate,@SaveData  function
		修改為可以有N場N局(一個營運單可以有N場，一場可以有N局) 2017-1-8
2020-06-18 OP#38809, 營運記錄 - 加入關聯單號
2020-06-19 OP#38774,營運SMS - 客上2倍SMS報數
*/
    @pSessionInfo AS NVARCHAR(255) = '',
	@pMainCompNo AS INT,
	@pUserLineGrp AS VARCHAR(5),
	@pIsOutside AS VARCHAR(1) = 'N',
	@pXMLOperateTranDtl AS XML,
	@pXMLOperateTranCompLst AS XML,
	@pXMLOperateTranIOULst AS XML,
	@pXMLOperateTranCustHis AS XML,
	@pXMLKeyValue AS XML,
	@pXMLOperateTranTrip AS XML,  --2020-06-18 OP#38809, 營運記錄 - 加入關聯單號
	@pCompNo AS INT,  --這個字段是臨時結算需要
	@pDefaultMainCompNo INT,  --這個字段是臨時結算需要
	@pCurSettleDate DATETIME,  --這個字段是臨時結算需要
	@pSettleShift CHAR(1), --這個字段是臨時結算需要
	@pRefNo VARCHAR(20) OUTPUT, --獲取營運單號，為了同步數據到RollsMary那邊
	@pRtnCode AS INT = 0 OUTPUT,
	@pTranDtRid AS BIGINT = - 1 OUTPUT,
	@pMsg AS NVARCHAR(MAX) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pRtnCode = - 1;
	SET @pUserLineGrp = ISNULL(@pUserLineGrp, '');
	SET @pMsg = 'OK';

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

	DECLARE @sDocHandleOperateTranDtl INT
		,@sDocHandleOperateTranComp INT
		,@sDocHandleOperateTranIOU INT
		,@sDocHandleOperateTranCustHis INT
		,@sDocHandleKeyValue INT
		,@sDocHandleOperateTranTrip INT
		

	BEGIN TRY
        EXEC sp_xml_preparedocument @sDocHandleOperateTranDtl OUTPUT, @pXMLOperateTranDtl;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranComp OUTPUT, @pXMLOperateTranCompLst;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranIOU OUTPUT, @pXMLOperateTranIOULst;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranCustHis OUTPUT, @pXMLOperateTranCustHis
		EXEC sp_xml_preparedocument @sDocHandleKeyValue OUTPUT, @pXMLKeyValue
		EXEC sp_xml_preparedocument @sDocHandleOperateTranTrip OUTPUT, @pXMLOperateTranTrip

		SELECT *
		INTO #sOperateTranDtl
		FROM OPENXML(@sDocHandleOperateTranDtl, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wOperateTranRID BIGINT,
				wSeqNo INT,
				wLastSectionNo INT,
				wCompNo INT,
				wCageCodeIn NVARCHAR(18),
				wCurDateTime DATETIME2,
				wDate DATETIME2,
				wShift NVARCHAR(1),
				wGunterID NVARCHAR(30),
				wPeriodCodeIn NVARCHAR(20),
				wGameSite VARCHAR(30),
				wGameSiteTax NUMERIC(18, 4),
				wAgentCodeIn NVARCHAR(18),
				wIntroducer NVARCHAR(18),
				wRollTranNo NVARCHAR(18),
				wMutiplyPercentage NUMERIC(18, 4),
				wCommType VARCHAR(5),
				wCommDay INT,
				wCommRate NUMERIC(18, 4),
				wTableName NVARCHAR(50),
				wPlayType NVARCHAR(50),
				wRemark NVARCHAR(1000),
				wExtRemark NVARCHAR(1000),
				wStatusPlace VARCHAR(5),
				wStatusOperate VARCHAR(5),
				wStatusSMS VARCHAR(5),
				wCapital NUMERIC(18, 4),
				wCapitalTemp NUMERIC(18, 4),
				wCapitalTempSMS NUMERIC(18, 4),
				wCapitalCurrCode NVARCHAR(5),
				wCapitalFxRate NUMERIC(18, 4),
				wCustAmount NUMERIC(18, 4),
				wCustCurrCode NVARCHAR(5),
				wCustFxRate NUMERIC(18, 4),
				wAmount NUMERIC(18, 4),
				wRolling NUMERIC(18, 4),--本場總轉碼
				wWinLoss NUMERIC(18, 4),--本場總上下數
				wLastSectionRolling  NUMERIC(18, 4),--最后一局當前局轉碼
				wLastSectionWinLoss	 NUMERIC(18, 4),--最后一局當前局上下數
				wLastSectionOnTableCapitalAmt  NUMERIC(18, 4),--最后一局出碼本金
				wUpdBy BIGINT,
				wUpdDt DATETIME2,
				wAgentCode_Display NVARCHAR(30),
				wAgentCName NVARCHAR(30),
				wIntroducerAgentCode_Display NVARCHAR(30),
				wUpdCName NVARCHAR(30),
				wUpdEName NVARCHAR(40),
				wCustomerRID BIGINT,
				wttlRolling NUMERIC(18, 4),
				wttlWinLose NUMERIC(18, 4),
				wttlCapital NUMERIC(18, 4),
				wRefNo NVARCHAR(20),
				wHRowID BIGINT,
				wCustCName NVARCHAR(30),
				wGameSiteName NVARCHAR(50),
				wIntroducerAgentCName NVARCHAR(30),
				wNewGameSite NVARCHAR(50),
				wStartBy BIGINT,
				wEndBy BIGINT,
				wSendAgentSMS VARCHAR(1),
				wSPIOURefNo NVARCHAR(15),
				wOpenBalance NUMERIC(18, 4),
				wOpenBalanceRemark NVARCHAR(500),
				wGunterLogin NVARCHAR(30),
				wGunterPassword NVARCHAR(30),
				wExternalAgentCodeName NVARCHAR(100),
				wFollowStaff NVARCHAR(100),
				wCapitalFxRateDiv NUMERIC(18, 4),
				wCustFxRateDiv NUMERIC(18, 4),
				wCapitalTempRemark NVARCHAR(100),
				wCustToCompFxRate NUMERIC(18, 4),
				wCustToCompFxRateDiv NUMERIC(18, 4),
				wCapitalToCompFxRate NUMERIC(18, 4),
				wCapitalToCompFxRateDiv NUMERIC(18, 4),
				wCompCommRate NUMERIC(18, 4),
				wOnTableCapitalAmt NUMERIC(18, 4),
				wCustBetRemark NVARCHAR(500),
				wOccupiedPercentage NUMERIC(18, 4),
				wCapitalTempSMSStr VARCHAR(100),
				wIsAdminMode VARCHAR(10),
				wIsMainIntroduce VARCHAR(1),
				wIsAllowSubmitRatio VARCHAR(1),
				wRefNoOutside NVARCHAR(20),
				wMultiplyOutside NUMERIC(18, 4),
				wCompGroup NVARCHAR(50),
				wIsBPlayCutOff VARCHAR(1), wAuthBy BIGINT,
			    wSettleCurrCode VARCHAR(3),
				wIntroduceRemark NVARCHAR(1000),
				wSectionNo INT, --現在界面上要可以看到以前的局數，所以需要傳這個值進來
				wCurSectionCapital NUMERIC(18, 4),
				wCurSectionRolling NUMERIC(18,4), --當前局的轉碼數 --2017-04-14 
				wCurSectionWinLoss NUMERIC(18,4), --當前局的上下數 --2017-04-14
				wCurSectionRemark NVARCHAR(1000), --當前局的備註 --2017-04-14
				wCurSectionOnTableCapitalAmt NUMERIC(18,4), --當前局的出碼本金 --2017-04-14
				wOpenAmountStr NVARCHAR(1000), --開工金額 R#31279 2017-05-08
				wCurSectionOrgCapital NUMERIC(18, 4), --當前局的本金(不算上下数) --2017-07-14 
				wCurSectionCompCapital NUMERIC(18, 4), --當前局的本金（有算上下數的）
                wSeatID INT                  --座位 OP#23439
				)

		SELECT *
		INTO #sOperateTranComp
		FROM OPENXML(@sDocHandleOperateTranComp, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wOperateTranRID BIGINT,
				wOperateTranDtlRID BIGINT,
				wSectionNo	INT,
				wOperateCompRID BIGINT,
				wRatio NUMERIC(18, 4),
				wCommRate NUMERIC(18, 4),
				wFromApp BIT,
				wAgentCodeInBid NVARCHAR(18),
				wLock CHAR(1),
				wUpdBy BIGINT,
				wUpdDt DATETIME2,
				wCName NVARCHAR(50)
				);

		SELECT *
		INTO #sOperateTranIOU
		FROM OPENXML(@sDocHandleOperateTranIOU, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wOperateTranDtlRID BIGINT,
				wIOURID BIGINT,
				wIOUType NVARCHAR(10),
				wIOURefNo NVARCHAR(15),
				wUpdBy BIGINT,
				wUpdDt DATETIME2
				)

        SELECT
			*
		INTO
			#sOperateTranCustHis
		FROM OPENXML (@sDocHandleOperateTranCustHis, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wOperateTranRID BIGINT, wOperateTranDate DATETIME2, wCapitalHKD NUMERIC(18,4), 
			wRollingHKD NUMERIC(18,4), wWinLossHKD NUMERIC(18,4), wUpdBy BIGINT, wUpdDt DATETIME2, wAddCapital VARCHAR(1)
		)

	    SELECT * 
		INTO #sKeyValue
		FROM OPENXML(@sDocHandleKeyValue, 'DataSet/Record', 1) WITH (
                wTableName   VARCHAR(30),
				wKey		 VARCHAR(50),
				wValueFirst  NVARCHAR(3000),
				wValueSecond NVARCHAR(100),
				wValueThird  NVARCHAR(100),
				wValueFourth NVARCHAR(100),
				wValueFifth NVARCHAR(100)
				)
        
		SELECT * 
		INTO #sOperateTranTrip
		FROM OPENXML(@sDocHandleOperateTranTrip, 'DataSet/Record', 1) WITH (
                wOperateRefNo VARCHAR(20),
				wStatus CHAR(1),
				wUpdBy BIGINT
				)


		-- CHECKING
		-- 檢查Status是否可以改
		DECLARE		
    	@sIsNewOperateTran					BIT = 0,
    	@sOperateTranRID					BIGINT,
       	@sOperateTranDtlRID					BIGINT,
		@sSectionNo							INT,--本局
        @sOperateTranDtlSeqNo				INT,
        @sOperateTranMultiplyPercentage		NUMERIC(18, 4),
        @sOperateTranRollTranNo 			varchar(14),
        --@sOperateTranUpdDt					DATETIME2,
        --@sOperateTranUpdBy					BIGINT,
        @sOperateCompCommRate				NUMERIC(18, 4),	
        @sOperateSite						NVARCHAR(50),
        @sOperateSiteTax					NUMERIC(18, 4),
        @sOperateTranRefNo 					varchar(15) = '',
        @sOperateTranSPIOURefNo 			varchar(15) = '',
        @sDtlStatusOperate					VARCHAR(5) = '',
        @sDtlStatusPlace					VARCHAR(5) = '',
        @sDtlIsAdminMode					VARCHAR(10) = 'N',
        @sDtlIsMainIntroduce				VARCHAR(1) = 'Y',
        @sOccupiedPercentage				NUMERIC(18, 4) = 0,
        @sOperateTranDtlCapitalTemp			NUMERIC(18, 4) = 0,
        @sRefNoOutside						NVARCHAR(20),
        @sMultiplyOutside					NUMERIC(18, 4),
--        @sIsMainCompInvolve					INT = 0,

        @sGameSiteExists					INT = 0,
        @sGameSiteActive					VARCHAR(1) = 'Y',
        @sGameSiteCode						INT,
        @sGameSiteSeqNo						INT,
        @sGameSiteTaxExists					INT = 0,

		@sCurrentDateTime					datetime2,
		@sCurrentAccountDate				datetime,
		@sCurrentAccountShift				varchar(1),
		@sUpdBy 							BIGINT,
        @sInputCapitalTemp					NUMERIC(18, 4),
		@sInputCapitalOrgTemp				NUMERIC(18, 4),
		@sTranCompNo						int,
        @sCompNoMain 						INT,
        @sIsCheckCredit						CHAR(1) = 'N',
		@sIsBPlayCutOff						VARCHAR(1)='N',

		@sOperateTranDtlCapitalXML			XML,
		@sOpAmount                          NUMERIC(18,4) = 0,
		@sCurCapital                        NUMERIC(18,4) = 0,
		@sLastCapital                       NUMERIC(18,4) = 0,
		@sCurSectionOnTableCapitalAmt       NUMERIC(18,4) = 0,
		@sOpenAmountStr						NVARCHAR(1000) ='', --開工金額 R#31279 2017-05-08
		@sOperateTranDtlCapitalRowID        BIGINT,
		@sStep                              INT,
		@sOrgCapital                        NUMERIC(18,4) = 0,

		@sOrgDtlStatusOperate               VARCHAR(5) = '', --最初的狀態，為了判斷是不是已經有新場
		@sIsOldSectioNo                     VARCHAR(1) = 'N', --用於判斷是否為已經結束的局數，如果是的話大部分的值是不能改的 --2017-01-14
		@sSettleCurrCode                    VARCHAR(3) = '', --結算貨幣，用于判斷營運單號的結尾
		@sCurSectionOrgCapital              NUMERIC(18,4) = 0, --當前局的本金（不算上下數） 2017-07-15
		@sCurSectionCompCapital             NUMERIC(18,4) = 0  --當前局的本金（這個比較特殊,從修改佔成開始算上一局eOperateTranDtlCapital的wCurCapital加修改佔成的加彩） 2017-07-15

		DECLARE @sIOUTran TABLE(
            wIOURID BIGINT, 
			wIOURefNo VARCHAR(15), 
			wIOUType VARCHAR(10), 
			wSPIOURID BIGINT, 
			wSPIOURefNo VARCHAR(50)
		)

		--DECLARE @sLookUp TABLE(
		--    wType VARCHAR(15),
		--	wCode VARCHAR(30),
		--	wTitle NVARCHAR(50),
		--	wActive CHAR(1),
		--	wUserLineGrp NVARCHAR(10)
		--)

		DECLARE @sCompany TABLE(
		    wCompNo INT,
			wHavePlaceStaff SMALLINT,
			wLocationCode NVARCHAR(5),
			wLocationGrp VARCHAR(15)
		)

		CREATE TABLE #sOrgOperateTranStaff (
			RowID				BIGINT,
			wOperateTranDtlRID	BIGINT,		
			wFollowBy			BIGINT,
			wType				VARCHAR(15),
			wStartDt			DATETIME2,
			wEndDt				DATETIME2,
			wStatus				CHAR,
			wUpdDt				DATETIME2,
			wAuthBy				BIGINT,
			wRemark				NVARCHAR(1000),			
			wFollowByCName		NVARCHAR (60)
		);

		--eIOUTran
		INSERT INTO @sIOUTran(wIOURID, wIOURefNo, wIOUType, wSPIOURID, wSPIOURefNo)
		SELECT k.wValueFirst, k.wValueSecond, wValueThird, wValueFourth, wValueFifth
		FROM #sKeyValue k
		WHERE k.wTableName = 'eIOUTran'

		--mLookUp
		--INSERT INTO @sLookUp(wType, wCode, wTitle, wActive, wUserLineGrp)
		--SELECT k.wValueFirst, k.wValueSecond, wValueThird, wValueFourth, wValueFifth
		--FROM #sKeyValue k
		--WHERE k.wTableName = 'mLookUp'

		--mCompany
		INSERT INTO @sCompany(wCompNo, wHavePlaceStaff, wLocationCode, wLocationGrp)
		SELECT k.wValueFirst, k.wValueSecond, k.wValueThird, k.wValueFourth
		FROM #sKeyValue k
		WHERE k.wTableName = 'mCompany'

		--compNoMain
		SELECT TOP 1 @sCompNoMain = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'compNoMain'

		--mSysTable
		SELECT TOP 1 @sIsCheckCredit = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'mSysTable' AND
		      k.wKey = 'IS_OPERATE_CHECK_CREDIT'

		--eCompShift
		SELECT TOP 1 @sCurrentAccountDate = k.wValueFirst, @sCurrentAccountShift = k.wValueSecond
		FROM #sKeyValue k
		WHERE k.wTableName = 'eCompShift'

		--eRollTranDtl
		SELECT TOP 1 @sOperateTranSPIOURefNo = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'eRollTranDtl'

		--mLookUp(2017.2.7用回RollsMary的mLookUp)
		SELECT TOP 1 @sGameSiteCode = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'mLookUp'


		SELECT @sOperateTranRollTranNo = MAX(wRollTranNo)
			,@sTranCompNo = MAX(wCompNo)
			,@sOperateCompCommRate = MAX(wCompCommRate)
		FROM #sOperateTranDtl;

		--IF (@sOperateCompCommRate = 0) BEGIN	--- Cancel this, if Rolling less than 10 萬, will set comprate to zero
		--	SELECT @sOperateCompCommRate = wValue FROM mSysTable sys WHERE wItemCode = 'OPERATE_COMPCOMMRATE';
		--END 
		SET @sCurrentDateTime = dbo.fnUTC8Now();
		--SELECT @sCurrentAccountDate = wDate
		--	,@sCurrentAccountShift = wShift
		--FROM eCompShift
		--WHERE wCompNo = @sTranCompNo
		--	AND wComplete = 0
		--SET @sCurrentAccountDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()));
		--SET @sCurrentAccountShift = 1;
		--SET @sCurrentAccountDate = @pCurrentAccountDate
		--SET @sCurrentAccountShift = @pCurrentAccountShift
		-------------------------------------------------------------------------------------------------------------------------------------
		--為了判斷是否有新場
		SELECT @sOrgDtlStatusOperate = wStatusOperate
		FROM #sOperateTranDtl

		--判斷是否修改的是已經結束的局
		IF ISNULL((SELECT TOP 1 RowID FROM #sOperateTranDtl),0) <> 0
		BEGIN
			SELECT TOP 1 @sOperateTranDtlRID = RowID
			FROM #sOperateTranDtl;
			IF ((SELECT TOP 1 wLastSectionNo FROM  #sOperateTranDtl) = (SELECT TOP 1 wLastSectionNo FROM dbo.eOperateTranDtl WHERE RowID = @sOperateTranDtlRID)) AND
			   (SELECT COUNT(1) FROM #sOperateTranDtl WHERE wSectionNo <> wLastSectionNo) > 0
			SET @sIsOldSectioNo = 'Y'
		END

		IF @sIsOldSectioNo <> 'Y'
		BEGIN
			-- If wStatusOperate = 2, save wUpdBy to wStartBy, if =5, save to wEndBy
			UPDATE #sOperateTranDtl
			SET wStartBy = CASE WHEN wStatusOperate = '2' THEN wUpdBy ELSE wStartBy END
				,wEndBy = CASE WHEN wStatusOperate = '6' THEN wUpdBy ELSE wEndBy END;

			-- END wStartBy, wEndBy
			-- IF THERE IS wStatusOperate Changes ---
			UPDATE tmp
			SET
				-- 已結算就唔轉PlaceStatus
				tmp.wStatusPlace = CASE WHEN tmp.wStatusOperate = '11' THEN 2 ELSE 1 END
			FROM eOperateTranDtl AS otd
			INNER JOIN #sOperateTranDtl AS tmp ON otd.RowID = tmp.RowID
			WHERE otd.wStatusOperate != tmp.wStatusOperate
				OR (
					otd.wStatusOperate = '5'
					AND tmp.wCurSectionCapital != ISNULL(tmp.wCapitalTemp + tmp.wCurSectionCapital, tmp.wCurSectionCapital)
					);

			-- END If THERE IS wStatusOperate Changes ---
			-- NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------
			/*
            SELECT 
            	@sIsMainCompInvolve = COUNT(*)
            FROM
            	#sOperateTranComp otc
            INNER JOIN
            	mOperateComp oc ON otc.wOperateCompRID = oc.RowID
            AND
            	oc.wMain = 1 AND otc.wRatio > 0
			*/
			UPDATE tmp
			SET wStatusPlace = '2'
				,wStatusOperate = (
					CASE wStatusOperate WHEN '3' THEN '1' -- 外場, 修改 => 設定中
						WHEN '4' THEN '9' -- 外場, 取消 => 已取消
						WHEN '6' THEN '10' -- 外場, 離場 => 已離場
						ELSE wStatusOperate END
					)
				,wCurSectionCapital = CASE WHEN wStatusOperate = '5' THEN wCurSectionCapital + wCapitalTemp ELSE wCurSectionCapital END
				,wCurSectionOrgCapital = CASE WHEN wStatusOperate = '5' THEN wCurSectionOrgCapital + wCapitalTemp ELSE wCurSectionOrgCapital END
				,wCurSectionCompCapital = CASE WHEN wStatusOperate = '5' THEN wCurSectionCompCapital + wCapitalTemp ELSE wCurSectionCompCapital END
				,wAmount = CASE WHEN wStatusOperate = '5' THEN (wCurSectionOrgCapital + wCapitalTemp) * wCapitalFxRate * wCustFxRate / wCapitalFxRateDiv / wCustFxRateDiv ELSE wAmount END --R#35269 2017-07-20 加彩的時候記得加wAmount
				,wCapitalTempSMSStr = CASE WHEN tmp.wCapitalTempSMSStr LIKE '%+%' THEN tmp.wCapitalTempSMSStr ELSE CAST(dbo.FormatNumber(tmp.wCurSectionCapital / 10000.0, DEFAULT, 0) AS VARCHAR(100)) END + CASE WHEN wStatusOperate = '5' THEN '+' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, DEFAULT, 0) AS NVARCHAR(30)) ELSE '' END
				,wCapitalTempSMS = CASE WHEN wStatusOperate = '5' THEN wCapitalTemp ELSE 0 END
				--,wRemark = CASE WHEN (wStatusOperate = '5' AND ISNULL(wCapitalTemp,0) > 0 ) THEN (CASE WHEN LEN(wRemark) > 0 THEN ISNULL(wRemark + CHAR(13), '') ELSE '' end) + N'加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + N'萬, ' ELSE wRemark END  -- + wCapitalTempRemark本金備註不加到備註裡面 2017-03-09 --已經去掉自動生成的系統備註 2017-04-05
				,@sOpAmount = CASE WHEN wStatusOperate = '5' THEN wCapitalTemp ELSE 0 END
			FROM #sOperateTranDtl tmp
			LEFT OUTER JOIN @sCompany AS c ON c.wHavePlaceStaff = 1
				AND tmp.wGameSite = c.wCompNo
				AND wIsMainIntroduce = 'Y'
			WHERE c.wCompNo IS NULL;-- OR @sIsMainCompInvolve = 0

			-- 加完彩清番個數佢
			UPDATE tmp
			SET wCapitalTemp = 0
			FROM #sOperateTranDtl AS tmp
			LEFT OUTER JOIN @sCompany AS c ON tmp.wGameSite = c.wCompNo
			WHERE c.wCompNo IS NULL;

			--如果狀態不是要求加彩的話，需要清空wCapitalTemp
			UPDATE tmp
			SET wCapitalTemp = 0
			FROM #sOperateTranDtl AS tmp
			WHERE tmp.wStatusOperate <> '5'
		END

        
		-- END NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------
		SELECT 
       		@sOperateSite = CASE WHEN ISNULL(wNewGameSite, '') = '' THEN wGameSiteName ELSE wNewGameSite END, 
			@sOperateTranMultiplyPercentage = wMutiplyPercentage,
			@sOperateTranDtlSeqNo = wSeqNo,
			@sOperateSiteTax = wGameSiteTax, 
			--@sOperateTranUpdBy = wUpdBy, 
			--@sOperateTranUpdDt = wUpdDt,
			@sOperateTranRID = wOperateTranRID,
			@sSectionNo = wLastSectionNo,
			@sDtlStatusOperate = wStatusOperate,
			@sDtlStatusPlace = wStatusPlace,
			@sDtlIsAdminMode = wIsAdminMode,
			@sDtlIsMainIntroduce = wIsMainIntroduce,
			@sOccupiedPercentage = wOccupiedPercentage,
			@sRefNoOutside = wRefNoOutside,
			@sMultiplyOutside = wMultiplyOutside,
			@sUpdBy = wUpdBy,
			@sIsBPlayCutOff=wIsBPlayCutOff,
			@sCurSectionOnTableCapitalAmt = wCurSectionOnTableCapitalAmt,
			@sOpenAmountStr=wOpenAmountStr,
			@sCurSectionOrgCapital = wCurSectionOrgCapital,
			@sCurSectionCompCapital = wCurSectionCompCapital
		FROM 
      		#sOperateTranDtl    

		-- INSERT INTO TABLE
		BEGIN TRAN tranOperateTranDtl
		--2017.02.07 mLookUp 要用回RollsMary的，RollsMary_Operate的mLookUp要刪掉的
		-- Check mLookup for GameSite & Tax --------------------------------------------------------------------------
		--IF ISNULL(@sOperateSite, '') != ''
		--BEGIN
		--    SELECT @sGameSiteExists = COUNT(*)
		--		,@sGameSiteActive = MAX(wActive)
		--	FROM dbo.mLookUp
		--	WHERE wType = 'OPERATESITE'
		--		AND wTitle = @sOperateSite
		--		AND wUserLineGrp = @pUserLineGrp;

		--	IF ISNULL(@sGameSiteExists, 0) = 0
		--	BEGIN
		--	    SELECT 
		--			@sGameSiteCode = RIGHT('00000'+ CONVERT(VARCHAR(5), MAX(CAST(wCode AS INT))+1), 5), 
		--			@sGameSiteSeqNo = MAX(wSeqNo) + 1 
  --              FROM dbo.mLookUp 
		--		WHERE wType = 'OPERATESITE' AND 
		--		      wUserLineGrp = @pUserLineGrp

  --      		INSERT INTO dbo.mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
	 --           VALUES ('OPERATESITE', @sGameSiteCode, @sGameSiteSeqNo, @sOperateSite, N'營運地點', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)
		--		PRINT CONCAT('New GameSiteCode:', @sGameSiteCode);

		--	    UPDATE #sOperateTranDtl
		--		SET wGameSite = @sGameSiteCode;
		--	END
		--	ELSE
		--	BEGIN
		--	    IF(@sGameSiteActive != 'Y')
		--		BEGIN
		--			UPDATE dbo.mLookUp
		--			SET wActive = 'Y'
		--			WHERE wType = 'OPERATESITE' AND
		--				  wTitle = @sOperateSite AND
		--				  wUserLineGrp = @pUserLineGrp
		--		END

		--	    SELECT @sGameSiteCode = wCode
		--		FROM dbo.mLookUp
		--		WHERE wType = 'OPERATESITE'
		--			AND wTitle = @sOperateSite
		--			AND wUserLineGrp = @pUserLineGrp;

		--		UPDATE #sOperateTranDtl
		--		SET wGameSite = @sGameSiteCode;
		--	END
		--END
		--ELSE
		--BEGIN
		--	SELECT @sOperateSite = wTitle
		--			,@sGameSiteCode = wCode
		--		FROM dbo.mLookUp AS lu
		--		INNER JOIN #sOperateTranDtl AS tmp ON lu.wType = 'OPERATESITE'
		--			AND lu.wCode = tmp.wGameSite
		--			AND lu.wUserLineGrp = @pUserLineGrp;
		--END

		--SELECT @sGameSiteTAXExists = COUNT(*) FROM mLookUp WHERE wType = 'OPERATESITETAX' AND wCode = @sGameSiteCode AND wUserLineGrp = @pUserLineGrp
  --      IF @sGameSiteTAXExists = 0 BEGIN
  --      	INSERT INTO dbo.mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
  --          VALUES ('OPERATESITETAX', @sGameSiteCode, ISNULL(@sGameSiteSeqNo, 1), @sOperateSiteTax, N'營運地點稅率', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)
  --      END
  --      ELSE BEGIN
  --      	UPDATE dbo.mLookUp
		--	SET wTitle = @sOperateSiteTax
		--	WHERE wType = 'OPERATESITETAX' AND
		--		  wCode = @sGameSiteCode AND
		--		  wUserLineGrp = @pUserLineGrp
  --      END
          --2017.02.07 mLookUp 要用回RollsMary的，RollsMary_Operate的mLookUp要刪掉的
		  UPDATE #sOperateTranDtl
		  SET wGameSite = @sGameSiteCode;
		-- END Check mLookup for GameSite & Tax ----------------------------------------------------------------------
		-- eOperateTran, suppose only 1 row data for each call -------------------------------------------------
		IF (
				SELECT COUNT(*)
				FROM #sOperateTranDtl
				WHERE wOperateTranRID = 0
				) > 0
		BEGIN
			DECLARE @sRtnOperateTranRefNo BIGINT,
			        @sLocationCode NVARCHAR(5),
					@sKeyValueXml XML
			--DECLARE @sUpdBy BIGINT;

			--SELECT @sUpdBy = wUpdBy
			--FROM #sOperateTranDtl;

			--這裡調用GetAutoGenRefNo，因為現在mSeqNo沒用了
			SET @sLocationCode = ISNULL((
				SELECT TOP 1 wLocationCode
				FROM @sCompany
				WHERE wLocationGrp = @sTranCompNo
				), '')

			SELECT @sKeyValueXml = 
					(SELECT 
					   k.wKey AS wItemCode,
					   k.wValueFirst AS wValue
					FROM
	            		#sKeyValue k
					WHERE k.wTableName = 'mSysTable' AND k.wKey = 'AUTOGEN_YTRAN_REFNOLEN'
					FOR XML RAW('Record'), ROOT('DataSet'))

		    EXEC spq.GetAutoGenRefNo -1, @sLocationCode, 'Y_TRAN', @sKeyValueXml, @sOperateTranRefNo OUTPUT;

			--EXEC spa.spaGetAutoGenRefNo - 1
			--	,@sTranCompNo
			--	,'Y_TRAN'
			--	,@sOperateTranRefNo OUTPUT;

			--EXEC spaGetRowID 10, 'eOperateTranRefNo', 1, @sRtnOperateTranRefNo OUTPUT
			--SELECT @sOperateTranRefNo = 'YTA' + 
			--	CASE WHEN LEN(@sRtnOperateTranRefNo) < 6
			--    THEN RIGHT('000000'+ CONVERT(VARCHAR, @sRtnOperateTranRefNo),6)
			--	 ELSE CAST(@sRtnOperateTranRefNo AS VARCHAR(50)) END

			-- 會計要求拎走 R / P 2017-07-12
			--IF (SELECT COUNT(*) FROM #sOperateTranDtl WHERE wOperateTranRID = 0 and wSettleCurrCode != 'HKD') > 0 BEGIN
			--	SELECT @sSettleCurrCode = wSettleCurrCode FROM #sOperateTranDtl WHERE wOperateTranRID = 0
			--	IF(@sSettleCurrCode = 'CNY')
			--	BEGIN
			--		SET @sOperateTranRefNo = @sOperateTranRefNo  + 'R'
			--	END
			--	ELSE IF(@sSettleCurrCode = 'PHP')
			--	BEGIN
			--		SET @sOperateTranRefNo = @sOperateTranRefNo  + 'P'
			--	END
			--END

			IF (SELECT COUNT(1) FROM dbo.eOperateTran WHERE wRefNo = @sOperateTranRefNo) > 1
			BEGIN
				SET @pMsg = CONCAT(N'營運單號',@sOperateTranRefNo,N'已經存在') --2017-04-19 正常情況下不會出現相同單號的情況，Sync出問題可能會有，所以需要check
				RAISERROR(@pMsg, 16,1);
			END

			INSERT INTO eOperateTran (
            	wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wIntroducer, 
                wAgentCodeIn, wStatus, wStatusSMS, wCompCommRate, wMutiplyPercentage, wCustCName,
	            wCapitalHKD, wRollingHKD, wWinLossHKD, 
                wUpdBy, wUpdDt, wCustomerRID, wRefNo, wStartDate, wEndDate, wLastSeqNo, wIsMainIntroduce, wIsAllowSubmitRatio,
                wOccupiedPercentage, wRefNoOutside, wMultiplyOutside, wCompGroup, wIsBPlayCutOff
                )
            SELECT
            	wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, wPeriodCodeIn, wIntroducer, 
                wAgentCodeIn, CASE WHEN wStatusOperate = '1' THEN '1' ELSE '2' END, 'O', @sOperateCompCommRate, wMutiplyPercentage, wCustCName,
                0,0,0,--wCapital, wRolling, wWinLoss, 
                wUpdBy, @sCurrentDateTime, wCustomerRID, @sOperateTranRefNo,
				wDate as wStartDate, null as wEndDate, 1 as wLastSeqNo, wIsMainIntroduce, wIsAllowSubmitRatio,
                wOccupiedPercentage, wRefNoOutside, wMultiplyOutside, wCompGroup, wIsBPlayCutOff
        	FROM
            	#sOperateTranDtl

			SET @sOperateTranRID = SCOPE_IDENTITY();
			

			UPDATE #sOperateTranDtl
			SET wOperateTranRID = @sOperateTranRID;

			SET @sIsNewOperateTran = 1;
		END

		SELECT TOP 1 @sOperateTranDtlRID = RowID
		FROM #sOperateTranDtl;

		IF ISNULL(@sOperateTranDtlRID, 0) = 0
		BEGIN -- 新增OperateTranDtl
			--SELECT @sOperateTranDtlSeqNo = MAX(wSeqNo)
			--FROM eOperateTranDtl
			--WHERE RowID = @sOperateTranDtlRID;

			--SET @sOperateTranDtlSeqNo = ISNULL(@sOperateTranDtlSeqNo, 0);
			--如果是已經有新場不可以修改的
			IF (@sOperateTranDtlSeqNo <= (SELECT TOP 1 wLastSeqNo FROM dbo.eOperateTran WHERE RowID = @sOperateTranRID) AND @sOperateTranDtlSeqNo <> 1)
			BEGIN
			    SET @pMsg = N'場數已經被更新，請檢查有沒重複提交，或有他人已經修改';
				RAISERROR(@pMsg, 16,1);
			END

			--UPDATE #sOperateTranDtl SET wSeqNo = @sOperateTranDtlSeqNo + 1
			INSERT INTO 
    	    	eOperateTranDtl (wOperateTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn, wIntroducer, wRollTranNo, wMutiplyPercentage, wCommType,wCommDay, wCommRate, wTableName, 
                wPlayType, wRemark,wExtRemark ,wStatusPlace, wStatusOperate, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,
                wCustBetRemark, wCapitalTempSMSStr,wSettleCurrCode,wLastSectionNo,wLastSectionRolling, wLastSectionWinLoss, wTotCapitalTempSMS, wIntroduceRemark, wOrgCapital,wSeatID)
        	SELECT 
        		wOperateTranRID, wSeqNo, wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn, wIntroducer, wRollTranNo, wMutiplyPercentage, wCommType, wCommDay,wCommRate, wTableName, 
                wPlayType, ISNULL(wCurSectionRemark, ''),isnull(wExtRemark,'') ,wStatusPlace, wStatusOperate, '0', wCurSectionCapital, wCapitalCurrCode, wCapitalFxRate, 
                wCustAmount, wCustCurrCode, wCustFxRate, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, @sCurrentDateTime, wSendAgentSMS, 
                wOpenBalance, wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, 
                wCustFxRateDiv, wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,
                wCustBetRemark, CAST(dbo.FormatNumber(wCurSectionCapital / 10000.0, default, 0) AS VARCHAR(100)),wSettleCurrCode, wLastSectionNo,
				ISNULL(wCurSectionRolling,0),ISNULL(wCurSectionWinLoss,0), ISNULL(wCurSectionCapital,0), wIntroduceRemark, wCurSectionOrgCapital,wSeatID
	        FROM 
    	    	#sOperateTranDtl

			SET @sOperateTranDtlRID = SCOPE_IDENTITY();


			-- [dbo].[eOperateTranDtlSection]
			INSERT INTO [dbo].[eOperateTranDtlSection]([wOperateTranRID]
						,[wOperateTranDtlRID]
						,[wSectionNo]
						,[wCurDateTime]
						,[wCapital]
						,[wRolling]
						,[wWinLoss]
						,[wAmount]
						,[wOpenBalance]
						,[wOnTableCapitalAmt]
						,[wMutiplyPercentage]
						,[wCapitalTempSMSStr]
						,[wGunterPassword]
						,[wUpdBy]
						,[wUpdDt]
						,[wRemark]
						,[wIntroduceRemark]
						,[wOpenAmountStr]
						,[wOrgCapital]
						,[wCompCapital])
			 SELECT  wOperateTranRID, 
					@sOperateTranDtlRID,
					wLastSectionNo,
					@sCurrentDateTime,
					wCapital, 
					wRolling, 
					wWinLoss,
					wAmount,
					wOpenBalance,
					@sCurSectionOnTableCapitalAmt,
					wMutiplyPercentage,
					wCapitalTempSMSStr,
					wGunterPassword,
					wUpdBy,
					@sCurrentDateTime, 
					wRemark,
					wIntroduceRemark,
					@sOpenAmountStr, --開工金額 R#31279 2017-05-08
					@sCurSectionOrgCapital,
					@sCurSectionCompCapital
				FROM [dbo].[eOperateTranDtl]  WHERE RowID = @sOperateTranDtlRID

			-- INSERT INTO OperateTranCustHis  ---------------------------------------------------------------------------------
			IF (@pIsOutside = 'N')
			BEGIN
				DELETE dbo.eOperateTranCustHis WHERE wOperateTranRID = @sOperateTranRID;
				INSERT INTO dbo.eOperateTranCustHis (
					wOperateTranRID,
					wOperateTranDate,
					wCapitalHKD,
					wRollingHKD,
					wWinLossHKD,
					wUpdBy,
					wUpdDt,
					wAddCapital
					)
				SELECT @sOperateTranRID,
					wOperateTranDate,
					wCapitalHKD,
					wRollingHKD,
					wWinLossHKD,
					@sUpdBy,
					@sCurrentDateTime,
					wAddCapital
				FROM #sOperateTranCustHis
			END
			--END INSERT INTO OperateTranCustHis  ---------------------------------------------------------------------------------

				/*
            -- 續場更新 IOU * 拖數 = SIOU Amount --------------------------------
            IF @sOperateTranDtlSeqNo > 1 BEGIN
            	DECLARE
                	@sIOUTotalAmount		NUMERIC(18, 4) = 0
                    
                SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM eOperateTran WHERE RowID = @sOperateTranRID    
                    
				SELECT
                	@sIOUTotalAmount = SUM(wAmount)
                FROM
                	eIOUTran iou WITH (NOLOCK)
                WHERE
                	iou.wSPIOURefNo = @sOperateTranSPIOURefNo
                AND
                	RIGHT(iou.wTranType, 1) = 'O'

				UPDATE
                	eSpecialIOUTran
                SET
                	wAmountHKD = @sIOUTotalAmount * @sOperateTranMultiplyPercentage,
                    wRemark = wRemark + '[系統修改, ' + CONVERT(VARCHAR(50), @sCurrentDateTime, 21) + '續場修改金額:' + CAST(@sIOUTotalAmount * @sOperateTranMultiplyPercentage AS VARCHAR(50)) + ']' + CHAR(13)
                WHERE
                	wRefNo = @sOperateTranSPIOURefNo
                AND
                	RIGHT(wTranType, 1) = 'O'
            END
            -- END 續場更新 IOU * 拖數 = SIOU Amount ----------------------------
*/
		END
		ELSE
		BEGIN -- 修改OperateTranDtl
			SELECT @sOperateTranRID = wOperateTranRID
			FROM #sOperateTranDtl;

			IF @sIsOldSectioNo <> 'Y'
			BEGIN 
				--如果是已經有新局不可以修改的
				IF (SELECT TOP 1 wLastSectionNo FROM  #sOperateTranDtl)  <> (SELECT TOP 1 wLastSectionNo FROM dbo.eOperateTranDtl WHERE RowID = @sOperateTranDtlRID)
				BEGIN
					SET @pMsg = N'局數已經被更新，請檢查有沒重複提交，或有他人已經修改';
					RAISERROR(@pMsg, 16,1);
				END

				--如果是已經有新場不可以修改的
				IF (@sOperateTranDtlSeqNo <> (SELECT TOP 1 wLastSeqNo FROM dbo.eOperateTran WHERE RowID = @sOperateTranRID)) AND (@sOrgDtlStatusOperate NOT IN ('10','11'))
				BEGIN
					SET @pMsg = N'場數已經被更新，請檢查有沒重複提交，或有他人已經修改';
					RAISERROR(@pMsg, 16,1);
				END

				-- !!!!! Seems useless, check later ----------------
				UPDATE ot
				SET wCustomerRID = otd.wCustomerRID
					,wAgentCodeIn = otd.wAgentCodeIn
					,wCapitalHKD = otd.wCurSectionCapital
					,wRollingHKD = otd.wRolling
					,wWinLossHKD = otd.wWinLoss
				FROM eOperateTran AS ot
				INNER JOIN #sOperateTranDtl AS otd ON ot.rowID = otd.wOperateTranRID
				WHERE ISNULL(ot.wCustomerRID,0) <> ISNULL(otd.wCustomerRID,0)
					OR ot.wAgentCodeIn <> otd.wAgentCodeIn
					OR ot.wCapitalHKD <> otd.wCurSectionCapital
					OR ot.wRollingHKD <> otd.wRolling
					OR ot.wWinLossHKD <> otd.wWinLoss

				-- END !!!!! Seems useless, check later ----------------
				UPDATE ot 
				SET 
            		wCustomerRID = tmp.wCustomerRID,
					wCustCName = tmp.wCustCName,
					wIsAllowSubmitRatio = tmp.wIsAllowSubmitRatio
				FROM
            		eOperateTran ot 
				INNER JOIN
            		#sOperateTranDtl tmp ON ot.RowID = tmp.wOperateTranRID
				WHERE
            		tmp.wSeqNo = 1
				AND
            		(ot.wCustomerRID = tmp.wCustomerRID OR ot.wCustCName = tmp.wCustCName)

				--如果是要求開場的修改,eOperateTranDtlCapital要判斷是否修改了本金，所以需要保留原來的本金值
				IF(@sDtlStatusOperate = '2')
				BEGIN
					SELECT @sOrgCapital = wCapital
					FROM dbo.eOperateTranDtl otd
					WHERE otd.RowID = @sOperateTranDtlRID
				END

				UPDATE
            		otd
				SET
        			wOperateTranRID = tmp.wOperateTranRID, 
					wSeqNo = tmp.wSeqNo, 
					wCompNo = tmp.wCompNo, 
					wCageCodeIn = tmp.wCageCodeIn, 
					wCurDateTime = tmp.wCurDateTime, 
					wDate = tmp.wDate, 
					wShift = tmp.wShift, 
					wGunterID = tmp.wGunterID,
					wPeriodCodeIn = tmp.wPeriodCodeIn, 
					wGameSite = tmp.wGameSite, 
					wGameSiteTax = tmp.wGameSiteTax, 
					wAgentCodeIn = tmp.wAgentCodeIn, 
					wIntroducer = tmp.wIntroducer, 
					wRollTranNo = tmp.wRollTranNo, 
					wMutiplyPercentage = tmp.wMutiplyPercentage, 
					wCommType = tmp.wCommType, 
					wCommDay = tmp.wCommDay,
					wCommRate = tmp.wCommRate, 
					wTableName = tmp.wTableName, 
					wPlayType = tmp.wPlayType, 
					wRemark = ISNULL(tmp.wCurSectionRemark,''), 
					wExtRemark = ISNULL(tmp.wExtRemark,''), 
					wStatusPlace = tmp.wStatusPlace, 
					-- 如果由設定中去要求取消, 就直接轉做取消, 唔洗確認
					wStatusOperate = CASE WHEN otd.wStatusOperate = '1' AND tmp.wStatusOperate = '4' THEN '9' ELSE tmp.wStatusOperate END, 
					wStatusSMS = tmp.wStatusSMS, 
					wCapital = tmp.wCurSectionCapital, 
					wCapitalTemp = tmp.wCapitalTemp,
					wCapitalTempSMS = tmp.wCapitalTempSMS,
					wCapitalCurrCode = tmp.wCapitalCurrCode, 
					wCapitalFxRate = tmp.wCapitalFxRate, 
					wCustAmount = tmp.wCustAmount, 
					wCustCurrCode = tmp.wCustCurrCode, 
					wCustFxRate = tmp.wCustFxRate, 
					wAmount = tmp.wAmount, --R#35269 營運只有最新一局才可以修改,eOperateTranDtl中的wAmount跟eOperateTranDtlSection裡面最后一局的值一樣
				   -- wRolling = tmp.wRolling, 某場局數SUM，所以不能再改
				   -- wWinLoss = tmp.wWinLoss, 
					wLastSectionRolling = ISNULL(tmp.wCurSectionRolling,0),
					wLastSectionWinLoss = ISNULL(tmp.wCurSectionWinLoss,0),
					wUpdBy = @sUpdBy, 
					wUpdDt = @sCurrentDateTime,
					wStartBy = tmp.wStartBy,
					wEndBy = tmp.wEndBy,
					wSendAgentSMS = tmp.wSendAgentSMS,
					wOpenBalance = tmp.wOpenBalance,
					wOpenBalanceRemark = tmp.wOpenBalanceRemark,
					wGunterLogin = tmp.wGunterLogin, 
					wGunterPassword = tmp.wGunterPassword, 
					wExternalAgentCodeName = tmp.wExternalAgentCodeName, 
					wFollowStaff = tmp.wFollowStaff, 
					wCapitalFxRateDiv = tmp.wCapitalFxRateDiv, 
					wCustFxRateDiv = tmp.wCustFxRateDiv,
					wCapitalTempRemark = tmp.wCapitalTempRemark,
					wCustToCompFxRate = tmp.wCustToCompFxRate, 
					wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
					wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
					wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
					wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
					wCustBetRemark = tmp.wCustBetRemark,
					wAuthBy = tmp.wAuthBy,
					wCapitalTempSMSStr = 
                		CASE WHEN tmp.wCapitalTempSMSStr LIKE '%+%' THEN tmp.wCapitalTempSMSStr ELSE CAST(dbo.FormatNumber(tmp.wCurSectionCapital / 10000.0, default, 0) AS VARCHAR(100)) END +
                		CASE WHEN @sOperateTranDtlCapitalTemp > 0 THEN '+' + CAST(dbo.FormatNumber(@sOperateTranDtlCapitalTemp / 10000.0, default, 0) AS VARCHAR(100)) ELSE '' END,
					wSettleCurrCode = tmp.wSettleCurrCode,
					wTotCapitalTempSMS = otd.wTotCapitalTempSMS + CASE WHEN ISNULL(tmp.wCapitalTempSMS,0) <> 0 THEN tmp.wCapitalTempSMS ELSE 0 END,
					wIntroduceRemark = tmp.wIntroduceRemark,
					wOrgCapital = tmp.wCurSectionOrgCapital,
					wSeatID = tmp.wSeatID
				FROM 
            		dbo.eOperateTranDtl otd
				INNER JOIN
    	    		#sOperateTranDtl tmp ON otd.RowID = tmp.RowID


				-- [dbo].[eOperateTranDtlSection]	
				UPDATE otds
				set wCapital = otd.wCapital,
					--wRolling = otd.wRolling,
				--	wWinLoss = otd.wWinLoss,
					wAmount = tmp.wAmount, --R#35269 因為admin模式下可能修改wAmount,這個時候其他場的wAmount會為wOrgCapital * tmp.wCapitalFxRate / tmp.wCapitalFxRateDiv,這個是舊版的邏輯
					--wOpenBalance = otd.wOpenBalance,
				--	wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
					wMutiplyPercentage = otd.wMutiplyPercentage,
					wCapitalTempSMSStr = otd.wCapitalTempSMSStr,
					wOnTableCapitalAmt = tmp.wCurSectionOnTableCapitalAmt,
					wGunterPassword = tmp.wGunterPassword,
					wRemark = otd.wRemark,
					wUpdBy = @sUpdBy,
					wUpdDt = @sCurrentDateTime,
					otds.wIntroduceRemark = otd.wIntroduceRemark,
					otds.wOpenAmountStr = @sOpenAmountStr, --開工金額 R#31279 2017-05-08
					otds.wOrgCapital = tmp.wCurSectionOrgCapital, --用當前局的本金（不算上下數）2017-07-15
					otds.wCompCapital = tmp.wCurSectionCompCapital
				FROM eOperateTranDtlSection	 AS otds INNER JOIN 
					dbo.eOperateTranDtl otd on otds.wOperateTranDtlRID = otd.RowID AND otds.wSectionNo = otd.wLastSectionNo  INNER JOIN 
					#sOperateTranDtl tmp ON otd.RowID = tmp.RowID ;
			END

		-- UPDATE OperateTranCustHis  ---------------------------------------------------------------------------------
			IF (@pIsOutside = 'N')
			BEGIN 
				DELETE eOperateTranCustHis 
				WHERE wOperateTranRID = @sOperateTranRID

				INSERT INTO dbo.eOperateTranCustHis
				(
				    wOperateTranRID,
				    wOperateTranDate,
				    wCapitalHKD,
				    wRollingHKD,
				    wWinLossHKD,
				    wUpdBy,
				    wUpdDt,
					wAddCapital
				)
				SELECT 
				    @sOperateTranRID,
				    wOperateTranDate,
				    wCapitalHKD,
				    wRollingHKD,
				    wWinLossHKD,
				    @sUpdBy,
				    @sCurrentDateTime,
					wAddCapital
				FROM 
				#sOperateTranCustHis
				WHERE RowID = 0
				/*
				UPDATE e
				SET e.wOperateTranRID = @sOperateTranRID,
					e.wOperateTranDate = eTemp.wOperateTranDate,
					e.wCapitalHKD = eTemp.wCapitalHKD,
				    e.wRollingHKD = eTemp.wRollingHKD,
				    e.wWinLossHKD = eTemp.wWinLossHKD,
					e.wUpdBy = @sOperateTranUpdBy,
					wUpdDt = GetDate()
				from eOperateTranCustHis e
				LEFT JOIN #sOperateTranCustHis AS eTemp on e.RowID = eTemp.RowID
				WHERE eTemp.RowId <> 0
				*/
			END
		-- END UPDATE OperateTranCustHis  ---------------------------------------------------------------------------------
		END

		
		SELECT @pRefNo = wRefNo
		FROM dbo.eOperateTran ot
		WHERE ot.RowID = @sOperateTranRID

		--2020-06-18 OP#38809, 保存關聯單號
		IF EXISTS(SELECT 1 FROM #sOperateTranTrip) BEGIN 
			DECLARE @pBaseJson NVARCHAR(MAX),
                    @pJson NVARCHAR(MAX);
			SET @pBaseJson = (SELECT TestMode = 0,NonceToken = '',LastUpdDT = @sCurrentDateTime FOR JSON PATH)
			SET @pJson = (SELECT TOP 1 @pRefNo AS wRefNo, wOperateRefNo, wStatus, wUpdBy FROM #sOperateTranTrip FOR JSON PATH)
			EXEC [spa].[SetProcessOperateTranTrip] @pBaseJson,@pJson,@pCompNo,'N',@pRtnCode OUTPUT, @pMsg OUTPUT
			IF @pRtnCode <> 0 BEGIN
			   RAISERROR(@pMsg, 16,1);
			END
		END
		 

	-- END eOperateTran, suppose only 1 row data for each call ---------------------------------------------
		IF @sIsOldSectioNo <> 'Y'
		BEGIN
			-- ADMIN Mode -----------------------------------------------------------------------------------------------
			UPDATE
				otd
			SET
				wCapitalCurrCode = tmp.wCapitalCurrCode,
				wCapitalFxRate = tmp.wCapitalFxRate,
				wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
				wCapitalToCompFxRate = tmp.wCapitalToCompFxRate, 
				wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
        		wCustCurrCode = tmp.wCustCurrCode,
				wCustFxRate = tmp.wCustFxRate,
				wCustFxRateDiv = tmp.wCustFxRateDiv,
				wCustToCompFxRate = tmp.wCustToCompFxRate, 
				wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
				wAmount = otd.wOrgCapital * tmp.wCapitalFxRate / tmp.wCapitalFxRateDiv,
				wCommType = tmp.wCommType,
				wCommDay = tmp.wCommDay,
				wCommRate = tmp.wCommRate,
				wMutiplyPercentage = tmp.wMutiplyPercentage,
				wIntroducer = tmp.wIntroducer
			FROM
          		eOperateTranDtl otd
			INNER JOIN
           		#sOperateTranDtl tmp ON otd.wOperateTranRID = tmp.wOperateTranRID
			WHERE
           		tmp.wIsAdminMode = 'Y'
			AND
        		otd.RowID != tmp.RowID


			UPDATE otds 
			SET wAmount = otds.wOrgCapital * tmp.wCapitalFxRate / tmp.wCapitalFxRateDiv,
					wMutiplyPercentage = tmp.wMutiplyPercentage
				FROM eOperateTranDtlSection otds INNER JOIN
					eOperateTranDtl otd ON otds.wOperateTranDtlRID = otd.RowID
				INNER JOIN
           			#sOperateTranDtl tmp ON otd.wOperateTranRID = tmp.wOperateTranRID
				WHERE
           			tmp.wIsAdminMode = 'Y'
				AND
        			otd.RowID != tmp.RowID	;



			----CompCredit1 Update on 2014-11-19 @rollex line 483
			-- 直接用最後狀態
			SELECT @sDtlStatusOperate = otd.wStatusOperate
			FROM eOperateTranDtl otd
			INNER JOIN #sOperateTranDtl tmp ON otd.RowID = tmp.RowID

			----END  CompCredit1 Update On 2014-11-19 @rollex line 487
			UPDATE
				otd
			SET
        		wStatusOperate = CASE tmp.wStatusOperate 
            						WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
									WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
									--WHEN '6' THEN '10'		-- 外場, 離場 => 已離場		--Task #36154  check admin模式問題 & 修改 20170807 	
									ELSE tmp.wStatusOperate END,
				wStatusPlace = '2'
			FROM
          		eOperateTranDtl otd
			INNER JOIN
           		#sOperateTranDtl tmp ON otd.RowID = tmp.RowID
			WHERE
           		tmp.wIsAdminMode = 'Y' AND 
				tmp.wStatusOperate IN ('3','4')			--Task #36154  check admin模式問題 & 修改 20170807 				

			-- END ADMIN Mode -------------------------------------------------------------------------------------------
			----CompCredit2 Update on 2014-11-19 @rollex line 508
			Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCurCount int = 0, @wBal NUMERIC(18, 4)

																																																																																										----營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
		-- 取消 eOperateCompCredit ---------------------
		--IF (@sOperateTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') 
  --      	AND ISNULL(@pIsOutside, 'N') != 'Y'
  --          AND (@sDtlStatusOperate = 9)
		--BEGIN
		--	SELECT IDENTITY(INT) AS ID
		--		,Upddt.*
		--		,CAST(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) AS NUMERIC(18, 0)) AS wCapitalHKD
		--		,Dtl.wCurDateTime
		--		,Dtl.wDate
		--		,Dtl.wPeriodCodeIn
		--		,Dtl.wRefNo
		--	INTO #UpdeOperateCompCreditC
		--	FROM #sOperateTranComp AS Upddt
		--		,#sOperateTranDtl AS Dtl

		--	--SET @sCompNoMain = dbo.fnGetMainCompNo(NULL, 'mac01');
		--	SET @sRecCount = (
		--			SELECT COUNT(*)
		--			FROM #sOperateTranComp
		--			)

		--	--這裡有點特殊,直接改成GetRowID
		--	--Get New row ID
		--	--EXEC spa.GetRowID @sCompNoMain
		--	--	,'eOperateCompCredit'
		--	--	,@pReturnRID = @sRID OUTPUT;

		--	--SET @sStartRID = @sRID - (@sRecCount - 1)

		--	--SELECT @sStartRID
		--	--WHILE (@sCurCount <= @sRecCount) 這裡把等於號去掉，因為 @sCurCount是從0開始的，並且判斷ID = @sCurCount + 1
		--	WHILE (@sCurCount < @sRecCount)
		--	BEGIN
		--		SET @wBal = 0

		--		UPDATE Credit
		--		SET @wBal = ISNULL(wCreditBalHKD, 0)
		--			,wStatus = 'C'
		--		FROM eOperateCompCredit AS Credit
		--		LEFT JOIN #UpdeOperateCompCreditC AS Upddt ON Credit.wOperateCompRID = Upddt.wOperateCompRID
		--		WHERE Upddt.ID = @sCurCount + 1
		--			AND Credit.wStatus = 'O'
				
		--		--每次都要獲取一個Id再插入
		--		EXEC spa.GetRowID @sCompNoMain
		--		,'eOperateCompCredit'
		--		,@pReturnRID = @sRID OUTPUT;

		--		INSERT INTO eOperateCompCredit (
		--			RowID
		--			,wOperateCompRID
		--			,wPeriodCodeIn
		--			,wDate
		--			,wCurDateTime
		--			,wCredit
		--			,wCreditBal
		--			,wStatus
		--			,wCurrCode
		--			,wFxRate
		--			,wCreditHKD
		--			,wCreditBalHKD
		--			,wUpdBy
		--			,wUpdDt
		--			,wRemark
		--			)
		--		SELECT @sRID AS RowID
		--			,wOperateCompRID
		--			,wPeriodCodeIn
		--			,wDate
		--			,wCurDateTime
		--			,wCapitalHKD * wRatio / 100 * 3 AS wCredit
		--			,(wCapitalHKD * wRatio / 100 * 3) + @wBal AS wCreditBal
		--			,'O' AS wStatus
		--			,'HKD' AS wCurrCode
		--			,1 AS wFxRate
		--			,wCapitalHKD * wRatio / 100 * 3 AS wCreditHKD
		--			,(wCapitalHKD * wRatio / 100 * 3) + @wBal AS wCreditBalHKD
		--			,wUpdBy
		--			,wUpdDt
		--			,'單號:' + wRefNo + '- 刪除單' AS wRemark
		--		FROM #UpdeOperateCompCreditC
		--		WHERE ID = @sCurCount + 1

		--		SET @sCurCount = @sCurCount + 1
		--	END

		--	IF object_id('tempdb..#UpdeOperateCompCreditC') IS NOT NULL
		--		DROP TABLE #UpdeOperateCompCreditC
		--END

		----End CompCredit2 Update on 2014-11-19 @rollex line 570
		-- eOperateTranComp, Rollex System AND (Admin Mode OR 首場) -------------------------------------------------
		--IF (@sOperateTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') AND ISNULL(@pIsOutside, 'N') != 'Y' BEGIN
		--Check wStatusOperate = 1 or ( wStatusOperate = 2 and ROWID = 0 )
		--  OP#4531 每場有可以轉變佔成比例 remove @sOperateTranDtlSeqNo <= 1 AND  Update on 2016-10-21  
																																																																																																																																																																																																									IF (@sDtlIsAdminMode = 'Y' OR (@sDtlStatusOperate <= 2)) AND ISNULL(@pIsOutside, 'N') != 'Y' BEGIN
			--DELETE eOperateTranComp	WHERE wOperateTranRID = @sOperateTranRID;
			/*INSERT INTO eOperateTranComp (
				wOperateTranRID
				,wOperateCompRID
				,wRatio
				,wCommRate
				,wFromApp
				,wAgentCodeInBid
				,wUpdBy
				,wUpdDt
				)
			SELECT @sOperateTranRID
				,tmp.wOperateCompRID
				,tmp.wRatio
				,tmp.wCommRate
				,tmp.wFromApp
				,tmp.wAgentCodeInBid
				,tmp.wUpdBy
				,tmp.wUpdDt
			FROM #sOperateTranComp AS tmp;*/
			----CompCredit3 Update on 2014-11-19 @rollex line 590
			--Keep Original data
			SELECT *
			INTO #OrgOperateTranComp
			FROM eOperateTranComp
			WHERE wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sSectionNo;
			--改為wOperateTranDtlRID, WHERE wOperateTranRID = @sOperateTranRID

			--Compare data and mark row status
			SELECT dt1.RowID
				,dt2.wOperateTranRID
				,dt2.wOperateTranDtlRID
				,ISNULL(dt2.wOperateCompRID, dt1.wOperateCompRID) AS wOperateCompRID
				,dt2.wRatio
				,dt1.wRatio AS wOrgRatio
				,ISNULL(dt2.wUpdBy, dt1.wUpdBy) AS wUpdBy
				,ISNULL(dt2.wUpdDt, dt1.wUpdDt) AS wUpdDt
				,dt2.wCommRate
				,dt2.wFromApp
				,dt2.wLock
				,dt2.wAgentCodeInBid
				,CASE WHEN dt2.RowID IS NULL THEN 'DELETE' WHEN dt1.RowID IS NULL THEN 'INSERT' WHEN dt1.wRatio != dt2.wRatio THEN 'MODIFYR' WHEN dt1.wOperateTranRID != dt2.wOperateTranRID
						OR dt1.wOperateCompRID != dt2.wOperateCompRID
						OR dt1.wRatio != dt2.wRatio
						OR dt1.wCommRate != dt2.wCommRate
						OR dt1.wFromApp != dt2.wFromApp
						OR dt1.wLock != dt2.wLock 
						OR dt1.wAgentCodeInBid != dt2.wAgentCodeInBid THEN 'MODIFY' ELSE '' END AS wRowStatus,
				ISNULL(dt2.wSectionNo,dt1.wSectionNo) AS wSectionNo
			INTO #UpdOperateTranComp
			FROM #OrgOperateTranComp AS dt1
			FULL OUTER JOIN #sOperateTranComp AS dt2 ON dt1.wOperateTranDtlRID = @sOperateTranDtlRID
				AND dt1.wOperateCompRID = dt2.wOperateCompRID AND dt1.wFromApp = dt2.wFromApp
				AND dt1.wLock = dt2.wLock AND dt1.wSectionNo = dt2.wSectionNo;

				--以下Only For print
		    PRINT('@sOperateTranDtlRID')
			select '#UpdOperateTranComp', *  from #UpdOperateTranComp
			select '#OrgOperateTranComp',*  from #OrgOperateTranComp
			select '#sOperateTranComp',* from #sOperateTranComp
		    PRINT(@sOperateTranDtlRID);
			--- end Only For Print

			-- Delete Data
			DELETE Orgdt
			FROM eOperateTranComp AS Orgdt
			INNER JOIN #UpdOperateTranComp AS Upddt ON Orgdt.RowID = Upddt.RowID
			WHERE Upddt.wRowStatus = 'DELETE'

			-- Update Data
			UPDATE Orgdt
			SET wRatio = Upddt.wRatio
				,wCommRate = Upddt.wCommRate
				,wFromApp = Upddt.wFromApp
				,wLock = Upddt.wLock
				,wAgentCodeInBid = Upddt.wAgentCodeInBid
				,wUpdBy = Upddt.wUpdBy
				,wUpdDt = Upddt.wUpdDt
			FROM eOperateTranComp AS Orgdt
			INNER JOIN #UpdOperateTranComp AS Upddt ON Orgdt.RowID = Upddt.RowID
			WHERE Upddt.wRowStatus IN ('MODIFYR', 'MODIFY')
			

			-- Insert Data
			INSERT INTO 
				eOperateTranComp(wOperateTranRID,wOperateTranDtlRID,wSectionNo, wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,wFromApp, wLock,wAgentCodeInBid)
			SELECT 
				@sOperateTranRID,@sOperateTranDtlRID, wSectionNo, wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,wFromApp, wLock,wAgentCodeInBid
			FROM 
				#UpdOperateTranComp WHERE wRowStatus = 'INSERT'

			----------------------------------------------------------------------------------------------------
			--營運管理在開單 / 結算時不用 新增/更新 "eOperateCompCredit" update on 2016-10-27
			---- Update eOperateCompCredit
			---- Add Modify record for add back record
			--INSERT INTO #UpdOperateTranComp (
			--	wOperateTranRID
			--	,wOperateTranDtlRID
			--	,wOperateCompRID
			--	,wRatio
			--	,wOrgRatio
			--	,wUpdBy
			--	,wUpdDt
			--	,wCommRate
			--	,wFromApp
			--	,wAgentCodeInBid
			--	,wRowStatus
			--	)
			--SELECT wOperateTranRID
			--	,wOperateTranDtlRID
			--	,wOperateCompRID
			--	,wRatio
			--	,wOrgRatio
			--	,wUpdBy
			--	,wUpdDt
			--	,wCommRate
			--	,wFromApp
			--	,wAgentCodeInBid
			--	,'INSERTM' AS wRowStatus
			--FROM #UpdOperateTranComp
			--WHERE wRowStatus IN ('MODIFYR', 'MODIFY')

			--SELECT IDENTITY(INT) AS ID
			--	,Upddt.*
			--	,CAST(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) AS NUMERIC(18, 0)) AS wCapitalHKD
			--	,Dtl.wCurDateTime
			--	,Dtl.wDate
			--	,Dtl.wPeriodCodeIn
			--	,Dtl.wRefNo
			--INTO #UpdeOperateCompCredit
			--FROM #UpdOperateTranComp AS Upddt
			--	,#sOperateTranDtl AS Dtl
			--WHERE Upddt.wRowStatus != ''

			----SET @sCompNoMain = dbo.fnGetMainCompNo(NULL, 'mac01');
			--SET @sRecCount = (
			--		SELECT COUNT(*)
			--		FROM #UpdeOperateCompCredit
			--		)

			----Get New row ID
			----EXEC spa.GetRowID @sCompNoMain
			----	,'eOperateCompCredit'
			----	,@pReturnRID = @sRID OUTPUT;

			----SET @sStartRID = @sRID - (@sRecCount - 1)

			----select @sStartRID
			----WHILE (@sCurCount <= @sRecCount) 這裡把等於號去掉，因為 @sCurCount是從0開始的，並且判斷ID = @sCurCount + 1
			--WHILE (@sCurCount < @sRecCount)
			--BEGIN
			--	SET @wBal = 0

			--	UPDATE Credit
			--	SET @wBal = ISNULL(wCreditBalHKD, 0)
			--		,wStatus = 'C'
			--	FROM eOperateCompCredit AS Credit
			--	LEFT JOIN #UpdeOperateCompCredit AS Upddt ON Credit.wOperateCompRID = Upddt.wOperateCompRID
			--	WHERE Upddt.ID = @sCurCount + 1
			--		AND Credit.wStatus = 'O'

			--	--Get New row ID
			--	EXEC spa.GetRowID @sCompNoMain
			--	,'eOperateCompCredit'
			--	,@pReturnRID = @sRID OUTPUT;

			--	INSERT INTO eOperateCompCredit (
			--		RowID,
			--		wOperateCompRID,
			--		wPeriodCodeIn,
			--		wDate,
			--		wCurDateTime,
			--		wCredit,
			--		wCreditBal,
			--		wStatus,
			--		wCurrCode,
			--		wFxRate,
			--		wCreditHKD,
			--		wCreditBalHKD,
			--		wUpdBy,
			--		wUpdDt,
			--		wRemark
			--		)
			--	SELECT @sRID AS RowID,
			--		wOperateCompRID,
			--		wPeriodCodeIn,
			--		wDate,
			--		wCurDateTime,
			--		wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3 AS wCredit,
			--		(wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3) + @wBal AS wCreditBal,
			--		'O' AS wStatus,
			--		'HKD' AS wCurrCode,
			--		1 AS wFxRate,
			--		wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3 AS wCreditHKD,
			--		(wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3) + @wBal AS wCreditBalHKD,
			--		wUpdBy,
			--		wUpdDt,
			--		CASE WHEN wRowStatus = 'INSERT' THEN N'單號:' + @sOperateTranRefNo + N'- 新增' WHEN wRowStatus = 'MODIFYR' THEN N'單號:' + wRefNo + N'- 修改' WHEN wRowStatus = 'DELETE' THEN N'單號:' + wRefNo + N'- 刪除' ELSE N'單號:' + wRefNo + N'- 修改' END AS wRemark
			--	FROM #UpdeOperateCompCredit
			--	WHERE ID = @sCurCount + 1

			--	SET @sCurCount = @sCurCount + 1
			--END

			-----------------------------------------------------------------------------------------------------
			--Delete Temp Table
			IF object_id('tempdb..#UpdOperateTranComp') IS NOT NULL
				DROP TABLE #UpdOperateTranComp

			IF OBJECT_ID('tempdb..#OrgOperateTranComp') IS NOT NULL
				DROP TABLE #OrgOperateTranComp

			--IF object_id('tempdb..#UpdeOperateCompCredit') IS NOT NULL
			--	DROP TABLE #UpdeOperateCompCredit
					----CompCredit3 Update on 2014-11-19 @rollex line 729
		END

																			-- END eOperateTranComp & Admin Mode -----------------------------------------------------------------
		-- UPDATE HEADER --------------------------------------------------------------------------------------------
		--SELECT TOP 1 @sOperateTranSPIOURefNo = iou.wSPIOURefNo
		--FROM eRollTranDtl rtd WITH (NOLOCK)
		--INNER JOIN #sOperateTranDtl tmp
		--	ON rtd.wTranNo = tmp.wRollTranNo
		--INNER JOIN eIOUTran iou WITH (NOLOCK)
		--	ON rtd.wIOURefNo = iou.wRefNo
		--WHERE rtd.wSetType = 'KEY'
		--	AND RIGHT(iou.wTranType, 1) = 'O'
		--	AND ISNULL(iou.wSPIOURefNo, '') != ''
		--IF ISNULL(@sOperateTranSPIOURefNo, '') = ''
		--BEGIN
		--	SELECT @sOperateTranSPIOURefNo = wSPIOURefNo
		--	FROM #sOperateTranDtl;
		--END

		--SET @sOperateTranSPIOURefNo = @pOperateTranSPIOURefNo
			IF ISNULL(@sOperateTranSPIOURefNo, '') = '' BEGIN
				SELECT @sOperateTranSPIOURefNo = wSPIOURefNo FROM #sOperateTranDtl;
			END

			--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21 ，加上每局可以佔成比例不一樣
			SELECT @sOccupiedPercentage = SUM(wRatio)
			FROM eOperateTranComp
			WHERE wOperateTranDtlRID = @sOperateTranDtlRID AND wSectionNo = @sSectionNo;
			--WHERE wOperateTranRID = @sOperateTranRID;

			WITH cteOperateTranSeqNo
			AS (
				SELECT wOperateTranRID
					,wLastSeqNo = COUNT(wSeqNo)
				FROM eOperateTranDtl
				WHERE wStatusOperate <> '9'
					AND wOperateTranRID = @sOperateTranRID
				GROUP BY wOperateTranRID
				)
				,cteUpdateHeader
			AS (
				SELECT otd.wOperateTranRID,
					ls.wLastSeqNo,
					-- 最後一場的本金
					wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
					-- 第一場的來貨人
					wIntroducer = MAX(CASE WHEN wSeqNo = 1 THEN wIntroducer ELSE '0' END),
					wMutiplyPercentage = MAX(CASE WHEN wSeqNo = 1 THEN wMutiplyPercentage ELSE '0' END),
					wLastStatusOperate = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusOperate ELSE '' END),
					wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
				FROM eOperateTranDtl AS otd
				LEFT OUTER JOIN cteOperateTranSeqNo AS ls ON otd.wOperateTranRID = ls.wOperateTranRID
				WHERE otd.wOperateTranRID = @sOperateTranRID
					AND otd.wStatusOperate NOT IN ('9')
				GROUP BY otd.wOperateTranRID
					,ls.wLastSeqNo
				)
			UPDATE
				ot
			SET
				wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
				wRollingHKD = ISNULL(otd.wRollingHKD, 0),
				wWinLossHKD = ISNULL(otd.wWinLossHKD, 0),
				wIntroducer = otd.wIntroducer,
				--wRefNo = ISNULL(@sOperateTranRefNo, ''),
				wSPIOURefNo = ISNULL(@sOperateTranSPIOURefNo, ''),
				wMutiplyPercentage = ISNULL(otd.wMutiplyPercentage, 0), --營運狀態:1:設定中,2:要求開場,3:要求修改,4:要求取消,5:要求加彩,6:要求離場,7:要求修改佔成, 8:已發離場訊息,9:已取消,10:已離場,11:已結算
				wStatus = CASE 
            				WHEN wLastStatusOperate IS NULL THEN '1' -- Case: 第一場就取消
							WHEN wLastStatusOperate = '1' OR (wLastStatusOperate ='6' AND wLastStatusPlace='2') OR wLastStatusOperate = '9' THEN '1' 
							WHEN wLastStatusOperate BETWEEN 2 AND 5 OR (wLastStatusOperate = '7') OR (wLastStatusOperate ='6' AND wLastStatusPlace='1') THEN '2'
							WHEN wLastStatusOperate = '10' THEN '3'
							WHEN wLastStatusOperate = '11' THEN '4' 
							ELSE '1' END,
				wCompCommRate = @sOperateCompCommRate,
				wIsMainIntroduce = @sDtlIsMainIntroduce,
				wOccupiedPercentage = @sOccupiedPercentage,
				--wRefNoOutside = @sRefNoOutside,
				wMultiplyOutside = @sMultiplyOutside,
				wLastSeqNo = ISNULL(otd.wLastSeqNo, 0),
				wIsBPlayCutOff=isnull(@sIsBPlayCutOff,'N')
			FROM
				eOperateTran ot
			LEFT JOIN
				cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
			WHERE
				ot.RowID = @sOperateTranRID

			-- LOGING ----------------------------------------------
			IF @@ROWCOUNT = 0
																																BEGIN
			DECLARE @sRecipients VARCHAR(MAX) = '';
			DECLARE @sSubject NVARCHAR(100);
			DECLARE @sMessage NVARCHAR(MAX);

			BEGIN TRY
				SELECT @sRecipients = 'jay@alliance.hk';

				IF @sRecipients <> ''
				BEGIN
					SET @sSubject = N'eOperateTranDtl更新, eOperateTran';
					SET @sMessage = (
							SELECT TOP 1 pMainCompNo = @pMainCompNo
								,pUserLineGrp = @pUserLineGrp
							FROM dbo.eOperateTran AS inputParam
							FOR XML AUTO
							);
					SET @sMessage = CONCAT (
							@sMessage
							,CAST(@pXMLOperateTranDtl AS NVARCHAR(MAX))
							);

					--這裡缺少
					EXEC msdb.dbo.sp_send_dbmail 'SUNCITY'
						,@recipients = @sRecipients
						,@subject = @sSubject
						,@body = @sMessage
						,@body_format = 'TEXT';
				END
			END TRY

			BEGIN CATCH
			END CATCH
		END

			--------------------------------------------------------
			-- When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 -------------------------------------------
			-- END When ot.wStatus updated to 1 CALL SP TO REMOVE SIOU & 凍結存款 ---------------------------------------
			-- END UPDATE HEADER ----------------------------------------------------------------------------------------
			----------------------------------------------------------------------------------------
			-- eOperateTranIOU
			IF ISNULL(@sOperateTranRollTranNo,'') != '' BEGIN

				-- Check any changes
				DECLARE @sCheckIOUAnyChanges		INT = 0
				SELECT
            		@sCheckIOUAnyChanges = COUNT(*)
				FROM
            		@sIOUTran iou
				INNER JOIN
            		eOperateTranIOU otiou 
				ON 
            		otiou.wOperateTranDtlRID = @sOperateTranDtlRID AND 
					ISNULL(otiou.wSPIOURID,0) = ISNULL(iou.wSPIOURID,0) AND 
					ISNULL(otiou.wSPIOURefNo,'') = ISNULL(iou.wSPIOURefNo,'') AND
					ISNULL(otiou.wIOURID,0) = ISNULL(iou.wIOURID,0) AND
					ISNULL(otiou.wIOURefNo,'') = ISNULL(iou.wIOURefNo,'') AND
					ISNULL(otiou.wIOUType,'') = ISNULL(iou.wIOUType,'')

				IF (SELECT COUNT(*) FROM @sIOUTran) != @sCheckIOUAnyChanges BEGIN
            		DELETE eOperateTranIOU WHERE wOperateTranDtlRID = @sOperateTranDtlRID;

            		INSERT INTO 
                		eOperateTranIOU(wOperateTranDtlRID, wSPIOURID, wSPIOURefNo, wIOURID, wIOUType, wIOURefNo, wUpdBy, wUpdDt)
					SELECT 
        				@sOperateTranDtlRID, wSPIOURID, wSPIOURefNo, wIOURID, wIOUType, wIOURefNo, @sUpdBy, @sCurrentDateTime 
					FROM 
        				@sIOUTran
				END
			END
			-- Credit Checking --> reject if any operate company exceed limit if checking is ON for this company
			IF (@sIsCheckCredit = 'Y') BEGIN
        		DECLARE @sCompExceedCreditCtn INT
				SET @sCompExceedCreditCtn = (
						SELECT COUNT(*) cnt
						FROM eOperateCompCredit occ
						INNER JOIN eOperateTranComp ctc
							ON occ.wOperateCompRID = ctc.wOperateCompRID
						INNER JOIN mOperateComp oc
							ON oc.RowID = ctc.wOperateCompRID
                        		AND	ctc.wOperateTranRID = @sOperateTranRID
								AND (
                            			(ISNULL(@sInputCapitalTemp, 0) > 0 AND oc.wIsCheckCreditAddCapital = 'Y')
									OR
                                		(ISNULL(@sInputCapitalTemp, 0) = 0 AND oc.wIsCheckCredit = 'Y')
									)
								AND occ.wStatus = 'O'
								AND (oc.wCredit + occ.wCreditBalHKD) < 0
								AND oc.wIsCheckCredit = 'Y'
						)

				IF (@sCompExceedCreditCtn > 0)
				BEGIN
					SET @pRtnCode = 4
					SET @pMsg = N'信用額不足'

					RAISERROR (@pMsg, 11, 1)
				END
			END

		
			---跟單員工 OperateTran Follow Staff begin
			DECLARE @sOldOperateTranDtlRID BIGINT
		
			SELECT TOP 1  @sOldOperateTranDtlRID = RowID FROM #sOperateTranDtl 
		
			IF @sOldOperateTranDtlRID = 0 BEGIN
				SELECT @sOldOperateTranDtlRID = dtl.RowID
				 FROM dbo.eOperateTranDtl  AS dtl
				 INNER JOIN #sOperateTranDtl AS cte ON dtl.wOperateTranRID = cte.wOperateTranRID AND dtl.wSeqNo = (cte.wSeqNo - 1)
			END
				
			INSERT INTO #sOrgOperateTranStaff 	
					( RowID ,
					  wOperateTranDtlRID ,
					  wFollowBy ,
					  wType ,
					  wStartDt ,
					  wEndDt ,
					  wStatus ,
					  wUpdDt ,
					  wAuthBy ,
					  wRemark,
					wFollowByCName		
					)				
			EXEC [spq].[GetOperateTranStaff]  @sOldOperateTranDtlRID

			DECLARE @sOperateTranStaffRID BIGINT;
			DECLARE @sOperateTranStaffXML XML  = '';

			--續場時,跟單員工自動更新至下一局
			IF (SELECT TOP 1 RowID FROM #sOperateTranDtl ) = 0 BEGIN

				--選取上一局自動結束的跟單員工
				UPDATE A SET A.wOperateTranDtlRID = @sOperateTranDtlRID,A.wStatus = 'E',A.wStartDt = '',A.wUpdDt = @sCurrentDateTime , A.wEndDt = NULL 
				FROM #sOrgOperateTranStaff AS A
				--INNER JOIN (SELECT TOP 1 * FROM  #sOrgOperateTranStaff  WHERE wStatus = 'C' ORDER BY wEndDt DESC)AS B ON A.RowID = B.RowID
				WHERE A.wStatus = 'F'

				--UPDATE #sOrgOperateTranStaff SET wOperateTranDtlRID = @sOperateTranDtlRID,wStatus = 'P',wStartDt = '',wUpdDt = GETDATE() , wEndDt = NULL
				--WHERE wStatus = 'C' 
			
				SELECT @sOperateTranStaffXML = (
					SELECT RowID,wOperateTranDtlRID,wFollowBy ,  wType ,
						  wStartDt ,
						  wEndDt ,
						  'P' AS wStatus,
						  wUpdDt ,
						  wAuthBy ,
						  wRemark,
						  wFollowByCName		
					FROM #sOrgOperateTranStaff WHERE wStatus = 'E' AND wOperateTranDtlRID = @sOperateTranDtlRID FOR XML RAW('Record'), ROOT('DataSet'));
		
				EXEC spa.SetOperateTranStaff 
					@pXML	= @sOperateTranStaffXML,
					@pActionType = 'I',
					@pMainCompNo = @pMainCompNo,
					@pNonceToken = '',
					@pRtnRowID	 = @sOperateTranStaffRID OUTPUT,
					@pErrCode	= @pRtnCode OUTPUT,
					@pErrMsg	= @pMsg		OUTPUT
			
				IF @pMsg <>  '' AND @pMsg <> 'OK'
				BEGIN
					RAISERROR(@pMsg,16,1);
				END
			END

			--離場或結算後,跟單員工自動更新狀態
			ELSE IF (@sDtlStatusOperate = 6 OR @sDtlStatusOperate = 10 OR @sDtlStatusOperate =11) BEGIN
				--OP#2323 自動結束的狀態為F
				IF (SELECT COUNT(RowID) FROM #sOrgOperateTranStaff WHERE wStatus = 'O')	>0	 BEGIN
					UPDATE #sOrgOperateTranStaff SET  wStatus = 'F' ,wEndDt = GETDATE()
					WHERE wStatus = 'O';
				
				END

				ELSE IF (SELECT COUNT(RowID) FROM #sOrgOperateTranStaff WHERE wStatus = 'P') >0 BEGIN
					UPDATE  #sOrgOperateTranStaff SET  wStatus = 'F' ,wEndDt = GETDATE()
					WHERE wStatus = 'P';
					
				END

				ELSE BEGIN
					UPDATE  #sOrgOperateTranStaff SET  wStatus = 'F' ,wEndDt = GETDATE()
					WHERE wStatus = 'C';
				END

				SELECT @sOperateTranStaffXML = (SELECT  * FROM #sOrgOperateTranStaff WHERE wStatus='F' FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC spa.SetOperateTranStaff 
					@pXML	= @sOperateTranStaffXML,
					@pActionType = 'U',
					@pMainCompNo = @pMainCompNo,
					@pNonceToken = '',
					@pRtnRowID	 = @sOperateTranStaffRID OUTPUT,
					@pErrCode	= @pRtnCode OUTPUT,
					@pErrMsg	= @pMsg		OUTPUT

				IF @pMsg <>  '' AND @pMsg <> 'OK'
				BEGIN
					RAISERROR(@pMsg,16,1);
				END

			END

			------OperateTran Follow Staff end



			SET @pRtnCode = 0;
			SET @pTranDtRid = @sOperateTranDtlRID;

			--要求開場就插入數據到eOperateTranDtlCapital,不需要確認
			IF @sDtlStatusOperate = '2' 
			BEGIN
				SELECT @sOperateTranDtlCapitalRowID = otdc.RowID,@sStep = otdc.wStep
				FROM [dbo].[eOperateTranDtlCapital] otdc
				INNER JOIN [dbo].[eOperateTranDtl] otd ON otdc.wOperateTranDtlRID = otd.RowID  AND otdc.wSectionNo = otd.wLastSectionNo
				WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wType = 'OPEN'
				IF ISNULL(@sOperateTranDtlCapitalRowID,0) = 0
				BEGIN
					SET @sLastCapital = 0
					SELECT TOP 1 @sLastCapital = ISNULL(otdc.wCurCapital,0)
					FROM [dbo].[eOperateTranDtlCapital] otdc
					WHERE otdc.wOperateTranRID = @sOperateTranRID
					ORDER BY otdc.wStep DESC

					-- [dbo].[eOperateTranDtlCapital]
					SELECT @sOperateTranDtlCapitalXML = (SELECT wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
							wLastSectionNo AS wSectionNo, wCompNo, @sCurrentDateTime AS wCurDateTime, 0 AS wIsFromRollex, 'OPEN' AS wType,
							wCapital - @sLastCapital AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
							wRemark, wUpdBy, @sCurrentDateTime AS wUpdDt
							FROM eOperateTranDtl
							WHERE RowID = @sOperateTranDtlRID
						FOR XML RAW('Record'),ROOT('DataSet'));

					EXEC spa.SetOperateTranDtlCapital 
						@pXML	= @sOperateTranDtlCapitalXML,
						@pActionType = 'I',
						@pMainCompNo = @pMainCompNo,
						@pNonceToken = '',
						@pErrCode	= @pRtnCode OUTPUT,
						@pErrMsg	= @pMsg		OUTPUT

					IF @pMsg <>  '' AND @pMsg <> 'OK'
					BEGIN
						RAISERROR(@pMsg,16,1);
					END
				END
				ELSE
				BEGIN
					--如果有修改本金才插數據到eOperateTranDtlCapital
					IF @sOrgCapital <> (SELECT wCapital FROM dbo.eOperateTranDtl WHERE RowID = @sOperateTranDtlRID)
					BEGIN
						SET @sCurCapital = 0
						SELECT TOP 1 @sCurCapital = otdc.wCurCapital
						FROM [dbo].[eOperateTranDtlCapital] otdc 
						WHERE otdc.wOperateTranRID = @sOperateTranRID AND otdc.wStep < @sStep
						ORDER BY otdc.wStep DESC

						SELECT @sOperateTranDtlCapitalXML = (SELECT otdc.RowID, otdc.wOperateTranRID AS wOperateTranRID, otdc.wOperateTranDtlRID AS wOperateTranDtlRID, otdc.wSeqNo, 
						otd.wLastSectionNo AS wSectionNo, otdc.wStep, otdc.wCompNo, otdc.wCurDateTime AS wCurDateTime, otdc.wIsFromRollex AS wIsFromRollex, otdc.wType AS wType,
						otd.wCapital - @sCurCapital AS wOpAmount, otd.wCapital AS wCurCapital,
						otdc.wRemark, @sUpdBy AS wUpdBy, @sCurrentDateTime AS wUpdDt
						FROM [dbo].[eOperateTranDtlCapital] otdc
						INNER JOIN eOperateTranDtl otd ON otd.RowID = otdc.wOperateTranDtlRID
						WHERE otdc.RowID = @sOperateTranDtlCapitalRowID
						FOR XML RAW('Record'),ROOT('DataSet'));

						EXEC spa.SetOperateTranDtlCapital
							@pXML	= @sOperateTranDtlCapitalXML,
							@pActionType = 'U',
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = '',
							@pErrCode	= @pRtnCode OUTPUT,
							@pErrMsg	= @pMsg		OUTPUT

						IF @pMsg <>  '' AND @pMsg <> 'OK'
						BEGIN
							RAISERROR(@pMsg,16,1);
						END
					END
				END

				--2020-1-7 R#61966,OP#27923 營運新增及修改問題，續場的時候修改了佔成需要Reset wCompCapital
				DECLARE @sIsUpdateRatio VARCHAR(1) = 'N'

				IF @sOperateTranDtlSeqNo > 1 AND @sSectionNo = 1
				BEGIN
					;WITH cteOperateTranCompNew AS(
						SELECT eotc.wOperateCompRID, eotc.wRatio
						FROM dbo.eOperateTranComp eotc
						WHERE eotc.wOperateTranDtlRID = @sOperateTranDtlRID AND
							  eotc.wSectionNo = @sSectionNo
					),cteOperateTranCompOld AS(
						SELECT eotc.wOperateCompRID, eotc.wRatio
						FROM dbo.eOperateTranComp eotc
						INNER JOIN dbo.eOperateTranDtl eotd ON eotd.RowID = eotc.wOperateTranDtlRID AND eotd.wLastSectionNo = eotc.wSectionNo
						WHERE eotd.wOperateTranRID = @sOperateTranRID AND 
							  eotd.wSeqNo = @sOperateTranDtlSeqNo - 1
					)
					SELECT @sIsUpdateRatio =  IIF(COUNT(1)> 0,'Y','N')
					FROM cteOperateTranCompNew cotcn
					FULL JOIN cteOperateTranCompOld cotco ON cotco.wOperateCompRID = cotcn.wOperateCompRID AND cotco.wRatio = cotcn.wRatio
					WHERE cotcn.wOperateCompRID IS NULL OR 
						  cotco.wOperateCompRID IS NULL

					IF @sIsUpdateRatio = 'Y'
					BEGIN
						SELECT TOP 1 @sCurCapital = eotdc.wCurCapital
						FROM dbo.eOperateTranDtlCapital eotdc
						WHERE eotdc.wOperateTranDtlRID = @sOperateTranDtlRID AND
							  eotdc.wSectionNo = @sSectionNo
						ORDER BY eotdc.wStep DESC

						UPDATE eotds
						SET eotds.wCompCapital = @sCurCapital
						FROM dbo.eOperateTranDtlSection eotds
						WHERE eotds.wOperateTranDtlRID = @sOperateTranDtlRID AND
							  eotds.wSectionNo = @sSectionNo
					END
				END
			END

			--不需要確認場地的加彩
			IF(@sDtlStatusOperate = '5' AND ISNULL(@sOpAmount,0) <> 0)
			BEGIN
				SELECT @sOperateTranDtlCapitalXML = (SELECT wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
						wLastSectionNo AS wSectionNo, wCompNo, @sCurrentDateTime AS wCurDateTime, 0 AS wIsFromRollex, 'ADDCAPITAL' AS wType,
						@sOpAmount AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
						wRemark, wUpdBy, @sCurrentDateTime AS wUpdDt
						FROM eOperateTranDtl
						WHERE RowID = @sOperateTranDtlRID
						FOR XML RAW('Record'),ROOT('DataSet'));

				EXEC spa.SetOperateTranDtlCapital
					@pXML	= @sOperateTranDtlCapitalXML,
					@pActionType = 'I',
					@pMainCompNo = @pMainCompNo,
					@pNonceToken = '',
					@pErrCode	= @pRtnCode OUTPUT,
					@pErrMsg	= @pMsg		OUTPUT

				IF @pMsg <>  '' AND @pMsg <> 'OK'
				BEGIN
					RAISERROR(@pMsg,16,1);
				END
			END

			--如果是要求離場的話，需要臨時結算
			IF(@sDtlStatusOperate = '6' OR @sDtlStatusOperate = '10')
			BEGIN
			   --刪除舊的記錄
				DELETE  otsd
					FROM [dbo].[eOperateTranSettleDtl] AS otsd INNER JOIN
							 [dbo].[eOperateTranDtl] AS otd  ON otsd.wOperateTranDtlRID = otd.RowID AND otsd.wSectionNo = otd.wLastSectionNo 
					 WHERE otsd.wOperateTranDtlRID = @sOperateTranDtlRID;

				DECLARE @sOrgWinLoss NUMERIC(18,4),@sNewWinLoss NUMERIC(18,4)
				SELECT @sOrgWinLoss = ISNULL(otds.wWinLoss,0), @sNewWinLoss = ISNULL(otd.wLastSectionWinLoss,0)
				FROM [dbo].[eOperateTranDtlSection] otds
						 INNER JOIN
						 [dbo].[eOperateTranDtl] otd ON otds.wOperateTranDtlRID = otd.RowID  AND otds.wSectionNo = otd.wLastSectionNo
					WHERE otds.wOperateTranDtlRID = @sOperateTranDtlRID;
				--有改输赢数的时候
				IF @sOrgWinLoss <> @sNewWinLoss
				BEGIN
					SELECT @sOperateTranDtlCapitalRowID = otdc.RowID,@sStep = otdc.wStep
					FROM [dbo].[eOperateTranDtlCapital] otdc
					INNER JOIN [dbo].[eOperateTranDtl] otd ON otdc.wOperateTranDtlRID = otd.RowID  AND otdc.wSectionNo = otd.wLastSectionNo
					WHERE otdc.wOperateTranDtlRID = @sOperateTranDtlRID AND otdc.wType = 'WINLOSS'
					IF ISNULL(@sOperateTranDtlCapitalRowID,0) = 0
					BEGIN
						SELECT @sOperateTranDtlCapitalXML = (SELECT wOperateTranRID, @sOperateTranDtlRID AS wOperateTranDtlRID, wSeqNo, 
								wLastSectionNo AS wSectionNo, wCompNo, @sCurrentDateTime AS wCurDateTime, 0 AS wIsFromRollex, 'WINLOSS' AS wType,
								wLastSectionWinLoss AS wOpAmount, 0 AS wCurCapital, --wCurCapital已经放在spa.SetOperateTranDtlCapital处理
								wRemark, wUpdBy, @sCurrentDateTime AS wUpdDt
						FROM eOperateTranDtl
						WHERE RowID = @sOperateTranDtlRID
						FOR XML RAW('Record'),ROOT('DataSet'));

						EXEC spa.SetOperateTranDtlCapital
							@pXML	= @sOperateTranDtlCapitalXML,
							@pActionType = 'I',
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = '',
							@pErrCode	= @pRtnCode OUTPUT,
							@pErrMsg	= @pMsg		OUTPUT

						IF @pMsg <>  '' AND @pMsg <> 'OK'
						BEGIN
							RAISERROR(@pMsg,16,1);
						END
					END
					ELSE
					BEGIN
						SET @sCurCapital = 0
						SELECT TOP 1 @sCurCapital = otdc.wCurCapital
						FROM [dbo].[eOperateTranDtlCapital] otdc 
						WHERE otdc.wOperateTranRID = @sOperateTranRID AND otdc.wStep < @sStep
						ORDER BY otdc.wStep DESC

						SELECT @sOperateTranDtlCapitalXML = (SELECT otdc.RowID, otdc.wOperateTranRID AS wOperateTranRID, otdc.wOperateTranDtlRID AS wOperateTranDtlRID, otdc.wSeqNo, 
						otd.wLastSectionNo AS wSectionNo, otdc.wStep, otdc.wCompNo, otdc.wCurDateTime AS wCurDateTime, otdc.wIsFromRollex AS wIsFromRollex, otdc.wType AS wType,
						otd.wLastSectionWinLoss AS wOpAmount, (@sCurCapital + otd.wLastSectionWinLoss) AS wCurCapital,
						otdc.wRemark, @sUpdBy AS wUpdBy, @sCurrentDateTime AS wUpdDt
						FROM [dbo].[eOperateTranDtlCapital] otdc
						INNER JOIN eOperateTranDtl otd ON otd.RowID = otdc.wOperateTranDtlRID
						WHERE otdc.RowID = @sOperateTranDtlCapitalRowID
						FOR XML RAW('Record'),ROOT('DataSet'));

						EXEC spa.SetOperateTranDtlCapital
							@pXML	= @sOperateTranDtlCapitalXML,
							@pActionType = 'U',
							@pMainCompNo = @pMainCompNo,
							@pNonceToken = '',
							@pErrCode	= @pRtnCode OUTPUT,
							@pErrMsg	= @pMsg		OUTPUT

						IF @pMsg <>  '' AND @pMsg <> 'OK'
						BEGIN
							RAISERROR(@pMsg,16,1);
						END
					END
				END

				UPDATE otds
					 SET otds.wRolling = otd.wLastSectionRolling,
						 otds.wWinLoss = otd.wLastSectionWinLoss
					FROM [dbo].[eOperateTranDtlSection] otds
						 INNER JOIN
						 [dbo].[eOperateTranDtl] otd ON otds.wOperateTranDtlRID = otd.RowID  AND otds.wSectionNo = otd.wLastSectionNo
					WHERE otds.wOperateTranDtlRID = @sOperateTranDtlRID;

			  --新增記錄到 eOperateTranSettleDtl， 以記錄當前的Rolling, WinLoss
				DECLARE @sXMLStr AS NVARCHAR(MAX);
				SELECT @sXMLStr = (SELECT 0 AS RowID,0 AS  wOperateTranSettleRID, otd.wOperateTranRID, wOperateTranDtlRID,@sCurrentDateTime AS wCurDateTime, 
						wSectionNo, wOperateCompRID, otd.wCommRate, wRatio, otd.wMutiplyPercentage, otd.wLastSectionRolling AS wRolling, otd.wLastSectionWinLoss AS wWinLoss, 
						wCapital, wCapitalTemp, wCapitalTempSMS, wCapitalTempSMSStr,0 AS wCapitalCommission,0 AS wCommissionHKD,
						0 AS wRealWinLossHKD, @sUpdBy AS wUpdBy, @sCurrentDateTime AS wUpdDt, NULL AS wSettleDateTime,otd.wRemark
						FROM [dbo].[eOperateTranComp] AS otc INNER JOIN
							 [dbo].[eOperateTranDtl] AS otd  ON otc.wOperateTranDtlRID = otd.RowID AND otc.wSectionNo = otd.wLastSectionNo 
						WHERE  otc.wOperateTranDtlRID = @sOperateTranDtlRID 
					FOR XML RAW('Record'),ROOT('DataSet'));
				EXEC [spa].[SetOperateTranSettleDtl] @sXMLStr, 'I', @pCompNo, NULL, @pRtnCode OUTPUT, @pMsg OUTPUT

				IF @pMsg <>  '' AND @pMsg <> 'OK'
				BEGIN
					RAISERROR(@pMsg,16,1);
				END

				EXEC spa.eOperateTempSettleProcess @pCompNo, @sOperateTranRID, @sUpdBy, @pDefaultMainCompNo, @pCurSettleDate, @pSettleShift, @pRtnCode OUTPUT, @pMsg OUTPUT

				IF @pMsg <>  '' AND @pMsg <> 'OK'
				BEGIN
					RAISERROR(@pMsg,16,1);
				END
				--更新eOperateTranDtl  wRolling,  wWinLoss
				;WITH cteSettleDtl AS(
					SELECT wRolling,wWinLoss,wRowNum = ROW_NUMBER() OVER(PARTITION BY wSectionNo ORDER BY wSectionNo)  
						FROM [dbo].[eOperateTranSettleDtl] 
						WHERE wOperateTranDtlRID = @sOperateTranDtlRID AND wOperateCompRID NOT IN('99999')
				),
				cteTotal AS(SELECT SUM(wRolling) wTotalRolling, SUM(wWinLoss) AS wTotalWinLoss 
					FROM cteSettleDtl WHERE wRowNum = 1)
				UPDATE otd
					SET wRolling = wTotalRolling, wWinLoss = wTotalWinLoss, wLastRolling = wLastSectionRolling, wLastWinLoss = wLastSectionWinLoss
					FROM [dbo].[eOperateTranDtl] AS otd CROSS JOIN
						cteTotal as total 
					WHERE otd.RowID = @sOperateTranDtlRID;
			
		
				--更新eOperateTran wRollingHKD,  wWinLossHKD
				;WITH cteOperateTranSeqNo
				AS (
					SELECT wOperateTranRID
						,wLastSeqNo = COUNT(wSeqNo)
					FROM eOperateTranDtl
					WHERE wStatusOperate <> '9'
						AND wOperateTranRID = @sOperateTranRID
					GROUP BY wOperateTranRID
					)
					,cteUpdateHeader
				AS (
					SELECT otd.wOperateTranRID,
						ls.wLastSeqNo,
						-- 最後一場的本金
						wCapitalHKD = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
						wRollingHKD = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
						wWinLossHKD = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0))
					FROM eOperateTranDtl AS otd
					LEFT OUTER JOIN cteOperateTranSeqNo AS ls ON otd.wOperateTranRID = ls.wOperateTranRID
					WHERE otd.wOperateTranRID = @sOperateTranRID
						AND otd.wStatusOperate NOT IN ('9')
					GROUP BY otd.wOperateTranRID
						,ls.wLastSeqNo
					)
				UPDATE
					ot
				SET
					wCapitalHKD = ISNULL(otd.wCapitalHKD, 0),
					wRollingHKD = ISNULL(otd.wRollingHKD, 0),
					wWinLossHKD = ISNULL(otd.wWinLossHKD, 0)
				FROM
					eOperateTran ot
				LEFT JOIN
					cteUpdateHeader otd ON ot.RowID = otd.wOperateTranRID
				WHERE
					ot.RowID = @sOperateTranRID	;
				--PRINT('dddddddddddddddddddddddddddddd')
			END

			--update eOperateTranDtlCapital 和 eOperateTranSettleDtl中的wRemark
			UPDATE otdc
			SET otdc.wRemark = otd.wRemark
			FROM dbo.eOperateTranDtlCapital otdc
			INNER JOIN dbo.eOperateTranDtl otd ON otdc.wOperateTranDtlRID = otd.RowID AND otdc.wSectionNo = otd.wLastSectionNo
			WHERE otd.RowID = @sOperateTranDtlRID
			
			UPDATE otsd
			SET otsd.wRemark = otd.wRemark
			FROM dbo.eOperateTranSettleDtl otsd
			INNER JOIN dbo.eOperateTranDtl otd ON otsd.wOperateTranDtlRID = otd.RowID AND otsd.wSectionNo = otd.wLastSectionNo
			WHERE otd.RowID = @sOperateTranDtlRID

			--2020-06-19 OP#38774,營運SMS - 客上2倍SMS報數
			IF @sOrgDtlStatusOperate = '6' AND @sDtlStatusOperate = '10' --從要求離場變為離場
			BEGIN
				EXEC spa.SetProcessOperateSMSCustWinDoubleToOpsMan @pRefNo = @pRefNo,                 -- varchar(20)
																   @pErrCode = @pRtnCode OUTPUT, -- int
																   @pErrMsg = @pMsg OUTPUT    -- nvarchar(200)

				IF @pRtnCode <> 0 
				BEGIN
					RAISERROR (@pMsg, 16, 1);
				END
			END
		END
		ELSE
		BEGIN
			-- 已經結束的局可以修改的地方
			-- 外線戶口,枱號,投注特徵,開場金額備註,本場出碼本金,本局出碼本金,來貨人備註,備註,
			-- 可以最近5場記錄 --前面已經處理
			UPDATE otd
			SET otd.wOnTableCapitalAmt = tmp.wOnTableCapitalAmt, otd.wIntroduceRemark = tmp.wIntroduceRemark, 
				otd.wCustBetRemark = tmp.wCustBetRemark, otd.wOpenBalanceRemark = tmp.wOpenBalanceRemark,
				otd.wExternalAgentCodeName = tmp.wExternalAgentCodeName,
				otd.wTableName = tmp.wTableName, otd.wUpdBy = tmp.wUpdBy, otd.wUpdDt = @sCurrentDateTime
			FROM dbo.eOperateTranDtl otd
			INNER JOIN #sOperateTranDtl tmp ON tmp.RowID = otd.RowID
			WHERE otd.RowID = @sOperateTranDtlRID

			UPDATE otds
			SET otds.wRemark = tmp.wCurSectionRemark, otds.wIntroduceRemark = tmp.wIntroduceRemark, otds.wOnTableCapitalAmt = tmp.wCurSectionOnTableCapitalAmt,
				otds.wUpdBy = @sUpdBy, otds.wUpdDt = @sCurrentDateTime
			FROM dbo.eOperateTranDtlSection otds
			INNER JOIN #sOperateTranDtl tmp ON tmp.RowID = otds.wOperateTranDtlRID AND tmp.wSectionNo = otds.wSectionNo
			WHERE otds.wOperateTranDtlRID = @sOperateTranDtlRID
		END

		COMMIT TRAN tranOperateTranDtl
		
	END TRY

	BEGIN CATCH
	    DECLARE @sA NVARCHAR(50);

		SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));

		IF XACT_STATE() != 0
			AND @@trancount > 0
		BEGIN
			ROLLBACK TRANSACTION;
		END

		DECLARE @vLogInfo NVARCHAR(MAX)
			,@sProc VARCHAR(100)
		DECLARE @sRtnCodeLog INT;
		DECLARE @sErrMessageLog NVARCHAR(MAX)

		SET @vLogInfo = '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'

		SELECT @sErrMessageLog = ERROR_MESSAGE();

		SELECT @sProc = OBJECT_NAME(@@PROCID);

		SET @pRtnCode = - 1;
		SET @pMsg = 'UNHANDLED_EXCEPTION';

		EXEC spa.WriteErrorLog @pMainCompNo
			,@pMainCompNo
			,@sProc
			,@vLogInfo
			,@sRtnCodeLog OUTPUT
			,@sErrMessageLog OUTPUT

		SET @pMsg += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
	END CATCH


	EXEC sp_xml_removedocument @sDocHandleOperateTranDtl

	EXEC sp_xml_removedocument @sDocHandleOperateTranComp

	EXEC sp_xml_removedocument @sDocHandleOperateTranIOU

	EXEC sp_xml_removedocument @sDocHandleOperateTranCustHis

	EXEC sp_xml_removedocument @sDocHandleKeyValue

	EXEC sp_xml_removedocument @sDocHandleOperateTranTrip

	IF OBJECT_ID('tempdb..#sOperateTranDtl') IS NOT NULL
				DROP TABLE #sOperateTranDtl

	IF OBJECT_ID('tempdb..#sOperateTranComp') IS NOT NULL
				DROP TABLE #sOperateTranComp

	IF OBJECT_ID('tempdb..#sOperateTranIOU') IS NOT NULL
				DROP TABLE #sOperateTranIOU

	IF OBJECT_ID('tempdb..#sOperateTranCustHis') IS NOT NULL
				DROP TABLE #sOperateTranCustHis

	IF OBJECT_ID('tempdb..#sKeyValue') IS NOT NULL
				DROP TABLE #sKeyValue
	IF OBJECT_ID('tempdb..#sOrgOperateTranStaff') IS NOT NULL
				DROP TABLE #sOrgOperateTranStaff
	IF OBJECT_ID('tempdb..#sOperateTranTrip') IS NOT NULL
				DROP TABLE #sOperateTranTrip				
END







GO
