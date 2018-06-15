SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SetOfflineTranLog]
    (
      @pXML XML ,
      @pCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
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
        DECLARE @sThisTableName VARCHAR(50) = 'eOfflineTranLog' ,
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
        INTO    #sDataSet_SetOfflineTranLog
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID BIGINT ,
			 wTranRID BIGINT,
			 wStatus CHAR(1),
			 wStartDateTime DATETIME2,
			 wEndDateTime DATETIME2,
			 wRemark NVARCHAR(500),
			 RecordState VARCHAR(1)
	   );

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranLog
                        WHERE   RecordState = 'I' )
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetOfflineTranLog
                    SET     RowID = 0
                    WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetOfflineTranLog;

                    WHILE @sRunningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetOfflineTranLog
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRunningIndex )
                                BEGIN
                                    EXEC spa.GetRowID @pCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetOfflineTranLog
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRunningIndex;
                                END;
                            SET @sRunningIndex = @sRunningIndex + 1;
                        END;

                    INSERT  INTO [dbo].[eOfflineTranLog]
                            ( [RowID] ,
                              [wTranRID] ,
                              [wStatus] ,
                              [wStartDateTime] ,
                              [wEndDateTime] ,
                              [wRemark]
				        )
                            SELECT  RowID ,
                                    wTranRID ,
                                    wStatus ,
                                    wStartDateTime ,
                                    wEndDateTime ,
                                    wRemark
                            FROM    #sDataSet_SetOfflineTranLog
                            WHERE   RecordState = 'I';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOfflineTranLog
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  eot
                    SET     eot.wTranRID = tmp.wTranRID ,
                            eot.wStatus = tmp.wStatus ,
                            eot.wStartDateTime = tmp.wStartDateTime ,
                            eot.wEndDateTime = tmp.wEndDateTime ,
                            eot.wRemark = tmp.wRemark
                    FROM    [dbo].[eOfflineTranLog] eot
                            INNER JOIN #sDataSet_SetOfflineTranLog tmp ON eot.RowID = tmp.RowID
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
        IF OBJECT_ID('tempdb..#sDataSet_SetOfflineTranLog') IS NOT NULL
            DROP TABLE #sDataSet_SetOfflineTranLog;
    END;
GO
