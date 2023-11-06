SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUN_SetTransferCentre] (
	@pLicense_Key VARCHAR(100),
	@pXMLFm XML,
	@pXMLTo XML,
	@pRequestID bigint=0,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
	)
AS

--DECLARE @pLicense_Key VARCHAR(100) = 'cc944270-fa49-404b-b602-1473f6e117dd',
--	@pXMLFm XML = convert(xml,N'<DataSet>
--<Record wAgentCodeIn="1000055729" wCName="劉XX" wCName_Auth="劉XX" wCurrCode="HKD" wAmount="20000.0" wUpdBy="100000001" wAuthby="100000001"/>
--</DataSet>'),
--	@pXMLTo XML = convert(xml,N'<DataSet>
--<Record wAgentCodeIn="2800022901" wCName="周焯華" wCurrCode="HKD" wAmount="20000.0" wUpdBy="0" wAuthby="0" wLocation=""/>
--</DataSet>'),
--	@pRequestID bigint=99000002584426,
--	@pErrCode INT = 0 ,
--	@pErrMsg NVARCHAR(1000) 

BEGIN
	/*
		版面：RollsMary.WebAPI.TG > SetTransferCentre

		OP#33195 [Sc service] 加入轉賬地區

	*/
	SET NOCOUNT ON;

	----dbml
	DECLARE @RtnResult AS TABLE(

		TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wGuid					VARCHAR(30)

	)

	--SELECT *
	--FROM @RtnResult;
	--RETURN;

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
		@sGuid VARCHAR(30) = dbo.fnGetGuid(@sMainCompNo, 'SUN')

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	CREATE TABLE #RtnResult (
	    TranID					INT
		,DtlID					INT
		,wTranSeq				INT
		,wTranSubSeq			INT
		,wTransferTranType		VARCHAR(6)
		,wTranType				VARCHAR(6)
		,wTransferType			VARCHAR(20)
		,wType					VARCHAR(10)	
		,wStoreType				VARCHAR(10)	
		,wRefNo					VARCHAR(20)
		,RowID					BIGINT
		,wTranAgentCodeIn		VARCHAR(14)
		,wTranAgentCode			NVARCHAR(20)
		,wTranAgentCode_Display	NVARCHAR(30)
		,wRelateAgentCodeIn		VARCHAR(14) 
		,wRelateAgentCode		NVARCHAR(20)
		,wCompNo				INT
		,wCompCName				NVARCHAR(20)
		,wLocationGrp			VARCHAR(15)	
		,wCageCodeIn			VARCHAR(14)
		,wCageCName				NVARCHAR(30)
		,wCounter				VARCHAR(2)	
		,wCurrCode				VARCHAR(3)		
		,wCurDateTime			DATETIME2
  		,wRemark				NVARCHAR(1500)
		,wSysRemark				NVARCHAR(1500)      
		,wIsInternalTran		CHAR(1)
		,wAmount				NUMERIC(18,4)
		,wAmountHKD				NUMERIC(18,4)
		,wFxRate				NUMERIC(12,6)
		,wFxRateToHKD			NUMERIC(12,6)
		,wPenalty				NUMERIC(18,4)
		,wPenaltyHKD			NUMERIC(18,4)
		,wAction				CHAR(1)
		,wCustomerRID			BIGINT
		,wCustomer				NVARCHAR(50)
		,wGuid					VARCHAR(30)
	)

	Create TABLE #Api_ReturnRowID (
	    RowID		BIGINT
	)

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
		wAgentCodeIn VARCHAR(14), wCName NVARCHAR(30),
		wAgentCodeIn_Auth VARCHAR(14), wCName_Auth NVARCHAR(30),
		wCurrCode VARCHAR(3), wAmount NUMERIC(18,4),
		wUpdBy BIGINT, wAuthBy BIGINT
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
		wAgentCodeIn VARCHAR(14), wCName NVARCHAR(30),
		wCurrCode VARCHAR(3), wAmount NUMERIC(18,4),
		wTranAmt NUMERIC(18,4), wLocation VARCHAR(20)
	)

	--SELECT * FROM #sDataSet_SUN_SetTransferCentre_FM
	--SELECT * FROM #sDataSet_SUN_SetTransferCentre_TO

	CREATE TABLE #TranComp (
		wLocationGrp VARCHAR(15),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCounter INT 
	)

	INSERT INTO #TranComp ( wLocationGrp , wCompNo , wCageCodeIn , wCounter)
	VALUES  
	 ( 'aust01' ,  31 , '3100000001' , 1 )
	 ,( 'kor01' ,  42 , '4200000001' , 1 )
	 ,( 'mac01' ,  95 , '9500000001' , 1 )
	 ,( 'philip01' , 43 , '4300000001' , 1 )
	 ,( 'philip02' , 43 , '4300000001' , 1 )
	 ,( 'viet01' ,  51 , '5100000001' , 1 )
	 ,( 'camb01' ,  52 , '5200000001' , 1 )

	Create table #sCurrList_SUN_SetTransferCentre
	(	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide numeric(12,6) default 0,
		wToCurr varchar(3)		
	);
	
	Insert into #sCurrList_SUN_SetTransferCentre (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
	EXEC dbo.spqGetCurrList '', 'HKD', '', '';	


	CREATE TABLE #TransferData (
		RowID INT IDENTITY,
		RefRID INT,
		wLocationGrp VARCHAR(15),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCounter VARCHAR(2),
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,4),
		wStoreType VARCHAR(10),
	)

	CREATE TABLE #TransferData_TO (
		RowID INT IDENTITY,
		RefRID INT ,
		wLocationGrp VARCHAR(15),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wCounter VARCHAR(2),
		wAgentCodeIn varchar(14),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,4),
		wStoreType VARCHAR(10),
	)

	BEGIN TRY
		
		-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

			--Checking------------------------------------------------------------------------------------------------
			IF (SELECT COUNT(*) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SUN_API_LICENSE_KEY' AND mst.wValue = @pLicense_Key) = 0
			BEGIN
				SET @pErrCode = '10005001';
				SET @pErrMsg = N'License Key Not Found';
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--如果其中一條TO 有LOCATION 所有TO 都需要有
			IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO WHERE ISNULL(wLocation,'') != '')
			BEGIN
				SET @sHasLocation = 'Y'
				IF EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO WHERE ISNULL(wLocation,'') = '')
				OR EXISTS (SELECT 1 FROM #sDataSet_SUN_SetTransferCentre_TO sto LEFT JOIN dbo.mCompany mc ON sto.wLocation = mc.wLocation WHERE mc.RowID IS NULL)
				BEGIN
					SET @pErrCode = '10005004';
					SET @pErrMsg = N'please select location';
					RAISERROR (@pErrMsg, 16, 1);    
				END
			END


			DECLARE @sCurrWithdrawal NUMERIC(18,4), @sTodayWithdrawal NUMERIC(18,4), @sLimit NUMERIC(18,4)
						
			SELECT @sCurrWithdrawal = (fm.wAmount * curr2.wFxRate) , @sLimit = CASE WHEN mae.wStopM = 'Y' OR ma.wType != 'AGENT' THEN 0 ELSE mae.wSunAppTransferLimit END 
			FROM #sDataSet_SUN_SetTransferCentre_FM FM
			INNER JOIN #sCurrList_SUN_SetTransferCentre curr2
			ON FM.wCurrCode = curr2.wCurr
			INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = FM.wAgentCodeIn
			INNER JOIN dbo.mAgentExt mae
			ON mae.wAgentCodeIn = FM.wAgentCodeIn

			SELECT @sTodayWithdrawal = SUM(ect.wCashChip * curr.wFxRate) 
			FROM #sDataSet_SUN_SetTransferCentre_FM FM
			INNER JOIN dbo.eChipTran ect 
			ON ect.wAgentCodeIn = FM.wAgentCodeIn
			INNER JOIN #sCurrList_SUN_SetTransferCentre curr
			ON ect.wCurrCode = curr.wCurr
			GROUP BY ect.wUpdBy,ect.wTranType,CONVERT(DATE,ect.wCurDateTime)
			HAVING ect.wUpdBy = '100000001' AND ect.wTranType = 'CR' AND CONVERT(DATE,ect.wCurDateTime) = CONVERT(DATE,dbo.fnUTC8Now())
						
			--SELECT @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0),@sLimit
			IF @sCurrWithdrawal + ISNULL(@sTodayWithdrawal,0) > @sLimit
			BEGIN
				SET @pErrCode = '10005002';
				SET @pErrMsg = N'Over Limit, your limit per day is ' + CONVERT(VARCHAR(20),@sLimit);
				RAISERROR (@pErrMsg, 16, 1);     
			END

			--------------------------------------------------------------------------------------------------
			--Special Checking 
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
				FROM dbo.eTransferCentreDtl etcd 
				INNER JOIN #sDataSet_SUN_SetTransferCentre_FM FM
				ON etcd.wAgentCodeIn = FM.wAgentCodeIn
				WHERE etcd.wCurDateTime >= FORMAT(GETDATE(),'yyyy-MM-dd')
				AND etcd.wIsTransfer = 'Y'
				AND etcd.wProcessType IN ('SUN','STC')
				AND etcd.wType = 'CHIP' AND etcd.wRelatType = 'CHIP'

				IF @sCurrWithdrawal + ISNULL(@sTodayTranAmt,0)  > 2000000
				BEGIN
					SET @pErrCode = 10005002
					SET @pErrMsg = CONCAT(CHAR(10),N'超出每天交易限額' )
					RAISERROR (@pErrMsg, 16, 1);  

				END	

			END
			--------------------------------------------------------------------------------------------------
			--前後數 提款額不能大於後數
			BEGIN
				DECLARE @sAfterBalAmt NUMERIC(18,4) = 0

				SELECT @sAfterBalAmt = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END 
				FROM #sDataSet_SUN_SetTransferCentre_FM FM
				INNER JOIN mAgentBalDtl mabd
				ON FM.wAgentCodeIn = mabd.wAgentCodeIn
				AND fm.wCurrCode = mabd.wCurrCode
				
				IF @sCurrWithdrawal > ISNULL(@sAfterBalAmt,0)
				BEGIN
					SET @pErrCode = 10005007
					SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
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
			--INNER JOIN dbo.mAgentBalRollingDay mabrd 
			--ON fm.wAgentCodeIn = mabrd.wAgentCodeIn
			--WHERE mabrd.wDate >= '2019-10-01' ) = 0
			--BEGIN
			--	SET @pErrCode = 10005007
			--	SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
			--	RAISERROR (@pErrMsg, 16, 1); 
			--END

			--;WITH cteRollingCnt AS (
			--	SELECT ct.wAgentCodeIn, COUNT(1) AS wCnt
			--	FROM #sDataSet_SUN_SetTransferCentre_TO ct
			--	INNER JOIN dbo.mAgentBalRollingDay mabrd 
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
			--	SET @pErrCode = 10005007
			--	SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
			--	RAISERROR (@pErrMsg, 16, 1); 
			--END

			--不達標戶口
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN sunerp.dbo.AgentLabelSnapshot als
			ON fm.wAgentCodeIn = als.AgentCodeIn
			WHERE als.LabelCode = 'NOTTOSTANDARD' ) > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN sunerp.dbo.AgentLabelSnapshot als
			ON ct.wAgentCodeIn = als.AgentCodeIn
			WHERE als.LabelCode = 'NOTTOSTANDARD' ) > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--新開戶			 			
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN dbo.mAgent ma
			ON fm.wAgentCodeIn = ma.wAgentCodeIn
			WHERE DATEDIFF(DAY,ma.wCreateDate, GETDATE()) <= 14 
			OR (ma.wShareGrp IN ('JJ') AND ma.wNationality <> 'KOR')  AND ma.wAgentCode_Old <> 'JJ123') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN dbo.mAgent ma
			ON ct.wAgentCodeIn = ma.wAgentCodeIn
			WHERE DATEDIFF(DAY,ma.wCreateDate, GETDATE()) <= 14
			OR ma.wStatus IN ('I','T')
			OR (ma.wShareGrp IN ('JJ') AND ma.wNationality <> 'KOR')  AND ma.wAgentCode_Old <> 'JJ123') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--帳房停用轉帳
			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm
			INNER JOIN dbo.mAgentExt ma
			ON fm.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wIsSunAppTransfer = 'N') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF (SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct
			INNER JOIN dbo.mAgentExt ma
			ON ct.wAgentCodeIn = ma.wAgentCodeIn
			WHERE ma.wIsSunAppTransfer = 'N') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--Check CF_INACTIVE
			IF @pErrCode = 0 AND 
			(SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_FM fm 
			INNER JOIN dbo.mAgentIdentity mai
			ON fm.wAgentCodeIn = mai.wAgentCodeIn
			AND mai.wType IN ('CF_INACTIVE','CF_NON_STANDARD') AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			IF @pErrCode = 0 AND 
			(SELECT COUNT(1) FROM #sDataSet_SUN_SetTransferCentre_TO ct 
			INNER JOIN dbo.mAgentIdentity mai
			ON ct.wAgentCodeIn = mai.wAgentCodeIn
			AND mai.wType IN ('CF_INACTIVE') AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pErrCode = 10005007
				SET @pErrMsg = CONCAT(CHAR(10),N'不符合轉帳條件' )
				RAISERROR (@pErrMsg, 16, 1); 
			END

			--------------------------------------------------------------------------------------------------
			--Keep log for run once time.

			SET @sXMLStr = (
				SELECT
				RowID = 0,
				wCurDateTime = dbo.fnUTC8Now(), 
				wApiName = 'SUN/V1/SetTransferCentre', 
				wCheckKey = @pRequestID, 
				wGuid = @sGuid
			FOR
				XML RAW('Record'),
					ROOT('DataSet')
			);

			INSERT INTO #Api_ReturnRowID
			EXEC [spa].[SetApiReceiveTran] @sXMLStr, 'I', '', @pErrCode OUTPUT, @pErrMsg OUTPUT;
									
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END


			----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
			--如果無指定地區...存款最大COMP 行先	
			IF (@sHasLocation = 'N')
			BEGIN
				--Search CompNo for Transfer-----------------------------------------------------------------------------------------------------------
				BEGIN 
			
					SELECT 
					ab.wCageCodeIn + '_' + ab.wCounter AS wCounterKey
					,ab.wAgentCodeIn
					,ab.wCompNo
					,ab.wCageCodeIn
					,ab.wCounter
					,ab.wCurrCode
					,ab.wStoreCashChip
					,ab.wMthInterestAmt
					,ab.wCapitalAmt
					,ab.wForeignCapitalAmt
					,ab.wFreezeAmt
					,ab.wYellowAmt
					,ab.wOperateAmt
					,ab.wHoldChipAmt
					,ab.wGroupMarkerAmt
					,ab.wStoreChip
					,ab.wChip_Store
					,ab.wChip_Win
					,ab.wLineGrp 
				
					,ab.wChip_S_Cash_New AS wChip_S_Cash
					,ab.wChip_S_CashChip_New AS wChip_S_CashChip
					,ab.wChip_S_Cheque_New AS wChip_S_Cheque
					,ab.wChip_W_Remittance_New AS wChip_W_Remittance
					,ab.wChip_W_Comm_New AS wChip_W_Comm
					,ab.wChip_W_Win_New  AS wChip_W_Win 

					INTO #sSUN_AgentBal
					FROM dbo.mAgentBal ab 
					INNER JOIN #sDataSet_SUN_SetTransferCentre_FM fm
					ON ab.wAgentCodeIn = fm.wAgentCodeIn
					AND ab.wCurrCode = fm.wCurrCode


					DECLARE
					@sTmpExcludeComp_LingGrp TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))			--排除公司名單 LingGrp
					DECLARE @sTmpExcludeComp_STORE_C TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_C
					DECLARE @sTmpExcludeComp_STORE_CC TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CC
					DECLARE @sTmpExcludeComp_STORE_CH TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))	--排除公司名單 STORE_CH
					DECLARE @sTmpExcludeComp_WIN_R TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN_R
					DECLARE @sTmpExcludeComp_WIN_C TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN_C
					DECLARE @sTmpExcludeComp_WIN TABLE (wCompNo INT,wCageCodeIn VARCHAR(14),wCounter VARCHAR(2),wCounterKey VARCHAR(20))		--排除公司名單 WIN

					---------------------------------------------------------
					DECLARE @sUserLineGrp NVARCHAR(10) = '' -- Set it Sun City
					DECLARE @sAgentLineGrp NVARCHAR(10),@sAgentCodeIn VARCHAR(14), @sCurrCode VARCHAR(3)

					SELECT @sAgentLineGrp = ISNULL(wLineGrp,'') 
					,@sAgentCodeIn = ma.wAgentCodeIn
					,@sCurrCode = fm.wCurrCode
					FROM dbo.mAgent ma
					INNER JOIN #sDataSet_SUN_SetTransferCentre_FM fm
					ON ma.wAgentCodeIn = fm.wAgentCodeIn

					SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY mc.wCompNo,mc.wCageCodeIn), mc.wCompNo, mc.wCageCodeIn, '1' AS wCounter 
					INTO #sSUN_RowNumMap
					FROM dbo.mCage mc WITH (NOLOCK)
					---------------------------------------------------------

					-- 沒有權限唔洗CHECK
					INSERT INTO @sTmpExcludeComp_LingGrp
						SELECT wCompNo, wCageCodeIn, wCounter, wCageCodeIn + '_' + wCounter AS wCounterKey FROM
							(SELECT	clg.wCompNo, rmap.wCageCodeIn, rmap.wCounter, clg.wLineGrp, clg.wCounterExcludeLineGrp,
								wHasRight = CASE 
    											-- CASE 1  太陽城情況, 
        										--	1, 因部份內容存卡wLineGrp = '', 但內容存卡太陽城有full access
        										--	2, Agent的線頭於該場有櫃檯, 無權限
        										-- CASE 2  外線情況
        										--  1, Agent Line Grp一定要用User一樣,
												--	2, 讓場地要有外櫃counter
        										WHEN @sUserLineGrp = '' AND (@sAgentLineGrp != '' AND ',' + clg.wCounterExcludeLineGrp + ',' LIKE '%,' + @sAgentLineGrp + ',%') THEN 'N' 
												WHEN @sUserLineGrp != '' AND @sUserLineGrp = @sAgentLineGrp AND ',' + clg.wCounterExcludeLineGrp + ',' NOT LIKE '%,' + @sUserLineGrp + ',%' THEN 'N'
												ELSE 'Y' 
            								END
							FROM mCompanyLineGrp clg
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

					--SELECT @sTTLTmpCompAmt
			
					WHILE (@sTTLTmpCompAmt > 0)
					BEGIN
				
						DECLARE @sTmpwCompNo INT = 0
						,@sTmpwCageCodeIn VARCHAR(14) = ''
						,@stmpwCounter VARCHAR(2) = ''
						,@sTmpCompAmt NUMERIC(18,4) = 0 
						,@sTmpLoctionGrp VARCHAR(15) = ''
						,@sTmpChipStoreType VARCHAR(10) = 'STORCE_C_N'


						;WITH cteCompSeq AS (
							SELECT ROW_NUMBER() OVER (ORDER BY ab.wChip_S_Cash DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'STORE_C_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE FLOOR(ab.wChip_S_Cash) > 0 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp) 
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_C) 
					
							UNION ALL 

							SELECT 2000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_S_CashChip DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'STORE_CC_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE FLOOR(ab.wChip_S_CashChip) > 0
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)      
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CC)                     
							
							UNION ALL 

							SELECT 3000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_S_Cheque DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'STORE_CH_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE FLOOR(ab.wChip_S_Cheque) > 0
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)   
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_STORE_CH)                        
							
							UNION ALL 

							SELECT 4000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Remittance DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_R_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE FLOOR(ab.wChip_W_Remittance) > 0
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)   
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_R)                        
							
							UNION ALL 

							SELECT 5000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Comm DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_C_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
							WHERE FLOOR(ab.wChip_W_Comm) > 0
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_LingGrp)                          
							AND ab.wCounterKey NOT IN (SELECT wCounterKey FROM @sTmpExcludeComp_WIN_C) 

							UNION ALL 

							SELECT 6000 + ROW_NUMBER() OVER (ORDER BY ab.wChip_W_Win DESC) AS wCompSeq, 
							mc.wCompNo, ab.wCageCodeIn, ab.wCounter, ab.wCounterKey, 'WIN_N' AS wChipStoreType
							FROM #sSUN_AgentBal ab
									INNER JOIN  #sDataSet_SUN_SetTransferCentre_FM at ON ab.wAgentCodeIn = at.wAgentCodeIn 
																		AND ab.wCurrCode = at.wCurrCode 																		
									INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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
																			
										INNER JOIN dbo.mCompany mc ON ab.wCompNo = mc.wCompNo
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

						END
						ELSE
						BEGIN
							SET @pErrCode = 10005003 -- int
							SET @pErrMsg = N'結存不足'
			
							IF (@pErrCode != 0)
							BEGIN
								RAISERROR (@pErrMsg, 16, 1);     
							END
						END

						SET @sTTLTmpCompAmt = CASE WHEN @sTmpCompAmt > @sTTLTmpCompAmt THEN 0 ELSE @sTTLTmpCompAmt - @sTmpCompAmt END;
					END

					--SELECT * FROM #TransferData

				END

				--Loop and find To Comp------------------------------------------------------------------------------------------------
				BEGIN

					DECLARE @sRunIndex INT = 1, @sRunCnt INT = 0, @sSubRunIndex INT = 1, @sSunRunCnt INT = 0
					SELECT @sRunIndex = 1, @sRunCnt = COUNT(*) FROM #TransferData td

					WHILE @sRunIndex <= @sRunCnt
					BEGIN
				
						DECLARE @sCanTranAmt NUMERIC(18,4) = 0
						SELECT @sCanTranAmt = wAmount FROM #TransferData td WHERE td.RowID = @sRunIndex

						SELECT @sSubRunIndex = 1 , @sSunRunCnt = COUNT(*) FROM #sDataSet_SUN_SetTransferCentre_TO 
						WHILE @sSubRunIndex <= @sSunRunCnt
						BEGIN
							DECLARE @sTranAmt NUMERIC(18,4) = 0, @sToAgentCodeIn VARCHAR(14) = ''
							SELECT @sTranAmt = wAmount - ISNULL(wTranAmt,0),@sToAgentCodeIn = wAgentCodeIn FROM #sDataSet_SUN_SetTransferCentre_TO WHERE wRowNum = @sSubRunIndex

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
			END
			ELSE
			--如果指定地區..只可以用同地區存款
			BEGIN
				--SELECT * FROM #sDataSet_SUN_SetTransferCentre_FM sdssstcf
				--SELECT * FROM #sDataSet_SUN_SetTransferCentre_TO sdssstct
				
				INSERT INTO #TransferData
						(	RefRID,
							wLocationGrp,
							wCompNo ,
							wCageCodeIn ,
							wCounter ,
							wAgentCodeIn ,
							wCurrCode ,
							wAmount ,
							wStoreType
						)
				SELECT 
					sto.wRowNum,
					tc.wLocationGrp,
					tc.wCompNo,
					tc.wCageCodeIn,
					tc.wCounter,
					(SELECT TOP 1 wAgentCodeIn FROM #sDataSet_SUN_SetTransferCentre_FM) AS wAgentCodeIn,
					sto.wCurrCode,
					sto.wAmount,
					'STORE_C_N' AS wStoreType
				FROM #sDataSet_SUN_SetTransferCentre_TO sto
				INNER JOIN dbo.mCompany mc
				ON sto.wLocation = mc.wLocation
				INNER JOIN #TranComp tc
				ON mc.wLocationGrp = tc.wLocationGrp
				AND mc.wCompNo = tc.wCompNo

				--SELECT * FROM #TransferData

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
					td.wCompNo,
					td.wCageCodeIn,
					td.wCounter,
					sto.wAgentCodeIn,
					td.wCurrCode,
					td.wAmount,
					'STORE_C_N' AS wStoreType							
				FROM #TransferData td 
				INNER JOIN #sDataSet_SUN_SetTransferCentre_TO sto
				ON td.RefRID = sto.wRowNum

				--SELECT * FROM #TransferData_TO

			END

			----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

			--Gen Remark---------------------------------------------------------------------------------------------------------------------------
			--1萬 人民幣轉帳至[(BB) 003組 1施閩]
			--從[(AA) 001組 1 周焯华]轉入
			DECLARE @sRemark_FM NVARCHAR(1000),@sRemark_TO NVARCHAR(1000)
			
			SELECT @sRemark_FM = ISNULL(@sRemark_FM,'') + CONVERT(NVARCHAR(20),CONVERT(REAL, CAST(dsto.wAmount AS NUMERIC(18,4)) / 10000)) + N'萬 ' + mc.wCName + N'轉帳至' + '[' + ma.wAgentCode_Display + ' ' + ma.wCName + '] '  
			FROM #sDataSet_SUN_SetTransferCentre_TO dsto
			INNER JOIN dbo.mAgent ma 
			ON dsto.wAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN dbo.mCurrency mc
			ON dsto.wCurrCode = mc.wCurrCode
			
			SELECT @sRemark_TO = N'從 [' + ma.wAgentCode_Display + ' ' + ma.wCName + N'] 轉入'  
			FROM #sDataSet_SUN_SetTransferCentre_FM dsfm
			INNER JOIN dbo.mAgent ma 
			ON dsfm.wAgentCodeIn = ma.wAgentCodeIn

			--SELECT @sRemark_FM,@sRemark_TO

			--Loop And Create TransferCentre Script------------------------------------------------------------------------------------------------
			BEGIN

				SELECT @sRunIndex = 1, @sRunCnt = COUNT(*) FROM #TransferData td

				WHILE @sRunIndex <= @sRunCnt
				BEGIN
					SET @sXMLStr = '';

					SET @sXMLStr = (SELECT																																																																											 
					(SELECT 
					wMainCompNo	= td.wCompNo
					,wMainCageCodeIn = td.wCageCodeIn
					,wMainCounter = td.wCounter
					,wCompNo = td.wCompNo
					,wCageCodeIn = td.wCageCodeIn
					,wCounter = td.wCounter	
					,wUpdBy	= @sUpdBy	
					,wAuthBy = @sAuthBy
					,wDepositor	= @sDepositor
					,wCustomerRid = null
					,wIDNo = ''
					,wFuncCd = 'apiSet.SUN_SetTransferCentre'	
					,td.wAgentCodeIn
					,wIsRecalStoreType = 'Y'

					FROM #TransferData td WHERE RowID = @sRunIndex
					FOR XML RAW('TransferModel'), TYPE) ,
				
					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = '1'
					,wTranSeq = '1'
					,RowID = 0
					,wAgentCodeIn = td.wAgentCodeIn
					,wTransferTranType = 'FROM'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = td.wCompNo
					,wCageCodeIn = td.wCageCodeIn
					,wCounter = td.wCounter
					,wAmount = ABS(td.wAmount)
					,wCurrCode = td.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wRefNo = ''
					,wRemark = @sRemark_FM
					,wSysRemark = @sRemark_FM
					FROM #TransferData td 
					INNER JOIN #sCurrList_SUN_SetTransferCentre curr
					ON td.wCurrCode = curr.wCurr
					WHERE RowID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 

					(SELECT 
					DtlID = '1'
					,wStoreType = td.wStoreType
					FROM #TransferData td 
					WHERE RowID = @sRunIndex
					FOR XML RAW('ChipTranDtl'), TYPE), 

					(SELECT 
					RunData = 'Y'					
					,TranID = '1'
					,DtlID = @sRunIndex + td.RowID
					,wTranSeq = @sRunIndex + td.RowID
					,RowID = 0
					,wAgentCodeIn = td.wAgentCodeIn
					,wTransferTranType = 'TO'
					,wTransferType = 'CHIP'
					,wType = 'B'
					,wCompNo = td.wCompNo
					,wCageCodeIn = td.wCageCodeIn
					,wCounter = td.wCounter
					,wAmount = ABS(td.wAmount)
					,wCurrCode = td.wCurrCode
					,wFxRate = 1
					,wFxRateToHKD = curr.wFxRate
					,wRefNo = ''

					,wRemark = @sRemark_TO
					,wSysRemark = @sRemark_TO

					FROM #TransferData_TO td 
					INNER JOIN #sCurrList_SUN_SetTransferCentre curr
					ON td.wCurrCode = curr.wCurr
					WHERE RefRID = @sRunIndex
					FOR XML RAW('TransferModelDtl'), TYPE), 
									
					(SELECT 
					DtlID = @sRunIndex + td.RowID
					,wStoreType = td.wStoreType
					FROM #TransferData_TO td 
					WHERE RefRID = @sRunIndex
					FOR XML RAW('ChipTranDtl'), TYPE) 

					FOR XML PATH('DataSet'))
					
					INSERT INTO #RtnResult
					EXEC [spa].[SetTransferCentre] @sXMLStr, 'N', '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

					IF (@pErrCode != 0)
					BEGIN
						RAISERROR (@pErrMsg, 16, 1);     
					END

					SET @sRunIndex = @sRunIndex + 1
				END

			END
			
			---------------------------------------------------------------------------------------------------
			

			EXEC spa.SetApiAuthDone
				@pRequestID = @pRequestID, -- bigint
			    @pGUID = @sGuid, -- varchar(30)
			    @pIsSuccess = 'Y', -- char(1)
			    @pQueryStr = N'', -- nvarchar(max)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT-- nvarchar(1000)
			
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
								
		SELECT *,@sGuid AS wGuid FROM #RtnResult
		

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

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
						
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

		Declare @pErrCodeLog int,  @pErrMsgLog NVARCHAR(1000)

		EXEC spa.SetApiAuthDone
			@pRequestID = @pRequestID, -- bigint
			@pGUID = @sGuid, -- varchar(30)
			@pIsSuccess = 'F', -- char(1)
			@pQueryStr = @pErrMsg,
			@pErrCode = @pErrCodeLog OUT , -- int
			@pErrMsg = @pErrMsgLog OUT  -- nvarchar(1000)
					

		-- Write Log
		EXEC spa.WriteErrorLog @sMainCompNo,
			@sMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle_FM
	EXEC sp_xml_removedocument @sDocHandle_TO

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

	IF object_id('tempdb..#sRollingCnt') IS NOT NULL
		DROP TABLE #sRollingCnt
END

SELECT @pErrMsg





GO
