CREATE PROCEDURE [spa].[OperateTranInsertUpdate](
    @pSessionInfo AS NVARCHAR(255) = '',
	@pMainCompNo AS INT,
	@pUserLineGrp AS VARCHAR(5),
	@pIsOutside AS VARCHAR(1) = 'N',
	@pXMLOperateTranDtl AS XML,
	@pXMLOperateTranCompLst AS XML,
	@pXMLOperateTranIOULst AS XML,
	@pXMLOperateTranCustHis AS XML,
	@pXMLKeyValue AS XML,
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

	DECLARE @sDocHandleOperateTranDtl INT
		,@sDocHandleOperateTranComp INT
		,@sDocHandleOperateTranIOU INT
		,@sDocHandleOperateTranCustHis INT
		,@sDocHandleIOUTran INT
		,@sDocHandleLookUp INT
		,@sDocHandleCompany INT
		,@sDocHandleKeyValue INT
		

	BEGIN TRY
        EXEC sp_xml_preparedocument @sDocHandleOperateTranDtl OUTPUT, @pXMLOperateTranDtl;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranComp OUTPUT, @pXMLOperateTranCompLst;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranIOU OUTPUT, @pXMLOperateTranIOULst;
		EXEC sp_xml_preparedocument @sDocHandleOperateTranCustHis OUTPUT, @pXMLOperateTranCustHis
		EXEC sp_xml_preparedocument @sDocHandleKeyValue OUTPUT, @pXMLKeyValue

		SELECT *
		INTO #sOperateTranDtl
		FROM OPENXML(@sDocHandleOperateTranDtl, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wOperateTranRID BIGINT,
				wSeqNo INT,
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
				wCommRate NUMERIC(18, 4),
				wTableName NVARCHAR(50),
				wPlayType NVARCHAR(50),
				wRemark NVARCHAR(1000),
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
				wRolling NUMERIC(18, 4),
				wWinLoss NUMERIC(18, 4),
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
				wCompGroup NVARCHAR(50)
				)

		SELECT *
		INTO #sOperateTranComp
		FROM OPENXML(@sDocHandleOperateTranComp, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wOperateTranRID BIGINT,
				wOperateCompRID BIGINT,
				wRatio NUMERIC(18, 4),
				wCommRate NUMERIC(18, 4),
				wFromApp BIT,
				wAgentCodeInBid NVARCHAR(18),
				wUpdBy BIGINT,
				wUpdDt DATETIME2,
				wCName NVARCHAR(50)
				)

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
		FROM OPENXML(@sDocHandleLookUp, 'DataSet/Record', 1) WITH (
                wTableName   VARCHAR(30),
				wKey		 VARCHAR(50),
				wValueFirst  NVARCHAR(100),
				wValueSecond NVARCHAR(100),
				wValueThird  NVARCHAR(100),
				wValueFourth NVARCHAR(100),
				wValueFifth NVARCHAR(100)
				)

		-- CHECKING
		-- 檢查Status是否可以改
		DECLARE		
    	@sIsNewOperateTran					BIT = 0,
    	@sOperateTranRID					BIGINT,
       	@sOperateTranDtlRID					BIGINT,
        @sOperateTranDtlSeqNo				INT,
        @sOperateTranMultiplyPercentage		NUMERIC(18, 4),
        @sOperateTranRollTranNo 			varchar(14),
        @sOperateTranUpdDt					DATETIME2,
        @sOperateTranUpdBy					BIGINT,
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
		@sIsBPlayCutOff				varchar(1)='N'

		DECLARE @sIOUTran TABLE(
            wIOURID BIGINT, 
			wIOURefNo VARCHAR(15), 
			wIOUType VARCHAR(10), 
			wSPIOURID BIGINT, 
			wSPIOURefNo VARCHAR(50)
		)

		DECLARE @sLookUp TABLE(
		    wType VARCHAR(15),
			wCode VARCHAR(30),
			wTitle NVARCHAR(50),
			wActive CHAR(1),
			wUserLineGrp NVARCHAR(10)
		)

		DECLARE @sCompany TABLE(
		    wCompNo INT,
			wHavePlaceStaff SMALLINT
		)

		--eIOUTran
		INSERT INTO @sIOUTran(wIOURID, wIOURefNo, wIOUType, wSPIOURID, wSPIOURefNo)
		SELECT k.wValueFirst, k.wValueSecond, wValueThird, wValueFourth, wValueFifth
		FROM #sKeyValue k
		WHERE k.wTableName = 'eIOUTran'

		--mLookUp
		INSERT INTO @sLookUp(wType, wCode, wTitle, wActive, wUserLineGrp)
		SELECT k.wValueFirst, k.wValueSecond, wValueThird, wValueFourth, wValueFifth
		FROM #sKeyValue k
		WHERE k.wTableName = 'mLookUp'

		--mCompany
		INSERT INTO @sCompany(wCompNo, wHavePlaceStaff)
		SELECT k.wValueFirst, k.wValueSecond
		FROM #sKeyValue k
		WHERE k.wTableName = 'mCompany'

		--compNoMain
		SELECT TOP 1 @sCompNoMain = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'compNoMain'

		--mSysTable
		SELECT TOP 1 @sIsCheckCredit = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'mSysTable'

		--eCompShift
		SELECT TOP 1 @sCurrentAccountDate = k.wValueFirst, @sCurrentAccountShift = k.wValueSecond
		FROM #sKeyValue k
		WHERE k.wTableName = 'eCompShift'

		--eRollTranDtl
		SELECT TOP 1 @sOperateTranSPIOURefNo = k.wValueFirst
		FROM #sKeyValue k
		WHERE k.wTableName = 'eRollTranDtl'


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
				AND tmp.wCapital != ISNULL(tmp.wCapitalTemp + tmp.wCapital, tmp.wCapital)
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
			,wCapital = CASE WHEN wStatusOperate = '5' THEN wCapital + wCapitalTemp ELSE wCapital END
			,wCapitalTempSMSStr = CASE WHEN tmp.wCapitalTempSMSStr LIKE '%+%' THEN tmp.wCapitalTempSMSStr ELSE CAST(dbo.FormatNumber(tmp.wCapital / 10000.0, DEFAULT, 0) AS VARCHAR(100)) END + CASE WHEN wStatusOperate = '5' THEN '+' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, DEFAULT, 0) AS NVARCHAR(30)) ELSE '' END
			,wCapitalTempSMS = CASE WHEN wStatusOperate = '5' THEN wCapitalTemp ELSE 0 END
			,wRemark = CASE WHEN wStatusOperate = '5' THEN ISNULL(wRemark + CHAR(13), '') + '加彩' + CAST(dbo.FormatNumber(wCapitalTemp / 10000, 2, 2) AS NVARCHAR(30)) + '萬, ' + wCapitalTempRemark ELSE wRemark END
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

		-- END NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------
		SELECT 
       		@sOperateSite = CASE WHEN ISNULL(wNewGameSite, '') = '' THEN wGameSiteName ELSE wNewGameSite END, 
			@sOperateTranMultiplyPercentage = wMutiplyPercentage,
			@sOperateTranDtlSeqNo = wSeqNo,
			@sOperateSiteTax = wGameSiteTax, 
			@sOperateTranUpdBy = wUpdBy, 
			@sOperateTranUpdDt = wUpdDt,
			@sOperateTranRID = wOperateTranRID,
			@sDtlStatusOperate = wStatusOperate,
			@sDtlStatusPlace = wStatusPlace,
			@sDtlIsAdminMode = wIsAdminMode,
			@sDtlIsMainIntroduce = wIsMainIntroduce,
			@sOccupiedPercentage = wOccupiedPercentage,
			@sRefNoOutside = wRefNoOutside,
			@sMultiplyOutside = wMultiplyOutside,
			@sUpdBy = wUpdBy,
			@sIsBPlayCutOff=wIsBPlayCutOff
		FROM 
      		#sOperateTranDtl    

		-- INSERT INTO TABLE
		BEGIN TRAN tranOperateTranDtl
		-- Check mLookup for GameSite & Tax --------------------------------------------------------------------------
		IF ISNULL(@sOperateSite, '') != ''
		BEGIN
		    SELECT @sGameSiteExists = COUNT(*)
				,@sGameSiteActive = MAX(wActive)
			FROM @sLookUp
			WHERE wType = 'OPERATESITE'
				AND wTitle = @sOperateSite
				AND wUserLineGrp = @pUserLineGrp;

			IF ISNULL(@sGameSiteExists, 0) = 0
			BEGIN
			    UPDATE #sOperateTranDtl
				SET wGameSite = @sGameSiteCode;
			END
			ELSE
			BEGIN
			    SELECT @sGameSiteCode = wCode
				FROM @sLookUp
				WHERE wType = 'OPERATESITE'
					AND wTitle = @sOperateSite
					AND wUserLineGrp = @pUserLineGrp;

				UPDATE #sOperateTranDtl
				SET wGameSite = @sGameSiteCode;
			END
		END
		ELSE
		BEGIN
			SELECT @sOperateSite = wTitle
					,@sGameSiteCode = wCode
				FROM @sLookUp AS lu
				INNER JOIN #sOperateTranDtl AS tmp ON lu.wType = 'OPERATESITE'
					AND lu.wCode = tmp.wGameSiteName
					AND lu.wUserLineGrp = @pUserLineGrp;
		END

		-- END Check mLookup for GameSite & Tax ----------------------------------------------------------------------
		-- eOperateTran, suppose only 1 row data for each call -------------------------------------------------
		IF (
				SELECT COUNT(*)
				FROM #sOperateTranDtl
				WHERE wOperateTranRID = 0
				) > 0
		BEGIN
			DECLARE @sRtnOperateTranRefNo BIGINT;
			--DECLARE @sUpdBy BIGINT;

			--SELECT @sUpdBy = wUpdBy
			--FROM #sOperateTranDtl;

			--這裡缺少調用spaGetAutoGenRefNo，因為現在mSeqNo沒用了
			--EXEC spa.spaGetAutoGenRefNo - 1
			--	,@sTranCompNo
			--	,'Y_TRAN'
			--	,@sOperateTranRefNo OUTPUT;

			--EXEC spaGetRowID 10, 'eOperateTranRefNo', 1, @sRtnOperateTranRefNo OUTPUT
			--SELECT @sOperateTranRefNo = 'YTA' + 
			--	CASE WHEN LEN(@sRtnOperateTranRefNo) < 6
			--    THEN RIGHT('000000'+ CONVERT(VARCHAR, @sRtnOperateTranRefNo),6)
			--	 ELSE CAST(@sRtnOperateTranRefNo AS VARCHAR(50)) END
			IF (SELECT COUNT(*) FROM #sOperateTranDtl WHERE wOperateTranRID = 0 and wSettleCurrCode != 'HKD') > 0 BEGIN
				SET @sOperateTranRefNo = @sOperateTranRefNo  + 'R'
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
			SELECT @sOperateTranDtlSeqNo = MAX(wSeqNo)
			FROM eOperateTranDtl
			WHERE RowID = @sOperateTranDtlRID;

			SET @sOperateTranDtlSeqNo = ISNULL(@sOperateTranDtlSeqNo, 0);

			--UPDATE #sOperateTranDtl SET wSeqNo = @sOperateTranDtlSeqNo + 1
			INSERT INTO 
    	    	eOperateTranDtl (wOperateTranRID, wSeqNo, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn, wIntroducer, wRollTranNo, wMutiplyPercentage, wCommType, wCommRate, wTableName, 
                wPlayType, wRemark, wStatusPlace, wStatusOperate, wStatusSMS, wCapital, wCapitalCurrCode, wCapitalFxRate, wCustAmount, 
                wCustCurrCode, wCustFxRate, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, wOpenBalance, 
                wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, wCustFxRateDiv, 
                wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,
                wCustBetRemark, wCapitalTempSMSStr,wSettleCurrCode)
        	SELECT 
        		wOperateTranRID, wSeqNo, wCompNo, wCageCodeIn, @sCurrentDateTime, @sCurrentAccountDate, @sCurrentAccountShift, wGunterID, wPeriodCodeIn, 
                wGameSite, wGameSiteTax, wAgentCodeIn, wIntroducer, wRollTranNo, wMutiplyPercentage, wCommType, wCommRate, wTableName, 
                wPlayType, ISNULL(wRemark, ''), wStatusPlace, wStatusOperate, '0', wCapital, wCapitalCurrCode, wCapitalFxRate, 
                wCustAmount, wCustCurrCode, wCustFxRate, wAmount, wRolling, wWinLoss, wStartBy, wEndBy, wUpdBy, wUpdDt, wSendAgentSMS, 
                wOpenBalance, wOpenBalanceRemark, wGunterLogin, wGunterPassword, wExternalAgentCodeName, wFollowStaff, wCapitalFxRateDiv, 
                wCustFxRateDiv, wCapitalTempRemark, wCustToCompFxRate, wCustToCompFxRateDiv, wCapitalToCompFxRate, wCapitalToCompFxRateDiv, wOnTableCapitalAmt,
                wCustBetRemark, CAST(dbo.FormatNumber(wCapital / 10000.0, default, 0) AS VARCHAR(100)),wSettleCurrCode
	        FROM 
    	    	#sOperateTranDtl

			SET @sOperateTranDtlRID = SCOPE_IDENTITY();

			-- INSERT INTO OperateTranCustHis  ---------------------------------------------------------------------------------
			IF (@pIsOutside = 'N')
			BEGIN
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
					@sOperateTranUpdBy,
					wUpdDt,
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

			-- !!!!! Seems useless, check later ----------------
			UPDATE ot
			SET wCustomerRID = otd.wCustomerRID
				,wAgentCodeIn = otd.wAgentCodeIn
				,wCapitalHKD = otd.wCapital
				,wRollingHKD = otd.wRolling
				,wWinLossHKD = otd.wWinLoss
			FROM eOperateTran AS ot
			INNER JOIN #sOperateTranDtl AS otd ON ot.rowID = otd.wOperateTranRID
			WHERE ot.wCustomerRID <> otd.wCustomerRID
				OR ot.wAgentCodeIn <> otd.wAgentCodeIn
				OR ot.wCapitalHKD <> otd.wCapital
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
                wCommRate = tmp.wCommRate, 
                wTableName = tmp.wTableName, 
                wPlayType = tmp.wPlayType, 
                wRemark = ISNULL(tmp.wRemark,''), 
                wStatusPlace = tmp.wStatusPlace, 
                -- 如果由設定中去要求取消, 就直接轉做取消, 唔洗確認
                wStatusOperate = CASE WHEN otd.wStatusOperate = '1' AND tmp.wStatusOperate = '4' THEN '9' ELSE tmp.wStatusOperate END, 
                wStatusSMS = tmp.wStatusSMS, 
                wCapital = tmp.wCapital, 
                wCapitalTemp = tmp.wCapitalTemp,
                wCapitalTempSMS = tmp.wCapitalTempSMS,
                wCapitalCurrCode = tmp.wCapitalCurrCode, 
                wCapitalFxRate = tmp.wCapitalFxRate, 
                wCustAmount = tmp.wCustAmount, 
                wCustCurrCode = tmp.wCustCurrCode, 
                wCustFxRate = tmp.wCustFxRate, 
                wAmount = tmp.wAmount, 
                wRolling = tmp.wRolling, 
                wWinLoss = tmp.wWinLoss, 
                wUpdBy = tmp.wUpdBy, 
                wUpdDt = tmp.wUpdDt,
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
                	CASE WHEN tmp.wCapitalTempSMSStr LIKE '%+%' THEN tmp.wCapitalTempSMSStr ELSE CAST(dbo.FormatNumber(tmp.wCapital / 10000.0, default, 0) AS VARCHAR(100)) END +
                	CASE WHEN @sOperateTranDtlCapitalTemp > 0 THEN '+' + CAST(dbo.FormatNumber(@sOperateTranDtlCapitalTemp / 10000.0, default, 0) AS VARCHAR(100)) ELSE '' END,
				wSettleCurrCode = tmp.wSettleCurrCode
	        FROM 
            	dbo.eOperateTranDtl otd
            INNER JOIN
    	    	#sOperateTranDtl tmp ON otd.RowID = tmp.RowID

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
				    @sOperateTranUpdBy,
				    wUpdDt,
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

	-- END eOperateTran, suppose only 1 row data for each call ---------------------------------------------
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
			wAmount = otd.wCapital * tmp.wCapitalFxRate / tmp.wCapitalFxRateDiv,
			wCommType = tmp.wCommType,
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
								WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
								ELSE tmp.wStatusOperate END,
            wStatusPlace = '2'
        FROM
          	eOperateTranDtl otd
        INNER JOIN
           	#sOperateTranDtl tmp ON otd.RowID = tmp.RowID
        WHERE
           	tmp.wIsAdminMode = 'Y'

		-- END ADMIN Mode -------------------------------------------------------------------------------------------
		----CompCredit2 Update on 2014-11-19 @rollex line 508
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCurCount int = 0, @wBal NUMERIC(18, 4)

		-- 取消 eOperateCompCredit ---------------------
		IF (@sOperateTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') 
        	AND ISNULL(@pIsOutside, 'N') != 'Y'
            AND (@sDtlStatusOperate = 9)
		BEGIN
			SELECT IDENTITY(INT) AS ID
				,Upddt.*
				,CAST(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) AS NUMERIC(18, 0)) AS wCapitalHKD
				,Dtl.wCurDateTime
				,Dtl.wDate
				,Dtl.wPeriodCodeIn
				,Dtl.wRefNo
			INTO #UpdeOperateCompCreditC
			FROM #sOperateTranComp AS Upddt
				,#sOperateTranDtl AS Dtl

			--SET @sCompNoMain = dbo.fnGetMainCompNo(NULL, 'mac01');
			SET @sRecCount = (
					SELECT COUNT(*)
					FROM #sOperateTranComp
					)

			--這裡有點特殊,直接改成GetRowID
			--Get New row ID
			EXEC spa.GetRowID @sCompNoMain
				,'eOperateCompCredit'
				,@pReturnRID = @sRID OUTPUT;

			--SET @sStartRID = @sRID - (@sRecCount - 1)

			--SELECT @sStartRID

			WHILE (@sCurCount <= @sRecCount)
			BEGIN
				SET @wBal = 0

				UPDATE Credit
				SET @wBal = ISNULL(wCreditBalHKD, 0)
					,wStatus = 'C'
				FROM eOperateCompCredit AS Credit
				LEFT JOIN #UpdeOperateCompCreditC AS Upddt ON Credit.wOperateCompRID = Upddt.wOperateCompRID
				WHERE Upddt.ID = @sCurCount + 1
					AND Credit.wStatus = 'O'

				INSERT INTO eOperateCompCredit (
					RowID
					,wOperateCompRID
					,wPeriodCodeIn
					,wDate
					,wCurDateTime
					,wCredit
					,wCreditBal
					,wStatus
					,wCurrCode
					,wFxRate
					,wCreditHKD
					,wCreditBalHKD
					,wUpdBy
					,wUpdDt
					,wRemark
					)
				SELECT @sRID AS RowID
					,wOperateCompRID
					,wPeriodCodeIn
					,wDate
					,wCurDateTime
					,wCapitalHKD * wRatio / 100 * 3 AS wCredit
					,(wCapitalHKD * wRatio / 100 * 3) + @wBal AS wCreditBal
					,'O' AS wStatus
					,'HKD' AS wCurrCode
					,1 AS wFxRate
					,wCapitalHKD * wRatio / 100 * 3 AS wCreditHKD
					,(wCapitalHKD * wRatio / 100 * 3) + @wBal AS wCreditBalHKD
					,wUpdBy
					,wUpdDt
					,'單號:' + wRefNo + '- 刪除單' AS wRemark
				FROM #UpdeOperateCompCreditC
				WHERE ID = @sCurCount + 1

				SET @sCurCount = @sCurCount + 1
			END

			IF object_id('tempdb..#UpdeOperateCompCredit') IS NOT NULL
				DROP TABLE #UpdeOperateCompCredit
		END

		----End CompCredit2 Update on 2014-11-19 @rollex line 570
		-- eOperateTranComp, Rollex System AND (Admin Mode OR 首場) -------------------------------------------------
		--IF (@sOperateTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') AND ISNULL(@pIsOutside, 'N') != 'Y' BEGIN
		--Check wStatusOperate = 1 or ( wStatusOperate = 2 and ROWID = 0 )
		IF (@sDtlIsAdminMode = 'Y' OR (@sOperateTranDtlSeqNo <= 1 AND @sDtlStatusOperate <= 2)) AND ISNULL(@pIsOutside, 'N') != 'Y' BEGIN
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
			WHERE wOperateTranRID = @sOperateTranRID

			--Compare data and mark row status
			SELECT dt1.RowID
				,dt2.wOperateTranRID
				,ISNULL(dt2.wOperateCompRID, dt1.wOperateCompRID) AS wOperateCompRID
				,dt2.wRatio
				,dt1.wRatio AS wOrgRatio
				,ISNULL(dt2.wUpdBy, dt1.wUpdBy) AS wUpdBy
				,ISNULL(dt2.wUpdDt, dt1.wUpdDt) AS wUpdDt
				,dt2.wCommRate
				,dt2.wFromApp
				,dt2.wAgentCodeInBid
				,CASE WHEN dt2.RowID IS NULL THEN 'DELETE' WHEN dt1.RowID IS NULL THEN 'INSERT' WHEN dt1.wRatio != dt2.wRatio THEN 'MODIFYR' WHEN dt1.wOperateTranRID != dt2.wOperateTranRID
						OR dt1.wOperateCompRID != dt2.wOperateCompRID
						OR dt1.wRatio != dt2.wRatio
						OR dt1.wCommRate != dt2.wCommRate
						OR dt1.wFromApp != dt2.wFromApp
						OR dt1.wAgentCodeInBid != dt2.wAgentCodeInBid THEN 'MODIFY' ELSE '' END AS wRowStatus
			INTO #UpdOperateTranComp
			FROM #OrgOperateTranComp AS dt1
			FULL OUTER JOIN #sOperateTranComp AS dt2 ON dt1.wOperateTranRID = @sOperateTranRID
				AND dt1.wOperateCompRID = dt2.wOperateCompRID AND dt1.wFromApp = dt2.wFromApp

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
				,wAgentCodeInBid = Upddt.wAgentCodeInBid
				,wUpdBy = Upddt.wUpdBy
				,wUpdDt = Upddt.wUpdDt
			FROM eOperateTranComp AS Orgdt
			INNER JOIN #UpdOperateTranComp AS Upddt ON Orgdt.RowID = Upddt.RowID
			WHERE Upddt.wRowStatus IN ('MODIFYR', 'MODIFY')

			-- Insert Data
			INSERT INTO 
				eOperateTranComp(wOperateTranRID,wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,wFromApp, wLock,wAgentCodeInBid)
			SELECT 
				@sOperateTranRID,wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,wFromApp, wLock,wAgentCodeInBid
			FROM 
				#UpdOperateTranComp WHERE wRowStatus = 'INSERT'

			----------------------------------------------------------------------------------------------------
			-- Update eOperateCompCredit
			-- Add Modify record for add back record
			INSERT INTO #UpdOperateTranComp (
				wOperateTranRID
				,wOperateCompRID
				,wRatio
				,wOrgRatio
				,wUpdBy
				,wUpdDt
				,wCommRate
				,wFromApp
				,wAgentCodeInBid
				,wRowStatus
				)
			SELECT wOperateTranRID
				,wOperateCompRID
				,wRatio
				,wOrgRatio
				,wUpdBy
				,wUpdDt
				,wCommRate
				,wFromApp
				,wAgentCodeInBid
				,'INSERTM' AS wRowStatus
			FROM #UpdOperateTranComp
			WHERE wRowStatus IN ('MODIFYR', 'MODIFY')

			SELECT IDENTITY(INT) AS ID
				,Upddt.*
				,CAST(wCapital * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv) AS NUMERIC(18, 0)) AS wCapitalHKD
				,Dtl.wCurDateTime
				,Dtl.wDate
				,Dtl.wPeriodCodeIn
				,Dtl.wRefNo
			INTO #UpdeOperateCompCredit
			FROM #UpdOperateTranComp AS Upddt
				,#sOperateTranDtl AS Dtl
			WHERE Upddt.wRowStatus != ''

			--SET @sCompNoMain = dbo.fnGetMainCompNo(NULL, 'mac01');
			SET @sRecCount = (
					SELECT COUNT(*)
					FROM #UpdeOperateCompCredit
					)

			--Get New row ID
			EXEC spa.GetRowID @sCompNoMain
				,'eOperateCompCredit'
				,@pReturnRID = @sRID OUTPUT;

			SET @sStartRID = @sRID - (@sRecCount - 1)

			--select @sStartRID
			WHILE (@sCurCount <= @sRecCount)
			BEGIN
				SET @wBal = 0

				UPDATE Credit
				SET @wBal = ISNULL(wCreditBalHKD, 0)
					,wStatus = 'C'
				FROM eOperateCompCredit AS Credit
				LEFT JOIN #UpdeOperateCompCredit AS Upddt ON Credit.wOperateCompRID = Upddt.wOperateCompRID
				WHERE Upddt.ID = @sCurCount + 1
					AND Credit.wStatus = 'O'

				INSERT INTO eOperateCompCredit (
					RowID,
					wOperateCompRID,
					wPeriodCodeIn,
					wDate,
					wCurDateTime,
					wCredit,
					wCreditBal,
					wStatus,
					wCurrCode,
					wFxRate,
					wCreditHKD,
					wCreditBalHKD,
					wUpdBy,
					wUpdDt,
					wRemark
					)
				SELECT @sStartRID + @sCurCount AS RowID,
					wOperateCompRID,
					wPeriodCodeIn,
					wDate,
					wCurDateTime,
					wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3 AS wCredit,
					(wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3) + @wBal AS wCreditBal,
					'O' AS wStatus,
					'HKD' AS wCurrCode,
					1 AS wFxRate,
					wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3 AS wCreditHKD,
					(wCapitalHKD * CASE WHEN wRowStatus IN ('MODIFYR', 'DELETE') THEN wOrgRatio * 1 ELSE wRatio * - 1 END / 100 * 3) + @wBal AS wCreditBalHKD,
					wUpdBy,
					wUpdDt,
					CASE WHEN wRowStatus = 'INSERT' THEN N'單號:' + @sOperateTranRefNo + N'- 新增' WHEN wRowStatus = 'MODIFYR' THEN N'單號:' + wRefNo + N'- 修改' WHEN wRowStatus = 'DELETE' THEN N'單號:' + wRefNo + N'- 刪除' ELSE N'單號:' + wRefNo + N'- 修改' END AS wRemark
				FROM #UpdeOperateCompCredit
				WHERE ID = @sCurCount + 1

				SET @sCurCount = @sCurCount + 1
			END

			-----------------------------------------------------------------------------------------------------
			--Delete Temp Table
			IF object_id('tempdb..#UpdOperateTranComp') IS NOT NULL
				DROP TABLE #UpdOperateTranComp

			IF object_id('tempdb..#OrgOperateTranComp') IS NOT NULL
				DROP TABLE #OrgOperateTranComp

			IF object_id('tempdb..#UpdeOperateCompCredit') IS NOT NULL
				DROP TABLE #UpdeOperateCompCredit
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

		SELECT @sOccupiedPercentage = SUM(wRatio)
		FROM eOperateTranComp
		WHERE wOperateTranRID = @sOperateTranRID;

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
			wMutiplyPercentage = ISNULL(otd.wMutiplyPercentage, 0),
			wStatus = CASE 
            			WHEN wLastStatusOperate IS NULL THEN '1' -- Case: 第一場就取消
						WHEN wLastStatusOperate = '1' OR (wLastStatusOperate ='6' AND wLastStatusPlace='2') OR wLastStatusOperate = '9' THEN '1' 
						WHEN wLastStatusOperate BETWEEN 2 AND 5 OR (wLastStatusOperate ='6' AND wLastStatusPlace='1') THEN '2'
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
        			@sOperateTranDtlRID, wSPIOURID, wSPIOURefNo, wIOURID, wIOUType, wIOURefNo, @sOperateTranUpdBy, @sOperateTranUpdDt 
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

		SET @pRtnCode = 0;
		SET @pTranDtRid = @sOperateTranDtlRID;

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

	EXEC sp_xml_removedocument @sDocHandleLookUp

	EXEC sp_xml_removedocument @sDocHandleCompany

	IF object_id('tempdb..#sOperateTranDtl') IS NOT NULL
				DROP TABLE #sOperateTranDtl

	IF object_id('tempdb..#sOperateTranComp') IS NOT NULL
				DROP TABLE #sOperateTranComp

	IF object_id('tempdb..#sOperateTranIOU') IS NOT NULL
				DROP TABLE #sOperateTranIOU

	IF object_id('tempdb..#sOperateTranCustHis') IS NOT NULL
				DROP TABLE #sOperateTranCustHis

	IF object_id('tempdb..#sKeyValue') IS NOT NULL
				DROP TABLE #sKeyValue
				
END
