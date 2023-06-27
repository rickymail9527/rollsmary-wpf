SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****154- eRemittanceTran ****/
CREATE PROCEDURE [spa].[SetRemittanceExchange]
(
    /*

		版面：其他-> 匯款管理
		Restult Same as Transfer Centre
			
		DECLARE @pErrCode INT = 0  ,
		@pErrMsg NVARCHAR(200) 

		exec spa.SetRemittanceExchange 10,10,30,1000000124,0,'Y',@pErrCode output,@pErrMsg output
		select @pErrCode,@pErrMsg
	*/

    @pMainCompNo INT,
    @pCompNo INT,
    @pMainCageCodeIn VARCHAR(14),
    @pMainCounter VARCHAR(2),
    @pCageCodeIn VARCHAR(14),
    @pXML XML,
    @pUpdBy BIGINT,
    @pAuthBy BIGINT,
    @pTryRun CHAR(1) = 'Y',
	@pIsCancel CHAR(1) = 'N',
	@pIsReserved CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    --SET FMTONLY OFF;

    DECLARE @Result AS TABLE
    (
        TranID INT,
        DtlID INT,
        wTranSeq INT,
        wTranSubSeq INT,
        wTransferTranType VARCHAR(6),
        wTranType VARCHAR(6),
        wTransferType VARCHAR(20),
        wType VARCHAR(10),
        wStoreType VARCHAR(10),
        wRefNo VARCHAR(20),
        RowID BIGINT,
        wTranAgentCodeIn VARCHAR(14),
        wTranAgentCode NVARCHAR(20),
        wTranAgentCode_Display NVARCHAR(30),
        wRelateAgentCodeIn VARCHAR(14),
        wRelateAgentCode NVARCHAR(20),
        wCompNo INT,
        wCompCName NVARCHAR(20),
        wLocationGrp VARCHAR(15),
        wCageCodeIn VARCHAR(14),
        wCageCName NVARCHAR(30),
        wCounter VARCHAR(2),
        wCurrCode VARCHAR(3),
        wCurDateTime DATETIME2,
        wRemark NVARCHAR(1500),
        wSysRemark NVARCHAR(1500),
        wIsInternalTran CHAR(1),
        wAmount NUMERIC(18, 4),
        wAmountHKD NUMERIC(18, 4),
        wFxRate NUMERIC(12, 6),
        wFxRateToHKD NUMERIC(12, 6),
        wPenalty NUMERIC(18, 4),
        wPenaltyHKD NUMERIC(18, 4),
        wAction CHAR(1),
        wCustomerRID BIGINT,
        wCustomer NVARCHAR(50),
        wPrtPage INT,
        wGuid VARCHAR(30)
    );
    --SELECT * FROM  @Result	RETURN

    DECLARE @sThisTableName VARCHAR(50) = 'RemittanceTranExchange', -- For RowID
            @sBeginTranCount INT = 0,
            @sGuid VARCHAR(30),
			@sIsCrossStoreCard CHAR(1),
			@sCrossStoreCardFxRate NUMERIC(12,6),
            @sXMLStr NVARCHAR(MAX) = '',
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sLoopCnt INT,
			@sLoopIndex INT = 1
	
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    CREATE TABLE #sDataSet_SetRemittanceExchange
    (
		RunID INT 
        ,RowID bigint
		,RefNo varchar(20)
		,Location varchar(30)
		,CompNo int
		,CageCodeIn varchar(14)
		,RemittanceDate DATE
		,CrtTimestamp datetime2(7)
		,AgentCodeIn varchar(14)
		,TranType varchar(2)
		,FromCurrCode varchar(3)
		,Amt numeric(18, 4)
		,FxRate numeric(12, 6)
		,FxRateDiv numeric(12, 6)
		,ToCurrCode varchar(3)
		,HandlingRate numeric(12, 6)
		,HandlingAmt numeric(18, 4)
		,TransferredAmt numeric(18, 4)
		,RefundAmt numeric(18, 4)
		,RefundHandlingAmt numeric(18, 4)
		,RefundedAmt numeric(18, 4)
		,Remark nvarchar(500)
		,DtlRemark nvarchar(500)
		,Store varchar(14)
		,IsPriority char(1)
		,RecStatus int
		,UpdBy bigint
		,UpdDT datetime2(7)
		,AuthBy bigint
		,BatchUUID varchar(30)
		,RefundBatchUUID VARCHAR(30)
		
		,BatchRowID	BIGINT
		,CrtTimestampSync datetime2(7)
		,UUID varchar(30)
		,UpdByExchange bigint
		,UpdDtExchange datetime2(7)
		,AuthByExchange bigint
		,ResponseStatus varchar(1)
		,RecStatusExchange varchar(1)
		,CancelRemark NVARCHAR(500)

		,WithStore VARCHAR(1)
		,IsCrossStoreCard CHAR(1)
		,CrossStoreCardFxRate NUMERIC(12,6)
    );

    INSERT INTO #sDataSet_SetRemittanceExchange
    (
		RunID,
        RowID,
		RefNo,
		Location,
		CompNo,
		CageCodeIn,
		RemittanceDate,
		CrtTimestamp,
		AgentCodeIn,
		TranType,
		FromCurrCode,
		Amt,
		FxRate,
		FxRateDiv,
		ToCurrCode,
		HandlingRate,
		HandlingAmt,
		TransferredAmt,
		RefundAmt,
		RefundHandlingAmt,
		RefundedAmt,
		Remark,
		DtlRemark,
		Store,
		IsPriority,
		RecStatus,
		UpdBy,
		UpdDT,
		AuthBy,
		BatchUUID,
		RefundBatchUUID,
		
		BatchRowID,		
		CrtTimestampSync,
		UUID,
		UpdByExchange,
		UpdDtExchange,
		AuthByExchange,
		ResponseStatus,
		RecStatusExchange,
		CancelRemark,

		WithStore,
		IsCrossStoreCard,
		CrossStoreCardFxRate

    )
    SELECT 
		   RunID = ROW_NUMBER() OVER(ORDER BY T.tmp.value('@RowID', 'bigint')),
		   RowID = T.tmp.value('@RowID', 'bigint'),
           RefNo = T.tmp.value('@RefNo', 'varchar(20)'),
           Location = T.tmp.value('@Location', 'varchar(30)'),
           CompNo = T.tmp.value('@CompNo', 'int'),
           CageCodeIn = T.tmp.value('@CageCodeIn', 'varchar(14)'),
		   RemittanceDate = T.tmp.value('@RemittanceDate', 'Date'),
           CrtTimestamp = T.tmp.value('@CrtTimestamp', 'datetime2(7)'),
           AgentCodeIn = T.tmp.value('@AgentCodeIn', 'varchar(14)'),
           TranType = T.tmp.value('@TranType', 'varchar(2)'),
           FromCurrCode = T.tmp.value('@FromCurrCode', 'varchar(3)'),
           Amt = T.tmp.value('@Amt', 'numeric(18, 4)'),
           FxRate = T.tmp.value('@FxRate', 'numeric(12, 6)'),
           FxRateDiv = T.tmp.value('@FxRateDiv', 'numeric(12, 6)'),
           ToCurrCode = T.tmp.value('@ToCurrCode', 'varchar(3)'),
           HandlingRate = T.tmp.value('@HandlingRate', 'numeric(12, 6)'),
           HandlingAmt = T.tmp.value('@HandlingAmt', 'numeric(18, 4)'),
           TransferredAmt = T.tmp.value('@TransferredAmt', 'numeric(18, 4)'),

           RefundAmt = T.tmp.value('@RefundAmt', 'numeric(18, 4)'),
           RefundHandlingAmt = T.tmp.value('@RefundHandlingAmt', 'numeric(18, 4)'),
           RefundedAmt = T.tmp.value('@RefundedAmt', 'numeric(18, 4)'),
          
		   Remark = T.tmp.value('@Remark', 'nvarchar(500)'),
		   DtlRemark = T.tmp.value('@DtlRemark', 'nvarchar(500)'),

           Store = T.tmp.value('@Store', 'varchar(14)'),
           IsPriority = T.tmp.value('@IsPriority', 'char(1)'),
           RecStatus = T.tmp.value('@RecStatus', 'int'),
           UpdBy = T.tmp.value('@UpdBy', 'bigint'),
           UpdDT = T.tmp.value('@UpdDT', 'datetime2(7)'),
           AuthBy = T.tmp.value('@AuthBy', 'bigint'),
           BatchUUID = T.tmp.value('@BatchUUID', 'varchar(30)'),
		   RefundBatchUUID = T.tmp.value('@RefundBatchUUID', 'varchar(30)'),

		   BatchRowID = T.tmp.value('@BatchRowID', 'bigint'),
           CrtTimestampSync = T.tmp.value('@CrtTimestampSync', 'datetime2(7)'),
           UUID = T.tmp.value('@UUID', 'varchar(30)'),
           UpdByExchange = T.tmp.value('@UpdByExchange', 'bigint'),
           UpdDtExchange = T.tmp.value('@UpdDtExchange', 'datetime2(7)'),
           AuthByExchange = T.tmp.value('@AuthByExchange', 'bigint'),
           ResponseStatus = T.tmp.value('@ResponseStatus', 'varchar(1)'),
           RecStatusExchange = T.tmp.value('@RecStatusExchange', 'varchar(1)'),
		   CancelRemark = T.tmp.value('@CancelRemark', 'Nvarchar(500)'),

		   WithStore = T.tmp.value('@WithStore', 'varchar(1)'),
		   IsCrossStoreCard = T.tmp.value('@IsCrossStoreCard', 'CHAR(1)'),
		   CrossStoreCardFxRate = T.tmp.value('@CrossStoreCardFxRate', 'NUMERIC(12,6)')
    FROM @pXML.nodes('/DataSet/Record') T(tmp);

    ----------------------------------------------------------------------------------------------
    CREATE TABLE #sCurrList
    (
        wCurr VARCHAR(3),
        wCName NVARCHAR(20),
        wEName NVARCHAR(20),
        wFxRate NUMERIC(12, 6) DEFAULT 0,
        wFxRateDivide NUMERIC(12, 6) DEFAULT 0,
        wToCurr VARCHAR(3)
    );

    INSERT INTO #sCurrList
    (
        wCurr,
        wCName,
        wEName,
        wFxRate,
        wFxRateDivide,
        wToCurr
    )
    EXEC dbo.spqGetCurrList '', 'HKD', '', '';


    BEGIN TRY


        --Checking
        IF
        (
            SELECT COUNT(1)
            FROM SUNERP.dbo.RemittanceTranExchange re
                INNER JOIN #sDataSet_SetRemittanceExchange ds
                    ON re.RowID = ds.BatchRowID
            WHERE re.RecStatus IN ('T','C')
        ) > 0
        BEGIN
            SET @pErrCode = '10021002';
            SET @pErrMsg = N'交易已完成或取消,請檢查數據!';        
        END;

		IF
        (
            SELECT COUNT(1)
            FROM SUNERP.dbo.RemittanceTranExchange re
                INNER JOIN #sDataSet_SetRemittanceExchange ds
                    ON re.RowID = ds.BatchRowID
            WHERE (re.RecStatus ='A' AND @pIsReserved = 'N')
			OR (re.RecStatus <> 'A' AND @pIsReserved = 'Y')
        ) > 0
        BEGIN
            SET @pErrCode = '10021003';
            SET @pErrMsg = N'交易出錯,請檢查數據!';        
        END;

		IF
        (
            SELECT COUNT(1)
            FROM SUNERP.dbo.RemittanceTranExchange re
                INNER JOIN #sDataSet_SetRemittanceExchange ds
                    ON re.RowID = ds.BatchRowID
            WHERE re.RecStatus ='R' AND re.ReservedBy != @pUpdBy
        ) > 0
        BEGIN
            SET @pErrCode = '10021004';
            SET @pErrMsg = N'記錄正在處理,請聯絡相關同事';        
        END;


        ----------------------------------------------------------------------------------------------

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF @pErrCode = 0
        BEGIN
            SET @sGuid = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'ERT');


			SELECT @sLoopCnt = COUNT(1), @sLoopIndex = 1 FROM #sDataSet_SetRemittanceExchange sdssre

			IF @pIsCancel <> 'Y' AND @pIsReserved <> 'Y'
			BEGIN
				WHILE (@sLoopIndex <= @sLoopCnt)
				BEGIN

					
					SET @sXMLStr = N'';
					SET @sIsCrossStoreCard = 'N'
					SET @sCrossStoreCardFxRate = 1;

					SELECT @sIsCrossStoreCard = IsCrossStoreCard, @sCrossStoreCardFxRate = CrossStoreCardFxRate FROM #sDataSet_SetRemittanceExchange ert WHERE ert.RunID = @sLoopIndex 


					IF	@sIsCrossStoreCard = 'N'
					BEGIN
						SET @sXMLStr =
						(
							SELECT
								(
									SELECT wMainCompNo = @pMainCompNo,
										   wMainCageCodeIn = @pMainCageCodeIn,
										   wMainCounter = @pMainCounter,
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wUpdBy = @pUpdBy,
										   wAuthBy = @pAuthBy,
										   wDepositor = ma.wCName,
										   wCustomerRid = 0,
										   wIDNo = '',
										   wFuncCd = 'spa.SetRemittanceExchange',
										   wAgentCodeIn = ert.AgentCodeIn,
										   wSearchOverSea = 'Y',
										   wWithStore = ISNULL(ert.WithStore,'N')
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ert.AgentCodeIn = ma.wAgentCodeIn
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModel'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '1',
										   DtlID = '1',
										   wTranSeq = '1',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END,
										   wTransferTranType = 'FROM',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = 0,                 --ert.wCompNo,
										   wCageCodeIn = '',            -- ert.wCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END),
										   wCurrCode = ert.ToCurrCode, --ert.wFromCurrCode,
										   wFxRate = 1,                 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ert.AgentCodeIn = ma.wAgentCodeIn
										INNER JOIN RollsMary.dbo.mAgent ma2
											ON ert.Store = ma2.wAgentCodeIn
										INNER JOIN #sCurrList curr
											ON ert.ToCurrCode = curr.wCurr
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '1',
										   wStoreType = 'STORE_C'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '1',
										   DtlID = '2',
										   wTranSeq = '2',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END,
										   wTransferTranType = 'TO',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END),
										   wCurrCode = ert.ToCurrCode,
										   wFxRate = 1,
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN dbo.mAgent ma
											ON ert.AgentCodeIn = ma.wAgentCodeIn
										INNER JOIN dbo.mAgent ma2
											ON ert.Store = ma2.wAgentCodeIn
										INNER JOIN #sCurrList curr
											ON ert.ToCurrCode = curr.wCurr
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '2',
										   wStoreType = 'WIN_R_N'
									FOR XML RAW('ChipTranDtl'), TYPE
								)
							FOR XML PATH('DataSet')
						);

						PRINT @sXMLStr;

						INSERT INTO @Result
						(
							TranID,
							DtlID,
							wTranSeq,
							wTranSubSeq,
							wTransferTranType,
							wTranType,
							wTransferType,
							wType,
							wStoreType,
							wRefNo,
							RowID,
							wTranAgentCodeIn,
							wTranAgentCode,
							wTranAgentCode_Display,
							wRelateAgentCodeIn,
							wRelateAgentCode,
							wCompNo,
							wCompCName,
							wLocationGrp,
							wCageCodeIn,
							wCageCName,
							wCounter,
							wCurrCode,
							wCurDateTime,
							wRemark,
							wSysRemark,
							wIsInternalTran,
							wAmount,
							wAmountHKD,
							wFxRate,
							wFxRateToHKD,
							wPenalty,
							wPenaltyHKD,
							wAction,
							wCustomerRID,
							wCustomer,
							wPrtPage				
						)
						EXEC spa.SetTransferCentre @sXMLStr,
												   @pTryRun,
												   '',
												   'Y',
												   @sGuid OUTPUT,
												   @pErrCode OUTPUT,
												   @pErrMsg OUTPUT;

						IF @pErrCode != 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;

					END 
					--先用人3卡做貨幣轉換 
					--流程固定為 人:人兌換
					--中間加入...人:港兌換

					ELSE IF @sIsCrossStoreCard = 'Y'
					BEGIN
						DECLARE @sCrossAgentCode NVARCHAR(20) = N'人3',
							@sCrossAgentCodeIn VARCHAR(14) = '',
							@sFxRate NUMERIC(12,6)
						SELECT @sCrossAgentCodeIn = ma.wAgentCodeIn FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCode = @sCrossAgentCode AND ma.wType = 'STORE'

						SELECT @sFxRate = wFxRate FROM dbo.fnGetCurrList_All('CNY','HKD','','') fgcla
						
						--OP#39417
						SET @sFxRate = @sCrossStoreCardFxRate

						SET @sXMLStr =
						(
							SELECT
								(
									SELECT wMainCompNo = @pMainCompNo,
										   wMainCageCodeIn = @pMainCageCodeIn,
										   wMainCounter = @pMainCounter,
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wUpdBy = @pUpdBy,
										   wAuthBy = @pAuthBy,
										   wDepositor = ma.wCName,
										   wCustomerRid = 0,
										   wIDNo = '',
										   wFuncCd = 'spa.SetRemittanceExchange',
										   wAgentCodeIn = ert.AgentCodeIn,
										   wSearchOverSea = 'Y',
										   wWithStore = ISNULL(ert.WithStore,'N')
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ert.AgentCodeIn = ma.wAgentCodeIn
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModel'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '1',
										   DtlID = '1',
										   wTranSeq = '1',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END,
										   wTransferTranType = 'FROM',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = 0,                 --ert.wCompNo,
										   wCageCodeIn = '',            -- ert.wCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END *
												CASE
													WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
														@sFxRate
													WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
														@sFxRate
													ELSE
														1
												END),
										   wCurrCode = CASE
															WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																'HKD'
															WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																'HKD'
															ELSE
																ert.ToCurrCode
														END,
										   wFxRate = 1,                 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																	  	'HKD'
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																	  	'HKD'
																	  ELSE
																	  	ert.ToCurrCode
																  END,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END * CASE
																		WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																			@sFxRate
																		WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																			@sFxRate
																		ELSE
																			1
																	END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																	  	'HKD'
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																	  	'HKD'
																	  ELSE
																	  	ert.ToCurrCode
																  END,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END * CASE
																		WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																			@sFxRate
																		WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																			@sFxRate
																		ELSE
																			1
																	END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ma.wAgentCodeIn =  
														  CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END
										INNER JOIN RollsMary.dbo.mAgent ma2
											ON ma2.wAgentCodeIn = 
														  CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														  END
										INNER JOIN #sCurrList curr
											ON curr.wCurr = CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  'HKD'
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  'HKD'
															  ELSE
																  ert.ToCurrCode
														  END 
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '1',
										   wStoreType = 'STORE_C'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '1',
										   DtlID = '2',
										   wTranSeq = '2',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														  END,
										   wTransferTranType = 'TO',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END * 
													CASE
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
															1
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
															1
														ELSE
															@sFxRate
													END),
										   wCurrCode = CASE
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
															ert.ToCurrCode
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
															ert.ToCurrCode
														ELSE
															'HKD'
													END,
										   wFxRate = 1,
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  CASE
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																	  	ert.ToCurrCode
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																	  	ert.ToCurrCode
																	  ELSE
																	  	'HKD'
																  END,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END * CASE
																		WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																			1
																		WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																			1
																		ELSE
																			@sFxRate
																	END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  CASE
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																	  	ert.ToCurrCode
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																	  	ert.ToCurrCode
																	  ELSE
																	  	'HKD'
																  END,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END * CASE
																		WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																			1
																		WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																			1
																		ELSE
																			@sFxRate
																	END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN dbo.mAgent ma
											ON ma.wAgentCodeIn =
														   CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END
										INNER JOIN dbo.mAgent ma2
											ON ma2.wAgentCodeIn =   
														  CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														  END
										INNER JOIN #sCurrList curr
											ON curr.wCurr = CASE
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
															ert.ToCurrCode
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
															ert.ToCurrCode
														ELSE
															'HKD'
													END 
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '2',
										   wStoreType = 'WIN_R_N'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '2',
										   DtlID = '3',
										   wTranSeq = '3',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  @sCrossAgentCodeIn																  
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  @sCrossAgentCodeIn
															  ELSE
																  ert.Store
														  END,
										   wTransferTranType = 'FROM',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = 0,                 --ert.wCompNo,
										   wCageCodeIn = '',            -- ert.wCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) ,
										   wCurrCode = ert.ToCurrCode,
										   wFxRate = 1,                 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ert.Store = ma.wAgentCodeIn
										INNER JOIN RollsMary.dbo.mAgent ma2
											ON @sCrossAgentCodeIn = ma2.wAgentCodeIn
										INNER JOIN #sCurrList curr
											ON curr.wCurr = ert.ToCurrCode
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '3',
										   wStoreType = 'STORE_C'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '2',
										   DtlID = '4',
										   wTranSeq = '4',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  @sCrossAgentCodeIn
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  @sCrossAgentCodeIn
															  ELSE
																  ert.Store
														  END,
										   wTransferTranType = 'TO',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) ,
										   wCurrCode = ert.ToCurrCode,
										   wFxRate = 1,
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN dbo.mAgent ma
											ON ert.Store = ma.wAgentCodeIn
										INNER JOIN dbo.mAgent ma2
											ON @sCrossAgentCodeIn = ma2.wAgentCodeIn
										INNER JOIN #sCurrList curr
											ON curr.wCurr = ert.ToCurrCode 
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '4',
										   wStoreType = 'WIN_R_N'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '3',
										   DtlID = '5',
										   wTranSeq = '5',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store														  
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														  END,
										   wTransferTranType = 'FROM',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = 0,                 --ert.wCompNo,
										   wCageCodeIn = '',            -- ert.wCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) ,
										   wCurrCode = ert.ToCurrCode,
										   wFxRate = 1,                 --ert.wFromFxRate	 -- ert.wTrasferredAmt / ert.wAmount
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN RollsMary.dbo.mAgent ma
											ON ma.wAgentCodeIn = 
															CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														    END
										INNER JOIN RollsMary.dbo.mAgent ma2
											ON ma2.wAgentCodeIn =
															CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store														  
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														    END
										INNER JOIN #sCurrList curr
											ON curr.wCurr = ert.ToCurrCode
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '5',
										   wStoreType = 'STORE_C'
									FOR XML RAW('ChipTranDtl'), TYPE
								),
								(
									SELECT RunData = 'Y',
										   TranID = '3',
										   DtlID = '6',
										   wTranSeq = '6',
										   RowID = 0,
										   wAgentCodeIn = CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														  END,
										   wTransferTranType = 'TO',
										   wTransferType = 'CHIP',
										   wType = 'B',
										   wCompNo = @pCompNo,
										   wCageCodeIn = @pCageCodeIn,
										   wCounter = '1',
										   wAmount = FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) ,
										   wCurrCode = ert.ToCurrCode,
										   wFxRate = 1,
										   wFxRateToHKD = curr.wFxRate,
										   wRefNo = ert.RefNo,
										   wRemark = CASE
														WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
															N'存入'
														WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
															N'取走'
														ELSE
															''
													 END,
										   wSysRemark = CONCAT(
																  N'匯款交易 ',
																  N' 提取 ',
																  --ma2.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma2.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma2.wAgentCode_Display
																	  ELSE
																		  ma.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######'),
																  N' 存入 ',
																  --ma.wAgentCode_Display,
																  CASE
																	  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																		  ma.wAgentCode_Display
																	  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																		  ma.wAgentCode_Display
																	  ELSE
																		  ma2.wAgentCode_Display
																  END,
																  ' ',
																  ert.ToCurrCode,
																  ' ',
																  FORMAT(FLOOR(CASE WHEN ert.RecStatus = 3 THEN ert.TransferredAmt ELSE ert.RefundedAmt END) / 10000, '#,##0.######')
															  )
									FROM #sDataSet_SetRemittanceExchange ert
										INNER JOIN dbo.mAgent ma
											ON ma.wAgentCodeIn = 
															CASE
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 3 THEN
																  ert.Store
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  ert.AgentCodeIn
														    END
										INNER JOIN dbo.mAgent ma2
											ON ma2.wAgentCodeIn =
															CASE
															  WHEN ert.TranType = 'CS' AND ert.RecStatus = 3 THEN
																  ert.Store														  
															  WHEN ert.TranType = 'CR' AND ert.RecStatus = 7 THEN
																  ert.Store
															  ELSE
																  @sCrossAgentCodeIn
														    END
										INNER JOIN #sCurrList curr
											ON curr.wCurr = ert.ToCurrCode 
									WHERE ert.RunID = @sLoopIndex
									FOR XML RAW('TransferModelDtl'), TYPE
								),
								(
									SELECT DtlID = '6',
										   wStoreType = 'WIN_R_N'
									FOR XML RAW('ChipTranDtl'), TYPE
								)


							FOR XML PATH('DataSet')
						);

						PRINT @sXMLStr;

						INSERT INTO @Result
						(
							TranID,
							DtlID,
							wTranSeq,
							wTranSubSeq,
							wTransferTranType,
							wTranType,
							wTransferType,
							wType,
							wStoreType,
							wRefNo,
							RowID,
							wTranAgentCodeIn,
							wTranAgentCode,
							wTranAgentCode_Display,
							wRelateAgentCodeIn,
							wRelateAgentCode,
							wCompNo,
							wCompCName,
							wLocationGrp,
							wCageCodeIn,
							wCageCName,
							wCounter,
							wCurrCode,
							wCurDateTime,
							wRemark,
							wSysRemark,
							wIsInternalTran,
							wAmount,
							wAmountHKD,
							wFxRate,
							wFxRateToHKD,
							wPenalty,
							wPenaltyHKD,
							wAction,
							wCustomerRID,
							wCustomer,
							wPrtPage				
						)
						EXEC spa.SetTransferCentre @sXMLStr,
												   @pTryRun,
												   '',
												   'Y',
												   @sGuid OUTPUT,
												   @pErrCode OUTPUT,
												   @pErrMsg OUTPUT;

						IF @pErrCode != 0
						BEGIN
							RAISERROR(@pErrMsg, 16, 1);
						END;
					END

					
					SET @sLoopIndex = @sLoopIndex + 1
				END 
			END 

			IF	@pTryRun = 'N'
			BEGIN

				UPDATE @Result SET wGuid = @sGuid

				IF	@pIsReserved = 'Y'
				BEGIN
					UPDATE re SET re.RecStatus = 'R'
					, re.ReservedBy = @pUpdBy
					, re.UpdBy = @pUpdBy
					, re.UpdDT = @sNow
					FROM SUNERP.dbo.RemittanceTranExchange re
						INNER JOIN #sDataSet_SetRemittanceExchange ds
							 ON re.RowID = ds.BatchRowID
							--ON CASE 
							-- WHEN ds.RecStatus = 3 AND re.BatchUUID = ds.BatchUUID THEN 1
							-- WHEN ds.RecStatus = 7 AND re.BatchUUID = ds.RefundBatchUUID THEN 1
							-- ELSE 0 END = 1
					WHERE re.RecStatus = 'A'
				END
				ELSE
				BEGIN
					UPDATE re SET re.RecStatus = CASE WHEN @pIsCancel = 'Y' THEN 'C' ELSE 'T' END
					, re.UpdBy = @pUpdBy
					, re.AuthBy = @pAuthBy
					, re.UUID = @sGuid
					, re.UpdDT = @sNow
					, re.CancelRemark = ISNULL(ds.CancelRemark,'')
					FROM SUNERP.dbo.RemittanceTranExchange re
						INNER JOIN #sDataSet_SetRemittanceExchange ds
							 ON re.RowID = ds.BatchRowID
							--ON CASE 
							-- WHEN ds.RecStatus = 3 AND re.BatchUUID = ds.BatchUUID THEN 1
							-- WHEN ds.RecStatus = 7 AND re.BatchUUID = ds.RefundBatchUUID THEN 1
							-- ELSE 0 END = 1
					WHERE re.RecStatus = 'R' AND re.ReservedBy = @pUpdBy
				END

				-- Send SMS
				IF EXISTS
				(
					SELECT 1
					FROM SUNERP.dbo.RemittanceTranExchange     AS re
					INNER JOIN #sDataSet_SetRemittanceExchange AS ds
						ON re.RowID = ds.BatchRowID
					WHERE re.RecStatus = 'T'
						  AND (re.RemittanceRecStatus IN ( 3, 7 ))
				)
				BEGIN

					DECLARE @sJsonSMSQueRequest NVARCHAR(4000) =
							(
								SELECT TOP 1
									   'REMITTANCETRAN'                                                                                  AS pSMSType,
									   ds.AgentCodeIn                                                                                    AS pAgentCodeIn,
									   ds.RowID                                                                                          AS pRowID,
									   ds.CompNo                                                                                         AS pCompNo,
									   ds.CageCodeIn                                                                                     AS pCageCodeIn,
									   ds.TranType                                                                                       AS pTranType,
									   ds.ToCurrCode                                                                                     AS pCurrCode,
									   CASE re.RemittanceRecStatus WHEN 3 THEN ds.TransferredAmt WHEN 7 THEN ds.RefundAmt ELSE 0 END	 AS pAmount,
									   CASE re.RemittanceRecStatus WHEN 3 THEN 5 WHEN 7 THEN 9 ELSE 0 END								 AS pRecStatus,
									   'N'                                                                                               AS pIsEdit,
									   re.UpdBy                                                                                          AS pUpdBy
								FROM SUNERP.dbo.RemittanceTranExchange     AS re
								INNER JOIN #sDataSet_SetRemittanceExchange AS ds
									ON re.RowID = ds.BatchRowID
								WHERE re.RecStatus = 'T'
									  AND (re.RemittanceRecStatus IN ( 3, 7 ))
								FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
							);

					DECLARE @sXML_SMSQue XML =
							(
								SELECT --TOP 1
									0                   AS RowID,
									ds.CompNo           AS CompNo,
									'REMITTANCETRAN'    AS SMSType,
									ds.RowID            AS ReferRID,
									''                  AS UUID,
									@sJsonSMSQueRequest AS JsonRequest,
									''                  AS JsonContent,
									'O'                 AS RecStatus,
									GETDATE()           AS CrtDT,
									re.UpdBy            AS CrtBy,
									GETDATE()           AS UpdDT,
									re.UpdBy            AS UpdBy,
									''                  AS Response,
									5                   AS Priority,
									GETDATE()           AS ActionDT
								FROM SUNERP.dbo.RemittanceTranExchange     AS re
								INNER JOIN #sDataSet_SetRemittanceExchange AS ds
									ON re.RowID = ds.BatchRowID
								WHERE re.RecStatus = 'T'
									  AND (re.RemittanceRecStatus IN ( 3, 7 ))
								FOR XML RAW('Record'), ROOT('DataSet')
							);

					EXEC SUNERP.spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
												   @pActionType = 'I',
												   @pMainCompNo = @pMainCompNo,
												   @pTestMode = 0,
												   @pIsReturnRID = 'N',
												   @pNonceToken = '',
												   @pErrCode = @pErrCode OUTPUT,
												   @pErrMsg = @pErrMsg OUTPUT;
					IF @pErrCode > 0
					BEGIN
						RAISERROR(@pErrMsg, 16, 1);
					END;
				END;
			END

        END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;

        SELECT *
        FROM @Result;
        RETURN;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SELECT @sErrorNum = ERROR_NUMBER(),
               @sCatchErrorMessage = ERROR_MESSAGE(),
               @xstate = XACT_STATE(),
               @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;

        -- Write Log
        EXEC spa.WriteErrorLog @pMainCompNo,
                               @pMainCompNo,
                               @sProcedureName,
                               @pErrMsg,
                               @sRtnCodeLog OUTPUT,
                               @sErrMessageLog OUTPUT;
    END CATCH;

    IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
        DROP TABLE #sCurrList;
	IF OBJECT_ID('tempdb..#sDataSet_SetRemittanceExchange') IS NOT NULL
		DROP TABLE #sDataSet_SetRemittanceExchange 

END;















GO
