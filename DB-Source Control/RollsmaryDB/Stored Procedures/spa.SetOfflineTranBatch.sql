SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineTranBatch]
    (
      @pXML XML ,
      @pCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	 @pBatchID BIGINT OUTPUT,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

     --result set
     --DECLARE @sReturnRowID TABLE (
     --  RowID  BIGINT
     --)     
     --SELECT * FROM @sReturnRowID; RETURN
     --end result 

     -- Insert statements for procedure here
        DECLARE @sThisTableName VARCHAR(50) = 'eOfflineTranBatch' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRunningIndex INT = 1 ,
            @sRowID BIGINT = 0;
		  
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
			 
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;			 		  	

        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wOffLineDateTime ) ,
                *
        INTO    #sDataSet_SetOfflineTranBatch
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID BIGINT ,
                wStatus CHAR(1) ,
                wOfflineDateTime DATETIME2 ,
                wStartSyncDateTime DATETIME2 ,
                wLastSyncDateTime DATETIME2, 
			 RecordState VARCHAR(1)
	   );

        BEGIN TRY
			IF EXISTS( SELECT	1
						FROM	dbo.eOfflineTranBatch eotb
						INNER JOIN #sDataSet_SetOfflineTranBatch sdssotb ON eotb.RowID = sdssotb.RowID
						WHERE sdssotb.RowID > 0
						AND sdssotb.RecordState = 'I' )
			BEGIN
				;
				THROW 50001, 'Data is duplicated', 1;
			END;

			IF EXISTS( SELECT	1
						FROM	dbo.eOfflineTranBatch eotb
						WHERE eotb.wStatus = 'O' ) AND
				EXISTS( SELECT 1
						FROM #sDataSet_SetOfflineTranBatch
						WHERE RowID = 0
						AND RecordState = 'I'
				)
			BEGIN
				;
				THROW 50001, 'Outstanding data is existed', 1;
			END;

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranBatch
                        WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
                    --UPDATE  #sDataSet_SetOfflineTranBatch
                    --SET     RowID = 0
                    --WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetOfflineTranBatch;

                    WHILE @sRunningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetOfflineTranBatch
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRunningIndex
									   AND RowID = 0 )
                                BEGIN
									-- ReadOnly login cannot select sequence
                                    EXEC RollsMary_Offline.spa.GetRowID @pCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetOfflineTranBatch
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRunningIndex;
                                END;
                            SET @sRunningIndex = @sRunningIndex + 1;
                        END;
				
                    INSERT  INTO [dbo].[eOfflineTranBatch]
                            ( RowID ,
                              wStatus ,
                              wOfflineDateTime ,
                              wStartSyncDateTime ,
                              wLastSyncDateTime
				        )
                            SELECT  RowID ,
                                    wStatus ,
                                    wOfflineDateTime ,
                                    wStartSyncDateTime ,
                                    wLastSyncDateTime
                            FROM    #sDataSet_SetOfflineTranBatch
                            WHERE   RecordState = 'I';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranBatch
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  eotb
                    SET     eotb.wStatus = tmp.wStatus ,
                            eotb.wOfflineDateTime = tmp.wOfflineDateTime ,
                            eotb.wStartSyncDateTime = tmp.wStartSyncDateTime ,
                            eotb.wLastSyncDateTime = tmp.wLastSyncDateTime
                    FROM    [dbo].[eOfflineTranBatch] eotb
                            INNER JOIN #sDataSet_SetOfflineTranBatch tmp ON eotb.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
                END;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
                        ROLLBACK;
                    ELSE
                        COMMIT;
                END;

		  SELECT TOP 1 @pBatchID = RowID
		  FROM #sDataSet_SetOfflineTranBatch;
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
                    EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProcedureName,
                        @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			
                       
        END CATCH;

        EXEC sp_xml_removedocument @sDocHandle;
        IF OBJECT_ID('tempdb..#sDataSet_SetOfflineTranBatch') IS NOT NULL
            DROP TABLE #sDataSet_SetOfflineTranBatch;
    END;
GO
