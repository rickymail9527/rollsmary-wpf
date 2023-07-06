SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[FinApp_SetTransferCentre] (
	@pLicense_Key	VARCHAR(100),
	@pJsonFm		NVARCHAR(MAX),
    @pJsonTo		NVARCHAR(MAX), 
	@pJsonPreView	NVARCHAR(MAX),
	@pRequestID		bigint=0,
	@pDialCode		VARCHAR(50),
	@pTel			VARCHAR(50),
	@pAppType		VARCHAR(20), --2021 Add AppType
	@pHistoryID		BIGINT = 0	 OUTPUT,
	@pErrCode		INT = 0	 OUTPUT,
	@pErrMsg		NVARCHAR(1000) OUTPUT
)
AS
BEGIN
	/*
		Finance App
		
		
		版面：RollsMary.WebAPI.SCM > SetTransferCentre

		Remarks: copy from RollsMary.api.SetTransferCentreV2

		EXEC [apiSet].[FinApp_SetTransferCentre]
		"cc944270-fa49-404b-b602-1473f6e117dd",
		N'{
			"wAgentCodeIn":"1000049328",
			"wCName":"劉7XX",
			"wAgentCodeIn_Auth":"1000049328",
			"wCName_Auth":"劉XX",
			"wCurrCode":"HKD",
			"wAmount": "2.0",
			"wUpdBy":"100000001",
			"wAuthBy":"100000001"
		}',
		N'[{
			"wAgentCodeIn":"1000048719",
			"wCName":"張XX",
			"wCurrCode":"HKD",
			"wAmount":"1.0",
			"wLocation":"macau"
		},{
			"wAgentCodeIn":"1000048718",
			"wCName":"張XX",
			"wCurrCode":"HKD",
			"wAmount":"1.0",
			"wLocation":"cambodia"
		}]',
		N'[{
			"wAgentCodeIn":"1000048719",
			"wCName":"張XX",
			"wCurrCode":"HKD",
			"wAmount":"1.0",
			"wLocation":"cambodia"
		},{
			"wAgentCodeIn":"1000048718",
			"wCName":"張XX",
			"wCurrCode":"HKD",
			"wAmount":"1.0",
			"wLocation":"macau"
		}]',
		42, '86', '88888888' ,0, ''

	*/
	SET NOCOUNT ON;

	----dbml
	IF 1 = 0 BEGIN
		DECLARE @RtnResult AS TABLE(
			TranID					INT,
			DtlID					INT,
			wTranSeq				INT,
			wTranSubSeq				INT,
			wTransferTranType		VARCHAR(6),
			wTranType				VARCHAR(6),
			wTransferType			VARCHAR(20),
			wType					VARCHAR(10)	,
			wStoreType				VARCHAR(10)	,
			wRefNo					VARCHAR(20),
			RowID					BIGINT,
			wTranAgentCodeIn		VARCHAR(14),
			wTranAgentCode			NVARCHAR(20),
			wTranAgentCode_Display	NVARCHAR(30),
			wRelateAgentCodeIn		VARCHAR(14) ,
			wRelateAgentCode		NVARCHAR(20),
			wCompNo					INT,
			wCompCName				NVARCHAR(20),
			wLocationGrp			VARCHAR(15)	,
			wCageCodeIn				VARCHAR(14),
			wCageCName				NVARCHAR(30),
			wCounter				VARCHAR(2),
			wCurrCode				VARCHAR(3),
			wCurDateTime			DATETIME2,
			wRemark					NVARCHAR(1500),
			wSysRemark				NVARCHAR(1500),
			wIsInternalTran			CHAR(1),
			wAmount					NUMERIC(18,4),
			wAmountHKD				NUMERIC(18,4),
			wFxRate					NUMERIC(12,6),
			wFxRateToHKD			NUMERIC(12,6),
			wPenalty				NUMERIC(18,4),
			wPenaltyHKD				NUMERIC(18,4),
			wAction					CHAR(1),
			wCustomerRID			BIGINT,
			wCustomer				NVARCHAR(50),
			wGuid					VARCHAR(30),
			wHistoryID				BIGINT
		)

		SELECT *
		FROM @RtnResult;
		RETURN;
	END

	DECLARE 
		@sMainCompNo			INT = 10,
		@sBeginTranCount		INT = 0,
		@sXMLStr				XML,
		@pBaseJson				NVARCHAR(MAX),
		@pJson					NVARCHAR(MAX),
		@sUpdBy					BIGINT,
		@sAuthBy				BIGINT,
		@sDepositor				NVARCHAR(100),
		@sHasLocation			VARCHAR(1) = 'N' --指定地區轉帳
	

	DECLARE @sGuid VARCHAR(30) = Rollsmary.dbo.fnGetGuid(@sMainCompNo, 'SUN')

	---------
	--/* For Transfer Histoy and Account Action Inofo Use*/
	DECLARE @pTransInfoJsonData				NVARCHAR(MAX),
			--@pTempRID						BIGINT,
			@sTempTranID					BIGINT,
			@sReturnRID						BIGINT;

	---------

	SET @sBeginTranCount = @@trancount;



	SELECT  @pErrCode = 0,
			@pErrMsg = '';

	CREATE TABLE #rtnresult 
	( 
		 tranid                 INT, 
		 dtlid                  INT, 
		 wtranseq               INT, 
		 wtransubseq            INT, 
		 wtransfertrantype      VARCHAR(6), 
		 wtrantype              VARCHAR(6), 
		 wtransfertype          VARCHAR(20), 
		 wtype                  VARCHAR(10), 
		 wstoretype             VARCHAR(10), 
		 wrefno                 VARCHAR(20), 
		 rowid                  BIGINT, 
		 wtranagentcodein       VARCHAR(14), 
		 wtranagentcode         NVARCHAR(20), 
		 wtranagentcode_display NVARCHAR(30), 
		 wrelateagentcodein     VARCHAR(14), 
		 wrelateagentcode       NVARCHAR(20), 
		 wcompno                INT, 
		 wcompcname             NVARCHAR(20), 
		 wlocationgrp           VARCHAR(15), 
		 wcagecodein            VARCHAR(14), 
		 wcagecname             NVARCHAR(30), 
		 wcounter               VARCHAR(2), 
		 wcurrcode              VARCHAR(3), 
		 wcurdatetime           DATETIME2, 
		 wremark                NVARCHAR(1500), 
		 wsysremark             NVARCHAR(1500), 
		 wisinternaltran        CHAR(1), 
		 wamount                NUMERIC(18, 4), 
		 wamounthkd             NUMERIC(18, 4), 
		 wfxrate                NUMERIC(12, 6), 
		 wfxratetohkd           NUMERIC(12, 6), 
		 wpenalty               NUMERIC(18, 4), 
		 wpenaltyhkd            NUMERIC(18, 4), 
		 waction                CHAR(1), 
		 wcustomerrid           BIGINT, 
		 wcustomer              NVARCHAR(50), 
		 wguid                  VARCHAR(30)
	) 

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)
	
	--  Set Transfer From SB  RECORD
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SUN_SetTransferCentre_FM
	FROM OPENJSON(@pJsonFm) 
	WITH (
		wAgentCodeIn		VARCHAR(14),
		wCName				NVARCHAR(30),
		wAgentCodeIn_Auth	VARCHAR(14),
		wCName_Auth			NVARCHAR(30),
		wCurrCode			VARCHAR(3),
		wAmount				NUMERIC(18,4),
		wUpdBy				BIGINT,
		wAuthBy				BIGINT,
		TempUUID		    BIGINT
	)

	UPDATE sdssstcf
	SET wUpdBy = '100000001', wAuthBy = '100000001'
	FROM #sDataSet_SUN_SetTransferCentre_FM sdssstcf

	SELECT @sUpdBy = wupdby, 
		   @sAuthBy = wauthby, 
		   @sDepositor = CASE 
							WHEN Isnull(wcname_auth, '') = '' THEN wcname 
							ELSE wcname_auth 
							END 
	FROM #sdataset_sun_settransfercentre_fm 


	--  Set Transfer To SB RECORD
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SUN_SetTransferCentre_TO
	FROM OPENJSON(@pJsonTo) 
	WITH (
		wAgentCodeIn	VARCHAR(14),
		wCName			NVARCHAR(30),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(18,4),
		wTranAmt		NUMERIC(18,4),
		wLocation		VARCHAR(20),
		TempInfoID		BIGINT
	)
	
	--  Preview RECORD
	SELECT
	    *
	INTO
	    #sDataSet_SUN_SetTransferCentre_Preview
	FROM OPENJSON(@pJsonPreView) 
	WITH (
		wAgentCodeIn	VARCHAR(14),
		wLocation		VARCHAR(20),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(18,4)
	)

	-- // For Debug use
	--SELECT '#sDataSet_SUN_SetTransferCentre_FM', * FROM #sDataSet_SUN_SetTransferCentre_FM
	--SELECT '#sDataSet_SUN_SetTransferCentre_TO',* FROM #sDataSet_SUN_SetTransferCentre_TO
	--SELECT '#sDataSet_SUN_SetTransferCentre_Preview',* FROM #sDataSet_SUN_SetTransferCentre_Preview
	--return

	------
	CREATE TABLE #TranComp (
		wLocationGrp	VARCHAR(15),
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wCounter		INT 
	)
	
	--OP#44225, 澳門版隱藏轉帳地區; 國際版不可以選擇澳門 
	IF (@pAppType = 'MACAU')
	BEGIN
		INSERT INTO #TranComp ( wLocationGrp , wCompNo , wCageCodeIn , wCounter)
		VALUES ( 'mac01' ,  95 , '9500000001' , 1 )
	END
	ELSE IF (@pAppType = 'INTERNATIONAL')
	BEGIN 
		INSERT INTO #TranComp ( wLocationGrp , wCompNo , wCageCodeIn , wCounter)
		VALUES  
		 ( 'aust01' ,  31 , '3100000001' , 1 )
		 ,( 'kor01' ,  42 , '4200000001' , 1 )
		 ,( 'philip01' , 43 , '4300000001' , 1 )
		 ,( 'philip02' , 43 , '4300000001' , 1 )
		 ,( 'viet01' ,  51 , '5100000001' , 1 )
		 ,( 'camb01' ,  52 , '5200000001' , 1 )
	END

	------
	Create table #sCurrList_SUN_SetTransferCentre
	(	
		wCurr			VARCHAR(3),
		wCName			NVARCHAR(20),
		wEName			NVARCHAR(20),
		wFxRate			NUMERIC(12,6) default 0,
		wFxRateDivide	NUMERIC(12,6) default 0,
		wToCurr			VARCHAR(3)		
	);
	
	Insert into #sCurrList_SUN_SetTransferCentre (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC Rollsmary.dbo.spqGetCurrList '', 'HKD', '', '';	

	------
	CREATE TABLE #TransferData (
		RowID			INT IDENTITY,
		RefRID			INT,
		wLocationGrp	VARCHAR(15),
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wCounter		VARCHAR(2),
		wAgentCodeIn	varchar(14),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(18,4),
		wStoreType		VARCHAR(10),
		TempUUID		BIGINT,
	)

	CREATE TABLE #TransferData_TO (
		RowID			INT IDENTITY,
		RefRID			INT ,
		wLocationGrp	VARCHAR(15),
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
		wCounter		VARCHAR(2),
		wAgentCodeIn	varchar(14),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(18,4),
		wStoreType		VARCHAR(10),
		TempInfoID		BIGINT
	)
	---------------------------------------------------------------------------------------------------------------------
	-- AppType Handle
	DECLARE @sCompList TABLE
    (
		wCompNo INT
	)

	INSERT INTO @sCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM Rollsmary.dbo.mCompany mc
	WHERE (@pAppType = 'MACAU' OR mc.wLocation <> 'macau' OR @pAppType = '') 
		AND (@pAppType = 'INTERNATIONAL' OR mc.wLocation = 'macau' OR @pAppType = '')
		
	---------------------------------------------------------------------------------------------------------------------
	BEGIN TRY
		----------------------------------------------------------------------------------------------------------
		-- Store Transfer History & Log
		
		-- Set TransferCentre History For Apps Transfer History Master

		INSERT INTO [SUNERP].[dbo].[FinanceAppsTransferHist]
		(
			TransferDt,
			AgentCodeIn,
			CurrCode,
			Amount,
			UUID
		)
		SELECT  dbo.fnUTC8Now() AS TransferDt,
				td.wAgentCodeIn AS AgentCodeIn,
				TRIM(td.wcurrcode) AS CurrCode,
				Abs(td.wamount) AS Amount,
				'0' AS UUID
		FROM   #sDataSet_SUN_SetTransferCentre_FM td
		WHERE　td.wRowNum = 1

		SET @pHistoryID = (SELECT SCOPE_IDENTITY() AS RowID);


		---- Set History RetrunID to ##sDataSet_SUN_SetTransferCentre_FM
		UPDATE #sDataSet_SUN_SetTransferCentre_FM
		SET TempUUID = @pHistoryID
		WHERE wRowNum = 1;

		-- // For Debug use
		--SELECT 'RUN #sDataSet_SUN_SetTransferCentre_FM', * FROM #sDataSet_SUN_SetTransferCentre_FM
		--return

		-- Run Sub Table [FinanceAppsTransferHist]
		DECLARE @sDataRunIndex INT = 1, @sDataRunCnt INT = 0, @pSubHistID INT =  0;
		SELECT @sDataRunIndex = 1, @sDataRunCnt = COUNT(*) FROM #sDataSet_SUN_SetTransferCentre_TO sDto
				
		WHILE @sDataRunIndex <= @sDataRunCnt
		BEGIN

			INSERT INTO [SUNERP].[dbo].[FinanceAppsTransferDtlHist]
			(
				AppsTransferHistRid,
				AgentCodeIn,
				ToAgentCodeIn,
				CurrCode,
				Amount,
				DisplayStatus, -- For Del History
				Location
			)
			SELECT  @pHistoryID AS AppsTransferHistRid,
					(SELECT TOP 1 td.wAgentCodeIn FROM #sDataSet_SUN_SetTransferCentre_FM td) AS AgentCodeIn,
					tdt.wAgentCodeIn AS ToAgentCodeIn,
					TRIM(tdt.wCurrCode) AS CurrCode,
					Abs(tdt.wAmount) AS Amount,
					'A',
					ISNULL(tdt.wLocation,'') AS Location
			FROM   #sDataSet_SUN_SetTransferCentre_TO tdt
			WHERE tdt.wRowNum = @sDataRunIndex 
			SET @pSubHistID = (SELECT SCOPE_IDENTITY() AS RowID);

			-- End Set TransferCentre History For Apps Transfer History

			/* For Debug use */
			--SELECT 'APPS_TRANSFER start', @pDialCode, @pTel, @pSubHistID	
			/* For Debug use */

			-- Set TransferCentre LOG
			SET @pTransInfoJsonData =  (
				SELECT
						wDialCode = @pDialCode,
						wTel = @pTel,
						wAgentCodeIn = (SELECT TOP 1 td.wAgentCodeIn FROM #sDataSet_SUN_SetTransferCentre_FM td),
						wActionType =  'APPS_TRANSFER',
						wActionStatus = 'F',
						wRefRid = @pSubHistID,
						wAppType = @pAppType	--2021 Add AppType	
				FOR JSON PATH
			);

	
			EXEC spa.SetProcessFinanceAppsAccountInfo @pActionType = 'SET_ACC_ACTION_HIST',               -- char(30)
														@pJsonData = @pTransInfoJsonData,                -- nvarchar(max)
														--@pAppType = @pAppType,							 -- varchar(20) --2021 Add AppType
														@pErrCode = @pErrCode OUTPUT,    -- int
														@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
														@pReturnRID = @sReturnRID OUTPUT-- bigint
				
			UPDATE #sDataSet_SUN_SetTransferCentre_TO
			SET TempInfoID = @sReturnRID
			WHERE wRowNum = @sDataRunIndex 


			-- END Set TransferCentre LOG 
					
			SET @sDataRunIndex = @sDataRunIndex + 1
		END

		----------------------------------------------------------------------------------------------------------
		--Checking------------------------------------------------------------------------------------------------
		--IF ( (SELECT Count(*) 
		--	  FROM   Rollsmary.dbo.mSystable mst 
		--	  WHERE  mst.witemcode = 'UEAPPS_API_LICENSE_KEY' 
		--			 AND mst.wvalue = @pLicense_Key) = 0 
		--	 AND (SELECT Count(*) 
		--		  FROM   SUNERP.dbo.SysTable st 
		--		  WHERE  st.ItemCode = 'UEAPPS_API_LICENSE_KEY' 
		--				 AND st.ItemValue = @pLicense_Key) = 0 ) 
		--  BEGIN 
		--	  SET @pErrCode = '8001';   --SET @pErrCode = '10005001'; 
		--	  SET @pErrMsg = N'ERR_LICENSE_KEY_NOT_FOUND'; 

		--	  RAISERROR (@pErrMsg,16,1); 
		--  END 

		--如果轉帳目標係同agent 同LOCATION 同currcode 有兩條需要throw error
		IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO GROUP BY wAgentCodeIn, wCurrCode, wLocation HAVING COUNT(1) > 1)
		BEGIN
			SET @pErrCode = '9058';
			SET @pErrMsg = N'轉帳目標代理,貨幣,地區;交易項目不能多於1';
			RAISERROR (@pErrMsg, 16, 1);  
		END

		--如果其中一條TO 有LOCATION 所有TO 都需要有
		IF EXISTS (SELECT 1
					FROM #sDataSet_SUN_SetTransferCentre_TO 
					WHERE ISNULL(wLocation,'') != '')
		BEGIN
			SET @sHasLocation = 'Y'

			IF EXISTS (SELECT 1 
						FROM #sDataSet_SUN_SetTransferCentre_TO 
						WHERE ISNULL(wLocation,'') = '')
				OR EXISTS (SELECT 1 
							FROM #sDataSet_SUN_SetTransferCentre_TO sto 
								LEFT JOIN Rollsmary.dbo.mCompany mc 
									ON sto.wLocation = mc.wLocation 
							WHERE mc.RowID IS NULL)
			BEGIN
				SET @pErrCode = '9018'; --SET @pErrCode = '10005004';
				SET @pErrMsg = N'ERR_LOCATION_IS_MISSING'; --SET @pErrMsg = N'please select location';
				RAISERROR (@pErrMsg, 16, 1);    
			END
		END
		--OP#44225, 澳門版隱藏轉帳地區; 國際版不可以選擇澳門 
		IF(@pAppType = 'MACAU')
		BEGIN
			IF EXISTS (SELECT 1
					FROM #sDataSet_SUN_SetTransferCentre_TO 
					WHERE ISNULL(wLocation,'') != 'MACAU')
			BEGIN
				SET @pErrCode = '9035'; --SET @pErrCode = '10005004';
				SET @pErrMsg = N'ERR_LOCATION_IS_INVALID'; --SET @pErrMsg = N'please select location';
				RAISERROR (@pErrMsg, 16, 1);  
			END
		END
		ELSE IF (@pAppType = 'INTERNATIONAL')
		BEGIN
			IF EXISTS (SELECT 1
					FROM #sDataSet_SUN_SetTransferCentre_TO 
					WHERE ISNULL(wLocation,'') = 'MACAU')
			BEGIN
				SET @pErrCode = '9035'; --SET @pErrCode = '10005004';
				SET @pErrMsg = N'ERR_LOCATION_IS_INVALID'; --SET @pErrMsg = N'please select location';
				RAISERROR (@pErrMsg, 16, 1);  
			END
		END

		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END
			DECLARE @sCurrWithdrawal	NUMERIC(18,4), 
					@sTodayWithdrawal	NUMERIC(18,4), 
					@sLimit				NUMERIC(18,4)
						
			SELECT @sCurrWithdrawal = ( fm.wAmount * curr2.wfxrate ), 
				   @sLimit = CASE 
							   WHEN mae.wstopm = 'Y' 
									 OR ma.wtype != 'AGENT' THEN 0 
							   ELSE mae.wsunapptransferlimit 
							 END 
			FROM   #sdataset_sun_settransfercentre_fm FM 
				   INNER JOIN #scurrlist_sun_settransfercentre curr2 
						   ON FM.wCurrcode = curr2.wcurr 
				   INNER JOIN rollsmary.dbo.magent ma 
						   ON ma.wAgentcodein = FM.wAgentcodein 
				   INNER JOIN rollsmary.dbo.magentext mae 
						   ON mae.wAgentcodein = FM.wAgentcodein 

			SELECT @sTodayWithdrawal = Sum(ect.wcashchip * curr.wfxrate) 
			FROM   #sdataset_sun_settransfercentre_fm FM 
				   INNER JOIN rollsmary.dbo.echiptran ect 
						   ON ect.wagentcodein = FM.wagentcodein 
				   INNER JOIN #scurrlist_sun_settransfercentre curr 
						   ON ect.wcurrcode = curr.wcurr 
			GROUP  BY ect.wupdby, 
					  ect.wtrantype, 
					  CONVERT(DATE, ect.wcurdatetime) 
			HAVING ect.wupdby = '100000001' 
				   AND ect.wtrantype = 'CR' 
				   AND CONVERT(DATE, ect.wcurdatetime) = CONVERT(DATE, rollsmary.dbo.Fnutc8now()) 
						
			--SELECT @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0),@sLimit
			--IF @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0) > @sLimit
			--BEGIN
			--	SET @pErrCode = '9019';  --SET @pErrCode = '10005002';
			--	SET @pErrMsg = N'Over Limit, your limit per day is ' + CONVERT(VARCHAR(20),@sLimit);
			--	RAISERROR (@pErrMsg, 16, 1);     
			--END

			IF (SELECT SUM(wAmount) FROM #sDataSet_SUN_SetTransferCentre_FM sdssstcf) <> (SELECT SUM(wAmount) FROM #sDataSet_SUN_SetTransferCentre_TO sdssstct)
			BEGIN
				SET @pErrCode = '9020'; --SET @pErrCode = '10005006';
				SET @pErrMsg = N'轉帳金額不符';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			--Special Checking 
			--OP#44225 轉帳每日上限只可以係戶口新錢10% (10%不可多於rollsmary戶口設定每日apps轉帳上限, 封頂200萬) 
			--------------------------------------------------------------------------------------------------
			--前後數 提款額不能大於後數
			--每日上限只可以係戶口新錢10%
			BEGIN
				DECLARE @sAfterBalAmt NUMERIC(18,4) = 0

				SELECT @sAfterBalAmt = SUM(mab.wChip_S_Cash_New + mab.wChip_S_CashChip_New + mab.wChip_S_Cheque_New + mab.wChip_W_Remittance_New + mab.wChip_W_Comm_New + mab.wChip_W_Win_New) 
				FROM #sDataSet_SUN_SetTransferCentre_FM FM
				INNER JOIN RollsMary.dbo.mAgentBal mab
					ON FM.wAgentCodeIn = mab.wAgentCodeIn
					AND FM.wCurrCode = mab.wCurrCode
				INNER JOIN @sCompList scl 
					ON scl.wCompNo = mab.wCompNo
				GROUP BY mab.wAgentCodeIn

				--Remark by mark OP#44225
				--SELECT @sAfterBalAmt = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END 
				--FROM #sDataSet_SUN_SetTransferCentre_FM FM
				--INNER JOIN RollsMary.dbo.mAgentBalDtl mabd
				--ON FM.wAgentCodeIn = mabd.wAgentCodeIn
				--AND fm.wCurrCode = mabd.wCurrCode
				
				IF @sCurrWithdrawal > (ISNULL(@sAfterBalAmt,0) * 0.1)
				BEGIN
					SET @pErrCode = 9053
					SET @pErrMsg = CONCAT(CHAR(10),N'提款額 每次上限只可以係戶口新錢10%' )
					RAISERROR (@pErrMsg, 16, 1);  
				END	
			END
			----每日APPS+帳房綜合只可以轉帳一次....而嗰一次最多只可以500萬HKD
			--每日轉帳上限為200 MARY+APP
			BEGIN
				DECLARE @sTodayTranAmt NUMERIC(18,4)
				--IF (SELECT COUNT(1) FROM dbo.eTransferCentreDtl etcd 
				--INNER JOIN #sDataSet_SUN_SetTransferCentre_FM FM
				--ON etcd.wAgentCodeIn = FM.wAgentCodeIn
				--WHERE etcd.wCurDateTime >= FORMAT(GETDATE(),'yyyy-MM-dd')
				--AND etcd.wIsTransfer = 'Y'
				--AND etcd.wProcessType IN ('SUN','STC')) > 0
				--BEGIN
				--	SET @pErrCode = 10005002
				--	SET @pErrMsg = CONCAT(CHAR(10),N'已超出每日轉帳次數或金額上限' )
				--	RAISERROR (@pErrMsg, 16, 1);  

				--END

				SELECT @sTodayTranAmt = SUM(etcd.wAmountHKD) 
				FROM RollsMary.dbo.eTransferCentreDtl etcd 
				INNER JOIN #sDataSet_SUN_SetTransferCentre_FM FM
				ON etcd.wAgentCodeIn = FM.wAgentCodeIn
				WHERE etcd.wCurDateTime >= FORMAT(GETDATE(),'yyyy-MM-dd')
				AND etcd.wIsTransfer = 'Y'
				AND etcd.wProcessType IN ('SUN','STC')
				AND etcd.wType = 'CHIP' AND etcd.wRelatType = 'CHIP'

				IF @sCurrWithdrawal + ISNULL(@sTodayTranAmt,0)  > 2000000
				BEGIN
					SET @pErrCode = 9051
					SET @pErrMsg = CONCAT(CHAR(10),N'超出每天交易限額' )
					RAISERROR (@pErrMsg, 16, 1);  

				END	

			END

			--------------------------------------------------------------------------------------------------
			--Special Checking
			--2019年10月1號打後到今日為止都無轉碼既 改為LABEL
			--2019-10-01號至2020-07-01號沒有轉碼超過10萬HK的戶口為不達標戶口
			--新開戶14日內都唔俾佢用apps轉帳
			--除戶主為韓國籍外，其他JJ線不能使用APPS轉帳。


			--IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			--INNER JOIN RollsMary.dbo.mAgentBalRollingDay mabrd 
			--ON fm.wAgentCodeIn = mabrd.wAgentCodeIn
			--WHERE mabrd.wDate >= '2019-10-01' ) = 0
			--BEGIN
			--	SET @pErrCode = 9052
			--	SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
			--	RAISERROR (@pErrMsg, 16, 1); 
			--END

			--;WITH cteRollingCnt AS (
			--	SELECT ct.wAgentCodeIn, COUNT(1) AS wCnt
			--	FROM #sDataSet_SUN_SetTransferCentre_TO ct
			--	INNER JOIN RollsMary.dbo.mAgentBalRollingDay mabrd 
			--	ON ct.wAgentCodeIn = mabrd.wAgentCodeIn		
			--	WHERE mabrd.wDate >= '2019-10-01' 
			--	GROUP BY ct.wAgentCodeIn 
			--)

			--SELECT ct.wAgentCodeIn, ISNULL(rc.wCnt,0) AS wCnt
			--INTO #sRollingCnt
			--FROM #sDataSet_SUN_SetTransferCentre_TO ct
			--LEFT JOIN cteRollingCnt rc
			--ON ct.wAgentCodeIn = rc.wAgentCodeIn

			--IF (SELECT COUNT(1) FROM #sRollingCnt WHERE wCnt = 0) > 0
			--BEGIN
			--	SET @pErrCode = 9052
			--	SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
			--	RAISERROR (@pErrMsg, 16, 1); 
			--END

			--不達標戶口
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN sunerp.dbo.AgentLabelSnapshot als
			ON fm.wAgentCodeIn = als.AgentCodeIn
			WHERE als.LabelCode = 'NOTTOSTANDARD' ) > 0
			BEGIN
				SET @pErrCode = 9054
				SET @pErrMsg = CONCAT(CHAR(10),N'不達標戶口' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN sunerp.dbo.AgentLabelSnapshot als
			ON ct.wAgentCodeIn = als.AgentCodeIn
			WHERE als.LabelCode = 'NOTTOSTANDARD' ) > 0
			BEGIN
				SET @pErrCode = 9054
				SET @pErrMsg = CONCAT(CHAR(10),N'不達標戶口' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--新開戶			 			
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN RollsMary.dbo.mAgent ma
			ON fm.wAgentCodeIn = ma.wAgentCodeIn
			WHERE DATEDIFF(DAY,ma.wCreateDate, GETDATE()) <= 14 
			OR (ma.wShareGrp IN ('JJ') AND ma.wNationality <> 'KOR')  AND ma.wAgentCode_Old <> 'JJ123') > 0
			BEGIN
				SET @pErrCode = 9055
				SET @pErrMsg = CONCAT(CHAR(10),N'新開戶' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN RollsMary.dbo.mAgent ma
			ON ct.wAgentCodeIn = ma.wAgentCodeIn
			WHERE DATEDIFF(DAY,ma.wCreateDate, GETDATE()) <= 14
			OR ma.wStatus IN ('I','T')
			OR (ma.wShareGrp IN ('JJ') AND ma.wNationality <> 'KOR')  AND ma.wAgentCode_Old <> 'JJ123') > 0
			BEGIN
				SET @pErrCode = 9055
				SET @pErrMsg = CONCAT(CHAR(10),N'新開戶' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--帳房停用轉帳
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN RollsMary.dbo.mAgentExt ma
			ON fm.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wIsSunAppTransfer = 'N') > 0
			BEGIN
				SET @pErrCode = 9056
				SET @pErrMsg = CONCAT(CHAR(10),N'帳房停用轉帳' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN RollsMary.dbo.mAgentExt ma
			ON ct.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wIsSunAppTransfer = 'N') > 0
			BEGIN
				SET @pErrCode = 9056
				SET @pErrMsg = CONCAT(CHAR(10),N'帳房停用轉帳' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--Check CF_INACTIVE
			IF @pErrCode = 0 AND 
			(SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm 
			INNER JOIN RollsMary.dbo.mAgentIdentity mai
			ON fm.wAgentCodeIn = mai.wAgentCodeIn
			AND mai.wType IN ('CF_INACTIVE','CF_NON_STANDARD') AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pErrCode = 9057
				SET @pErrMsg = CONCAT(CHAR(10),N'合資不達標/合資不活躍' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF @pErrCode = 0 AND 
			(SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct 
			INNER JOIN RollsMary.dbo.mAgentIdentity mai
			ON ct.wAgentCodeIn = mai.wAgentCodeIn
			AND mai.wType IN ('CF_INACTIVE') AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pErrCode = 9057
				SET @pErrMsg = CONCAT(CHAR(10),N'合資不達標/合資不活躍' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--------------------------------------------------------------------------------------------------
			--Keep log for run once time.

			SET @pBaseJson =  (
				SELECT 
					TestMode = 0,
					NonceToken = '',
					LastUpdDT = dbo.fnUTC8Now()
				FOR JSON PATH
			)

			SET @pJson =  (
				SELECT 
					RowID = 0,
					CrtTimestamp = dbo.fnUTC8Now(),
					ApiName = 'Finance/SetTransferCentre',
					CheckKey = @pRequestID,
					UUID = @sGuid,
					RecordState = 'I'
				FOR JSON PATH
			)

			INSERT INTO #Api_ReturnRowID
			EXEC [SUNERP].[spa].[SetFinanceAppsApiReceiveTran] @pBaseJson, @pJson, @sMainCompNo, Y, @pErrCode OUTPUT, @pErrMsg OUTPUT;
						
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			-- 如果無指定地區...存款最大COMP 行先	

			-- Search CompNo for Transfer
			BEGIN 
			
				SELECT 
					ab.wCageCodeIn + '_' + ab.wCounter AS wCounterKey,
					ab.wAgentCodeIn,
					ab.wCompNo,
					ab.wCageCodeIn,
					ab.wCounter,
					ab.wCurrCode,
					ab.wStoreCashChip,
					ab.wMthInterestAmt,
					ab.wCapitalAmt,
					ab.wForeignCapitalAmt,
					ab.wFreezeAmt,
					ab.wYellowAmt,
					ab.wOperateAmt,
					ab.wHoldChipAmt,
					ab.wGroupMarkerAmt,
					ab.wStoreChip,
					ab.wChip_Store,
					ab.wChip_Win,
					ab.wLineGrp ,

					ab.wChip_S_Cash_New AS wChip_S_Cash,
					ab.wChip_S_CashChip_New AS wChip_S_CashChip,
					ab.wChip_S_Cheque_New AS wChip_S_Cheque,
					ab.wChip_W_Remittance_New AS wChip_W_Remittance,
					ab.wChip_W_Comm_New AS wChip_W_Comm,
					ab.wChip_W_Win_New AS wChip_W_Win 

				INTO #sSUN_AgentBal
				FROM Rollsmary.dbo.mAgentBal ab 
					INNER JOIN #sDataSet_SUN_SetTransferCentre_FM fm
						ON ab.wAgentCodeIn = fm.wAgentCodeIn
							AND ab.wCurrCode = fm.wCurrCode

				DECLARE @sTmpExcludeComp_LingGrp_bak TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 LingGrp
				DECLARE @sTmpExcludeComp_LingGrp	 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 LingGrp
				DECLARE @sTmpExcludeComp_STORE_C	 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_C
				DECLARE @sTmpExcludeComp_STORE_CC	 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CC
				DECLARE @sTmpExcludeComp_STORE_CH	 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CH
				DECLARE @sTmpExcludeComp_WIN_R		 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 WIN_R
				DECLARE @sTmpExcludeComp_WIN_C		 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 WIN_C
				DECLARE @sTmpExcludeComp_WIN		 TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 WIN

				--------------------------------------------------------------------------------------------------
				DECLARE @sUserLineGrp NVARCHAR(10) = '' 
				DECLARE @sAgentLineGrp NVARCHAR(10),@sAgentCodeIn VARCHAR(14), @sCurrCode VARCHAR(3)

				SELECT @sAgentLineGrp = Isnull(wlinegrp, ''), 
					   @sAgentCodeIn = ma.wagentcodein, 
					   @sCurrCode = fm.wcurrcode,
					   @sTempTranID = fm.TempUUID
				FROM   rollsmary.dbo.magent ma 
					   INNER JOIN #sdataset_sun_settransfercentre_fm fm 
							   ON ma.wagentcodein = fm.wagentcodein 

				SELECT  wRowNum = ROW_NUMBER() OVER(ORDER BY mc.wCompNo,mc.wCageCodeIn), 
						mc.wCompNo, 
						mc.wCageCodeIn,
						'1' AS wCounter 
				INTO #sSUN_RowNumMap
				FROM Rollsmary.dbo.mCage mc WITH (NOLOCK)

				--------------------------------------------------------------------------------------------------
				-- 沒有權限唔洗CHECK
				INSERT INTO @sTmpExcludeComp_LingGrp
					SELECT  wCompNo,
							wCageCodeIn, 
							wCounter, 
							wCageCodeIn + '_' + wCounter AS wCounterKey 
					FROM (SELECT clg.wCompNo, 
								rmap.wCageCodeIn,
								rmap.wCounter,
								clg.wLineGrp, 
								clg.wCounterExcludeLineGrp,
								wHasRight = CASE 
    											-- CASE 1  太陽城情況, 
        										--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
        										--	2, Agent的線頭於該場有櫃檯, 無權限
        										-- CASE 2  外線情況
        										--  1, Agent Line Grp一定要用User一樣,
												--	2, 讓場地要有外櫃counter
        										WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') 
													THEN 'N' 
												WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' 
													THEN 'N'
												ELSE 'Y' 
            								END
						FROM Rollsmary.dbo.mCompanyLineGrp clg
							INNER JOIN #sSUN_RowNumMap rmap
								ON clg.wCageCodeIn = rmap.wCageCodeIn
						WHERE clg.wHaveCounter = 1
							AND	clg.wExpireYearMth = ''
							AND	clg.wLineGrp = '') AS HasRight
				WHERE wHasRight = 'N';

				--SELECT * FROM #sSUN_AgentBal
				--SELECT * FROM @sTmpExcludeComp_Win
				--SELECT * FROM @sTmpExcludeComp_Store


				DECLARE @sTTLTmpCompAmt NUMERIC(18,4) = 0
				SELECT @sTTLTmpCompAmt = wAmount FROM #sDataSet_SUN_SetTransferCentre_FM 

				DECLARE @sInx INT = 1, @sCnt int = 1

				SELECT ROW_NUMBER() OVER (ORDER BY sto.wLocation) AS RunID, sto.wLocation, SUM(sto.wAmount) AS wAmount
				INTO #sToLocationAmt
				FROM #sDataSet_SUN_SetTransferCentre_TO sto
				GROUP BY sto.wLocation

				--如果有LOCATION 就要分開LOCATION LOOP
				IF @sHasLocation = 'Y'
				BEGIN
					SELECT @sCnt = COUNT(*) 
					FROM #sDataSet_SUN_SetTransferCentre_TO

					INSERT INTO @sTmpExcludeComp_LingGrp_bak
					SELECT * 
					FROM @sTmpExcludeComp_LingGrp
				END

				--SELECT @sTTLTmpCompAmt
				WHILE (@sInx <= @sCnt)
				BEGIN
					IF @sHasLocation = 'Y'
					BEGIN
						
						DECLARE @sLocation VARCHAR(20)
						
						SELECT @sTTLTmpCompAmt = wAmount, 
								@sLocation = wLocation 
						FROM #sToLocationAmt 
						WHERE RunID = @sInx

						------------------------------------

						DELETE FROM @sTmpExcludeComp_LingGrp 
						
						INSERT INTO @sTmpExcludeComp_LingGrp
						SELECT * 
						FROM @sTmpExcludeComp_LingGrp_bak
						
						INSERT INTO @sTmpExcludeComp_LingGrp
						(
						    wCompNo,
						    wCageCodeIn,
						    wCounter,
						    wCounterKey
						)
						
						SELECT mc.wcompno, 
							   mc2.wcagecodein, 
							   '1'                         AS wCounter, 
							   mc2.wcagecodein + '_' + '1' AS wCounterKey 
						FROM   rollsmary.dbo.mcompany mc 
							   INNER JOIN rollsmary.dbo.mcage mc2 
									   ON mc.wcompno = mc2.wcompno 
						WHERE  mc.wlocation <> @sLocation 

					END

					--OP#45020 轉帳功能要封了不可以動用馬尼拉地區的錢做轉帳
					--BEGIN
					--	INSERT INTO @sTmpExcludeComp_LingGrp
					--	(
					--	    wCompNo,
					--	    wCageCodeIn,
					--	    wCounter,
					--	    wCounterKey
					--	)
						
					--	SELECT mc.wcompno, 
					--		   mc2.wcagecodein, 
					--		   '1'                         AS wCounter, 
					--		   mc2.wcagecodein + '_' + '1' AS wCounterKey 
					--	FROM   rollsmary.dbo.mcompany mc 
					--		   INNER JOIN rollsmary.dbo.mcage mc2 
					--				   ON mc.wcompno = mc2.wcompno 
					--	WHERE mc.wlocation = 'philippines'
					--END

					IF (@pAppType = 'INTERNATIONAL')
					BEGIN
						INSERT INTO @sTmpExcludeComp_LingGrp
						(
						    wCompNo,
						    wCageCodeIn,
						    wCounter,
						    wCounterKey
						)
						
						SELECT mc.wcompno, 
							   mc2.wcagecodein, 
							   '1'                         AS wCounter, 
							   mc2.wcagecodein + '_' + '1' AS wCounterKey 
						FROM   rollsmary.dbo.mcompany mc 
							   INNER JOIN rollsmary.dbo.mcage mc2 
									   ON mc.wcompno = mc2.wcompno 
						WHERE mc.wlocation = 'macau'
					END

					WHILE (@sTTLTmpCompAmt > 0)
					BEGIN
				
						DECLARE @sTmpwCompNo			INT = 0, 
								@sTmpwCageCodeIn		VARCHAR(14) = '', 
								@stmpwCounter			VARCHAR(2) = '', 
								@sTmpCompAmt			NUMERIC(18, 4) = 0, 
								@sTmpLoctionGrp			VARCHAR(15) = '', 
								@sTmpChipStoreType		VARCHAR(10) = 'STORCE_C_N' 

						;WITH cteCompSeq AS (
							SELECT Row_number() OVER ( ORDER BY ab.wchip_s_cash DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'STORE_C_N' AS wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_s_cash) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_C) 
					
							UNION ALL 

							SELECT 2000 + Row_number() OVER (ORDER BY ab.wchip_s_cashchip DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'STORE_CC_N' AS wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_s_cashchip) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_CC)                
							
							UNION ALL 

							SELECT 3000 + Row_number() OVER (ORDER BY ab.wchip_s_cheque DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'STORE_CH_N' AS wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_s_cheque) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_CH)             
							
							UNION ALL 

							SELECT 4000 + Row_number() OVER (ORDER BY ab.wchip_w_remittance DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'WIN_R_N' AS 
								   wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_w_remittance) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN_R) 
							
							UNION ALL 

							SELECT 5000 + Row_number() OVER (ORDER BY ab.wchip_w_comm DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'WIN_C_N'                                             AS wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_w_comm) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN_C) 

							UNION ALL 

							SELECT 6000 + Row_number() OVER (ORDER BY ab.wchip_w_win DESC) AS wCompSeq, 
								   mc.wcompno, 
								   ab.wcagecodein, 
								   ab.wcounter, 
								   ab.wcounterkey, 
								   'WIN_N' AS wChipStoreType 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
							WHERE  Floor(ab.wchip_w_win) > 0 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN) 

						), ctewChip_S_Cash_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_s_cash, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'STORE_C_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_C) 
							ORDER  BY cs.wcompseq 
						), ctewChip_S_CashChip_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_s_cashchip, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'STORE_CC_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_CC) 
							ORDER  BY cs.wcompseq 
						), ctewChip_S_Cheque_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_s_cheque, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'STORE_CH_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_STORE_CH) 
							ORDER  BY cs.wcompseq 
						), ctewChip_W_Remittance_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_w_remittance, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'WIN_R_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN_R) 
							ORDER  BY cs.wcompseq 
						), ctewChip_W_Comm_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_w_comm, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'WIN_C_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN_C) 
								ORDER BY cs.wCompSeq 
						), ctewChip_W_Win_data AS (
							SELECT TOP 1 wCompNo = ab.wcompno, 
										 wCageCodeIn = ab.wcagecodein, 
										 wCounter = ab.wcounter, 
										 wCounterKey = ab.wcounterkey, 
										 wAmount = Floor(Isnull(ab.wchip_w_win, 0)), 
										 wlocationGrp = CASE 
														  WHEN mc.wcompno = 30 THEN 'philip02' 
														  ELSE mc.wlocationgrp 
														END, 
										 wChipStoreType = cs.wchipstoretype 
							FROM   #ssun_agentbal ab 
								   INNER JOIN #sdataset_sun_settransfercentre_fm at 
										   ON ab.wagentcodein = at.wagentcodein 
											  AND ab.wcurrcode = at.wcurrcode 
								   INNER JOIN rollsmary.dbo.mcompany mc 
										   ON ab.wcompno = mc.wcompno 
								   INNER JOIN ctecompseq cs 
										   ON ab.wcompno = cs.wcompno 
											  AND ab.wcounterkey = cs.wcounterkey 
							WHERE  cs.wchipstoretype = 'WIN_N' 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_LingGrp) 
								   AND ab.wcounterkey NOT IN (SELECT wcounterkey 
															  FROM   @sTmpExcludeComp_WIN) 
							ORDER  BY cs.wcompseq 
						), ctw_data AS (
							SELECT * FROM ctewChip_S_Cash_data
							UNION ALL
							SELECT * FROM ctewChip_S_CashChip_data
							UNION ALL
							SELECT * FROM ctewChip_S_Cheque_data
							UNION ALL
							SELECT * FROM ctewChip_W_Remittance_data
							UNION ALL
							SELECT * FROM ctewChip_W_Comm_data
							UNION ALL
							SELECT * FROM ctewChip_W_Win_data
						)        
						
											        
						---- Check Comp enough credit---------------------------
						SELECT Top 1 @sTmpwCompNo = wCompNo, 
									 @sTmpwCageCodeIn = wCageCodeIn,
									 @sTmpwCounter = wCounter,
									 @sTmpCompAmt = wAmount,
									 @sTmpLoctionGrp = wlocationGrp,
									 @sTmpChipStoreType = wChipStoreType
						FROM ctw_data;	
						--


						-- Update ExcludeComp List
						IF (@sTmpChipStoreType = 'STORE_C_N')
						BEGIN
							INSERT INTO @sTmpExcludeComp_STORE_C VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;
						END
						ELSE IF (@sTmpChipStoreType = 'STORE_CC_N')
						BEGIN								                       
							INSERT INTO @sTmpExcludeComp_STORE_CC VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;     
						END 
						ELSE IF (@sTmpChipStoreType = 'STORE_CH_N')
						BEGIN								                       
							INSERT INTO @sTmpExcludeComp_STORE_CH VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;     
						END 
						ELSE IF (@sTmpChipStoreType = 'WIN_R_N')
						BEGIN								                       
							INSERT INTO @sTmpExcludeComp_WIN_R VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;     
						END 
						ELSE IF (@sTmpChipStoreType = 'WIN_C_N')
						BEGIN								                       
							INSERT INTO @sTmpExcludeComp_WIN_C VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;     
						END 
						ELSE IF (@sTmpChipStoreType = 'WIN_N')
						BEGIN								                       
							INSERT INTO @sTmpExcludeComp_WIN VALUES (@sTmpwCompNo,@sTmpwCageCodeIn,@sTmpwCounter,@sTmpwCageCodeIn + '_' + @sTmpwCounter);;     
						END 


						IF	@sTmpCompAmt > 0
						BEGIN 
							INSERT INTO #TransferData
									( 
										wLocationGrp,
										wCompNo,
										wCageCodeIn,
										wCounter,
										wAgentCodeIn,
										wCurrCode,
										wAmount,
										wStoreType,
										TempUUID
									)
							VALUES  ( 
										@sTmpLoctionGrp,
										@sTmpwCompNo, 
										@sTmpwCageCodeIn, 
										@sTmpwCounter, 
										@sAgentCodeIn, 
										@sCurrCode, 
										CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END, 
										@sTmpChipStoreType,
										@sTempTranID
									)


							DECLARE @sbalamt NUMERIC(18,4) = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END

							UPDATE bal 
								SET 
									bal.wStoreCashChip = bal.wStoreChip - @sbalamt,
									bal.wChip_Store = bal.wChip_Store - CASE WHEN @sTmpChipStoreType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_Win = bal.wChip_Win - CASE WHEN @sTmpChipStoreType IN ('WIN_C_N','WIN_N') THEN @sbalamt ELSE 0 END,						
									bal.wChip_S_Cash = bal.wChip_S_Cash - CASE WHEN @sTmpChipStoreType IN ('STORE_C_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_S_CashChip = bal.wChip_S_CashChip - CASE WHEN @sTmpChipStoreType IN ('STORE_CC_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_S_Cheque = bal.wChip_S_Cheque - CASE WHEN @sTmpChipStoreType IN ('STORE_CH_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_W_Remittance = bal.wChip_W_Remittance - CASE WHEN @sTmpChipStoreType IN ('WIN_R_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_W_Comm = bal.wChip_W_Comm - CASE WHEN @sTmpChipStoreType IN ('WIN_C_N') THEN @sbalamt ELSE 0 END,
									bal.wChip_W_Win = bal.wChip_W_Win - CASE WHEN @sTmpChipStoreType IN ('WIN_N') THEN @sbalamt ELSE 0 END
							FROM #sSUN_AgentBal bal
							WHERE bal.wCompNo = @sTmpwCompNo
								AND bal.wCageCodeIn = @sTmpwCageCodeIn
								AND bal.wCounter = @sTmpwCounter
								AND bal.wAgentCodeIn = @sAgentCodeIn

						END
						ELSE
						BEGIN
							SET @pErrCode = 9016  --SET @pErrCode = 10005003 -- int
							SET @pErrMsg = N'結存不足'
			
							IF (@pErrCode != 0)
							BEGIN
								RAISERROR (@pErrMsg, 16, 1);     
							END
						END

						SET @sTTLTmpCompAmt = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN 0 ELSE @sTTLTmpCompAmt - @sTmpCompAmt END;
					END

					SET @sInx = @sInx + 1
				END

				/*For Debug use*/
				--SELECT * FROM #TransferData
				/*For Debug use*/

			END


			--Loop and find To Comp------------------------------------------------------------------------------------------------
			BEGIN

				DECLARE @sRunIndex INT = 1, @sRunCnt INT = 0, @sSubRunIndex INT = 1, @sSunRunCnt INT = 0
				SELECT @sRunIndex = 1, @sRunCnt = COUNT(*) FROM #TransferData td

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
				
					DECLARE @sCanTranAmt NUMERIC(18,4) = 0, @sTranLocation VARCHAR(20)

					;WITH ctelocation AS (
						SELECT DISTINCT mc.wLocation, mc.wLocationGrp FROM Rollsmary.dbo.mCompany mc 
					)
					SELECT @sCanTranAmt = wAmount, @sTranLocation = cl.wLocation FROM #TransferData td
						INNER JOIN ctelocation cl
							ON td.wLocationGrp = cl.wLocationGrp
					WHERE td.RowID = @sRunIndex
					
					SELECT @sSubRunIndex = 1 , @sSunRunCnt = COUNT(*) FROM #sDataSet_SUN_SetTransferCentre_TO 

					WHILE @sSubRunIndex <= @sSunRunCnt
					BEGIN
						DECLARE @sTranAmt NUMERIC(18,4) = 0, @sToAgentCodeIn VARCHAR(14) = '', @sTempInfoID BIGINT = 0;

						SELECT 
							@sTranAmt = wAmount - ISNULL(wTranAmt,0),
							@sToAgentCodeIn = wAgentCodeIn,
							@sTempInfoID = TempInfoID
						FROM #sDataSet_SUN_SetTransferCentre_TO 
						WHERE wRowNum = @sSubRunIndex AND (wLocation = '' OR wLocation = @sTranLocation)
						--WHERE wRowNum = @sSubRunIndex

						IF	@sTranAmt > 0 AND @sCanTranAmt > 0
						BEGIN	
						
							INSERT INTO #TransferData_TO
										( 
											RefRID,
											wLocationGrp,
											wCompNo ,
											wCageCodeIn ,
											wCounter ,
											wAgentCodeIn ,
											wCurrCode ,
											wAmount ,
											wStoreType,
											TempInfoID
										 )
							SELECT  td.RowID,
						    		td.wLocationGrp,
									comp.wCompNo,
									comp.wCageCodeIn,
									comp.wCounter,
									@sToAgentCodeIn,
									td.wCurrCode,
									CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END,
									'STORE_C_N' AS wStoreType,
									@sTempInfoID
							FROM #TransferData td 
								INNER JOIN #TranComp comp
									ON td.wLocationGrp = comp.wLocationGrp
							WHERE td.RowID = @sRunIndex 

							UPDATE sct 
							SET    sct.wtranamt = Isnull(sct.wtranamt, 0) + CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END 
							FROM   #sdataset_sun_settransfercentre_to sct 
							WHERE  sct.wrownum = @sSubRunIndex 

							SET @sCanTranAmt = @sCanTranAmt - CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END
						END

						SET @sSubRunIndex = @sSubRunIndex + 1
					END

					SET @sRunIndex = @sRunIndex + 1
				END

				-- SELECT * FROM #TransfUEAPPS_API_LICENSE_KEYerData_TO

			END
			

			--Check Preview
			SELECT td.wAgentCodeIn, mc.wLocation, td.wCurrCode, SUM(td.wAmount) AS wAmount 
			INTO #CurrentResult
			FROM #TransferData_TO td
				INNER JOIN Rollsmary.dbo.mCompany mc
					ON td.wCompNo = mc.wCompNo
			GROUP BY td.wAgentCodeIn, mc.wLocation, td.wCurrCode

			--@20201229 -- Fix 冇揀地區出ERR 
			--IF (
			--	SELECT COUNT(*) FROM #CurrentResult cr
			--		LEFT JOIN #sDataSet_SUN_SetTransferCentre_Preview pr
			--			ON cr.wLocation = pr.wLocation
			--				AND pr.wCurrCode = cr.wCurrCode
			--				AND pr.wAmount = cr.wAmount
			--	WHERE pr.wLocation IS NULL
			--) > 0
			--BEGIN
			--	SET @pErrCode = '9021';  --SET @pErrCode = '10005005';
			--	SET @pErrMsg = N'轉賬地區結存有變更, 請重新操作';
			--	RAISERROR (@pErrMsg, 16, 1);   
			--END 

						
			--------------------------------------------------------------------------------------------------
			--Gen Remark--------------------------------------------------------------------------------------------------
			--1萬 人民幣轉帳至[(BB) 003組 1施閩]
			--從[(AA) 001組 1 周焯华]轉入

			DECLARE @sRemark_FM NVARCHAR(1000),@sRemark_TO NVARCHAR(1000)
			
			SELECT @sRemark_FM = Isnull(@sRemark_FM, '') 
								 + CONVERT(NVARCHAR(20), CONVERT(REAL, Cast(dsto.wamount AS 
								 NUMERIC 
										(18, 4)) / 10000)) 
								 + N'萬 ' + mc.wcname + N'轉帳至' + '[' 
								 + ma.wagentcode_display + ' ' + ma.wcname + '] ' 
			FROM   #sdataset_sun_settransfercentre_to dsto 
				   INNER JOIN rollsmary.dbo.magent ma 
						   ON dsto.wagentcodein = ma.wagentcodein 
				   INNER JOIN rollsmary.dbo.mcurrency mc 
						   ON dsto.wcurrcode = mc.wcurrcode 
			
			SELECT @sRemark_TO = N'從 [' + ma.wagentcode_display + ' ' 
								 + ma.wcname + N'] 轉入' 
			FROM   #sdataset_sun_settransfercentre_fm dsfm 
				   INNER JOIN rollsmary.dbo.magent ma 
						   ON dsfm.wagentcodein = ma.wagentcodein 

			--SELECT @sRemark_FM,@sRemark_TO

			--Loop And Create TransferCentre Script--------------------------------------------------------------------------------------------------
			BEGIN

				SELECT @sRunIndex = 1, @sRunCnt = COUNT(*) FROM #TransferData td

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
						(
							SELECT wMainCompNo = td.wcompno, 
								   wMainCageCodeIn = td.wcagecodein, 
								   wMainCounter = td.wcounter, 
								   wCompNo = td.wcompno, 
								   wCageCodeIn = td.wcagecodein, 
								   wCounter = td.wcounter, 
								   wUpdBy = @sUpdBy, 
								   wAuthBy = @sAuthBy, 
								   wDepositor = @sDepositor, 
								   wCustomerRid = NULL, 
								   wIDNo = '', 
								   wFuncCd = 'apiSet.SUN_SetTransferCentre', 
								   td.wagentcodein, 
								   wIsRecalStoreType = 'Y'
							FROM #TransferData td WHERE RowID = @sRunIndex
							FOR XML RAW('TransferModel'), TYPE
						),
						(
							SELECT RunData = 'Y', 
								   TranID = '1', 
								   DtlID = '1', 
								   wTranSeq = '1', 
								   RowID = 0, 
								   wAgentCodeIn = td.wagentcodein, 
								   wTransferTranType = 'FROM', 
								   wTransferType = 'CHIP', 
								   wType = 'B', 
								   wCompNo = td.wcompno, 
								   wCageCodeIn = td.wcagecodein, 
								   wCounter = td.wcounter, 
								   wAmount = Abs(td.wamount), 
								   wCurrCode = td.wcurrcode, 
								   wFxRate = 1, 
								   wFxRateToHKD = curr.wfxrate, 
								   wRefNo = '', 
								   wRemark = @sRemark_FM, 
								   wSysRemark = @sRemark_FM 
							FROM   #transferdata td 
								   INNER JOIN #scurrlist_sun_settransfercentre curr 
										   ON td.wcurrcode = curr.wcurr 
							WHERE  rowid = @sRunIndex 
							FOR xml raw('TransferModelDtl'), type 
						), 
						(
							SELECT DtlID = '1', 
								   wStoreType = td.wstoretype 
							FROM   #transferdata td 
							WHERE  rowid = @sRunIndex 
							FOR xml raw('ChipTranDtl'), type 
						), 
						(
							SELECT RunData = 'Y', 
								   TranID = '1', 
								   DtlID = @sRunIndex + td.rowid, 
								   wTranSeq = @sRunIndex + td.rowid, 
								   RowID = 0, 
								   wAgentCodeIn = td.wagentcodein, 
								   wTransferTranType = 'TO', 
								   wTransferType = 'CHIP', 
								   wType = 'B', 
								   wCompNo = td.wcompno, 
								   wCageCodeIn = td.wcagecodein, 
								   wCounter = td.wcounter, 
								   wAmount = Abs(td.wamount), 
								   wCurrCode = td.wcurrcode, 
								   wFxRate = 1, 
								   wFxRateToHKD = curr.wfxrate, 
								   wRefNo = '', 
								   wRemark = @sRemark_TO, 
								   wSysRemark = @sRemark_TO 
							FROM   #transferdata_to td 
								   INNER JOIN #scurrlist_sun_settransfercentre curr 
										   ON td.wcurrcode = curr.wcurr 
							WHERE  refrid = @sRunIndex 
							FOR xml raw('TransferModelDtl'), type 
						), 			
						(
							SELECT DtlID = @sRunIndex + td.rowid, 
								   wStoreType = td.wstoretype 
							FROM   #transferdata_to td 
							WHERE  refrid = @sRunIndex 
							FOR xml raw('ChipTranDtl'), type 
						)
					FOR XML PATH('DataSet'))


					DECLARE @pSTCErrCode INT = 0, @pSTCErrMsg NVARCHAR(200);
			
					INSERT INTO #RtnResult
					EXEC [Rollsmary].[spa].[SetTransferCentre] @sXMLStr, 'N', '', 'Y', @sGuid OUTPUT, @pSTCErrCode OUTPUT, @pSTCErrMsg OUTPUT;

					IF (@pSTCErrCode <> 0)
					BEGIN
						SET @pErrCode = 9024;
						SET @pErrMsg = 'ERR_TRANSFER_FAIL (' + @pSTCErrMsg + ')';
					END;



					------ Set TransferCentre History For Apps Transfer History
					UPDATE [SUNERP].[dbo].[FinanceAppsTransferHist]
					SET UUID = @sGuid
					WHERE RowID = (SELECT TOP 1 td.TempUUID FROM #TransferData td)
					------ End Set TransferCentre History For Apps Transfer History

					------ Set TransferCentre LOG
					DECLARE @sLogRunIndex INT, @sLogRunCnt INT;

					SELECT @sLogRunIndex = 1, @sLogRunCnt = COUNT(*) FROM #TransferData_TO td

					WHILE @sLogRunIndex <= @sLogRunCnt
					BEGIN
						UPDATE SUNERP.dbo.FinanceAppsAccountInfo
						SET ActionStatus = (CASE WHEN @pErrCode != 0 THEN 'F' ELSE 'S' END)
						WHERE RowID = (SELECT TOP 1 TempInfoID FROM #TransferData_TO WHERE RowID = @sLogRunIndex)

						SET @sLogRunIndex = @sLogRunIndex + 1
					END	
					------ END Set TransferCentre LOG 
					IF (@pErrCode != 0)
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);     
					END

					SET @sRunIndex = @sRunIndex + 1
				END

			END
			
			--------------------------------------------------------------------------------------------------
			
			EXEC SUNERP.spa.SetFinanceAppsApiAuthDone 
				@pRequestID = @pRequestID, -- bigint
				@pUUID = @sGuid, -- varchar(30)
				@pIsSuccess = 'Y', -- char(1)
				@pQueryStr = N'', -- nvarchar(max)
				@pAppType = @pAppType,	-- varchar(20)  --2021 Add AppType
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT-- nvarchar(1000)

			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END

			SELECT *, @sGuid AS wGuid, @pHistoryID AS wHistoryID FROM #RtnResult

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	       COMMIT
	    END

	END TRY
	BEGIN CATCH
		
		DECLARE @sErrorNum			INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate				INT,
				@sProcedureName		VARCHAR(100),
				@sRtnCodeLog		INT,
				@sErrMessageLog		NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			   @sCatchErrorMessage = ERROR_MESSAGE(),
			   @xstate = XACT_STATE(),
			   @sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END
		if @pErrMsg<>@sCatchErrorMessage
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
						
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)

		EXEC SUNERP.spa.SetFinanceAppsApiAuthDone 
			@pRequestID = @pRequestID, -- bigint
			@pUUID = @sGuid, -- varchar(30)
			@pIsSuccess = 'F', -- char(1)
			@pQueryStr = @pErrMsg,
			@pAppType = @pAppType,	-- varchar(20) --2021 Add AppType
			@pErrCode = @pErrCodeLog OUTPUT , -- int
			@pErrMsg = @pErrMsgLog OUTPUT  -- nvarchar(1000)
					

		-- Write Log
		EXEC SUNERP.spa.WriteErrorLog 
			@sMainCompNo, 
			@sMainCompNo,
			'DB',
			'ERROR',
			@sProcedureName, 
			@pErrMsg, 
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT;

	END CATCH


	IF object_id('tempdb..#RtnResult') IS NOT NULL
		DROP TABLE #RtnResult

	IF object_id('tempdb..#Api_ReturnRowID') IS NOT NULL
		DROP TABLE #Api_ReturnRowID

	IF object_id('tempdb..#sSUN_AgentBal') IS NOT NULL
		DROP TABLE #sSUN_AgentBal

	IF object_id('tempdb..#sSUN_RowNumMap') IS NOT NULL
		DROP TABLE #sSUN_RowNumMap

	IF object_id('tempdb..#sDataSet_SUN_SetTransferCentre_FM') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetTransferCentre_FM

	IF object_id('tempdb..#sDataSet_SUN_SetTransferCentre_TO') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetTransferCentre_TO

	IF object_id('tempdb..#TranComp') IS NOT NULL
		DROP TABLE #TranComp

	IF object_id('tempdb..#sCurrList_SUN_SetTransferCentre') IS NOT NULL
		DROP TABLE #sCurrList_SUN_SetTransferCentre

	IF object_id('tempdb..#TransferData') IS NOT NULL
		DROP TABLE #TransferData

	IF object_id('tempdb..#TransferData_TO') IS NOT NULL
		DROP TABLE #TransferData_TO

	IF object_id('tempdb..#TransferData_FROM') IS NOT NULL
		DROP TABLE #TransferData_FROM

	IF object_id('tempdb..#sToLocationAmt') IS NOT NULL
		DROP TABLE #sToLocationAmt

	IF object_id('tempdb..#sDataSet_SUN_SetTransferCentre_Preview') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetTransferCentre_Preview

	IF object_id('tempdb..#CurrentResult') IS NOT NULL
		DROP TABLE #CurrentResult
END

--SELECT @pErrCode AS ErrCode , @pErrMsg AS pErrMsg



GO
