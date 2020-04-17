SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetIOUTranOA]
    (
      @pXML XML ,
      @pMainCompNo INT ,
      @pTestMode INT = 0 , -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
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

        DECLARE @sThisTableName VARCHAR(50) = 'eIOUTranOA' ,
            @sBeginTranCount INT = 0 ,
            @sDocHandle INT ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0;

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	   
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ) ,
                *
        INTO    #sDataSet_SetIOUTranOA
        FROM    OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (RowID BIGINT
           ,wCompNo INT
           ,wCurDateTime DATETIME2(7) 
           ,wIOURID BIGINT
           ,wIOURefNo VARCHAR(15) 
           ,wOARefNo VARCHAR(15)
		 ,RecordState VARCHAR(1));

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetIOUTranOA
                        WHERE   RecordState = 'I' )
                BEGIN

				-- Set RowID by Sequence
				;
                    UPDATE  #sDataSet_SetIOUTranOA
                    SET     RowID = 0
                    WHERE   RecordState = 'I';

                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetIOUTranOA;

                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            IF EXISTS ( SELECT  1
                                        FROM    #sDataSet_SetIOUTranOA
                                        WHERE   RecordState = 'I'
                                                AND wRowNum = @sRuningIndex )
                                BEGIN
                                    EXEC spa.GetRowID @pMainCompNo,
                                        @sThisTableName, @sRowID OUTPUT;
                                    UPDATE  #sDataSet_SetIOUTranOA
                                    SET     RowID = @sRowID
                                    WHERE   wRowNum = @sRuningIndex;
                                END;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;

                    INSERT  INTO [dbo].[eIOUTranOA]
                            ( RowID ,
                              wCompNo ,
                              wCurDateTime ,
                              wIOURID ,
                              wIOURefNo ,
                              wOARefNo
				        )
                            SELECT  RowID ,
                                    wCompNo ,
                                    wCurDateTime ,
                                    wIOURID ,
                                    wIOURefNo ,
                                    wOARefNo
                            FROM    #sDataSet_SetIOUTranOA
                            WHERE   RecordState = 'I';

                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetIOUTranOA
                        WHERE   RecordState = 'U' )
                BEGIN
                    UPDATE  iou
                    SET     iou.wCompNo = tmp.wCompNo ,
                            iou.wCurDateTime = tmp.wCurDateTime ,
                            iou.wIOURID = tmp.wIOURID ,
                            iou.wIOURefNo = tmp.wIOURefNo ,
                            iou.wOARefNo = tmp.wOARefNo
                    FROM    [dbo].[eIOUTranOA] iou
                            INNER JOIN #sDataSet_SetIOUTranOA tmp ON iou.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'U';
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
        IF OBJECT_ID('tempdb..#sDataSet_SetIOUTranOA') IS NOT NULL
            DROP TABLE #sDataSet_SetIOUTranOA;
    END;
GO
