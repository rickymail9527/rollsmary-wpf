SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineTran]
    (
      @pXML XML ,
      @pCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
      @sTranID BIGINT OUTPUT ,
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
        DECLARE @sThisTableName VARCHAR(50) = 'eOfflineTran' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRunningIndex INT = 1 ,
            @sRowID BIGINT = 0;

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
			 
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	   
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ) ,
                *
        INTO    #sDataSet_SetOfflineTran
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID BIGINT ,
			 wCompNo INT,
			 wCageCodeIn VARCHAR(14),
			 wCurDateTime DATETIME2,
			 wBatchID BIGINT,
                wType VARCHAR(30),
			 wStatus CHAR(1),
			 wGuid VARCHAR(30),
			 wIsCompletedTran CHAR(1),
			 RecordState VARCHAR(1)
	   );
	   
        BEGIN TRY
			IF EXISTS( SELECT	1
						FROM	dbo.eOfflineTran eot
						INNER JOIN #sDataSet_SetOfflineTran sdssot ON eot.RowID = sdssot.RowID
						WHERE sdssot.RowID > 0
						AND sdssot.RecordState = 'I' )
			BEGIN
				;
				THROW 50001, 'Data is duplicated', 1;
			END;

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTran
                        WHERE   RecordState = 'I' )
                BEGIN
				-- Set RowID by Sequence
                    --UPDATE  #sDataSet_SetOfflineTran
                    --SET     RowID = 0
                    --WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetOfflineTran;

                    WHILE @sRunningIndex <= @sRecCount
                        BEGIN					   
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetOfflineTran
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRunningIndex
									   AND RowID = 0 )
                                BEGIN
                                    -- ReadOnly login cannot select sequence
									EXEC RollsMary_Offline.spa.GetRowID @pCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetOfflineTran
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRunningIndex;
                                END;
                            SET @sRunningIndex = @sRunningIndex + 1;
                        END;

                    INSERT  INTO [dbo].[eOfflineTran]
                            ( [RowID] ,
                              [wCompNo] ,
                              [wCageCodeIn] ,
                              [wCurDateTime] ,
                              [wBatchID] ,
                              [wType] ,
                              [wStatus] ,
                              [wGuid] ,
						[wIsCompletedTran]
				        )
                            SELECT  RowID ,
                                    wCompNo ,
                                    wCageCodeIn ,
                                    wCurDateTime ,
                                    wBatchID ,
                                    wType ,
                                    wStatus ,
                                    wGuid ,
							 wIsCompletedTran
                            FROM    #sDataSet_SetOfflineTran
                            WHERE   RecordState = 'I';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTran
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  eot
                    SET     eot.wCompNo = tmp.wCompNo ,
                            eot.wCageCodeIn = tmp.wCageCodeIn ,
                            eot.wCurDateTime = tmp.wCurDateTime ,
                            eot.wBatchID = tmp.wBatchID ,
                            eot.wType = tmp.wType ,
                            eot.wStatus = tmp.wStatus ,
                            eot.wGuid = tmp.wGuid ,
					   eot.wIsCompletedTran = tmp.wIsCompletedTran
                    FROM    [dbo].[eOfflineTran] eot
                            INNER JOIN #sDataSet_SetOfflineTran tmp ON eot.RowID = tmp.RowID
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

            SELECT TOP 1
                    @sTranID = RowID
            FROM    #sDataSet_SetOfflineTran;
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
        IF OBJECT_ID('tempdb..#sDataSet_SetOfflineTran') IS NOT NULL
            DROP TABLE #sDataSet_SetOfflineTran;
    END;
GO
