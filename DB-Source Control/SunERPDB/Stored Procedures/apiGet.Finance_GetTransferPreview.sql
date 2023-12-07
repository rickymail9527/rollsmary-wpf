SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Finance_GetTransferPreview] (
	@pLicense_Key	VARCHAR(100),
	@pXMLFm			XML,
	@pXMLTo			XML,
	@pAppType		VARCHAR(20) = '',
	@pErrCode		INT = 0			OUTPUT,
	@pErrMsg		NVARCHAR(1000)	OUTPUT
)
AS


/*
	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(1000);
	EXEC [apiGet].[Finance_GetTransferPreview]  @pLicense_Key = '134',           -- varchar(100)
												@pXMLFm = N'<DataSet>
															<Record wAgentCodeIn="1000048718" wCName="劉XX" wCName_Auth="劉XX" wCurrCode="HKD" wAmount="70000.0" wUpdBy="100000001" wAuthby="100000001"/>
															</DataSet>',
												@pXMLTo = N'<DataSet>
															<Record wAgentCodeIn="2800022901" wCName="張XX" wCurrCode="HKD" wAmount="40000.0" wUpdBy="0" wAuthby="0" wLocation=""/>
															<Record wAgentCodeIn="1000010180" wCName="張XX" wCurrCode="HKD" wAmount="30000.0" wUpdBy="0" wAuthby="0" wLocation=""/>
															</DataSet>',
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(1000)
*/
/*
	--DECLARE @pLicense_Key VARCHAR(100) = 'cc944270-fa49-404b-b602-1473f6e117dd',
	--	@pXMLFm XML = convert(xml,N'<DataSet>
	--<Record wAgentCodeIn="1000048718" wCName="劉XX" wCName_Auth="劉XX" wCurrCode="HKD" wAmount="70000.0" wUpdBy="100000001" wAuthby="100000001"/>
	--</DataSet>'),
	--	@pXMLTo XML = convert(xml,N'<DataSet>
	--<Record wAgentCodeIn="2800022901" wCName="張XX" wCurrCode="HKD" wAmount="40000.0" wUpdBy="0" wAuthby="0" wLocation=""/>
	--<Record wAgentCodeIn="1000010180" wCName="張XX" wCurrCode="HKD" wAmount="30000.0" wUpdBy="0" wAuthby="0" wLocation=""/>
	--</DataSet>'),
	--	@pErrCode INT = 0 ,
	--	@pErrMsg NVARCHAR(1000) 
*/

BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetTransferCentre

		轉帳前先PREVIEW

	*/
	SET NOCOUNT ON;

	----dbml
	DECLARE @RtnResult	AS TABLE(
		wAgentCodeIn	VARCHAR(14),
		wLocation		VARCHAR(20),
		wCurrCode		VARCHAR(3),
		wAmount			NUMERIC(18,4)
	)

	--SELECT *
	--FROM @RtnResult;
	--RETURN

	DECLARE 
		@sMainCompNo			INT = 10,
		@sBeginTranCount		INT = 0,
		@sDocHandle_FM			INT,
		@sDocHandle_TO			INT,
		@sXMLStr				XML,
		@sUpdBy					BIGINT,
		@sAuthBy				BIGINT,
		@sDepositor				NVARCHAR(100),
		@sHasLocation			VARCHAR(1) = 'N' --指定地區轉帳
		
	DECLARE
		@sGuid VARCHAR(30) = RollsMary.dbo.fnGetGuid(@sMainCompNo, 'SUN')

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';


	EXEC sp_xml_preparedocument @sDocHandle_FM OUTPUT, @pXMLFm
	EXEC sp_xml_preparedocument @sDocHandle_TO OUTPUT, @pXMLTo


	--  FROM RECORD
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SUN_SetTransferCentre_FM
	FROM OPENXML (@sDocHandle_FM, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn		VARCHAR(14), 
		wCName				NVARCHAR(30),
		wAgentCodeIn_Auth	VARCHAR(14), 
		wCName_Auth			NVARCHAR(30),
		wCurrCode			VARCHAR(3), 
		wAmount				NUMERIC(18,4),
		wUpdBy				BIGINT, 
		wAuthBy				BIGINT
	)

	SELECT @sUpdBy = wUpdBy,@sAuthBy = wAuthBy, @sDepositor = CASE WHEN ISNULL(wCName_Auth,'') = '' THEN wCName ELSE wCName_Auth END FROM #sDataSet_SUN_SetTransferCentre_FM

	--  TO RECORD
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
	    *
	INTO
	    #sDataSet_SUN_SetTransferCentre_TO
	FROM OPENXML (@sDocHandle_TO, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn	VARCHAR(14), 
		wCName			NVARCHAR(30),
		wCurrCode		VARCHAR(3), 
		wAmount			NUMERIC(18,4),
		wTranAmt		NUMERIC(18,4), 
		wLocation		VARCHAR(20)
	)

	--SELECT * FROM #sDataSet_SUN_SetTransferCentre_FM
	--SELECT * FROM #sDataSet_SUN_SetTransferCentre_TO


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
	EXEC RollsMary.dbo.spqGetCurrList '', 'HKD', '', '';	


	CREATE TABLE #TransferData (
		RowID		 INT IDENTITY,
		RefRID		 INT,
		wLocationGrp VARCHAR(15),
		wCompNo		 INT,
		wCageCodeIn  VARCHAR(14),
		wCounter	 VARCHAR(2),
		wAgentCodeIn VARCHAR(14),
		wCurrCode	 VARCHAR(3),
		wAmount		 NUMERIC(18,4),
		wStoreType   VARCHAR(10)
	)

	CREATE TABLE #TransferData_TO (
		RowID		 INT IDENTITY,
		RefRID		 INT ,
		wLocationGrp VARCHAR(15),
		wCompNo		 INT,
		wCageCodeIn  VARCHAR(14),
		wCounter	 VARCHAR(2),
		wAgentCodeIn VARCHAR(14),
		wCurrCode	 VARCHAR(3),
		wAmount		 NUMERIC(18,4),
		wStoreType   VARCHAR(10),
	)
	
	CREATE TABLE #TranComp (
		wLocationGrp VARCHAR(15),
		wCompNo		 INT,
		wCageCodeIn  VARCHAR(14),
		wCounter	 INT 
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

		--Checking------------------------------------------------------------------------------------------------
		
		--如果轉帳目標係同agent 同LOCATION 同currcode 有兩條需要throw error
		IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO GROUP BY wAgentCodeIn, wCurrCode, wLocation HAVING COUNT(1) > 1)
		BEGIN
			SET @pErrCode = '9058';
			SET @pErrMsg = N'轉帳目標代理,貨幣,地區;交易項目不能多於1';
			RAISERROR (@pErrMsg, 16, 1);  
		END

		--如果其中一條TO 有LOCATION 所有TO 都需要有
		IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO WHERE ISNULL(wLocation,'') != '')
		BEGIN
			SET @sHasLocation = 'Y'
			IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO WHERE ISNULL(wLocation,'') = '')
			OR EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO sto LEFT JOIN RollsMary.dbo.mCompany mc ON sto.wLocation = mc.wLocation WHERE mc.RowID IS NULL)
			BEGIN
				SET @pErrCode = '9018';
				SET @pErrMsg = N'ERR_LOCATION_IS_MISSING';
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


		DECLARE @sCurrWithdrawal NUMERIC(18,4), @sTodayWithdrawal NUMERIC(18,4), @sLimit NUMERIC(18,4)
						
		SELECT @sCurrWithdrawal = ( fm.wAmount * curr2.wFxRate ), 
			   @sLimit = CASE 
						   WHEN mae.wStopM = 'Y' 
								 OR ma.wType != 'AGENT' THEN 0 
						   ELSE mae.wSunAppTransferLimit 
						 END 
		FROM   #sDataSet_SUN_SetTransferCentre_FM FM 
			   INNER JOIN #sCurrList_SUN_SetTransferCentre curr2 
					   ON FM.wCurrCode = curr2.wCurr 
			   INNER JOIN RollsMary.dbo.mAgent ma 
					   ON ma.wAgentCodeIn = FM.wAgentCodeIn 
			   INNER JOIN RollsMary.dbo.mAgentExt mae 
					   ON mae.wAgentCodeIn = FM.wAgentCodeIn 

		SELECT @sTodayWithdrawal = Sum(ect.wCashChip * curr.wFxRate) 
		FROM   #sDataSet_SUN_SetTransferCentre_FM FM 
			   INNER JOIN RollsMary.dbo.eChipTran ect 
					   ON ect.wAgentCodeIn = FM.wAgentCodeIn 
			   INNER JOIN #sCurrList_SUN_SetTransferCentre curr 
					   ON ect.wCurrCode = curr.wCurr 
		GROUP  BY ect.wUpdBy, 
				  ect.wTranType, 
				  CONVERT(DATE, ect.wCurDateTime) 
		HAVING ect.wUpdBy = '100000001' 
			   AND ect.wTranType = 'CR' 
			   AND CONVERT(DATE, ect.wCurDateTime) = CONVERT(DATE, dbo.fnUTC8Now()) 
						
		--SELECT @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0),@sLimit
		IF @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0) > @sLimit
		BEGIN
			SET @pErrCode = '9019';
			SET @pErrMsg = N'Over Limit, your limit per day is ' + CONVERT(VARCHAR(20),@sLimit);
			RAISERROR (@pErrMsg, 16, 1);     
		END

		IF (SELECT SUM(wAmount) FROM #sDataSet_SUN_SetTransferCentre_FM sdssstcf) <> (SELECT SUM(wAmount) FROM #sDataSet_SUN_SetTransferCentre_TO sdssstct)
		BEGIN
			SET @pErrCode = '9020';
			SET @pErrMsg = N'轉帳金額不符';
			RAISERROR (@pErrMsg, 16, 1);     
		END

		--------------------------------------------------------------------------------------------------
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
		----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
		--如果無指定地區...存款最大COMP 行先	

		--Search CompNo for Transfer-----------------------------------------------------------------------------------------------------------
		BEGIN 
			
			SELECT ab.wCageCodeIn + '_' + ab.wCounter AS wCounterKey, 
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
				   ab.wLineGrp, 

					ab.wChip_S_Cash_New AS wChip_S_Cash,
					ab.wChip_S_CashChip_New AS wChip_S_CashChip,
					ab.wChip_S_Cheque_New AS wChip_S_Cheque,
					ab.wChip_W_Remittance_New AS wChip_W_Remittance,
					ab.wChip_W_Comm_New AS wChip_W_Comm,
					ab.wChip_W_Win_New AS wChip_W_Win 

			INTO   #sSUN_AgentBal 
			FROM   RollsMary.dbo.mAgentBal ab 
				   INNER JOIN #sDataSet_SUN_SetTransferCentre_FM fm 
						   ON ab.wAgentCodeIn = fm.wAgentCodeIn 
							  AND ab.wCurrCode = fm.wCurrCode 

			DECLARE @sTmpExcludeComp_LingGrp_bak TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	 --排除公司名單 LingGrp
			DECLARE @sTmpExcludeComp_LingGrp TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	 --排除公司名單 LingGrp
			DECLARE @sTmpExcludeComp_STORE_C TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_C
			DECLARE @sTmpExcludeComp_STORE_CC TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CC
			DECLARE @sTmpExcludeComp_STORE_CH TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CH
			DECLARE @sTmpExcludeComp_WIN_R TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN_R
			DECLARE @sTmpExcludeComp_WIN_C TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN_C
			DECLARE @sTmpExcludeComp_WIN TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN

			---------------------------------------------------------
			DECLARE @sUserLineGrp NVARCHAR(10) = '' -- Set it Sun City
			DECLARE @sAgentLineGrp NVARCHAR(10),@sAgentCodeIn VARCHAR(14), @sCurrCode VARCHAR(3)

			SELECT @sAgentLineGrp = ISNULL(wLineGrp, ''), 
				   @sAgentCodeIn = ma.wAgentCodeIn, 
				   @sCurrCode = fm.wCurrCode 
			FROM   RollsMary.dbo.mAgent ma 
				   INNER JOIN #sDataSet_SUN_SetTransferCentre_FM fm 
						   ON ma.wAgentCodeIn = fm.wAgentCodeIn 

			SELECT wRowNum = ROW_NUMBER() 
							   OVER( 
								 ORDER BY mc.wCompNo, mc.wCageCodeIn), 
				   mc.wCompNo, 
				   mc.wCageCodeIn, 
				   '1' AS wCounter 
			INTO   #sSUN_RowNumMap 
			FROM   RollsMary.dbo.mCage mc WITH (NOLOCK) 
			---------------------------------------------------------

			-- 沒有權限唔洗CHECK
			INSERT INTO @sTmpExcludeComp_LingGrp 
			SELECT wCompNo, 
				   wCageCodeIn, 
				   wCounter, 
				   wCageCodeIn + '_' + wCounter AS wCounterKey 
			FROM   (SELECT clg.wCompNo, 
						   rmap.wCageCodeIn, 
						   rmap.wCounter, 
						   clg.wLineGrp, 
						   clg.wCounterExcludeLineGrp, 
						   wHasRight = CASE 
										 -- CASE 1  太陽城情況,  
										 --  1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access 
										 --  2, Agent的線頭於該場有櫃檯, 無權限 
										 -- CASE 2  外線情況 
										 --  1, Agent Line Grp一定要用User一樣, 
										 --  2, 讓場地要有外櫃counter 
										 WHEN @sUserLineGrp = '' 
											  AND ( @sAgentLineGrp != '' 
													AND ',' + clg.wCounterExcludeLineGrp + 
														',' LIKE 
														'%,' + @sAgentLineGrp + ',%' ) THEN 
										 'N' 
										 WHEN @sUserLineGrp != '' 
											  AND @sUserLineGrp = @sAgentLineGrp 
											  AND ',' + clg.wCounterExcludeLineGrp + ',' NOT 
												  LIKE 
												  '%,' + @sUserLineGrp + ',%' THEN 'N' 
										 ELSE 'Y' 
									   END 
					FROM   RollsMary.dbo.mCompanyLineGrp clg 
						   INNER JOIN #sSUN_RowNumMap rmap 
								   ON clg.wCageCodeIn = rmap.wCageCodeIn 
					WHERE  clg.wHaveCounter = 1 
						   AND clg.wExpireYearMth = '' 
						   AND clg.wLineGrp = '') AS HasRight 
			WHERE  wHasRight = 'N'; 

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
				SELECT @sCnt = COUNT(*) FROM #sDataSet_SUN_SetTransferCentre_TO
				INSERT INTO @sTmpExcludeComp_LingGrp_bak
				SELECT * FROM @sTmpExcludeComp_LingGrp
			END

			--SELECT @sTTLTmpCompAmt
			WHILE (@sInx <= @sCnt)
			BEGIN
				IF @sHasLocation = 'Y'
				BEGIN
					DECLARE @sLocation VARCHAR(20)
					SELECT @sTTLTmpCompAmt = wAmount, @sLocation = wLocation FROM #sToLocationAmt WHERE RunID = @sInx
					DELETE FROM @sTmpExcludeComp_LingGrp 
						
					INSERT INTO @sTmpExcludeComp_LingGrp
					SELECT * FROM @sTmpExcludeComp_LingGrp_bak

					INSERT INTO @sTmpExcludeComp_LingGrp
					(
						wCompNo,
						wCageCodeIn,
						wCounter,
						wCounterKey
					)
						
					SELECT mc.wCompNo, 
						   mc2.wCageCodeIn, 
						   '1'                         AS wCounter, 
						   mc2.wCageCodeIn + '_' + '1' AS wCounterKey 
					FROM   RollsMary.dbo.mCompany mc 
						   INNER JOIN RollsMary.dbo.mCage mc2 
								   ON mc.wCompNo = mc2.wCompNo 
					WHERE  mc.wLocation <> @sLocation 
				END

				--OP#45020 轉帳功能要封了不可以動用馬尼拉地區的錢做轉帳
				--BEGIN
				--	INSERT INTO @sTmpExcludeComp_LingGrp
				--	(
				--		wCompNo,
				--		wCageCodeIn,
				--		wCounter,
				--		wCounterKey
				--	)
						
				--	SELECT mc.wcompno, 
				--			mc2.wcagecodein, 
				--			'1'                         AS wCounter, 
				--			mc2.wcagecodein + '_' + '1' AS wCounterKey 
				--	FROM   rollsmary.dbo.mcompany mc 
				--			INNER JOIN rollsmary.dbo.mcage mc2 
				--					ON mc.wcompno = mc2.wcompno 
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
				
				DECLARE @sTmpwCompNo       INT = 0, 
						@sTmpwCageCodeIn   VARCHAR(14) = '', 
						@stmpwCounter      VARCHAR(2) = '', 
						@sTmpCompAmt       NUMERIC(18, 4) = 0, 
						@sTmpLoctionGrp    VARCHAR(15) = '', 
						@sTmpChipStoreType VARCHAR(10) = 'STORCE_C_N' 


					;WITH cteCompSeq AS (
						SELECT ROW_NUMBER() 
								 OVER ( 
								   ORDER BY ab.wChip_S_Cash DESC) AS wCompSeq, 
							   mc.wCompNo, 
							   ab.wCageCodeIn, 
							   ab.wCounter, 
							   ab.wCounterKey, 
							   'STORE_C_N'                          AS wChipStoreType 
						FROM   #sSUN_AgentBal ab 
							   INNER JOIN #sDataSet_SUN_SetTransferCentre_FM at 
									   ON ab.wAgentCodeIn = at.wAgentCodeIn 
										  AND ab.wCurrCode = at.wCurrCode 
							   INNER JOIN RollsMary.dbo.mCompany mc 
									   ON ab.wCompNo = mc.wCompNo 
						WHERE  Floor(ab.wChip_S_Cash) > 0 
							   AND ab.wCounterKey NOT IN (SELECT wCounterKey 
														  FROM   @sTmpExcludeComp_LingGrp) 
							   AND ab.wCounterKey NOT IN (SELECT wCounterKey 
														  FROM   @sTmpExcludeComp_STORE_C) 
					
						UNION ALL 

						SELECT 2000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_S_CashChip DESC) AS wCompSeq, 
						mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'STORE_CC_N' AS wChipStoreType
						FROM #sSUN_AgentBal ab
								INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																	AND ab.wCurrCode = at.wCurrCode 																		
								INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
						WHERE FLOOR(ab.wChip_S_CashChip) > 0
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)      
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CC)                     
							
						UNION ALL 

						SELECT 3000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_S_Cheque DESC) AS wCompSeq, 
						mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'STORE_CH_N' AS wChipStoreType
						FROM #sSUN_AgentBal ab
								INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																	AND ab.wCurrCode = at.wCurrCode 																		
								INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
						WHERE FLOOR(ab.wChip_S_Cheque) > 0
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)   
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CH)                        
							
						UNION ALL 

						SELECT 4000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Remittance DESC) AS wCompSeq, 
						mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_R_N' AS wChipStoreType
						FROM #sSUN_AgentBal ab
								INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																	AND ab.wCurrCode = at.wCurrCode 																		
								INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
						WHERE FLOOR(ab.wChip_W_Remittance) > 0
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)   
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_R)                        
							
						UNION ALL 

						SELECT 5000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Comm DESC) AS wCompSeq, 
						mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_C_N' AS wChipStoreType
						FROM #sSUN_AgentBal ab
								INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																	AND ab.wCurrCode = at.wCurrCode 																		
								INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
						WHERE FLOOR(ab.wChip_W_Comm) > 0
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)                          
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_C) 

						UNION ALL 

						SELECT 6000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Win DESC) AS wCompSeq, 
						mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_N' AS wChipStoreType
						FROM #sSUN_AgentBal ab
								INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																	AND ab.wCurrCode = at.wCurrCode 																		
								INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
						WHERE FLOOR(ab.wChip_W_Win) > 0
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)  
						AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN) 

					), ctewChip_S_Cash_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo, 
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey,
							wAmount = FLOOR(ISNULL(ab.wChip_S_Cash,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey
							WHERE cs.wChipStoreType = 'STORE_C_N'
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_C) 
							ORDER BY cs.wCompSeq 
					), ctewChip_S_CashChip_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo, 
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey,
							wAmount = FLOOR(ISNULL(ab.wChip_S_CashChip,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey
							WHERE cs.wChipStoreType = 'STORE_CC_N'
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CC) 
							ORDER BY cs.wCompSeq 
					), ctewChip_S_Cheque_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo, 
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey,
							wAmount = FLOOR(ISNULL(ab.wChip_S_Cheque,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey
							WHERE cs.wChipStoreType = 'STORE_CH_N'
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CH) 
							ORDER BY cs.wCompSeq 
					), ctewChip_W_Remittance_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo, 
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey,
							wAmount = FLOOR(ISNULL(ab.wChip_W_Remittance,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey
							WHERE cs.wChipStoreType = 'WIN_R_N'
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_R) 
							ORDER BY cs.wCompSeq 
					), ctewChip_W_Comm_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo, 
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey,
							wAmount = FLOOR(ISNULL(ab.wChip_W_Comm,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey
							WHERE cs.wChipStoreType = 'WIN_C_N'
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_C) 
							ORDER BY cs.wCompSeq 
					), ctewChip_W_Win_data AS (
						SELECT Top 1 wCompNo = ab.wCompNo,
							wCageCodeIn = ab.wCageCodeIn,
							wCounter = ab.wCounter,
							wCounterKey = ab.wCounterKey, 
							wAmount = FLOOR(ISNULL(ab.wChip_W_Win,0)),
							wlocationGrp = CASE WHEN mc.wCompNo = 30 THEN 'philip02' ELSE mc.wLocationGrp END,
							wChipStoreType = cs.wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 
																			
									INNER JOIN RollsMary.dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
									INNER JOIN cteCompSeq cs ON ab.wCompNo = cs.wCompNo AND ab.wCounterKey = cs.wCounterKey 
							WHERE cs.wChipStoreType = 'WIN_N'  
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN)  
							ORDER BY cs.wCompSeq 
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
											        
					--Check Comp enough credit---------------------------
					SELECT Top 1 @sTmpwCompNo = wCompNo, 
								@sTmpwCageCodeIn = wCageCodeIn,
								@sTmpwCounter = wCounter,
								@sTmpCompAmt = wAmount,
								@sTmpLoctionGrp = wlocationGrp,
								@sTmpChipStoreType = wChipStoreType
					FROM ctw_data	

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
								( wLocationGrp,
									wCompNo ,
									wCageCodeIn ,
									wCounter ,
									wAgentCodeIn ,
									wCurrCode ,
									wAmount ,
									wStoreType
								)
						VALUES  ( @sTmpLoctionGrp,
									@sTmpwCompNo , 
									@sTmpwCageCodeIn , 
									@sTmpwCounter , 
									@sAgentCodeIn , 
									@sCurrCode , 
									CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END , 
									@sTmpChipStoreType  
								)


						DECLARE @sbalamt NUMERIC(18,4) = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN @sTTLTmpCompAmt ELSE @sTmpCompAmt END

						UPDATE bal SET 
						bal.wStoreCashChip = bal.wStoreChip - @sbalamt
						,bal.wChip_Store = bal.wChip_Store - CASE WHEN @sTmpChipStoreType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N') THEN @sbalamt ELSE 0 END 
						,bal.wChip_Win = bal.wChip_Win - CASE WHEN @sTmpChipStoreType IN ('WIN_C_N','WIN_N') THEN @sbalamt ELSE 0 END
	
						,bal.wChip_S_Cash = bal.wChip_S_Cash - CASE WHEN @sTmpChipStoreType IN ('STORE_C_N') THEN @sbalamt ELSE 0 END
						,bal.wChip_S_CashChip = bal.wChip_S_CashChip - CASE WHEN @sTmpChipStoreType IN ('STORE_CC_N') THEN @sbalamt ELSE 0 END
						,bal.wChip_S_Cheque = bal.wChip_S_Cheque - CASE WHEN @sTmpChipStoreType IN ('STORE_CH_N') THEN @sbalamt ELSE 0 END
						,bal.wChip_W_Remittance = bal.wChip_W_Remittance - CASE WHEN @sTmpChipStoreType IN ('WIN_R_N') THEN @sbalamt ELSE 0 END
						,bal.wChip_W_Comm = bal.wChip_W_Comm - CASE WHEN @sTmpChipStoreType IN ('WIN_C_N') THEN @sbalamt ELSE 0 END
						,bal.wChip_W_Win = bal.wChip_W_Win - CASE WHEN @sTmpChipStoreType IN ('WIN_N') THEN @sbalamt ELSE 0 END
						
						FROM #sSUN_AgentBal bal
						WHERE bal.wCompNo = @sTmpwCompNo
						AND bal.wCageCodeIn = @sTmpwCageCodeIn
						AND bal.wCounter = @sTmpwCounter
						AND bal.wAgentCodeIn = @sAgentCodeIn

					END
					ELSE
					BEGIN
						SET @pErrCode = 9016 -- int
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
		

		END

		----------------------------------------------------------------------------------------------------------------------------------------

		--Loop and find To Comp------------------------------------------------------------------------------------------------
		BEGIN

			DECLARE @sRunIndex INT = 1, @sRunCnt INT = 0, @sSubRunIndex INT = 1, @sSunRunCnt INT = 0
			SELECT @sRunIndex = 1, @sRunCnt = COUNT(*) FROM #TransferData td

			WHILE @sRunIndex <= @sRunCnt
			BEGIN
				
				DECLARE @sCanTranAmt NUMERIC(18,4) = 0, @sTranLocation VARCHAR(20)
				;WITH ctelocation AS (
					SELECT DISTINCT mc.wLocation, mc.wLocationGrp FROM RollsMary.dbo.mCompany mc 
				)
				SELECT @sCanTranAmt = wAmount, @sTranLocation = cl.wLocation FROM #TransferData td
				INNER JOIN ctelocation cl
				ON td.wLocationGrp = cl.wLocationGrp
				WHERE td.RowID = @sRunIndex
					

				SELECT @sSubRunIndex = 1 , @sSunRunCnt = COUNT(*) FROM #sDataSet_SUN_SetTransferCentre_TO 
				WHILE @sSubRunIndex <= @sSunRunCnt
				BEGIN
					DECLARE @sTranAmt NUMERIC(18,4) = 0, @sToAgentCodeIn VARCHAR(14) = ''
					SELECT @sTranAmt = wAmount - ISNULL(wTranAmt,0),@sToAgentCodeIn = wAgentCodeIn FROM #sDataSet_SUN_SetTransferCentre_TO WHERE wRowNum = @sSubRunIndex AND (wLocation = '' OR wLocation = @sTranLocation)

					IF	@sTranAmt > 0 AND @sCanTranAmt > 0
					BEGIN	
						
						INSERT INTO #TransferData_TO
								( RefRID,
									wLocationGrp,
									wCompNo ,
									wCageCodeIn ,
									wCounter ,
									wAgentCodeIn ,
									wCurrCode ,
									wAmount ,
									wStoreType
								)
						SELECT td.RowID,
							td.wLocationGrp,
							comp.wCompNo,
							comp.wCageCodeIn,
							comp.wCounter,
							@sToAgentCodeIn,
							td.wCurrCode,
							CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END,
							'STORE_C_N' AS wStoreType							
						FROM #TransferData td 
						INNER JOIN #TranComp comp
						ON td.wLocationGrp = comp.wLocationGrp
						WHERE td.RowID = @sRunIndex 

						UPDATE sct SET sct.wTranAmt = ISNULL(sct.wTranAmt,0) + CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END 
						FROM #sDataSet_SUN_SetTransferCentre_TO sct WHERE sct.wRowNum = @sSubRunIndex

						SET @sCanTranAmt = @sCanTranAmt - CASE WHEN @sCanTranAmt > @sTranAmt THEN @sTranAmt ELSE @sCanTranAmt END
					END

					SET @sSubRunIndex = @sSubRunIndex + 1
				END

				SET @sRunIndex = @sRunIndex + 1
			END

			--SELECT * FROM #TransferData_TO

		END

		SELECT td.wAgentCodeIn, mc.wLocation, td.wCurrCode, SUM(td.wAmount) AS wAmount 
		FROM #TransferData_TO td
		INNER JOIN RollsMary.dbo.mCompany mc
		ON td.wCompNo = mc.wCompNo
		GROUP BY td.wAgentCodeIn, mc.wLocation, td.wCurrCode


	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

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

		Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)

		-- Write Log
		EXEC SUNERP.spa.WriteErrorLog 
			@sMainCompNo, 
			@sMainCompNo,
			'DB',
			'ERROR',
			@sProcedureName, 
			@pErrMsg, 
			@pErrCodeLog OUTPUT,
			@pErrMsgLog OUTPUT;
	END CATCH			
		

	EXEC sp_xml_removedocument @sDocHandle_FM
	EXEC sp_xml_removedocument @sDocHandle_TO


	IF object_id('tempdb..#sSUN_AgentBal') IS NOT NULL
		DROP TABLE #sSUN_AgentBal

	IF object_id('tempdb..#sSUN_RowNumMap') IS NOT NULL
		DROP TABLE #sSUN_RowNumMap

	IF object_id('tempdb..#sDataSet_SUN_SetTransferCentre_FM') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetTransferCentre_FM

	IF object_id('tempdb..#sDataSet_SUN_SetTransferCentre_TO') IS NOT NULL
		DROP TABLE #sDataSet_SUN_SetTransferCentre_TO
		
	IF object_id('tempdb..#sCurrList_SUN_SetTransferCentre') IS NOT NULL
		DROP TABLE #sCurrList_SUN_SetTransferCentre

	IF object_id('tempdb..#TransferData') IS NOT NULL
		DROP TABLE #TransferData



	IF object_id('tempdb..#sToLocationAmt') IS NOT NULL
		DROP TABLE #sToLocationAmt

	IF object_id('tempdb..#TransferData_TO') IS NOT NULL
		DROP TABLE #TransferData_TO

	IF object_id('tempdb..#TranComp') IS NOT NULL
		DROP TABLE #TranComp

END


--SELECT @pErrMsg








SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON


GO
