SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineOA]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		--result set
		--DECLARE @sReturnRowID TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sReturnRowID; RETURN
		--end result 

        DECLARE @sThisTableName VARCHAR(50) = 'eOfflineOA' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sNow DATETIME2 = dbo.fnUTC8Now() ,
            @sIsOnline CHAR(1) ,
            @sLastOfflineDateTime DATETIME2 ,
            @sBatchID BIGINT ,
            @sBatchXML XML;
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetOfflineOA
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH (RowID BIGINT
           ,wOARefNo VARCHAR(30)
           ,wCompNo INT
           ,wCageCodeIn VARCHAR(14)
           ,wTranType VARCHAR(5)
           ,wIOUType VARCHAR(10)
           ,wDate DATE
           ,wCurDateTime DATETIME2(7)
           ,wShift CHAR(1)
           ,wRefNo VARCHAR(15)
           ,wCurrCode VARCHAR(3)
           ,wAmount NUMERIC(18,4)
           ,wPenaltyRtnAmount NUMERIC(18,4)
           ,wReturnType VARCHAR(10)
           ,wPeriodCodeIn VARCHAR(14)
           ,wStatus CHAR(1)
           ,wRollSource VARCHAR(15)
           ,wUpdBy BIGINT
           ,wUpdDt DATETIME2(7)
		 ,wBatchID BIGINT
		 ,RecordState VARCHAR(1));

        BEGIN TRY
			IF EXISTS( SELECT	1
						FROM	dbo.eOfflineOA eoo
						INNER JOIN #sDataSet_SetOfflineOA soo ON eoo.RowID = soo.RowID
						WHERE soo.RowID > 0
						AND soo.RecordState = 'I' )
			BEGIN
				;
				THROW 50001, 'Data is duplicated', 1;
			END;

		  --Check Offline Status
		  ;
            SELECT  @sIsOnline = func.wIsOnline ,
                    @sLastOfflineDateTime = func.wOfflineDateTime ,
                    @sBatchID = func.wBatchID
            FROM    RollsMary.dbo.fnGetOfflineStatus() func;

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @sIsOnline = 'N'
                BEGIN

				--If Batch ID is missed, it will created a new one.
				--SetOfflineTranBatch
				;
                    IF @sBatchID IS NULL
                        BEGIN
                            SET @sBatchXML = ( SELECT   0 AS RowID ,
                                                        'O' AS wStatus ,
                                                        @sLastOfflineDateTime AS wOfflineDateTime ,
                                                        NULL AS wStartSyncDateTime ,
                                                        NULL AS wLastSyncDateTime ,
                                                        'I' AS RecordState
                                             FOR
                                               XML RAW('Record') ,
                                                   ROOT('DataSet')
                                             );

                            EXEC [RollsMary].[spa].[SetOfflineTranBatch] @sBatchXML,
                                @pMainCompNo, 0, @sBatchID OUT, @pErrCode OUT,
                                @pErrMsg OUT;

                            IF @pErrCode > 0
                                BEGIN
                                    RAISERROR (@pErrMsg, 16, 1);
                                END;										  
                        END;

                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineOA
                        WHERE   RecordState = 'I' )
                BEGIN
					   -- Set RowID by Sequence
					   ;
                    --UPDATE  #sDataSet_SetOfflineOA
                    --SET     RowID = 0
                    --WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetOfflineOA;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetOfflineOA
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex
                                                AND RowID = 0 )
                                BEGIN
                                    EXEC spa.GetRowID @pMainCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetOfflineOA
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;	

					IF (@sIsOnline = 'N')
					BEGIN
						UPDATE #sDataSet_SetOfflineOA
						SET wBatchID = @sBatchID
						WHERE RecordState = 'I';
					END;

                    INSERT  INTO [dbo].[eOfflineOA]
                            ( RowID ,
                              wOARefNo ,
                              wCompNo ,
                              wCageCodeIn ,
                              wTranType ,
                              wIOUType ,
                              wDate ,
                              wCurDateTime ,
                              wShift ,
                              wRefNo ,
                              wCurrCode ,
                              wAmount ,
                              wPenaltyRtnAmount ,
                              wReturnType ,
                              wPeriodCodeIn ,
                              wStatus ,
                              wRollSource ,
                              wUpdBy ,
                              wUpdDt ,
                              wBatchID
				        )
                            SELECT  RowID ,
                                    wOARefNo ,
                                    wCompNo ,
                                    wCageCodeIn ,
                                    wTranType ,
                                    wIOUType ,
                                    wDate ,
                                    wCurDateTime ,
                                    wShift ,
                                    wRefNo ,
                                    wCurrCode ,
                                    wAmount ,
                                    wPenaltyRtnAmount ,
                                    wReturnType ,
                                    wPeriodCodeIn ,
                                    wStatus ,
                                    wRollSource ,
                                    wUpdBy ,
                                    @sNow ,
                                    wBatchID
                            FROM    #sDataSet_SetOfflineOA
                            WHERE   RecordState = 'I';

                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineOA
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  oa
                    SET     oa.wOARefNo = tmp.wOARefNo ,
                            oa.wCompNo = tmp.wCompNo ,
                            oa.wCageCodeIn = tmp.wCageCodeIn ,
                            oa.wTranType = tmp.wTranType ,
                            oa.wIOUType = tmp.wIOUType ,
                            oa.wDate = tmp.wDate ,
                            oa.wCurDateTime = tmp.wCurDateTime ,
                            oa.wShift = tmp.wShift ,
                            oa.wRefNo = tmp.wRefNo ,
                            oa.wCurrCode = tmp.wCurrCode ,
                            oa.wAmount = tmp.wAmount ,
                            oa.wPenaltyRtnAmount = tmp.wPenaltyRtnAmount ,
                            oa.wReturnType = tmp.wReturnType ,
                            oa.wPeriodCodeIn = tmp.wPeriodCodeIn ,
                            oa.wStatus = tmp.wStatus ,
                            oa.wRollSource = tmp.wRollSource ,
                            oa.wUpdBy = tmp.wUpdBy ,
                            oa.wUpdDt = @sNow ,
					   oa.wBatchID = tmp.wBatchID
                    FROM    [dbo].[eOfflineOA] oa
                            INNER JOIN #sDataSet_SetOfflineOA tmp ON oa.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineOA
                        WHERE   RecordState = 'D' )
                BEGIN			
                    UPDATE  oa
                    SET     oa.wStatus = 'T' ,
                            oa.wUpdDt = @sNow
                    FROM    [dbo].[eOfflineOA] oa
                            INNER JOIN #sDataSet_SetOfflineOA tmp ON po_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
                END;          

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
                        ROLLBACK;
                    ELSE
                        COMMIT;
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
            SET @pErrCode = ERROR_NUMBER();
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
        IF OBJECT_ID('tempdb..#sDataSet_SetOfflineOA') IS NOT NULL
            DROP TABLE #sDataSet_SetOfflineOA;
    END;
GO
