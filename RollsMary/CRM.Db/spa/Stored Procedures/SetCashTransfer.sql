

CREATE PROCEDURE [spa].[SetCashTransfer]
    (
      @pXML XML ,
	 --@pXMLTransferCentre XML ,
      @pMainCompNo INT ,
      @pMainCageCodeIn VARCHAR(14) ,
      @pMainCounter VARCHAR(2) ,
      @pCompNo INT ,
      @pCageCodeIn VARCHAR(14) ,
      @pAuthBy BIGINT ,
      @pType VARCHAR(20) ,
      @pRemark NVARCHAR(500) ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pNonceToken VARCHAR(64) ,
      @pReturnResultSet CHAR(1) = 'N' ,
      @pCashTransferRid BIGINT OUTPUT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        --SELECT  ct.* ,
        --        'N' AS RecordState
        --FROM    dbo.eCashTransfer ct;

        DECLARE @sThisTableName VARCHAR(50) = 'eCashTransfer' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sNow DATETIME2 = dbo.fnUTC8Now() ,
            @sXMLStr NVARCHAR(MAX) = '' ,
            @sGuid VARCHAR(30) ,
            @sTryRun CHAR(1) ,
            @sCurrCd VARCHAR(30) ,
            @sUpdBy BIGINT;

        DECLARE @refNo VARCHAR(30);

        SET @sBeginTranCount = @@trancount;
        SET @sTryRun = IIF(( @pTestMode != 0 ), 'Y', 'N');
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetCashTransfer
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
				RowID BIGINT,
				wRefNo VARCHAR(30),
				wInCounterRid BIGINT,
				wInAgentCodeIn VARCHAR(14),
				wOutAgentCodeIn VARCHAR(14),
				wIsAuthorized CHAR(1),
				wCurrCd VARCHAR(30),
				wCurrRate NUMERIC(18, 4),
				wAmount NUMERIC(18, 4),
				wRemark NVARCHAR(500),
				wStatus CHAR(1),
				wCashTransferStatus VARCHAR(5) ,
				wTransferGUID VARCHAR(30) ,
				wRelatedBookingRefNo VARCHAR(500) ,
				wCrtBy BIGINT,
				wCrtDt DATETIME2,
				wUpdBy BIGINT,
				wUpdDt DATETIME2,
				RecordState VARCHAR(1)
			); 
			
        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCashTransfer
                        WHERE   RecordState = 'I' )
                BEGIN
                    SELECT TOP 1
                            @sCurrCd = wCurrCd
                    FROM    #sDataSet_SetCashTransfer;

                    CREATE TABLE #sCurrList
                        (
                          wCurr VARCHAR(3) ,
                          wCName NVARCHAR(20) ,
                          wEName NVARCHAR(20) ,
                          wFxRate NUMERIC(12, 6) DEFAULT 0 ,
                          wFxRateDivide NUMERIC(12, 6) DEFAULT 0 ,
                          wToCurr VARCHAR(3)
                        );

                    INSERT  INTO #sCurrList
                            ( wCurr ,
                              wCName ,
                              wEName ,
                              wFxRate ,
                              wFxRateDivide ,
                              wToCurr
                            )
                            EXEC RollsMary.dbo.spqGetCurrList '', @sCurrCd, '',
                                '';

                    SET @sGuid = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'STC');

                    SET @sXMLStr = '';

                    SET @sXMLStr = ( SELECT ( SELECT    DtlID = '1' ,
                                                        wTtlAmt = '0' ,
                                                        wStoreType = ''
                                            FOR
                                              XML RAW('ChipTranDtl') ,
                                                  TYPE
                                            ) ,
                                            ( SELECT    RunData = 'Y' ,
                                                        TranID = '1' ,
                                                        DtlID = '1' ,
                                                        wTranSeq = '1' ,
                                                        RowID = 0 ,
                                                        wAgentCodeIn = tmp.wOutAgentCodeIn ,
                                                        wTransferTranType = 'FROM' ,
                                                        wTransferType = 'CHIP' ,
                                                        wType = 'B' ,
                                                        wCompNo = 0 ,
                                                        wCageCodeIn = '' ,
                                                        wAmount = FLOOR(tmp.wAmount) ,
                                                        wCurrCode = tmp.wCurrCd ,
                                                        wFxRate = tmp.wCurrRate ,
                                                        wFxRateToHKD = tmp.wCurrRate ,
                                                        wRefNo = '' ,
                                                        wRemark = tmp.wRemark ,
                                                        wSysRemark = CONCAT(tmp.wRemark,
                                                              CHAR(13),
                                                              CHAR(10), N'從',
                                                              '[',
                                                              ma2.wAgentCode_Display,
                                                              ' ', ma2.wCName,
                                                              ']', N'轉入') ,
                                                        wPenalty = '0'
                                              FROM      #sDataSet_SetCashTransfer tmp
                                                        LEFT JOIN RollsMary.dbo.mAgent ma ON tmp.wInAgentCodeIn = ma.wAgentCodeIn
                                                        LEFT JOIN RollsMary.dbo.mAgent ma2 ON tmp.wOutAgentCodeIn = ma2.wAgentCodeIn
                                                        LEFT JOIN #sCurrList curr ON tmp.wCurrCd = curr.wCurr
                                            FOR
                                              XML RAW('TransferModelDtl') ,
                                                  TYPE
                                            ) ,
                                            ( SELECT    DtlID = '2' ,
                                                        wTtlAmt = '0' ,
                                                        wStoreType = 'STORE_C'
                                            FOR
                                              XML RAW('ChipTranDtl') ,
                                                  TYPE
                                            ) ,
                                            ( SELECT    RunData = 'Y' ,
                                                        TranID = '1' ,
                                                        DtlID = '2' ,
                                                        wTranSeq = '2' ,
                                                        RowID = 0 ,
                                                        wAgentCodeIn = tmp.wInAgentCodeIn ,
                                                        wTransferTranType = 'TO' ,
                                                        wTransferType = 'CHIP' ,
                                                        wType = 'B' ,
                                                        wCompNo = @pCompNo ,
                                                        wCageCodeIn = @pCageCodeIn ,
                                                        wCounter = '1' ,
                                                        wAmount = FLOOR(tmp.wAmount) ,
                                                        wCurrCode = tmp.wCurrCd ,
                                                        wFxRate = tmp.wCurrRate ,
                                                        wFxRateToHKD = tmp.wCurrRate ,
                                                        wRefNo = '' ,
                                                        wRemark = '' ,
                                                        wSysRemark = CONCAT(tmp.wRemark,
                                                              CHAR(13),
                                                              CHAR(10), N'從',
                                                              '[',
                                                              ma2.wAgentCode_Display,
                                                              ' ', ma2.wCName,
                                                              ']', N'轉入') ,
                                                        wPenalty = '0'
                                              FROM      #sDataSet_SetCashTransfer tmp
                                                        LEFT JOIN RollsMary.dbo.mAgent ma ON tmp.wInAgentCodeIn = ma.wAgentCodeIn
                                                        LEFT JOIN RollsMary.dbo.mAgent ma2 ON tmp.wOutAgentCodeIn = ma2.wAgentCodeIn
                                                        LEFT JOIN #sCurrList curr ON tmp.wCurrCd = curr.wCurr
                                            FOR
                                              XML RAW('TransferModelDtl') ,
                                                  TYPE
                                            ) ,
                                            ( SELECT    wMainCompNo = @pMainCompNo ,
                                                        wMainCageCodeIn = @pMainCageCodeIn ,
                                                        wMainCounter = @pMainCounter ,
                                                        wCompNo = @pCompNo ,
                                                        wCageCodeIn = @pCageCodeIn ,
                                                        wCounter = '1' ,
                                                        wUpdBy = tmp.wUpdBy ,
                                                        wAuthBy = @pAuthBy ,
                                                        wDepositor = ma.wCName ,
                                                        wFuncCd = 'CRM.spa.SetCashTransfer' ,
                                                        wAgentCodeIn = '' ,
                                                        wSearchOverSea = 'N' ,
                                                        wRemark = tmp.wRemark ,
                                                        wRateBase = 'D' ,
                                                        wCanVoid = 'N' ,
                                                        wSMSRemark = CONCAT(FORMAT(FLOOR(tmp.wAmount)
                                                              / 10000,
                                                              '#,##0.######'),
                                                              N'萬', ' ',
                                                              curr.wCName,
                                                              N' 轉帳', N'至',
                                                              '[',
                                                              ma.wAgentCode_Display,
                                                              ma.wCName, ']') ,
                                                        wCheckGuid = 'Y' ,
                                                        wType = '' ,
                                                        pSendSMS = 'True' ,
                                                        wWithStore = 'N' ,
                                                        wWinFirst = 'N' ,
                                                        wSelfTransfer = 'N' ,
                                                        wDiffCurrRtnMRate = 'N' ,
                                                        wHardCodeFlow1 = 'N' ,
                                                        wSkipSpecialIOU = 'N'
                                              FROM      #sDataSet_SetCashTransfer tmp
                                                        LEFT JOIN RollsMary.dbo.mAgent ma ON tmp.wInAgentCodeIn = ma.wAgentCodeIn
                                                        LEFT JOIN RollsMary.dbo.mAgent ma2 ON tmp.wOutAgentCodeIn = ma2.wAgentCodeIn
                                                        LEFT JOIN #sCurrList curr ON tmp.wCurrCd = curr.wCurr
                                            FOR
                                              XML RAW('TransferModel') ,
                                                  TYPE
                                            )
                                   FOR
                                     XML PATH('DataSet')
                                   );

                    PRINT @sXMLStr;

                    EXEC RollsMary.spa.SetTransferCentre @sXMLStr, 'Y', '',
                        'Y', @sGuid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

                    --EXEC RollsMary.spa.SetTransferCentre @sXMLStr, @sTryRun,
                    --    '', 'Y', @sGuid OUTPUT, @pErrCode OUTPUT,
                    --    @pErrMsg OUTPUT;

                    IF @pErrCode != 0
                        BEGIN
                            RAISERROR (@pErrMsg, 16, 1);
                        END;
				
                    IF NOT EXISTS ( SELECT  1
                                    FROM    sys.objects
                                    WHERE   object_id = OBJECT_ID('seqeCashTransferRefNo')
                                            AND type = 'SO' )
                        BEGIN
                            CREATE SEQUENCE seqeCashTransferRefNo START WITH 10000 INCREMENT BY 1 MAXVALUE 99999999999999;
                        END;

                    UPDATE  #sDataSet_SetCashTransfer
                    SET     RowID = 0
                    WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetCashTransfer;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetCashTransfer
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spq.GetRowID @pMainCompNo,
                                        @sThisTableName,
                                        @pCashTransferRid OUTPUT;

                                    SET @refNo = 'TI'
                                        + FORMAT(NEXT VALUE FOR[dbo].[seqeCashTransferRefNo],
                                                 '000000');

                                    UPDATE  #sDataSet_SetCashTransfer
                                    SET     RowID = @pCashTransferRid ,
                                            wRefNo = @refNo ,
                                            wTransferGUID = @sGuid
                                    WHERE   wRowNum = @sRuningIndex;
                                END;

                            SET @sRuningIndex = @sRuningIndex + 1;
                        END; 				   

				--wRelatedBookingRefNo will be updated in SetCashTransferDtl later
                    INSERT  INTO [dbo].[eCashTransfer]
                            ( RowID ,
                              wRefNo ,
                              wInCounterRid ,
                              wInAgentCodeIn ,
                              wOutAgentCodeIn ,
                              wIsAuthorized ,
                              wCurrCd ,
                              wCurrRate ,
                              wAmount ,
                              wRemark ,
                              wStatus ,
                              wCashTransferStatus ,
                              wTransferGUID ,
						wRelatedBookingRefNo ,
                              wCrtBy ,
                              wCrtDt ,
                              wUpdBy ,
                              wUpdDt
                            )
                            SELECT  s.RowID ,
                                    s.wRefNo ,
                                    s.wInCounterRid ,
                                    s.wInAgentCodeIn ,
                                    s.wOutAgentCodeIn ,
                                    s.wIsAuthorized ,
                                    s.wCurrCd ,
                                    s.wCurrRate ,
                                    s.wAmount ,
                                    s.wRemark ,
                                    s.wStatus ,
                                    s.wCashTransferStatus ,
                                    s.wTransferGUID ,
							 s.wRelatedBookingRefNo ,
                                    s.wUpdBy ,
                                    @sNow ,
                                    s.wUpdBy ,
                                    @sNow
                            FROM    #sDataSet_SetCashTransfer s
                            WHERE   RecordState = 'I';
                END;
            
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCashTransfer
                        WHERE   RecordState = 'U' )
                BEGIN
				--wRelatedBookingRefNo will be updated in SetCashTransferDtl later
                    UPDATE  ect
                    SET     [wRefNo] = tmp.wRefNo ,
                            [wInCounterRid] = tmp.wInCounterRid ,
                            [wInAgentCodeIn] = tmp.wInAgentCodeIn ,
                            [wOutAgentCodeIn] = tmp.wOutAgentCodeIn ,
                            [wIsAuthorized] = tmp.wIsAuthorized ,
                            [wAmount] = tmp.wAmount ,
                            [wCurrCd] = tmp.wCurrCd ,
                            [wCurrRate] = tmp.wCurrRate ,
                            [wRemark] = tmp.wRemark ,
                            [wStatus] = tmp.wStatus ,
                            [wCashTransferStatus] = tmp.wCashTransferStatus ,
                            [wTransferGUID] = tmp.wTransferGUID ,
					   [wRelatedBookingRefNo] = tmp.wRelatedBookingRefNo ,
                            [wUpdBy] = tmp.wUpdBy ,
                            [wUpdDt] = @sNow
                    FROM    [dbo].[eCashTransfer] AS ect
                            INNER JOIN #sDataSet_SetCashTransfer tmp ON ect.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetCashTransfer
                        WHERE   RecordState = 'D' )
                BEGIN
                    SELECT TOP 1
                            @sUpdBy = wUpdBy
                    FROM    #sDataSet_SetCashTransfer;

                    EXEC RollsMary.spa.SetTransferCentreRollBack @pMainCompNo,
                        @pMainCageCodeIn, @pMainCounter, @pType, @pRemark,
                        @sGuid, 'Y', 'Y', @sUpdBy, @pAuthBy, @pNonceToken, '',
                        @pErrCode, @pErrMsg;				   						

                    --EXEC RollsMary.spa.SetTransferCentreRollBack @pMainCompNo,
                    --    @pMainCageCodeIn, @pMainCounter, @pType, @pRemark,
                    --    @sGuid, 'N', @sTryRun, @sUpdBy, @pAuthBy, @pNonceToken, '',
                    --    @pErrCode, @pErrMsg;	

                    IF @pErrCode != 0
                        BEGIN
                            RAISERROR (@pErrMsg, 16, 1);
                        END;

				--wTransferRollBackGUID is obsolete, if rollbackGUID is requied, pls look for  RollsMary.dbo.eTransferCentre.wRollBackGuid
                    UPDATE  ect
                    SET     [wCashTransferStatus] = 'DL' ,
                            [wUpdDt] = @sNow ,
                            [wUpdBy] = tmp.wUpdBy
                    FROM    [dbo].[eCashTransfer] AS ect
                            INNER JOIN #sDataSet_SetCashTransfer tmp ON ect.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;

            SET @pCashTransferRid = ( SELECT TOP 1
                                                [RowID]
                                      FROM      #sDataSet_SetCashTransfer
                                    );

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
                        ROLLBACK;
                    ELSE
                        COMMIT;
                END;

			-- Return RowID affected
            IF @pReturnResultSet = 'Y'
                BEGIN
                    SELECT  RowID
                    FROM    #sDataSet_SetCashTransfer;
                END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);

            SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 70001;
                END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate != 0
                        ROLLBACK;

                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo,
                        @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                        @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;
		
        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
            DROP TABLE #sCurrList;
        IF OBJECT_ID('tempdb..#sDataSet_SetCashTransfer') IS NOT NULL
            DROP TABLE #sDataSet_SetCashTransfer;       
    END;