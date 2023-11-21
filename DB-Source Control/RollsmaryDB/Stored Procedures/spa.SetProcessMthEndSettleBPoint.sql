SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessMthEndSettleBPoint]
(
	/*
		版面: 月結找B分 回白卡
		exec [spa].[SetProcessMthEndSettleBPoint] 1, '', 0, ''
	*/
	@pSettleTranBPointPayRid	BIGINT,
	@pRtnGuid					VARCHAR(30) = '' OUTPUT,
	@pErrCode					INT = 0 OUTPUT,
	@pErrMsg					NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sXMLStr				NVARCHAR(MAX),
		@sRtnRemark				NVARCHAR(2000)

	DECLARE 
		@sCompNo				INT,
		@sCageCodeIn			VARCHAR(14),
		@sFromAgentCodeIn		VARCHAR(14),
		@sToAgentCodeIn			VARCHAR(14),
		@sCurrCode				VARCHAR(3),
		@sAmount				NUMERIC(18, 4)

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec [spq].[GetCurrList] '', '', '', ''
	
	--Return table ------------------------------------------------------
	DECLARE @rtn TABLE (
		RowID BIGINT,
		wTable VARCHAR(50),
		wInputRowID BIGINT,
		wCageTotal NUMERIC(18, 4),
		wGrpTotal NUMERIC(18, 4),
		wGrpAllTotal NUMERIC(18, 4)
		)
	--SELECT * FROM @rtn RETURN;


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	---------------------------------------------------------------------
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (
			SELECT COUNT(1)
			FROM dbo.eSettleTranBPointPay estbpp
			WHERE estbpp.RowID = @pSettleTranBPointPayRid
				AND estbpp.wStatus = 'O'
		) = 1
		BEGIN
			--SELECT '#1'
			SELECT 
				@sCompNo = est.wCompNo,
				@sCageCodeIn = est.wCageCodeIn,
				@sFromAgentCodeIn = estbpp.wFromAgentCodeIn,
				@sToAgentCodeIn = estbpp.wToAgentCodeIn,
				@sCurrCode = estbpp.wCurrCode,
				@sAmount = estbpp.wAmount
			FROM dbo.eSettleTranBPointPay estbpp
			INNER JOIN dbo.eSettleTran est
				ON est.wAgentCodeIn = estbpp.wToAgentCodeIn
					AND est.wYearMth = estbpp.wYearMth
					AND est.wSettleTranNo = estbpp.wSettleTranNo
			WHERE estbpp.RowID = @pSettleTranBPointPayRid 
				AND estbpp.wStatus = 'O'

			--SELECT @sCompNo, @sCageCodeIn
				
			DECLARE @guid VARCHAR(30) = dbo.fnGetGuid(95, 'MEB');
			SET @sXMLStr = '';

			SET @sXMLStr = (SELECT																																																																											 
			(SELECT 
			wMainCompNo	= @sCompNo
			,wMainCageCodeIn = @sCageCodeIn
			,wMainCounter = 1
			,wCompNo = @sCompNo 	
			,wCageCodeIn = @sCageCodeIn
			,wCounter = 1
			,wUpdBy	= 1000000000	
			,wAuthBy = 1000000000
			,wIDNo = ''
			,wFuncCd = 'spa.SetProcessMthEndSettleBPoint'	
			,wAgentCodeIn = @sFromAgentCodeIn

			FOR XML RAW('TransferModel'), TYPE) ,
				
			(SELECT 
			RunData = 'Y'					
			,TranID = '1'
			,DtlID = '1'
			,wTranSeq = '1'
			,RowID = 0
			,wAgentCodeIn = @sFromAgentCodeIn
			,wTransferTranType = 'FROM'
			,wTransferType = 'CHIP'
			,wType = 'B'
			,wCompNo = 0
			,wCageCodeIn = ''
			,wCounter = 1
			,wAmount = @sAmount
			,wCurrCode = @sCurrCode
			,wFxRate = 1
			,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = @sCurrCode AND wToCurrCode = 'HKD')
			,wRemark = N'系統月結B分結算, 回股東白卡' 
			,wSysRemark = N'系統月結B分結算, 回股東白卡' 

			FOR XML RAW('TransferModelDtl'), TYPE), 

			(SELECT 
			RunData = 'Y'					
			,TranID = '1'
			,DtlID = '2'
			,wTranSeq = '2'
			,RowID = 0
			,wAgentCodeIn = @sToAgentCodeIn
			,wTransferTranType = 'TO'
			,wTransferType = 'CHIP'
			,wType = 'B'
			,wCompNo = @sCompNo
			,wCageCodeIn = @sCageCodeIn
			,wCounter = 1
			,wAmount = @sAmount
			,wCurrCode = @sCurrCode
			,wFxRate = 1
			,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = @sCurrCode AND wToCurrCode = 'HKD')
			,wRemark = N'系統月結B分結算, 回股東白卡' 
			,wSysRemark = N'系統月結B分結算, 回股東白卡' 

			FOR XML RAW('TransferModelDtl'), TYPE),
			(SELECT 
				DtlID = '1'
				,wStoreType = 'WIN'
				FOR XML RAW('ChipTranDtl'), TYPE), 

			(SELECT 
				DtlID = '2'
				,wStoreType = 'WIN_N'
				FOR XML RAW('ChipTranDtl'), TYPE) 

			FOR XML PATH('DataSet'))

			--SELECT @sXMLStr
			PRINT 'Process';

			exec [spa].[SetTransferCentre] @sXMLStr,'N' ,'', 'N',@guid output,@pErrCode output,@pErrMsg OUTPUT
			
            IF @pErrCode != 0
            BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END;
			ELSE
			BEGIN
				UPDATE estbpp
				SET estbpp.wStatus = 'C', estbpp.wGuid = @guid
				--SELECT * 
				FROM dbo.eSettleTranBPointPay estbpp
				WHERE estbpp.RowID = @pSettleTranBPointPayRid
			END 
		END
		ELSE
		BEGIN
			SET @pErrCode = 999
			SET @pErrMsg = N'沒有相關記錄'
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		SELECT
	        *
	    FROM
	        @rtn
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

		SET @pRtnGuid = '';

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog 95, 95, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	/*
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'vwMonthlyInterest', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sXMLStr				NVARCHAR(MAX),
		@sRtnRemark				NVARCHAR(2000)

	DECLARE
	--Lang------------------------------
	@lYear NVARCHAR(4) = N'年',
	@lMonth NVARCHAR(2) = N'月',
	@lCapitalM NVARCHAR(100) = N'月息單',
	@lPayment NVARCHAR(100) = N'派發',
	@lCreditTypeMonRate NVARCHAR(100) = N'月息',
	@lTenk NVARCHAR(100) = N'萬',
	@lInterestRate NVARCHAR(100) = N'利率',
	@lDeduct NVARCHAR(100) = N'扣取',
	@lPenalty NVARCHAR(100) = N'罰息',
	@lReal NVARCHAR(100) = N'實出',
	@lPoint NVARCHAR(100) = N'積分',
	@lCancel NVARCHAR(100) = N'取消'
	--@pNewLine	NVARCHAR(10) = CHAR(13) + CHAR(10)
	--Lang------------------------------	

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE  @rtn TABLE (
		RowID BIGINT,
		wTable VARCHAR(50),
		wInputRowID BIGINT,
		wCageTotal NUMERIC(18, 4),
		wGrpTotal NUMERIC(18, 4),
		wGrpAllTotal NUMERIC(18, 4)
		)
	--SELECT * FROM @rtn RETURN;

	--Get Currency Rate------------------------------------------------------
	CREATE TABLE #tmpCurrRate
	(
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18,6),
		wFxRateDivide DECIMAL(18,6),
		wFxRate_Mth DECIMAL(18,6),
		wFxRateDivide_Mth DECIMAL(18,6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	INSERT INTO #tmpCurrRate        
	exec [spq].[GetCurrList] '', '', '', ''

	--------------------------------------------------------------------------

	DECLARE @tempEM TABLE
	(
		RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wShift CHAR(1), 
		wAgentCodeIn VARCHAR(14), wAgentCode_Display NVARCHAR(30), wAgentCName NVARCHAR(30), 
		wCapitalTranRid BIGINT, wCustomerRid BIGINT, wCurrCode VARCHAR(3),wRefNo VARCHAR(15), wDepositDateTime DATETIME2, 
		wYearMth VARCHAR(6),wTtlRolling NUMERIC,wTtlCapitalAmount NUMERIC,wOrgPoint NUMERIC(18, 4),wPoint NUMERIC,wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wIsPartialPoint CHAR(1),
		wInterestDate DATETIME2, wCapitalAmount NUMERIC, wRate NUMERIC(7,4), wInterestAmount NUMERIC, 
		wTtlPenalty NUMERIC, wOrgChargePenalty numeric(18, 4),wChargePenalty NUMERIC, wRealPenalty NUMERIC, wRealInterestAmount NUMERIC, 
		wConfrimInterestAmount NUMERIC, wConfrimPenalty NUMERIC, wPeriodCodeIn VARCHAR(14), 
		wCurDateTime DATETIME2,wPenaltyID BIGINT, wRemark NVARCHAR(1000), wStatus CHAR(1), wCrtBy BIGINT, 
		wUpdBy BIGINT, wUpdDt DATETIME2,wGuid VARCHAR(30)
	)

	DECLARE @tMonthlyInterest TABLE
	(
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCounter VARCHAR(2),wShift char(1),wAgentCodeIn varchar(14),
	    wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	    wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	    wYearMth varchar(6),wOrgPoint NUMERIC(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	    wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	    wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	    wPenaltyID bigint,wRemark nvarchar(1000),wGuid VARCHAR(30),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	    wUpdDt datetime2(7)
	)


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--  vwMonthlyInterest
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	    *
	INTO
	    #sDataSetProcess
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wShift char(1),wAgentCodeIn varchar(14),
	                wAgentCode_Display nvarchar(30),wAgentCName nvarchar(30),wCapitalTranRid bigint,wCurrCode varchar(3),
	                wCustomerRid bigint,wRefNo varchar(15),wDepositDateTime datetime2(7),wTtlRolling numeric(22, 4),wTtlCapitalAmount numeric(18, 4),
	                wYearMth varchar(6),wOrgPoint numeric(18, 4),wPoint numeric(18, 4),wIsPartialPoint char(1),wOrgInterestAmount NUMERIC,wConfrimPoint NUMERIC,wInterestDate date,wCapitalAmount numeric(18, 4),
	                wRate numeric(7, 4),wInterestAmount numeric(18, 4),wTtlPenalty numeric(18, 4),wOrgChargePenalty numeric(18, 4),wChargePenalty numeric(18, 4),wRealPenalty numeric(18, 4),
	                wRealInterestAmount numeric(18, 4),wConfrimInterestAmount numeric(18, 4),wConfrimPenalty numeric(18, 4),wPeriodCodeIn varchar(14),wCurDateTime datetime2(7),
	                wPenaltyID bigint,wRemark nvarchar(1000),wStatus char(1),wCrtBy bigint,wUpdBy bigint,
	                wUpdDt datetime2(7),wGuid VARCHAR(30)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...

	DECLARE @cRowNum bigint,@pRtnCode int,@pProcessXML XML,@pChipTranXML XML,@pIOUPenaltyXML XML,@cStatus nvarchar(1), @cYearMth VARCHAR(6);
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking

	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
  
		--Checking
  		IF ((SELECT COUNT(*) FROM #sDataSetProcess dsp
		INNER JOIN eMonthlyInterest mi 
		ON dsp.wRefNo = mi.wRefNo
		AND dsp.wYearMth = mi.wYearMth      
		WHERE mi.wStatus = 'S' AND dsp.wStatus = 'S') > 0)
		BEGIN
			SET @pErrCode = '444'
			SET @pErrMsg = N'月息不能重覆派發'
			RAISERROR (@pErrMsg, 16, 1);        
		END       

		DECLARE cur1 CURSOR LOCAL FOR
		SELECT wRowNum
		FROM #sDataSetProcess
		OPEN cur1
		FETCH NEXT FROM cur1 INTO @cRowNum
		WHILE @@FETCH_STATUS = 0
		BEGIN	

			DELETE FROM @tempEM;
			SET @cStatus = NULL			
			
			DECLARE @guid VARCHAR(30) = dbo.fnGetGuid(@pCompNo, 'MTI');

			SET @pRtnGuid = @guid;

			IF (SELECT COUNT(*) FROM #sDataSetProcess WHERE wRowNum = @cRowNum AND wStatus = 'S') >  0 BEGIN 
				UPDATE #sDataSetProcess SET wGuid = @guid
				WHERE wRowNum = @cRowNum 
			END 

			SELECT @pProcessXML = 
				(SELECT 
					*
					FROM #sDataSetProcess WHERE wRowNum = @cRowNum
					FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO @tempEM
			EXEC [spa].[eMonthlyInterestProcess] @pProcessXML,@pRtnCode

			INSERT INTO @sReturnRowID
			SELECT RowID FROM @tempEM

			INSERT	INTO @rtn
					( RowID,
					  wTable,
					  wInputRowID,
					  wCageTotal,
					  wGrpTotal,
					  wGrpAllTotal )
			SELECT
				te.RowID,
				'eMonthlyInterest',
				1,
				NULL,
				NULL,
				NULL
			FROM
				@tempEM AS te;
					  

			SELECT TOP 1 @cStatus = wStatus, @cYearMth = wYearMth FROM @tempEM

			---------------------------------------------------------------------------------------------------------------------
			
			IF @cStatus IN ('S','T')
			BEGIN
				DECLARE @submitChipLstCount			int = 0
						,@sDebutAgentCodeIn			varchar(14)
						,@sDebutAgentCName			nvarchar(50)
						,@curDateTime				datetime= DATEADD(HOUR,8,GETUTCDATE())
						,@remark					nvarchar(2000)=''
						,@pUpdBy					BIGINT
						,@pAuthBy					BIGINT
						,@pUpdDt					DATETIME2   

				SELECT TOP 1 @sDebutAgentCodeIn = wValue FROM mSysTable WHERE wItemCode = 'MI_SYSDEBUCTACC';
				SELECT TOP 1 @sDebutAgentCName = wCName FROM mAgent WHERE wAgentCodeIn = @sDebutAgentCodeIn;
						
				--EMonthlyInterestModel To vwMonthlyInterest
				INSERT INTO @tMonthlyInterest(RowID,wAgentCodeIn,wCageCodeIn,wCounter,wCapitalAmount,wCapitalTranRid,wChargePenalty,wCompNo,wConfrimInterestAmount,wConfrimPenalty,wCrtBy,wCurDateTime,wPenaltyID,
					wCustomerRid,wDepositDateTime,wInterestAmount,wInterestDate,wPeriodCodeIn,wRealInterestAmount,wRealPenalty,wRefNo,wRemark,wShift,wStatus,wTtlPenalty,wUpdBy,wUpdDt,wAgentCName,wAgentCode_Display,
					wRate,wCurrCode,wYearMth,wTtlCapitalAmount,wTtlRolling,wPoint,wIsPartialPoint,wOrgInterestAmount,wConfrimPoint,wOrgPoint,wOrgChargePenalty,wGuid)
				SELECT TOP 1
					ISNULL(RowID, 0),
					wAgentCodeIn,
					wCageCodeIn,
					'1',
					ISNULL(wCapitalAmount, 0),
					ISNULL(wCapitalTranRid, 0),
					ISNULL(wChargePenalty, 0),
					wCompNo,
					ISNULL(wConfrimInterestAmount, 0),
					ISNULL(wConfrimPenalty, 0 ),
					ISNULL(wCrtBy, 0 ),
					ISNULL(wCurDateTime, CONVERT(DATETIME, '1900-1-1')),
					wPenaltyID,
					wCustomerRid,
					wDepositDateTime,
					ISNULL(wInterestAmount, 0),
					ISNULL(wInterestDate, CONVERT(DATETIME, '1900-1-1')),
					wPeriodCodeIn,
					ISNULL(wRealInterestAmount, 0),
					ISNULL(wRealPenalty, 0),
					wRefNo,
					wRemark = wRemark + CHAR(13) + CHAR(10)+'['+ SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),1,4) + @lYear + SUBSTRING(CONVERT(VARCHAR(30),wInterestDate,112),5,2) + @lMonth + ', ' + wAgentCode_Display + ' ' + wAgentCName + ' ' + @lCapitalM + wRefNo + @lPayment + @lCreditTypeMonRate + CONVERT(VARCHAR, CAST((wInterestAmount / 10000.0) AS money), 1) + @lTenk + '(' + @lInterestRate + CONVERT(VARCHAR, CAST(wRate AS money), 1) + '%), ' + '[wPenalty]' + ' ,' + @lReal + CONVERT(VARCHAR, CAST((wConfrimInterestAmount / 10000.0) AS money), 1) + @lTenk + (CASE WHEN @pIsMonthlySendInterest = 0 THEN  ', ' + @lPoint + CONVERT(VARCHAR, CAST((wConfrimPoint/ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = t.wCurrCode AND wToCurrCode = 'HKD'),0) ) AS money), 1) ELSE '' END) + ']',
					wShift,
					wStatus,
					ISNULL(wTtlPenalty, 0),
					ISNULL(wUpdBy, 0),
					ISNULL(wUpdDt, CONVERT(DATETIME, '1900-1-1')),
					wAgentCName,
					wAgentCode_Display,
					wRate,
					wCurrCode,
					wYearMth,
					wTtlCapitalAmount,
					wTtlRolling,
					wPoint,
					wIsPartialPoint,
					ISNULL(wOrgInterestAmount, 0),
					ISNULL(wConfrimPoint, 0),
					ISNULL(wOrgPoint,0),ISNULL(wOrgChargePenalty,0),wGuid
				FROM @tempEM t

				IF @cStatus = 'S'
				BEGIN
  
					SELECT @sRtnRemark = wRemark FROM  @tMonthlyInterest            
				
					--Return Penalty-------------------------------------------------------------------------------------------------------------					
					IF (SELECT TOP 1 wConfrimPenalty FROM @tempEM) <> 0
					BEGIN

						SET @sXMLStr = '';
  
  						SELECT @sXMLStr = '<DataSet><Record 
						RowID="0" 
						wCompNo = "' + CAST(wCompNo AS VARCHAR(5)) + '" 
						wCageCodeIn = "' + CAST(wCageCodeIn AS VARCHAR(14)) + '" 
						wCounter = "' + CAST(wCounter AS VARCHAR(2)) + '" 
						wCurrCode = "' + wCurrCode + '"
						wFxRate = "1"
						wPenaltyRtnAmount = "' + CAST(wConfrimPenalty AS VARCHAR(50)) + '"															
						wAgentCodeIn = "' + wAgentCodeIn + '"
						wCurDateTime = "' + CONVERT(VARCHAR, wCurDateTime, 21) + '"
						wDate ="' + CONVERT(VARCHAR, wCurDateTime, 21) + '"
						wDepositor = "' + mi.wAgentCName + '"
						wCustomerRid = "' + CONVERT(VARCHAR, wCustomerRid, 20) + '"
						wRemark = "' + mi.wRemark + '"
						wSysRemark = "' + mi.wRemark + '"
						wDebutAgentCodeIn = "' + @sDebutAgentCodeIn + '"
						wMType = "IOU"
						wIOUType = "IOU"
						/>
						</DataSet>'
						,@pUpdBy = wUpdBy	
						,@pUpdDt = wUpdDt	
						FROM @tMonthlyInterest mi
						
						--SELECT @sXMLStr
						
						EXEC [spa].[SetPenaltyCentre] @sXMLStr, null, 'R', @pMainCompNo, @pMainCageCodeIn, @pMainCounter, 'N', @pUpdBy, @pAuthBy, @pUpdDt, @guid, 'Y', @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRtnRemark OUTPUT

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
                    
					END
  
					SET @sRtnRemark = REPLACE(@sRtnRemark,'[wPenalty]','');    
					UPDATE @tMonthlyInterest SET wRemark = @sRtnRemark    

					-- Transfer Interest				
					IF (SELECT TOP 1 wConfrimInterestAmount FROM @tempEM) <> 0 
					BEGIN

						SET @sXMLStr = '';

						SET @sXMLStr = (SELECT																																																																											 
						(SELECT 
						wMainCompNo	= @pMainCompNo
						,wMainCageCodeIn = @pMainCageCodeIn
						,wMainCounter = @pMainCounter
						,wCompNo = mi.wCompNo 	
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wUpdBy	= mi.wUpdBy	
						,wAuthBy = @pAuthBy
						,wDepositor	= mi.wAgentCName
						,wCustomerRid = mi.wCustomerRid
						,wIDNo = ''
						,wFuncCd = 'spa.SetProcessMonthlyInterest'	
						,wAgentCodeIn = @sDebutAgentCodeIn

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModel'), TYPE) ,
				
						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '1'
						,wTranSeq = '1'
						,RowID = 0
						,wAgentCodeIn = @sDebutAgentCodeIn
						,wTransferTranType = 'FROM'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = mi.wCompNo
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wAmount = mi.wConfrimInterestAmount
						,wCurrCode = mi.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = mi.wCurrCode AND wToCurrCode = 'HKD')

						,wRemark = wRemark 
						,wSysRemark = wRemark 

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModelDtl'), TYPE), 

						(SELECT 
						RunData = 'Y'					
						,TranID = '1'
						,DtlID = '2'
						,wTranSeq = '2'
						,RowID = 0
						,wAgentCodeIn = mi.wAgentCodeIn
						,wTransferTranType = 'TO'
						,wTransferType = 'CHIP'
						,wType = 'B'
						,wCompNo = mi.wCompNo
						,wCageCodeIn = mi.wCageCodeIn
						,wCounter = mi.wCounter
						,wAmount = mi.wConfrimInterestAmount
						,wCurrCode = mi.wCurrCode
						,wFxRate = 1
						,wFxRateToHKD = (SELECT TOP 1 wFxRate FROM #tmpCurrRate WHERE wCurrCode = mi.wCurrCode AND wToCurrCode = 'HKD')

						,wRemark = wRemark 
						,wSysRemark = wRemark 

						FROM @tMonthlyInterest mi
						FOR XML RAW('TransferModelDtl'), TYPE), 
							
						(SELECT 
						DtlID = '1'
						,wStoreType = 'WIN'
						,wMonthlyRowID = mi.RowID
						FROM @tMonthlyInterest mi
						FOR XML RAW('ChipTranDtl'), TYPE), 

						(SELECT 
						DtlID = '2'
						,wStoreType = 'WIN_N'
						,wMonthlyRowID = mi.RowID
						FROM @tMonthlyInterest mi
						FOR XML RAW('ChipTranDtl'), TYPE) 

						FOR XML PATH('DataSet'))

						--SELECT @sXMLStr
						PRINT 'Process';

						exec [spa].[SetTransferCentre] @sXMLStr,'N' ,'', 'N',@guid output,@pErrCode output,@pErrMsg OUTPUT

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;

                        EXEC spa.SetProcessUsrMonthlyInterest @guid, @pCompNo, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
                        
						-- Insert Return Table
						INSERT INTO @rtn
						SELECT ct.RowID, 'eChipTran',1, null, null, null  FROM dbo.eChipTran ct
						INNER JOIN @tMonthlyInterest mi
						ON ct.wAgentCodeIn = mi.wAgentCodeIn
						AND ct.wGuid = @guid
						AND ct.wTranType = 'CS'
					END
					ELSE
					BEGIN
						-- 零月息...都要GEN FOR SMS
						SET @sXMLStr = '';

						SET @sXMLStr = (
						SELECT -1 AS RowID
						,mi.wCompNo AS wCompNo
						,mi.wCageCodeIn AS wCageCodeIn
						,cs.wDate AS wDate
						,mi.wCurDateTime AS wCurDateTime
						,cs.wShift AS wShift
						,mi.wCurDateTime AS wOrgDate
						,'1' AS wCounter
						,'CS' AS wTranType
						,mi.wAgentCodeIn AS wAgentCodeIn
						,mi.wAgentCName AS wDepositor
						,'' AS wRefNo
						,mi.wCurrCode AS wChipCode
						,0 AS wCashChip
						,0 AS wNNChip
						,0 AS wCashChip_ToNew
						,0 AS wNNChip_ToNew
						,'WIN_N' AS wStoreType
						,'B' AS wType
						,mi.wRemark AS wRemark
						,'O' AS wStatus
						,NULL AS wLastSettleDate
						,0 AS wTotSetAmt_Cash
						,0 AS wTotSetAmt_NN
						,sp.wPeriodCodeIn AS wPeriodCodeIn 
						,1 AS wPrtPage
						,1 AS wPrtRow
						,'' AS wLinkRefNo
						,@guid AS wGuid
						,@pUpdBy AS wUpdBy
						,@pUpdDt AS wUpdDt
						,0 AS wGrpTotAmt_Cash
						,'N' AS wIsInternal
						,'N' AS wIsInterest
						,'N' AS wInterestYearMth
						,@pAuthBy AS wAuthBy
						,'' AS wIOURefNo
						,mi.wCustomerRid AS wCustomerRid
						,mi.wCurrCode AS wCurrCode
						,1 AS wFxRate
						,'N' AS wIsTransfer
						,mi.wRemark AS wSysRemark
						,mi.RowID AS wMonthlyRowID 
																
						FROM @tMonthlyInterest mi
						INNER JOIN dbo.eCompShift cs
						ON mi.wCompNo = cs.wCompNo
						AND mi.wCageCodeIn = cs.wCageCodeIn
						AND cs.wComplete = 0
						INNER JOIN mSettlePeriod sp 
						ON sp.wCompNo = mi.wCompNo
						AND sp.wCageCodeIn = mi.wCageCodeIn
						AND cs.wDate between sp.wStartDate And sp.wEndDate
						FOR XML RAW('Record'), ROOT('DataSet') )

						DECLARE @sTmpChipRowID BIGINT 
						EXEC spa.SetChipTran @sXMLStr,'I',@pMainCompNo,@pNonceToken,'N',@sTmpChipRowID output,@pErrCode output,@pErrMsg output	

                        IF @pErrCode != 0
                        BEGIN
					        RAISERROR (@pErrMsg, 16, 1);
				        END;
						
						INSERT INTO @rtn
						SELECT @sTmpChipRowID, 'eChipTran',1, null, null, null				                  
					END                  
				END
				ELSE
				BEGIN
					PRINT 'RollBack';
					-- RollBack
					SET @sXMLStr = '';
  
  					SELECT @guid = wGuid 
					,@pUpdBy = wUpdBy	
					,@pUpdDt = wUpdDt
					FROM @tMonthlyInterest mi

					EXEC spa.SetTransferCentreRollBack @pMainCompNo, @pMainCageCodeIn, @pMainCounter, 'MTHINT', '', @guid, 'N','Y',@pUpdBy,@pAuthBy,'','N', @pErrCode OUTPUT, @pErrMsg OUTPUT;

					IF @pErrCode != 0
						BEGIN
							RAISERROR (@pErrMsg, 16, 1);
						END;

					--EXEC spa.SetProcessUsrMonthlyInterestRollBack @guid, @pCompNo, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT;

					--IF @pErrCode != 0
					--	BEGIN
					--		RAISERROR (@pErrMsg, 16, 1);
					--	END;    
                        
				END

				IF (SELECT TOP 1 wConfrimInterestAmount FROM @tempEM) <> 0 
				BEGIN
					DECLARE @CustomerRid BIGINT,@cRowId BIGINT;
					SELECT TOP 1  @sRowID = RowID FROM @tMonthlyInterest smi

					IF (
							SELECT COUNT(*)
							FROM @tMonthlyInterest smi
							WHERE ISNULL(wConfrimPoint, 0) != 0
								AND (
									wStatus = 'S'
									OR wStatus = 'T'
									)
							) > 0
					BEGIN
						DECLARE @sRID BIGINT
						DECLARE @sCageCodeIn BIGINT = (
								SELECT TOP 1 wCageCodeIn
								FROM mCage
								WHERE wCompNo = 10
								)
						DECLARE @sUpdtBy BIGINT
						DECLARE @sPeriodProcessCodeIn VARCHAR(14) = '10_' + dbo.fnGetNowPeriodYearMonth(10) + '_00'
						DECLARE @sPeriodCodeIn NVARCHAR(14) 
						DECLARE @sDate DATETIME2
						DECLARE @sShift CHAR(1)
						DECLARE @sAgentCodeIn VARCHAR(14)
						DECLARE @sCurrCode VARCHAR(3)
						DECLARE @sFxRate NUMERIC(12,6)
						DECLARE @sAmount NUMERIC
						DECLARE @sExpireYearMth VARCHAR(6) = dbo.fnAddYearMth(dbo.fnGetNowPeriodYearMonth(10), 5)

						SET @remark = REPLACE(@remark,'<wPenalty>','')
						SET @sFxRate = isnull((Select top 1 wFxRate FROM dbo.fnGetCurrList( (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi), 'HKD', dbo.fnGetNowPeriodYearMonth(10), '', '')), 0)
						
						
						-- ISNULL((SELECT TOP 1 wFxRate FROM vwCurrencyRate WHERE wCurrCode = (SELECT TOP 1 wCurrCode FROM @tMonthlyInterest smi) AND wToCurrCode = 'HKD'),0)
						SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn,
							@sCurrCode = wCurrCode,

							@sAmount = wConfrimPoint,
							@sUpdtBy = wUpdBy,
							@sPeriodCodeIn = '10_' + wYearMth + '_00'
						FROM @tMonthlyInterest smi

						SELECT TOP 1 @sDate = msp.wDate,
							@sShift = wShift
						FROM dbo.eCompShift msp
						WHERE wCompNo = 10
							AND DATEADD(HOUR, 8, GETUTCDATE()) BETWEEN msp.wStartDateTime AND CASE WHEN msp.wEndDateTime IS NULL THEN DATEADD(HOUR, 8, GETUTCDATE()) ELSE msp.wEndDateTime END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'S'
								) > 0
						BEGIN
							EXEC spaGetRowID 10,
								'eBFTran',
								1,
								@sRID OUTPUT;

							INSERT INTO dbo.eBFTran (
								RowID,
								wCompNo,
								wCageCodeIn,
								wPeriodCodeIn,
								wDate,
								wShift,
								wCurDateTime,
								wTranNo,
								wAgentCodeIn,
								wFrAgentCodeIn,
								wCurrCode,
								wInAmt,
								wOutAmt,
								wExpirePeriod,
								wActionType,
								wItemGrp,
								wRemark,
								wTotSetAmt,
								wLastSettleDate,
								wStatus,
								wUpdBy,
								wUpdDt,
								wSettleTranNo,
								wPeriodCodeIn_Process,
								wBFRID,
								wSettleInstantTranNo,
								wFxRate,
								wInAmtHKD,
								wOutAmtHKD,
								wTotSetAmtHKD,
								wExpGroup,
								wPointType,
								wMonthlyInterestRID
								)
							VALUES (
								@sRID, -- RowID - bigint
								10, -- wCompNo - int
								@sCageCodeIn, -- wCageCodeIn - nvarchar
								@sPeriodProcessCodeIn, -- wPeriodCodeIn - nvarchar
								@sDate, -- wDate - datetime
								@sShift, -- wShift - nvarchar
								DATEADD(HOUR, 8, GETUTCDATE()), -- wCurDateTime - datetime
								@sRID, -- wTranNo - nvarchar
								@sAgentCodeIn, -- wAgentCodeIn - nvarchar
								'', -- wFrAgentCodeIn - nvarchar
								@sCurrCode, -- wCurrCode - nvarchar
								@sAmount/@sFxRate, -- wInAmt - numeric
								0, -- wOutAmt - numeric
								@sExpireYearMth, -- wExpirePeriod - nvarchar
								'', -- wActionType - nvarchar
								'DRINK', -- wItemGrp - nvarchar
								@remark, -- wRemark - nvarchar
								0, -- wTotSetAmt - numeric
								NULL, -- wLastSettleDate - datetime
								'O', -- wStatus - nvarchar
								@sUpdtBy, -- wUpdBy - bigint
								DATEADD(HOUR, 8, GETUTCDATE()), -- wUpdDt - datetime
								'', -- wSettleTranNo - nvarchar
								@sPeriodCodeIn, -- wPeriodCodeIn_Process - nvarchar
								NULL, -- wBFRID - bigint
								'', -- wSettleInstantTranNo - nvarchar
								@sFxRate, -- wFxRate - numeric
								ISNULL(@sAmount, 0), -- wInAmtHKD - numeric
								0, -- wOutAmtHKD - numeric
								0, -- wTotSetAmtHKD - numeric
								NULL, -- wExpGroup - nvarchar,
								'MTHINT_POINT', -- wPointType - varchar
								@sRowID -- wMonthlyInterestRID - bigint
								)

								UPDATE eMonthlyInterest
								SET
									eMonthlyInterest.wPointID = @sRID -- bigint
								WHERE RowID = @sRowID
						END

						IF (
								SELECT COUNT(*)
								FROM @tMonthlyInterest smi
								WHERE wStatus = 'T'
								) > 0
						BEGIN
						DECLARE @sBointID BIGINT
						SELECT TOP 1 @sBointID = emi.wPointID FROM eMonthlyInterest emi WHERE emi.RowID = @sRowID
						DELETE FROM eBFTran
						WHERE RowID = @sBointID

						END
					END

					
				END
			END

			-- //continue to loop if the status is not 已派息
			FETCH NEXT FROM cur1 INTO @cRowNum
		END--end loop
		CLOSE cur1
		DEALLOCATE cur1


		--Update Back Status------------------------------------------------------------

		--UPDATE ioupp SET					
		--	wTotSettleAmt = (SELECT SUM(wAmount) FROM dbo.eIOUPenaltySettle WHERE wPenaltyRID = ioupp.RowID), --ioupp.wTotSettleAmt - ioup.wOutAmt,
		--	wTotSettleAmtHKD = (SELECT SUM(wAmountHKD) FROM dbo.eIOUPenaltySettle WHERE wPenaltyRID = ioupp.RowID), --(ioupp.wTotSettleAmt - ioup.wOutAmt) * ioupp.wFxRate,
		--	wLastSettleDate = null,
		--	wStatus = 'O'                    
		--FROM @tMonthlyInterest emi
		--INNER JOIN dbo.eIOUPenalty ioup
		--ON emi.wGuid = ioup.wGuid
		--INNER JOIN dbo.eIOUPenaltySettle ioups
		--ON ioup.RowID = ioups.wSettleRID
		--INNER JOIN dbo.eIOUPenalty ioupp
		--ON ioups.wPenaltyRID = ioupp.RowID
		--WHERE ioup.wOutAmt > 0 AND emi.wStatus = 'T'
		---------------------------------------------------------------------------------
		UPDATE esttr
		SET esttr.wNeedGen = 'Y'
		FROM dbo.eSettleTran_TryRun esttr
		WHERE esttr.wYearMth > @cYearMth
			AND esttr.wNeedGen <> 'Y'

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

		SELECT
	        *
	    FROM
	        @rtn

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

		SET @pRtnGuid = '';

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));

	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END

	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle
	*/
END


GO
