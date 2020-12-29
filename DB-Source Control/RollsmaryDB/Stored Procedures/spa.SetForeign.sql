SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetForeign] (
	@pXMLForeignTranDtl		   XML,
	@pXMLForeignTranAgentLst	   XML,
	@pXMLForeignTranDtlInOut	   XML,
	@pMainCompNo			   INT,
	@pNonceToken			   VARCHAR(64), 
	@pErrCode				   INT = 0 OUTPUT,
	@pErrMsg				   NVARCHAR(200) OUTPUT
	
)
AS
BEGIN
SET NOCOUNT ON;
SET XACT_ABORT ON;

	DECLARE
		@sGUID						VARCHAR(30),
		@sThisTableName				VARCHAR(50) = 'eForeign', -- For RowID
		@sBeginTranCount				INT = 0,
		@sRecCount					INT = 0,
		@sRuningIndex				INT = 1,
		@sRowID					BIGINT = 0,
		@sDocHandleForeignTranDtl		INT,
		@sDocHandleForeignTranAgent	INT,		
		@sDocHandleForeignTranDtlInOut	INT,
		@sNow						DATETIME2(7) = dbo.fnUTC8Now(),          
		@sXMLStr					NVARCHAR(MAX)	-- For Update Record



	DECLARE @sReturnRowID TABLE (
		RowID		BIGINT,
		wRefNo	VARCHAR(20)
	)
	--SELECT * FROM @sReturnRowID RETURN 
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '', @sGUID = dbo.fnGetGuid(0, 'SFN')--FORMAT(@sNow,'yyyyMMddHHmmssfff')
	    
	EXEC sp_xml_preparedocument @sDocHandleForeignTranDtl OUTPUT, @pXMLForeignTranDtl
	EXEC sp_xml_preparedocument @sDocHandleForeignTranAgent OUTPUT, @pXMLForeignTranAgentLst
	EXEC sp_xml_preparedocument @sDocHandleForeignTranDtlInOut OUTPUT, @pXMLForeignTranDtlInOut

	SELECT
		*
	INTO #sForeignTranDtl
	FROM OPENXML (@sDocHandleForeignTranDtl, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wForeignTranRID BIGINT, wSeqNo INT, wCompNo INT, wCageCodeIn varchar(14), wCurDateTime DATETIME2, wDate DATETIME2, wShift NVARCHAR(1), 
		wGunterID NVARCHAR(30), wPeriodCodeIn varchar(14), wGameSite varchar(30),wGameSiteTax NUMERIC(18, 4), wAgentCodeIn varchar(14),  wRollTranNo varchar(14),  wCommType VARCHAR(5),
		wCommRate NUMERIC(18, 4), wTableName NVARCHAR(50), wPlayType VARCHAR(10),wRemark NVARCHAR(1000), wStatusPlace VARCHAR(5), wStatusForeign VARCHAR(5), wStatusSMS VARCHAR(5),
		wCapital NUMERIC(18, 4), wCapitalThisGame NUMERIC(18, 4), wCapitalTemp NUMERIC(18, 4), wCapitalTempSMS NUMERIC(18, 4), wCapitalCurrCode varchar(3), wCapitalFxRate NUMERIC(12,6), wCustAmount NUMERIC(18, 4), 
		wCustCurrCode varchar(3), wCustFxRate NUMERIC(12,6),wSettleCurrCode varchar(3) ,wAmount NUMERIC(18, 4), wRolling NUMERIC(18, 4), wWinLoss NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2,
		wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30),  wUpdCName NVARCHAR(30), 
		wUpdEName NVARCHAR(40), wCustomerRID BIGINT, wttlRolling NUMERIC(18, 4), wttlWinLose NUMERIC(18, 4), wttlCapital NUMERIC(18, 4), wRefNo varchar(20), wHRowID BIGINT,
		wCustCName NVARCHAR(30), wGameSiteName NVARCHAR(50), wIntroducerAgentCName NVARCHAR(30),wNewGameSite VARCHAR(50), wStartBy BIGINT, wEndBy BIGINT, wSendAgentSMS VARCHAR(1),
		wSPIOURefNo varchar(15), wOpenBalance NUMERIC(18, 4), wOpenBalanceRemark NVARCHAR(500),            
		wGunterLogin NVARCHAR(30), wGunterPassword NVARCHAR(30), wExternalAgentCodeName NVARCHAR(100),
		wFollowStaff NVARCHAR(100), wFollowStaffTel NVARCHAR(100), wCapitalFxRateDiv NUMERIC(12,6), wCustFxRateDiv NUMERIC(12,6), wCapitalTempRemark NVARCHAR(100), wMainDailySeqNo int,
		wCustToCompFxRate NUMERIC(12,6), wCustToCompFxRateDiv NUMERIC(12,6),
		wCapitalToCompFxRate NUMERIC(12,6), wCapitalToCompFxRateDiv NUMERIC(12,6),
		wCompCommRate NUMERIC(18, 4), wCompDrinkRate NUMERIC(18, 4), wCompDiscountRebateRate NUMERIC(18, 4),
		wOnTableCapitalAmt NUMERIC(18, 4),
		wIsAdminMode VARCHAR(10),
		wForeignType NVARCHAR(2),wForeignTourNo NVARCHAR(20),
		wCurrCode varchar(3),wCountryCode NVARCHAR(50),wGameSiteCode VARCHAR(30),
		wAddCustType VARCHAR(1),
		wCapitalType NVARCHAR(15),
		wDrinkRate NUMERIC(18, 4),wDiscountRebateRate NUMERIC(18, 4), wCreditDay NUMERIC(18, 4),wExpense NUMERIC(18, 4),wCashOut NUMERIC(18, 4), wAirTicketRebate NUMERIC(18, 4),
		wCustExtID NVARCHAR(20),wCustExtName NVARCHAR(50),
		wInDateTime DATETIME2(7), wOutDateTime DATETIME2(7), wAuthBy BIGINT,wPoint NUMERIC(18, 4), wCreditExpireDate DATETIME2, wQuickRepayDay INT, 
		wQuickRepayExpireDate DATETIME2, wQuickRepayCommRebateRate NUMERIC(12,6), wForeignCashRollQuickRepayRebateRate NUMERIC(12,6),
		wGambleTableDownAmt NUMERIC(18, 4), wGambleTableUpAmt NUMERIC(18, 4), wCapitalTmpStr VARCHAR(200), wIsTourFinish CHAR(1), wIsTurnoverTran CHAR(1)
	)
        
	SELECT
		*
	INTO #sForeignTranAgent
	FROM OPENXML (@sDocHandleForeignTranAgent, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wForeignTranRID BIGINT, wAgentCodeIn varchar(14), wParticipantName NVARCHAR(40), wParticipantType NVARCHAR(15), 
		wRatio NUMERIC(18, 4), wCommRate NUMERIC(18, 4), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), RecordState VARCHAR(1)
	)        

	SELECT
		*
	INTO #sForeignTranDtlInOut
	FROM OPENXML (@sDocHandleForeignTranDtlInOut, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wForeignTranDtlRID BIGINT, wCurDateTime DATETIME2,wInOutType NVARCHAR(5),wAmount NUMERIC(18,4),
		wCustFxRate NUMERIC(12,6),wCustFxRateDiv NUMERIC(12,6),wCustToCompFxRate NUMERIC(12,6), wCustToForeignSiteFxRate NUMERIC(12,6),
		wCustomerRID BIGINT,wCustName NVARCHAR(50),wCustExtID NVARCHAR(25),wCustExtName NVARCHAR(50),wForeignTourNo NVARCHAR(20),
		wCustToCompFxRateDiv NUMERIC(12,6), wCustToForeignSiteFxRateDiv NUMERIC(12,6),
		wRemark NVARCHAR(500), wUpdBy BIGINT, wUpdDt DATETIME2, wCName NVARCHAR(50), wExpType NVARCHAR(5), RecordState VARCHAR(1)
	)


	DECLARE
		@sForeignTranRID					BIGINT,
		@sForeignTranDtlRID					BIGINT,
		@sForeignTranDtlSeqNo				INT,
	   
		@sForeignCompCommRate				NUMERIC(18, 4),
		@sForeignCompDrinkRate				NUMERIC(18, 4),		
		@sForeignCompDiscountRebateRate		NUMERIC(18, 4),
	   
		@sForeignTranSPIOURefNo 			varchar(15) = '',
		@sDtlIsAdminMode					VARCHAR(10) = 'N',        

		@sTranCompNo						INT,	   
		@sForeignTourNo						VARCHAR(20),
		@sCapital							NUMERIC(18, 4),
		@sCapitalType						VARCHAR(15),
		@sAddCustType						VARCHAR(1),
		@sCustomerRID						BIGINT,	   
		@sCustExtID							NVARCHAR(20),
		@sUpdBy								BIGINT,
		@sAuthBy							BIGINT,
		@sIsNew								CHAR(1) = 'N',
		@sAgentCodeIn						VARCHAR(14),
		@sDate								DATE,
		@sCompNo							INT,
		@sCageCodeIn						VARCHAR(14),
		@sCustCurrCode_Old					VARCHAR(3) = '',
		@sCustCurrCode						VARCHAR(3) = '',
		@sSettleCurrCode_Old				VARCHAR(3) = '',
		@sSettleCurrCode					VARCHAR(3) = '',
		@sRecalRollDay						VARCHAR(1) = 'N',
		@sIsTurnoverTran					CHAR(1) = 'N';
	
	Create Table #tempForeignTourDtl(
		RowID bigint,	
		wForeignTranRID		bigint,
		wForeignTourRID		bigint,
		wCapitalType		VARCHAR(15),
		wCapitalAmt			numeric(18,4) default 0,
		wCustomerRid		bigint,
		wCustName			NVARCHAR(30),
		wCustExtID			NVARCHAR(20),
		wCustExtName		NVARCHAR(30),
		wForeignTranRefNo	varchar(20),
		wGameSiteCode		varchar(30),
		wForeignTourNo		VARCHAR(20),
		wTourType			VARCHAR(10)
	)
	   
	-- Set Default Value for non-nullable column
	UPDATE
		#sForeignTranDtl
	SET  
		wFollowStaffTel = ISNULL(wFollowStaffTel, ''),
		wCapitalThisGame = ISNULL(wCapitalThisGame, 0),
		wCapitalTempRemark = ISNULL(wCapitalTempRemark, '')

	SELECT 
		@sUpdBy = wUpdBy,
		@sAuthBy = wAuthBy,
		@sAddCustType = wAddCustType,
		@sCapitalType = wCapitalType,
		@sForeignTourNo = wForeignTourNo,
		@sForeignTranRID = wForeignTranRID,
		@sForeignTranDtlRID = RowID,
		@sForeignTranDtlSeqNo = wSeqNo,
		@sCustExtID = wCustExtID,	   
		@sDtlIsAdminMode = wIsAdminMode,
		@sTranCompNo = wCompNo,
		@sCapital = wCapital,
		@sCustomerRID = wCustomerRID,
		@sAgentCodeIn = wAgentCodeIn,
		@sDate = wDate,
		@sCompNo = wCompNo,
		@sCageCodeIn = wCageCodeIn,
		@sCustCurrCode = wCustCurrCode,
		@sSettleCurrCode = wSettleCurrCode,
		@sIsTurnoverTran = wIsTurnoverTran
	FROM #sForeignTranDtl
	
	BEGIN TRY
	-------------------------------------------------------------------------------------------------------------------------------------
	--To check the tour has added customer or not
	IF (@sAddCustType = 'Y') 
	BEGIN
	DECLARE @TourCustCount INT
	SET @TourCustCount = (SELECT count(*) FROM mForeignTourDtl mDtl
				INNER JOIN mForeignTour m ON m.RowId =  mDtl.wForeignTourRID
				LEFT JOIN mCustomer mc ON mDtl.wCustomerRid = mc.rowId  
				WHERE m.wForeignTourNo = @sForeignTourNo and mDtl.wStatus = 'O')
		
		IF (@TourCustCount = 0)
		BEGIN
			SET @pErrMsg = 'NOCUSTEXIST';
				 
		END	
	END
	
	---------------------------------------------------------------------------------------------------------------------------------------------------
	--to Check the new added customer or new changed customer takes part in the tour or not

	IF (@sAddCustType = 'N') 
	BEGIN
		DECLARE @CustCount INT
		SET @CustCount = (
			SELECT Count(*) FROM mForeignTourDtl mDtl 
			left join mForeignTour m on m.RowId =  mDtl.wForeignTourRID
			left join mCustomer mc on mDtl.wCustomerRid = mc.rowId  
			WHERE 
				m.wForeignTourNo = @sForeignTourNo  and 
				((isnull(@sCustomerRID,0) != 0 and mDtl.wCustomerRid = @sCustomerRID) 
				or (isnull(@sCustExtID,'') != '' and mDtl.wCustExtID = @sCustExtID)) and mDtl.wStatus = 'O')

		IF (@CustCount = 0 and (@sCustomerRID != 0 or @sCustExtID != ''))
		BEGIN
			DECLARE @ForeignTourRID bigint
			SET @ForeignTourRID = (SELECT rowID FROM mForeignTour WHERE wForeignTourNo = @sForeignTourNo)
			
			set @sRowID = 0;

			--------- Add Foreign Tour ------------
			SET @sXMLStr = '';
			SET @sXMLStr = (select
				wForeignTourRID = @ForeignTourRID
				,wCustomerRid = f.wCustomerRID
				,wCapitalAmt = f.wCapital
				,wRemark = f.wRemark
				,wUpdBy = @sUpdBy
				,wUpdDt = @sNow
				,wCapitalType = f.wCapitalType
				,wStatus = 'O'
				,wCustExtID = f.wCustExtID
				,wCustExtName = f.wCustExtName
			from #sForeignTranDtl f
			FOR XML RAW('Record'), ROOT('DataSet'))

			------------ EXEC Insert mForeignTourDtl -------------------------
			EXEC spa.SetForeignTourDtl @sXMLStr, 'I', @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
			END
		END
	END
	---------------------------------------------------------------------------------------------------------------------------------------------------
	
	-----------------------------------------------------------------------------------------------------------------------------------------------	
	--to Create a List which contain the tour customer information
	if ((isnull(@sForeignTranRID,'') = '' ) or (@sForeignTranRID = 0))
	BEGIN
		if (@sAddCustType = 'Y') --'Y' For add the whole foreign customer in the tour list in once time process
		BEGIN
			--- Auto Add Whole Tour Customer Opening Detail
			INSERT INTO #tempForeignTourDtl (
				RowId, 
				wForeignTranRID, 
				wForeignTourRID, 
				wCapitalType, 
				wCapitalAmt, 
				wForeignTranRefNo, 
				wCustomerRid, 
				wCustName, 
				wGameSiteCode, 
				wForeignTourNo,
				wTourType,
				wCustExtID,
				wCustExtName)
			SELECT 
				mDtl.RowId, 
				0, 
				mDtl.wForeignTourRID, 
				mDtl.wCapitalType, 
				mDtl.wCapitalAmt, 
				'', 
				mDtl.wCustomerRid, 
				mc.wCustCName, 
				m.wGameSite, 
				m.wForeignTourNo, 
				m.wTourType, 
				mDtl.wCustExtID, 
				mDtl.wCustExtName
			FROM
				mForeignTourDtl mDtl 
			INNER JOIN mForeignTour m
				ON m.RowId = mDtl.wForeignTourRID
			LEFT JOIN mCustomer mc
				ON mDtl.wCustomerRid = mc.rowId
			WHERE 
				m.wForeignTourNo = @sForeignTourNo
				AND mDtl.wStatus = 'O';      
                         
			UPDATE #sForeignTranDtl SET wStatusForeign = '2'
		END
		ELSE if (@sAddCustType = 'N') --'N' For add an individual customer
		BEGIN		
			INSERT INTO #tempForeignTourDtl (
				RowId, 
				wForeignTranRID, 
				wForeignTourRID, 
				wCapitalType, 
				wCapitalAmt, 
				wForeignTranRefNo, 
				wCustomerRid, 
				wCustName, 
				wGameSiteCode, 
				wForeignTourNo, 
				wTourType, 
				wCustExtID, 
				wCustExtName)
			SELECT 
				mDtl.RowId , 
				0 , 
				mDtl.wForeignTourRID , 
				@sCapitalType , 
				@sCapital , 
				'' , 
				mc.RowID , 
				mc.wCustCName , 
				m.wGameSite , 
				m.wForeignTourNo , 
				m.wTourType , 
				mDtl.wCustExtID , 
				mDtl.wCustExtName
			FROM
				mForeignTourDtl mDtl 
			LEFT JOIN mForeignTour m
				ON m.RowId = mDtl.wForeignTourRID
			LEFT JOIN mCustomer mc
				ON mDtl.wCustomerRid = mc.rowId
			WHERE 
				m.wForeignTourNo = @sForeignTourNo
				AND (ISNULL( @sCustomerRID , 0) != 0
				AND mDtl.wCustomerRid = @sCustomerRID
				OR ISNULL(@sCustExtID , '') != ''
				AND mDtl.wCustExtID = @sCustExtID)
				AND mDtl.wStatus = 'O';
				 
		END

		----------------------------------------------------------------------------------------------------
		DECLARE @cuRowId BIGINT
		DECLARE cuForeignTour CURSOR local static read_only		
		FOR 
		SELECT RowId 
			FROM #tempForeignTourDtl 
			WHERE wForeignTourNo = @sForeignTourNo  ORDER BY RowId
								
		OPEN cuForeignTour
		FETCH NEXT FROM cuForeignTour INTO @cuRowId 
		WHILE (@@FETCH_STATUS = 0)
		BEGIN			
			declare @sTmpRtnForeignTranRefNo varchar(15) = ''

			-- 2018-12-24：R#54391雙面轉碼RefNo Like 'TTA000001'
			IF @sIsTurnoverTran = 'Y'
			BEGIN
			    IF NOT EXISTS(SELECT 1 FROM sys.objects WHERE OBJECT_ID = OBJECT_ID('seqeTurnoverTranRefNo') AND type = 'SO') BEGIN
			        CREATE SEQUENCE seqeTurnoverTranRefNo START WITH 1 INCREMENT BY 1 MAXVALUE 99999999999999
			    END

			    SET @sTmpRtnForeignTranRefNo = 'TTA' + FORMAT(NEXT VALUE FOR dbo.seqeTurnoverTranRefNo, '000000')
			END
			ELSE
			BEGIN
			    exec dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'F_TRAN', @sTmpRtnForeignTranRefNo output;
			END

			update #tempForeignTourDtl set wForeignTranRefNo = @sTmpRtnForeignTranRefNo where rowId = @cuRowId

			FETCH NEXT FROM cuForeignTour INTO @cuRowId 
		END
		CLOSE cuForeignTour
		DEALLOCATE cuForeignTour

	END
	ELSE
	BEGIN
		INSERT INTO #tempForeignTourDtl (
			RowId,
			wForeignTranRID,
			wForeignTourRID,
			wCapitalType,
			wCapitalAmt,
			wForeignTranRefNo,
			wCustomerRid,
			wCustName,
			wGameSiteCode,
			wForeignTourNo,
			wTourType,
			wCustExtID,
			wCustExtName)
			SELECT 
			mDtl.RowID,
			mDtl.wForeignTranRID,
			m.RowID,
			mDtl.wCapitalType,
			mDtl.wCapital,
			mDtl.wRefNo,
			mDtl.wCustomerRid,
			mc.wCustCName,
			m.wGameSite,
			m.wForeignTourNo,
			m.wTourType,
			mDtl.wCustExtID,
			mDtl.wCustExtName
		FROM
		#sForeignTranDtl mDtl 
		INNER JOIN mForeignTour m
			ON m.wForeignTourNo = mDtl.wForeignTourNo
		LEFT JOIN mCustomer mc
			ON mDtl.wCustomerRid = mc.rowId
		WHERE 
			mDtl.wForeignTourNo = @sForeignTourNo
			AND (ISNULL ( @sCustomerRID , 0) != 0
			AND mDtl.wCustomerRid = @sCustomerRID
			OR ISNULL ( @sCustExtID , '') != ''
			AND mDtl.wCustExtID = @sCustExtID);
		
        -- 2019-01-09: 由單面轉碼 --> 雙面轉碼、由雙面轉碼 --> 單面轉碼，RefNo要跟住一齊轉	
        ---------------------------------------------------------------------------------------------------
        --IF EXISTS (SELECT 1 FROM #sForeignTranDtl)
        --BEGIN
        --    DECLARE @vRefNo VARCHAR(15),
        --            @vRowID BIGINT;

        --    DECLARE curForeignTran CURSOR LOCAL STATIC READ_ONLY
        --    FOR SELECT RowID FROM #sForeignTranDtl;
								
        --    OPEN curForeignTran;
        --    FETCH NEXT FROM curForeignTran INTO @vRowID; 

        --    WHILE (@@FETCH_STATUS = 0)
        --    BEGIN
        --        SET @vRefNo = (SELECT TOP(1) wRefNo FROM #sForeignTranDtl WHERE RowID = @vRowID);

        --        IF @sIsTurnoverTran = 'Y'
        --        BEGIN
        --            IF @vRefNo NOT LIKE 'TTA%'
        --            BEGIN
        --                IF NOT EXISTS(SELECT 1 FROM sys.objects WHERE OBJECT_ID = OBJECT_ID('seqeTurnoverTranRefNo') AND type = 'SO') 
        --                BEGIN
        --                    CREATE SEQUENCE seqeTurnoverTranRefNo START WITH 1 INCREMENT BY 1 MAXVALUE 99999999999999
        --                END

        --                SET @vRefNo = 'TTA' + FORMAT(NEXT VALUE FOR dbo.seqeTurnoverTranRefNo, '000000')
        --            END;
        --        END
        --        ELSE
        --        BEGIN
        --            IF @vRefNo LIKE 'TTA%'
        --            BEGIN
        --                EXEC dbo.spaGetAutoGenRefNo -1, @sTranCompNo, 'F_TRAN', @vRefNo OUTPUT;
        --            END
        --        END

        --        UPDATE #sForeignTranDtl SET wRefNo = @vRefNo WHERE RowID = @vRowID

        --        FETCH NEXT FROM curForeignTran INTO @vRowID;
        --    END;

        --    CLOSE curForeignTran;
        --    DEALLOCATE curForeignTran;
        --END;
        ---------------------------------------------------------------------------------------------------
        -- END 2019-01-09: 由單面轉碼 --> 雙面轉碼、由雙面轉碼 --> 單面轉碼，RefNo要跟住一齊轉	
	END
	-------------------------------------------------------------------------------------------------------------------------------------------------

	--select * from #tempForeignTourDtl return
	SELECT 
		@sForeignCompCommRate = MAX(wCompCommRate), 
		@sForeignCompDrinkRate = MAX(wCompDrinkRate), 
		@sForeignCompDiscountRebateRate= MAX(wCompDiscountRebateRate) 
	FROM #sForeignTranDtl;   

	-------------------------------------------------------------------------------------------------------------------------------------	

	SELECT TOP 1 
		eftdr.RowID ,
		eftdr.wForeignTranDtlRID ,
		eftdr.wCapitalType ,
		eftdr.wCapital ,
		eftdr.wRolling ,
		eftdr.wCommRate ,
		eftdr.wUpdBy ,
		eftdr.wUpdDt,
		'U' AS RecordState
	INTO #sForeignTranDtlRoll
	FROM dbo.eForeignTranDtlRoll eftdr
	INNER JOIN #sForeignTranDtl sftd
		ON sftd.RowID = eftdr.wForeignTranDtlRID


	-- If wStatusForeign = 2, save wUpdBy to wStartBy, if =5, save to wEndBy
	UPDATE
		#sForeignTranDtl
	SET
		wStartBy = CASE WHEN wStatusForeign = '2' THEN wUpdBy ELSE wStartBy END,
		wEndBy = CASE WHEN wStatusForeign = '6' THEN wUpdBy ELSE wEndBy END

	UPDATE
		tmp
	SET
		wStatusPlace = '2',
		wStatusForeign = CASE wStatusForeign 
					WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
			WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
			WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
					ELSE wStatusForeign END,
		wCapital = CASE WHEN wStatusForeign IN ('5', '12') THEN wCapital + ISNULL(wCapitalTemp, 0) ELSE wCapital END,
		--wCapitalThisGame = CASE WHEN wStatusForeign = '5' THEN wCapitalThisGame + wCapitalTemp ELSE wCapitalThisGame END,  --OP#796
		wCapitalTempSMS = IIF(wStatusForeign = 12, 0, ISNULL(wCapitalTempSMS, 0)) + (CASE WHEN wStatusForeign IN ('5', '12') THEN wCapitalTemp ELSE 0 END),
		wRemark = CASE WHEN wStatusForeign IN ('5', '12') THEN 
				CONCAT(ISNULL(wRemark + CHAR(13), ''), N'加彩', FORMAT(wCapitalTemp / 10000,'#,###0.####'), N'萬, ', wCapitalTempRemark) 
			ELSE wRemark END,
		wCapitalTmpStr = CASE WHEN wStatusForeign IN ('5', '12') THEN 
			(CASE WHEN wCapitalTmpStr = '' THEN '' ELSE wCapitalTmpStr + '+' END) + FORMAT(wCapitalTemp / 10000,'#,###0.####') ELSE wCapitalTmpStr END
	FROM 
		#sForeignTranDtl tmp 
	WHERE
		tmp.wForeignTranRID = (select top 1 wForeignTranRID from #sForeignTranDtl)
				
	UPDATE sftdr
	SET 
		sftdr.wCapital = CASE WHEN wStatusForeign IN ('5', '12') THEN sftdr.wCapital + sftd.wCapitalTemp ELSE sftd.wCapital END,
		sftdr.wRolling = sftd.wRolling
	FROM #sForeignTranDtlRoll sftdr
	INNER JOIN #sForeignTranDtl sftd
		ON sftd.RowID = sftdr.wForeignTranDtlRID
		 
			   
	-- 加完彩清番個數佢
	UPDATE
		tmp
	SET 
		wCapitalTemp = 0,
		wCapitalTempRemark = ''
	FROM 
		#sForeignTranDtl tmp 
	LEFT JOIN mCompany c 
		ON tmp.wGameSite = c.wCompNo
	WHERE
		c.wCompNo IS NULL 
	-- END NOT suncity cage 外場 OR 沒有太股佔成 ------------------------------------------------------------------
            
	SELECT @sForeignTranRID = wForeignTranRID FROM #sForeignTranDtl

	IF @sBeginTranCount = 0 BEGIN
	BEGIN TRAN
	END
    	
	-- New
	-- eForeignTran, suppose only 1 row data for each call -------------------------------------------------
	IF (SELECT COUNT(*) FROM #sForeignTranDtl WHERE wForeignTranRID = 0) > 0 
	BEGIN
	DECLARE @sRtnForeignTranRefNo BIGINT

		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			wCompNo = f.wCompNo,
			wCageCodeIn = f.wCageCodeIn,
			wCurDateTime = @sNow,
			wDate = @sNow,
			wShift = f.wShift,
			wPeriodCodeIn = f.wPeriodCodeIn,
			wAgentCodeIn = f.wAgentCodeIn,
			wStatus = CASE WHEN f.wStatusForeign = '1' THEN '1' ELSE '2' END,
			wStatusSMS = 'O',
			wCapital = ftd.wCapitalAmt,
			wRolling = 0,
			wWinLoss = 0,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			wRefNo = ftd.wForeignTranRefNo,
			wStartDate = f.wDate,
			--wEndDate,
			wLastSeqNo = 1,
			wForeignType = f.wForeignType,
			wForeignTourNo = @sForeignTourNo,
			wCurrCode = f.wCurrCode,
			wGameSiteCode = ftd.wGameSiteCode,
			wCustomerRID = ftd.wCustomerRID,
			wCustCName = ftd.wCustName,
			wCustExtID = ftd.wCustExtID,
			wCustExtName = ftd.wCustExtName,
			wCompCommRate = f.wCompCommRate,
			wCompDrinkRate = f.wCompDrinkRate,
			wCompDiscountRebateRate = f.wCompDiscountRebateRate
		FROM
		#sForeignTranDtl f 
		INNER JOIN #tempForeignTourDtl ftd
			ON ftd.wForeignTourNo = f.wForeignTourNo
		ORDER BY ftd.rowID
		FOR XML RAW('Record'), ROOT('DataSet'))
            
		--------------------EXEC INSERT ForeignTran --------------------------
		EXEC spa.SetForeignTran @sXMLStr, 'I', @pMainCompNo, @pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;    
		
		UPDATE t SET t.wForeignTranRID = e.RowID FROM #tempForeignTourDtl t
		INNER JOIN eForeignTran e on e.wRefNo = t.wForeignTranRefNo 
            
		SET @sForeignTranRID = @sRowID
	END
        
	IF ISNULL(@sForeignTranDtlRID, 0) = 0 
	BEGIN -- 新增ForeignTranDtl
		SELECT @sForeignTranDtlSeqNo = MAX(wSeqNo) FROM eForeignTranDtl WHERE RowID = @sForeignTranDtlRID
		SET @sForeignTranDtlSeqNo = ISNULL(@sForeignTranDtlSeqNo, 0)
		SET @sIsNew = 'Y'
                
		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			wForeignTranRID = ftd.wForeignTranRID, 
			wSeqNo = f.wSeqNo, 
			wCompNo = f.wCompNo, 
			wCageCodeIn = wCageCodeIn, 
			wCurDateTime = @sNow, 
			wDate = @sNow,
			wShift = f.wShift, 
			wGunterID = f.wGunterID,
			wPeriodCodeIn = f.wPeriodCodeIn, 
			wGameSite = ftd.wGameSiteCode, 
			wGameSiteTax = f.wGameSiteTax,
			wAgentCodeIn = f.wAgentCodeIn, 
			wRollTranNo = f.wRollTranNo, 
			wCommType = f.wCommType,
			wCommRate = f.wCommRate,
			wTableName = f.wTableName,
			wPlayType = f.wPlayType,
			wRemark = ISNULL(f.wRemark, ''), 
			wStatusPlace = f.wStatusPlace,
			wStatusForeign = f.wStatusForeign, 
			wStatusSMS = '0', 
			wCapital = CASE WHEN f.wAddCustType = 'Y' THEN ftd.wCapitalAmt ELSE f.wCapital END, 
			wCapitalTemp = f.wCapitalTemp,
			wCapitalTempSMS = f.wCapitalTempSMS,
			wCapitalThisGame = f.wCapitalThisGame,
			wCapitalCurrCode = f.wCapitalCurrCode, 
			wCapitalFxRate = f.wCapitalFxRate, 
			wCustAmount = f.wCustAmount, 
			wCustCurrCode = f.wCustCurrCode, 
			wCustFxRate = f.wCustFxRate,
			wSettleCurrCode = f.wSettleCurrCode, 
			wAmount = (CASE WHEN f.wAmount = 0 THEN
						ftd.wCapitalAmt * dbo.fnZeroThanOneElseValue
					(f.wCapitalFxRate) * dbo.fnZeroThanOneElseValue
					(f.wCustFxRate) / dbo.fnZeroThanOneElseValue
					(f.wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue
					(f.wCustFxRateDiv) ELSE f.wAmount END),
			wRolling = f.wRolling, 
			wWinLoss = f.wWinLoss, 
			wStartBy = f.wStartBy, 
			wEndBy = f.wEndBy, 
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow, 
			wSendAgentSMS = f.wSendAgentSMS, 
			wOpenBalance = f.wOpenBalance, 
			wOpenBalanceRemark = f.wOpenBalanceRemark,
			wGunterLogin = f.wGunterLogin, 
			wGunterPassword = f.wGunterPassword, 
			wExternalAgentCodeName = f.wExternalAgentCodeName, 
			wFollowStaff = f.wFollowStaff, 
			wFollowStaffTel = f.wFollowStaffTel,
			wCapitalFxRateDiv = f.wCapitalFxRateDiv, 
			wCustFxRateDiv = f.wCustFxRateDiv, 
			wCapitalTempRemark = f.wCapitalTempRemark, 
			wCustToCompFxRate = f.wCustFxRate, 
			wCustToCompFxRateDiv = f.wCustFxRateDiv, 
			wCapitalToCompFxRate = f.wCapitalFxRate, 
			wCapitalToCompFxRateDiv = f.wCapitalFxRateDiv, 
			wOnTableCapitalAmt = f.wOnTableCapitalAmt,
			wCapitalType = ftd.wCapitalType,
			wDrinkRate = f.wDrinkRate, 
			wDiscountRebateRate = f.wDiscountRebateRate, 
			wCreditDay = f.wCreditDay, 
			wExpense = f.wExpense, 
			wCashOut = f.wCashOut, 
			wAirTicketRebate = f.wAirTicketRebate, 
			wInDateTime = f.wInDateTime, 
			wOutDateTime = f.wOutDateTime, 
			wAuthBy = f.wAuthBy,
			wPoint = f.wPoint,
			wCreditExpireDate = f.wCreditExpireDate,
			wQuickRepayDay = f.wQuickRepayDay,
			wQuickRepayExpireDate = f.wQuickRepayExpireDate,
			wQuickRepayCommRebateRate = f.wQuickRepayCommRebateRate,
			wForeignCashRollQuickRepayRebateRate = f.wForeignCashRollQuickRepayRebateRate,
			wGambleTableDownAmt = f.wGambleTableDownAmt,
			wGambleTableUpAmt = f.wGambleTableUpAmt,
			wCapitalTmpStr = f.wCapitalTmpStr,
			wIsTourFinish = f.wIsTourFinish,

			wAddCustType = f.wAddCustType
		FROM
		#sForeignTranDtl f 
		INNER JOIN #tempForeignTourDtl ftd
			ON ftd.wForeignTourNo = f.wForeignTourNo
		FOR XML RAW('Record'), ROOT('DataSet'))

		--------------------EXEC INSERT ForeignTranDtl --------------------------
		EXEC spa.SetForeignTranDtl @sXMLStr, 'I', @pMainCompNo, @pNonceToken, 'N', @sRowID output, @pErrCode output, @pErrMsg output;
			
		SET @sForeignTranDtlRID = @sRowID
		UPDATE t SET RowID = @sRowID FROM #sForeignTranDtl t
		
	END
	ELSE BEGIN -- 修改ForeignTranDtl
        	
		SELECT @sForeignTranRID = wForeignTranRID FROM #sForeignTranDtl;
		SET @sIsNew = 'N';

		SELECT 
			@sCustCurrCode_Old = eftd.wCustCurrCode, 
			@sSettleCurrCode_Old = eftd.wSettleCurrCode 
		FROM dbo.eForeignTranDtl eftd
		WHERE eftd.RowID = @sForeignTranDtlRID
            
		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = ot.RowID,
			wCompNo = ot.wCompNo,
			wCageCodeIn = ot.wCageCodeIn,
			wCurDateTime = ot.wCurDateTime,
			wDate = ot.wDate,
			wShift = ot.wShift,
			wPeriodCodeIn = ot.wPeriodCodeIn,
			wForeignTourNo = ot.wForeignTourNo,
			wRefNo = ot.wRefNo,
			-- wRefNo = ISNULL(otd.wRefNo, ot.wRefNo), -- 2019-01-09: 由單面轉碼 --> 雙面轉碼、由雙面轉碼 --> 單面轉碼，RefNo要跟住一齊轉	
			wSPIOURefNo = ot.wSPIOURefNo,
			wAgentCodeIn = otd.wAgentCodeIn,
			wCustomerRID = otd.wCustomerRID,
			wCustCName = ot.wCustCName,
			wForeignType = ot.wForeignType,
			wStatus = ot.wStatus,
			wStatusSMS = ot.wStatusSMS,
			wCurrCode = otd.wCurrCode,
			wCapital = otd.wCapital,
			wRolling = otd.wRolling,
			wWinLoss = otd.wWinLoss,
			wStartDate = ot.wStartDate,
			wEndDate = ot.wEndDate,
			wLastSeqNo = ot.wLastSeqNo,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			wGameSiteCode = otd.wGameSite,
			wCountryCode = ot.wCountryCode,
			wCustExtID = otd.wCustExtId,
			wCustExtName = otd.wCustExtName,
			wCompCommRate = otd.wCompCommRate,
			wCompDrinkRate = otd.wCompCommRate,
			wCompDiscountRebateRate = otd.wCompDiscountRebateRate
		FROM
			eForeignTran ot 
		INNER JOIN
			#sForeignTranDtl otd ON ot.RowID = otd.wForeignTranRID
		WHERE
			ot.wCustomerRID != otd.wCustomerRID OR
			ot.wAgentCodeIn != otd.wAgentCodeIn OR
			ot.wCapital != otd.wCapital OR
			ot.wRolling != otd.wRolling OR
			ot.wWinLoss != otd.wWinLoss OR
			ot.wCustExtID != otd.wCustExtID OR
			ot.wCompCommRate != otd.wCompCommRate OR
			ot.wCompDrinkRate != otd.wCompDrinkRate OR
			ot.wCompDiscountRebateRate != otd.wCompDiscountRebateRate OR
			isnull(ot.wGameSiteCode,0) != otd.wGameSite
			-- OR ot.wRefNo != otd.wRefNo
		FOR XML RAW('Record'), ROOT('DataSet'))
        
		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN
			--------------------EXEC Update ForeignTran --------------------------
			EXEC spa.SetForeignTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
			IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTran ERROR', 16, 1);
			END
		END

		---edit record
		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = otd.RowID,
			wForeignTranRID = tmp.wForeignTranRID,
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
			wRollTranNo = tmp.wRollTranNo,
			wCommType = tmp.wCommType,
			wCommRate = tmp.wCommRate,
			wDrinkRate = tmp.wDrinkRate,
			wDiscountRebateRate = tmp.wDiscountRebateRate,
			wTableName = tmp.wTableName,
			wPlayType = tmp.wPlayType,
			wRemark = tmp.wRemark,
			wStatusPlace = tmp.wStatusPlace,
			wStatusForeign = tmp.wStatusForeign,
			wStatusSMS = tmp.wStatusSMS,
			wCapitalType = tmp.wCapitalType,
			wCapital = tmp.wCapital,
			wCapitalThisGame = tmp.wCapitalThisGame,
			wCapitalTemp = tmp.wCapitalTemp,
			wCapitalTempSMS = tmp.wCapitalTempSMS,
			wCapitalCurrCode = tmp.wCapitalCurrCode,
			wCapitalFxRate = tmp.wCapitalFxRate,
			wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
			wCustAmount = tmp.wCustAmount,
			wCustCurrCode = tmp.wCustCurrCode,
			wCustFxRate = tmp.wCustFxRate,
			wCustFxRateDiv = tmp.wCustFxRateDiv,
			wSettleCurrCode = tmp.wSettleCurrCode,
			wAmount = tmp.wAmount,
			wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
			wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
			wCustToCompFxRate = tmp.wCustToCompFxRate,
			wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
			wRolling = tmp.wRolling,
			wWinLoss = tmp.wWinLoss,
			wSendAgentSMS = tmp.wSendAgentSMS,
			wOpenBalance = tmp.wOpenBalance,
			wOpenBalanceRemark = tmp.wOpenBalanceRemark,
			wStartBy = tmp.wStartBy,
			wEndBy = tmp.wEndBy,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			wGunterLogin = tmp.wGunterLogin,
			wGunterPassword = tmp.wGunterPassword,
			wExternalAgentCodeName = tmp.wExternalAgentCodeName,
			wFollowStaff = tmp.wFollowStaff,
			wFollowStaffTel = tmp.wFollowStaffTel,
			wCapitalTempRemark = tmp.wCapitalTempRemark,
			wMainDailySeqNo = tmp.wMainDailySeqNo,
			wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
			wExpense = tmp.wExpense,
			wCashOut = tmp.wCashOut,
			wCreditDay = tmp.wCreditDay,
			wAirTicketRebate = tmp.wAirTicketRebate,
			wInDateTime = tmp.wInDateTime,
			wOutDateTime = tmp.wOutDateTime,
			wAuthBy = tmp.wAuthBy,
			wPoint = tmp.wPoint,

			wCreditExpireDate = tmp.wCreditExpireDate,
			wQuickRepayDay = tmp.wQuickRepayDay,
			wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
			wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
			wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate,
			wGambleTableDownAmt = tmp.wGambleTableDownAmt,
			wGambleTableUpAmt = tmp.wGambleTableUpAmt,
			wCapitalTmpStr = tmp.wCapitalTmpStr,
			wIsTourFinish = tmp.wIsTourFinish
		FROM 
			eForeignTranDtl otd
		INNER JOIN #sForeignTranDtl tmp 
			ON otd.RowID = tmp.RowID
		FOR XML RAW('Record'), ROOT('DataSet'))
			
		IF ISNULL(@sXMLStr,'') != ''
		BEGIN
			--------------------EXEC Update ForeignTranDtl --------------------------
			EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
			END
		END  


		-- for sync the record -- 
		SET @sXMLStr = '';
		SET @sXMLStr = (SELECT
			RowID = otd.RowID,
			wForeignTranRID = otd.wForeignTranRID,
			wSeqNo = otd.wSeqNo,
			wCompNo = otd.wCompNo,
			wCageCodeIn = otd.wCageCodeIn,
			wCurDateTime = otd.wCurDateTime,
			wDate = otd.wDate,
			wShift = otd.wShift,
			wGunterID = otd.wGunterID,
			wPeriodCodeIn = otd.wPeriodCodeIn,
			wGameSite = otd.wGameSite,
			wGameSiteTax = otd.wGameSiteTax,
			wAgentCodeIn = otd.wAgentCodeIn,
			wRollTranNo = otd.wRollTranNo,
			wCommType = otd.wCommType,
			wCommRate = tmp.wCommRate,
			wDrinkRate = tmp.wDrinkRate,
			wDiscountRebateRate = tmp.wDiscountRebateRate,
			wTableName = otd.wTableName,
			wPlayType = otd.wPlayType,
			wRemark = otd.wRemark,
			wStatusPlace = otd.wStatusPlace,
			wStatusForeign = otd.wStatusForeign,
			wStatusSMS = otd.wStatusSMS,
			wCapitalType = otd.wCapitalType,
			wCapital = otd.wCapital,
			wCapitalThisGame = otd.wCapitalThisGame,
			wCapitalTemp = otd.wCapitalTemp,
			wCapitalTempSMS = otd.wCapitalTempSMS,
			wCapitalCurrCode = otd.wCapitalCurrCode,
			wCapitalFxRate = otd.wCapitalFxRate,
			wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
			wCustAmount = otd.wCustAmount,
			wCustCurrCode = otd.wCustCurrCode,
			wCustFxRate = otd.wCustFxRate,
			wCustFxRateDiv = otd.wCustFxRateDiv,
			wSettleCurrCode = otd.wSettleCurrCode,
			wAmount = otd.wAmount,
			wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
			wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
			wCustToCompFxRate = otd.wCustToCompFxRate,
			wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
			wRolling = otd.wRolling,
			wWinLoss = otd.wWinLoss,
			wSendAgentSMS = otd.wSendAgentSMS,
			wOpenBalance = otd.wOpenBalance,
			wOpenBalanceRemark = otd.wOpenBalanceRemark,
			wStartBy = otd.wStartBy,
			wEndBy = otd.wEndBy,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			wGunterLogin = otd.wGunterLogin,
			wGunterPassword = otd.wGunterPassword,
			wExternalAgentCodeName = otd.wExternalAgentCodeName,
			wFollowStaff = otd.wFollowStaff,
			wFollowStaffTel = otd.wFollowStaffTel,
			wCapitalTempRemark = otd.wCapitalTempRemark,
			wMainDailySeqNo = otd.wMainDailySeqNo,
			wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
			wExpense = otd.wExpense,
			wCashOut = otd.wCashOut,
			wCreditDay = tmp.wCreditDay,
			wAirTicketRebate = tmp.wAirTicketRebate,
			wInDateTime = otd.wInDateTime,
			wOutDateTime = otd.wOutDateTime,
			wAuthBy = otd.wAuthBy,
			wPoint = otd.wPoint,

			wCreditExpireDate = tmp.wCreditExpireDate,
			wQuickRepayDay = tmp.wQuickRepayDay,
			wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
			wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
			wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate,
			wGambleTableDownAmt = otd.wGambleTableDownAmt,
			wGambleTableUpAmt = otd.wGambleTableUpAmt,
			wCapitalTmpStr = otd.wCapitalTmpStr,
			wIsTourFinish = tmp.wIsTourFinish
		FROM 
			eForeignTranDtl otd
		INNER JOIN #sForeignTranDtl tmp 
			ON otd.RowID != tmp.RowID
			and otd.wForeignTranRID = tmp.wForeignTranRID
		FOR XML RAW('Record'), ROOT('DataSet'))
			
		IF	ISNULL(@sXMLStr,'') != ''
		BEGIN
			--------------------EXEC Update ForeignTranDtl --------------------------
			EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
			END
		END  
	-------------------------------------------------

	END
	-- END eForeignTran, suppose only 1 row data for each call ---------------------------------------------


	-- ADMIN Mode -----------------------------------------------------------------------------------------------            
	SET @sXMLStr = '';
	SET @sXMLStr = (SELECT
		RowID = otd.RowID,
		wForeignTranRID = otd.wForeignTranRID,
		wSeqNo = otd.wSeqNo,
		wCompNo = otd.wCompNo,
		wCageCodeIn = otd.wCageCodeIn,
		wCurDateTime = otd.wCurDateTime,
		wDate = otd.wDate,
		wShift = otd.wShift,
		wGunterID = otd.wGunterID,
		wPeriodCodeIn = otd.wPeriodCodeIn,
		wGameSite = otd.wGameSite,
		wGameSiteTax = otd.wGameSiteTax,
		wAgentCodeIn = otd.wAgentCodeIn,
		wRollTranNo = otd.wRollTranNo,
		wCommType = otd.wCommType,
		wCommRate = otd.wCommRate,
		wDrinkRate = otd.wDrinkRate,
		wDiscountRebateRate = otd.wDiscountRebateRate,
		wTableName = otd.wTableName,
		wPlayType = otd.wPlayType,
		wRemark = otd.wRemark,
		wStatusPlace = '2',
		--wStatusForeign = tmp.wStatusForeign,
		wStatusForeign = CASE tmp.wStatusForeign 
            			WHEN '3' THEN '1'		-- 外場, 修改 => 設定中
					WHEN '4' THEN '9'		-- 外場, 取消 => 已取消
					WHEN '6' THEN '10'		-- 外場, 離場 => 已離場
					ELSE tmp.wStatusForeign END,
		wStatusSMS = otd.wStatusSMS,
		wCapitalType = otd.wCapitalType,
		wCapital = otd.wCapital,
		wCapitalThisGame = tmp.wCapitalThisGame,
		wCapitalTemp = otd.wCapitalTemp,
		wCapitalTempSMS = otd.wCapitalTempSMS,
		wCapitalCurrCode = otd.wCapitalCurrCode,
		wCapitalFxRate = otd.wCapitalFxRate,
		wCapitalFxRateDiv = otd.wCapitalFxRateDiv,
		wCustAmount = otd.wCustAmount,
		wCustCurrCode = otd.wCustCurrCode,
		wCustFxRate = otd.wCustFxRate,
		wCustFxRateDiv = otd.wCustFxRateDiv,
		wSettleCurrCode = otd.wSettleCurrCode,
		wAmount = otd.wAmount,
		wCapitalToCompFxRate = otd.wCapitalToCompFxRate,
		wCapitalToCompFxRateDiv = otd.wCapitalToCompFxRateDiv,
		wCustToCompFxRate = otd.wCustToCompFxRate,
		wCustToCompFxRateDiv = otd.wCustToCompFxRateDiv,
		wRolling = otd.wRolling,
		wWinLoss = otd.wWinLoss,
		wSendAgentSMS = otd.wSendAgentSMS,
		wOpenBalance = otd.wOpenBalance,
		wOpenBalanceRemark = otd.wOpenBalanceRemark,
		wStartBy = otd.wStartBy,
		wEndBy = otd.wEndBy,
		wUpdBy = @sUpdBy,
		wUpdDt = @sNow,
		wGunterLogin = otd.wGunterLogin,
		wGunterPassword = otd.wGunterPassword,
		wExternalAgentCodeName = otd.wExternalAgentCodeName,
		wFollowStaff = otd.wFollowStaff,
		wFollowStaffTel = tmp.wFollowStaffTel,
		wCapitalTempRemark = otd.wCapitalTempRemark,
		wMainDailySeqNo = otd.wMainDailySeqNo,
		wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
		wExpense = otd.wExpense,
		wCashOut = otd.wCashOut,
		wCreditDay = otd.wCreditDay,
		wAirTicketRebate = otd.wAirTicketRebate,
		wInDateTime = otd.wInDateTime,
		wOutDateTime = otd.wOutDateTime,
		wAuthBy = otd.wAuthBy,
		wPoint = otd.wPoint,

		wCreditExpireDate = tmp.wCreditExpireDate,
		wQuickRepayDay = tmp.wQuickRepayDay,
		wQuickRepayExpireDate = tmp.wQuickRepayExpireDate,
		wQuickRepayCommRebateRate = tmp.wQuickRepayCommRebateRate,
		wForeignCashRollQuickRepayRebateRate = tmp.wForeignCashRollQuickRepayRebateRate,
		wGambleTableDownAmt = tmp.wGambleTableDownAmt,
		wGambleTableUpAmt = tmp.wGambleTableUpAmt,
		wCapitalTmpStr = tmp.wCapitalTmpStr,
		wIsTourFinish = tmp.wIsTourFinish
	FROM 
	eForeignTranDtl otd
	INNER JOIN #sForeignTranDtl tmp 
		ON otd.RowID = tmp.RowID
	WHERE
		tmp.wIsAdminMode = 'Y'
	FOR XML RAW('Record'), ROOT('DataSet'))
			
	IF	ISNULL(@sXMLStr,'') != ''
	BEGIN
		--------------------EXEC Update ForeignTranDtl --------------------------
		EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
		IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
		END
	END

	SET @sXMLStr = '';
	SET @sXMLStr = (SELECT
		RowID = otd.RowID,
		wForeignTranRID = otd.wForeignTranRID,
		wSeqNo = otd.wSeqNo,
		wCompNo = otd.wCompNo,
		wCageCodeIn = otd.wCageCodeIn,
		wCurDateTime = otd.wCurDateTime,
		wDate = otd.wDate,
		wShift = otd.wShift,
		wGunterID = otd.wGunterID,
		wPeriodCodeIn = otd.wPeriodCodeIn,
		wGameSite = otd.wGameSite,
		wGameSiteTax = otd.wGameSiteTax,
		wAgentCodeIn = otd.wAgentCodeIn,
		wRollTranNo = otd.wRollTranNo,
		wCommType = tmp.wCommType,
		wCommRate = tmp.wCommRate,
		wDrinkRate = tmp.wDrinkRate,
		wDiscountRebateRate = tmp.wDiscountRebateRate,
		wTableName = otd.wTableName,
		wPlayType = otd.wPlayType,
		wRemark = otd.wRemark,
		wStatusPlace = otd.wStatusPlace,
		wStatusForeign = otd.wStatusForeign,
		wStatusSMS = otd.wStatusSMS,
		wCapitalType = otd.wCapitalType,
		wCapital = otd.wCapital,
		wCapitalThisGame = otd.wCapitalThisGame,
		wCapitalTemp = otd.wCapitalTemp,
		wCapitalTempSMS = otd.wCapitalTempSMS,
		wCapitalCurrCode = tmp.wCapitalCurrCode,
		wCapitalFxRate = tmp.wCapitalFxRate,
		wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,
		wCustAmount = otd.wCustAmount,
		wCustCurrCode = tmp.wCustCurrCode,
		wCustFxRate = tmp.wCustFxRate,
		wCustFxRateDiv = tmp.wCustFxRateDiv,
		wSettleCurrCode = otd.wSettleCurrCode,
		wAmount = dbo.fnZeroThanOneElseValue(otd.wCapital) * dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRate) / 
			dbo.fnZeroThanOneElseValue(tmp.wCapitalFxRateDiv),
		wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,
		wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
		wCustToCompFxRate = tmp.wCustToCompFxRate,
		wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,
		wRolling = otd.wRolling,
		wWinLoss = otd.wWinLoss,
		wSendAgentSMS = otd.wSendAgentSMS,
		wOpenBalance = otd.wOpenBalance,
		wOpenBalanceRemark = otd.wOpenBalanceRemark,
		wStartBy = otd.wStartBy,
		wEndBy = otd.wEndBy,
		wUpdBy = @sUpdBy,
		wUpdDt = @sNow,
		wGunterLogin = otd.wGunterLogin,
		wGunterPassword = otd.wGunterPassword,
		wExternalAgentCodeName = otd.wExternalAgentCodeName,
		wFollowStaff = tmp.wFollowStaff,
		wFollowStaffTel = otd.wFollowStaffTel,
		wCapitalTempRemark = otd.wCapitalTempRemark,
		wMainDailySeqNo = otd.wMainDailySeqNo,
		wOnTableCapitalAmt = otd.wOnTableCapitalAmt,
		wExpense = otd.wExpense,
		wCashOut = otd.wCashOut,
		wCreditDay = tmp.wCreditDay,
		wAirTicketRebate = tmp.wAirTicketRebate,
		wInDateTime = otd.wInDateTime,
		wOutDateTime = otd.wOutDateTime,
		wAuthBy = otd.wAuthBy,
		wPoint = otd.wPoint,

		wCreditExpireDate = otd.wCreditExpireDate,
		wQuickRepayDay = otd.wQuickRepayDay,
		wQuickRepayExpireDate = otd.wQuickRepayExpireDate,
		wQuickRepayCommRebateRate = otd.wQuickRepayCommRebateRate,
		wForeignCashRollQuickRepayRebateRate = otd.wForeignCashRollQuickRepayRebateRate,
		wGambleTableDownAmt = otd.wGambleTableDownAmt,
		wGambleTableUpAmt = otd.wGambleTableUpAmt,
		wCapitalTmpStr = otd.wCapitalTmpStr,
		wIsTourFinish = tmp.wIsTourFinish
	FROM 
	eForeignTranDtl otd
	INNER JOIN #sForeignTranDtl tmp 
		ON otd.wForeignTranRID = tmp.wForeignTranRID
	WHERE
		tmp.wIsAdminMode = 'Y' AND otd.RowID != tmp.RowID
	FOR XML RAW('Record'), ROOT('DataSet'))
			
	IF	ISNULL(@sXMLStr,'') != ''
	BEGIN
		--------------------EXEC Update ForeignTranDtl --------------------------
		EXEC spa.SetForeignTranDtl @sXMLStr, 'U', @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;
					
		IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTranDtl ERROR', 16, 1);
		END
	END  

	-- END ADMIN Mode -------------------------------------------------------------------------------------------


	-- UPDATE HEADER --------------------------------------------------------------------------------------------
	SELECT 
	TOP 1
		@sForeignTranSPIOURefNo = iou.wSPIOURefNo 
	FROM 
		eRollTranDtl rtd WITH (NOLOCK)
    INNER JOIN dbo.eRollTranDtlIOU rtdi WITH (NOLOCK) ON rtd.RowID = rtdi.wReferRID
	INNER JOIN
		#sForeignTranDtl tmp ON rtd.wTranNo = tmp.wRollTranNo
	INNER JOIN
		eIOUTran iou WITH (NOLOCK) ON rtdi.wIOURefNo = iou.wRefNo
	WHERE 
		rtd.wSetType = 'KEY'
		AND 
		RIGHT(iou.wTranType,1) = 'O' AND ISNULL(iou.wSPIOURefNo, '') != ''

	IF ISNULL(@sForeignTranSPIOURefNo, '') = '' BEGIN
		SELECT @sForeignTranSPIOURefNo = wSPIOURefNo FROM #sForeignTranDtl;
	END

	DECLARE
		@upCapital		    NUMERIC(18, 4),
		@upRolling		    NUMERIC(18, 4),
		@upWinLoss		    NUMERIC(18, 4),
		@upStatus		    varchar(5),
		@upLastSeqNo	    int

		
	;WITH cteForeignTranSeqNo AS (
		SELECT
			wForeignTranRID, wLastSeqNo = COUNT(wSeqNo)
		FROM
			eForeignTranDtl
		WHERE
			wStatusForeign != '9' AND wForeignTranRID = @sForeignTranRID
		GROUP BY
			wForeignTranRID
	),
	cteUpdateHeader AS (
		SELECT
			otd.wForeignTranRID, ls.wLastSeqNo,
			wCapital = CAST(SUM(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wCapital ELSE 0 END * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
			wRolling = CAST(SUM(wRolling * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
			wWinLoss = CAST(SUM(wWinLoss * dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)) AS NUMERIC(18, 0)),
			wLastStatusForeign = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusForeign ELSE '' END),
			wLastStatusPlace = MAX(CASE WHEN wSeqNo = ls.wLastSeqNo THEN wStatusPlace ELSE '' END)
		FROM
			eForeignTranDtl otd
		LEFT JOIN
			cteForeignTranSeqNo ls ON otd.wForeignTranRID = ls.wForeignTranRID
		WHERE
			otd.wForeignTranRID = @sForeignTranRID
			AND
			otd.wStatusForeign NOT IN ('9')
		GROUP BY
			otd.wForeignTranRID, ls.wLastSeqNo
	)

	UPDATE
		ot
	SET
		@upCapital = ISNULL(otd.wCapital, 0),
		@upRolling = ISNULL(otd.wRolling, 0),
		@upWinLoss = ISNULL(otd.wWinLoss, 0),
		@upStatus = CASE 
				WHEN wLastStatusForeign = '1' OR (wLastStatusForeign ='6' AND wLastStatusPlace='2') OR wLastStatusForeign = '9' THEN '1' 
				WHEN wLastStatusForeign BETWEEN 2 AND 5 OR (wLastStatusForeign ='6' AND wLastStatusPlace='1') THEN '2'
				WHEN wLastStatusForeign = '10' THEN '3'
				WHEN wLastStatusForeign = '11' THEN '4' 
			ELSE '1' END,
		@upLastSeqNo = ISNULL(otd.wLastSeqNo, 0)
	FROM
		eForeignTran ot
	LEFT JOIN
		cteUpdateHeader otd ON ot.RowID = otd.wForeignTranRID
	WHERE
		ot.RowID = @sForeignTranRID
           
    
	SET @sXMLStr = '';
	SET @sXMLStr = (SELECT
		RowID = f.RowID,
		wCompNo = f.wCompNo,
		wCageCodeIn = f.wCageCodeIn,
		wCurDateTime = f.wCurDateTime,
		wDate = f.wDate,
		wShift = f.wShift,
		wPeriodCodeIn = f.wPeriodCodeIn,
		wAgentCodeIn = f.wAgentCodeIn,
		wStatus = @upStatus,
		wStatusSMS = 'O',
		wCapital = @upCapital,
		wRolling = @upRolling,
		wWinLoss = @upWinLoss,
		wUpdBy = @sUpdBy,
		wUpdDt = @sNow,
		wRefNo = f.wRefNo,
		wSPIOURefNo = ISNULL(@sForeignTranSPIOURefNo, ''),
		wStartDate = f.wDate,
		wEndDate = f.wEndDate,
		wLastSeqNo = @upLastSeqNo,
		wForeignType = f.wForeignType,
		wForeignTourNo = @sForeignTourNo,
		wCurrCode = f.wCurrCode,
		wGameSiteCode = f.wGameSiteCode,
		wCustomerRID = f.wCustomerRID,
		wCustCName = f.wCustCName,
		wCustExtID = f.wCustExtID,
		wCustExtName = f.wCustExtName,
		wCompCommRate = @sForeignCompCommRate,
		wCompDrinkRate = @sForeignCompDrinkRate,
		wCompDiscountRebateRate = @sForeignCompDiscountRebateRate
	FROM
		eForeignTran f 
	WHERE
		f.RowID = @sForeignTranRID
	FOR XML RAW('Record'), ROOT('DataSet'))
            
	--------------------EXEC Update ForeignTran --------------------------
	EXEC spa.SetForeignTran @sXMLStr, 'U', @pMainCompNo, @pNonceToken, 'N',@sRowID output,@pErrCode output,@pErrMsg output;

	-- END UPDATE HEADER ----------------------------------------------------------------------------------------
   
   
	-- Update eForeignTranDtlInOut
	SELECT @sXMLStr = (SELECT 
		RowID,
		wForeignTranDtlRID,
		wCurDateTime,
		wInOutType,
		wAmount,
		wCustFxRate,
		wCustFxRateDiv,
		wCustToCompFxRate,
		wCustToCompFxRateDiv,
		wRemark,
		wUpdBy = @sUpdBy,
		wUpdDt = @sNow,
		wCustomerRID,
		wCustExtID,
		wCustExtName,
		wForeignTourNo,
		wCustName,
		wCustToForeignSiteFxRate,
		wCustToForeignSiteFxRateDiv,
		wExpType,
		RecordState
	FROM #sForeignTranDtlInOut
	FOR XML RAW('Record'), ROOT('DataSet'))

	--------------------EXEC INSERT ForeignTranDtlInOut --------------------------
	EXEC spa.SetForeignTranDtlInOut @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

	IF @pErrCode > 0 BEGIN
		RAISERROR ('UPDATE ForeignTranDtlInOut ERROR', 16, 1);
	END
	--End eForeignTranDtlInOut
   
   

	-- eForeignTranComp & Admin Mode ----------------------------------------------------------------------------
	IF (@sForeignTranDtlSeqNo <= 1 OR @sDtlIsAdminMode = 'Y') BEGIN
	---- For insert
		IF (@sAddCustType = 'Y') --'Y' For add the whole foreign customer in the tour list in once time process
		BEGIN
			SET @sXMLStr = (
				SELECT 
					RowID = f.RowID,
					wForeignTranRID = fd.RowID,
					wAgentCodeIn = f.wAgentCodeIn,
					wParticipantName = f.wParticipantName,
					wParticipantType = f.wParticipantType,
					wRatio = f.wRatio,
					wCommRate = f.wCommRate,
					wUpdBy = @sUpdBy,
					wUpdDt = @sNow,
					RecordState = f.RecordState
				FROM eForeignTran fd
				left join #sForeignTranAgent f
					ON fd.wForeignTourNo = @sForeignTourNo
					AND fd.RowID != f.wForeignTranRID
				where
					f.RecordState = 'I'
				order by fd.RowID
			FOR XML RAW('Record'), ROOT('DataSet'))

			------------------EXEC Update ForeignTranAgent --------------------------
			EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
			END
		END
		ELSE 
		BEGIN
			SET @sXMLStr = (
				SELECT 
					RowID = f.RowID,
					wForeignTranRID = @sRowID,
					wAgentCodeIn = f.wAgentCodeIn,
					wParticipantName = f.wParticipantName,
					wParticipantType = f.wParticipantType,
					wRatio = f.wRatio,
					wCommRate = f.wCommRate,
					wUpdBy = @sUpdBy,
					wUpdDt = @sNow,
					RecordState = f.RecordState
				FROM #sForeignTranAgent f
				where
					f.RecordState = 'I'
			FOR XML RAW('Record'), ROOT('DataSet'))

			------------------EXEC Update ForeignTranAgent --------------------------
			EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

			IF @pErrCode > 0 BEGIN
				RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
			END
		END
	   	   
		UPDATE #sForeignTranAgent SET wForeignTranRID = @sForeignTranRID

		-- For Update
		SET @sXMLStr = (SELECT 
			RowID,
			wForeignTranRID,
			wAgentCodeIn,
			wParticipantName,
			wParticipantType,
			wRatio,
			wCommRate,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			RecordState
		FROM #sForeignTranAgent f
		where
			f.RecordState != 'I'
		FOR XML RAW('Record'), ROOT('DataSet'))

		--------------------EXEC Update ForeignTranAgent --------------------------
		EXEC spa.SetForeignTranAgent @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

		IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTranAgent ERROR', 16, 1);
		END
	END
	-- END eForeignTranComp & Admin Mode -----------------------------------------------------------------
    

	-- Start Update eForeignTranDtlRoll --------------------------------------------------------------
	IF (@sIsNew = 'N') BEGIN
		-- For Update
		SET @sXMLStr = (SELECT 
			RowID ,
			wForeignTranDtlRID ,
			wCapitalType ,
			wCapital ,
			wRolling ,
			wCommRate ,
			wUpdBy = @sUpdBy,
			wUpdDt = @sNow,
			RecordState
		FROM #sForeignTranDtlRoll f
		FOR XML RAW('Record'), ROOT('DataSet'))

		--------------------EXEC Update ForeignTranDtlRoll --------------------------
		EXEC spa.SetForeignTranDtlRoll @sXMLStr, @pMainCompNo, @pNonceToken,'N',@sRowID output,@pErrCode output,@pErrMsg output;

		IF @pErrCode > 0 BEGIN
			RAISERROR ('UPDATE ForeignTranDtlRoll ERROR', 16, 1);
		END
	END
	-- End Update eForeignTranDtlRoll --------------------------------------------------------------


	IF (@sCustCurrCode <> @sCustCurrCode_Old) OR (@sSettleCurrCode <> @sSettleCurrCode_Old) BEGIN
		SET @sRecalRollDay = 'Y';		
	END 


     -- Recal Day staging table
	IF (@upRolling <> 0 OR @upWinLoss <> 0 OR @sRecalRollDay = 'Y')
     BEGIN
         EXEC spa.SetQueProcsRecalRollDay
                 @pAgentCodeIn = @sAgentCodeIn, -- varchar(14)
                 @pFmDate = @sDate,			-- date
                 @pToDate = @sDate,			-- date
                 @pCompNo = @sCompNo,			-- int
                 @pCageCodeIn = @sCageCodeIn; -- varchar(14)
     END

	-- Return RowID affected
	if (@sAddCustType = 'N') begin
		SELECT
			RowID,
			wRefNo
		FROM
			#sForeignTranDtl
	end
	else
	BEGIN
        
		SELECT 
			fd.RowID,
			f.wRefNo
		from 
			eForeignTranDtl fd
		inner join eForeignTran f
			ON f.RowID = fd.wForeignTranRID
		where
			fd.wSeqNo = 1
			AND f.wForeignTourNo = @sForeignTourNo
	end

	-- 2018-12-24：雙面轉碼
	EXEC spa.SetTurnoverTranForForeign @pXMLForeignTranDtl, @sForeignTranRID, @sForeignTranDtlRID, @pMainCompNo;

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
		COMMIT
	END
	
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

	-- Clean XML document In db
	EXEC sp_xml_removedocument @sDocHandleForeignTranDtl
	EXEC sp_xml_removedocument @sDocHandleForeignTranAgent
	EXEC sp_xml_removedocument @sDocHandleForeignTranDtlInOut


	if object_id('tempdb..#tempForeignTourDtl') is not null
		DROP table #tempForeignTourDtl

	if object_id('tempdb..#sForeignTranDtl') is not null
		DROP table #sForeignTranDtl
	if object_id('tempdb..#sForeignTranAgent') is not null
		DROP table #sForeignTranAgent
	if object_id('tempdb..#sForeignTranDtlInOut') is not null
		DROP table #sForeignTranDtlInOut



END
GO
