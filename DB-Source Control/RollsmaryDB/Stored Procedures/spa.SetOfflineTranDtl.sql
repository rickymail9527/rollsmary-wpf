SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOfflineTranDtl]
    (
      @pXML XML ,
      @pCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @sTranDtlRID BIGINT OUTPUT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

     --result set
     --DECLARE @sReturnRowID TABLE (
     --  RowID  BIGINT
     --)     
     --SELECT * FROM @sReturnRowID; RETURN
     --end result 

    -- Insert statements for procedure here
        DECLARE @sThisTableName VARCHAR(50) = 'eOfflineTranDtl' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRunningIndex INT = 1 ,
            @sRowID BIGINT = 0;

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	   
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wTranRID ) ,
                *
        INTO    #sDataSet_SetOfflineTranDtl
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID BIGINT ,
                wTranRID BIGINT ,
                wType VARCHAR(50) ,
			 wParams NVARCHAR(MAX) ,
			 wParamsUpdate NVARCHAR(MAX) ,
                wSeq INT ,
                wStatus CHAR(1) ,
                wRemark NVARCHAR(500) ,
			 RecordState VARCHAR(1)
	   );

        BEGIN TRY
			IF EXISTS( SELECT	1
						FROM	dbo.eOfflineTranDtl eotd
						INNER JOIN #sDataSet_SetOfflineTranDtl sdssotd ON eotd.RowID = sdssotd.RowID
						WHERE sdssotd.RowID > 0
						AND sdssotd.RecordState = 'I' )
			BEGIN
				;
				THROW 50001, 'Data is duplicated', 1;
			END;

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranDtl
                        WHERE   RecordState = 'I' )
                BEGIN
				-- Set RowID by Sequence
                    --UPDATE  #sDataSet_SetOfflineTranDtl
                    --SET     RowID = 0
                    --WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetOfflineTranDtl;

                    WHILE @sRunningIndex <= @sRecCount
                        BEGIN
					   
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetOfflineTranDtl
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRunningIndex
									   AND RowID = 0 )
                                BEGIN
                                    -- ReadOnly login cannot select sequence
									EXEC RollsMary_Offline.spa.GetRowID @pCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetOfflineTranDtl
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRunningIndex;
                                END;
                            SET @sRunningIndex = @sRunningIndex + 1;
                        END;

                    INSERT  INTO [dbo].[eOfflineTranDtl]
                            ( [RowID] ,
                              [wTranRID] ,
                              [wType] ,
                              [wParams] ,
						[wParamsUpdate] ,
                              [wSeq] ,
                              [wStatus] ,
                              [wRemark]
				        )
                            SELECT  RowID ,
                                    wTranRID ,
                                    wType ,
                                    wParams ,
							 wParamsUpdate ,
                                    wSeq ,
                                    wStatus ,
                                    wRemark
                            FROM    #sDataSet_SetOfflineTranDtl
                            WHERE   RecordState = 'I';
                END;
		  
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranDtl
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  eotd
                    SET     eotd.wTranRID = tmp.wTranRID ,
                            eotd.wType = tmp.wType ,
                            eotd.wParams = tmp.wParams ,
					   eotd.wParamsUpdate = tmp.wParamsUpdate ,
                            eotd.wSeq = tmp.wSeq ,
                            eotd.wStatus = tmp.wStatus ,
                            eotd.wRemark = tmp.wRemark
                    FROM    [dbo].[eOfflineTranDtl] eotd
                            INNER JOIN #sDataSet_SetOfflineTranDtl tmp ON eotd.RowID = tmp.RowID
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
					@sTranDtlRID = RowID
			FROM #sDataSet_SetOfflineTranDtl;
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
        IF OBJECT_ID('tempdb..#sDataSet_SetOfflineTranDtl') IS NOT NULL
            DROP TABLE #sDataSet_SetOfflineTranDtl;
    END;

GO
