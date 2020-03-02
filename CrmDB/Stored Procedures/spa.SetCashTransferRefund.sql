SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCashTransferRefund]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS 
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sThisTableName VARCHAR(50) = 'eCashTransferRefund' , -- For RowID 
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
                
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
        
 
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetCashTransferRefund
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
        WITH (
                
			RowID	bigint
			,wRefNo	VARCHAR(30)
			,wRefRID	bigint
			,wInAgentCodeIn	VARCHAR(14)
			,wOutAgentCodeIn	VARCHAR(14)
			,wCurrCode	VARCHAR(3)
			,wAmount	DECIMAL(18,4)
			,wType	VARCHAR(10)
			,wRemark	NVARCHAR(1000)
			,wStatus	CHAR(1)
			,wCashTransferStatus	VARCHAR(5)
			,wTransferGUID	VARCHAR(30)
			,wCrtBy	bigint
			,wCrtDt	DATETIME2(7)
			,wUpdBy	bigint
			,wUpdDt	DATETIME2(7)

        );
        
        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF @pActionType = 'I'
                BEGIN
                -- Set RowID by Sequence
                    UPDATE  #sDataSet_SetCashTransferRefund
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetCashTransferRefund;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spq.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
                    
                            UPDATE  #sDataSet_SetCashTransferRefund
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
                
                    INSERT  INTO dbo.[eCashTransferRefund]
                            ( RowID
								,wRefNo
								,wRefRID
								,wInAgentCodeIn
								,wOutAgentCodeIn
								,wCurrCode
								,wAmount
								,wType
								,wRemark
								,wStatus
								,wCashTransferStatus
								,wTransferGUID
								,wCrtBy
								,wCrtDt
								,wUpdBy
								,wUpdDt
                            )
                            SELECT
                                   RowID
									,wRefNo
									,wRefRID
									,wInAgentCodeIn
									,wOutAgentCodeIn
									,wCurrCode
									,wAmount
									,wType
									,wRemark
									,wStatus
									,wCashTransferStatus
									,wTransferGUID
									,wCrtBy
									,dbo.fnUTC8Now() AS wCrtDt
									,wUpdBy
									,dbo.fnUTC8Now() AS wUpdDt
                            FROM    #sDataSet_SetCashTransferRefund s;
                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  d
                        SET     							
						wRefNo					= tmp.wRefNo				
						,wRefRID				= tmp.wRefRID				
						,wInAgentCodeIn			= tmp.wInAgentCodeIn		
						,wOutAgentCodeIn		= tmp.wOutAgentCodeIn		
						,wCurrCode				= tmp.wCurrCode			
						,wAmount				= tmp.wAmount				
						,wType					= tmp.wType				
						,wRemark				= tmp.wRemark				
						,wStatus				= tmp.wStatus				
						,wCashTransferStatus	= tmp.wCashTransferStatus	
						,wTransferGUID			= tmp.wTransferGUID		
						,wCrtBy					= tmp.wCrtBy				
						,wCrtDt					= tmp.wCrtDt				
						,wUpdBy					= tmp.wUpdBy				
						,wUpdDt					= dbo.fnUTC8Now() 				
                        FROM    dbo.eCashTransferRefund AS d
                                INNER JOIN #sDataSet_SetCashTransferRefund tmp ON d.RowID = tmp.RowID
                        WHERE   d.RowID = tmp.RowID;
                    END;
                

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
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
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
            
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
            
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate != 0
                        ROLLBACK;
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo,
                        @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                        @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;

        END CATCH;
    
        EXEC sp_xml_removedocument @sDocHandle;

        IF OBJECT_ID('tempdb..#sDataSet_SetCashTransferRefund') IS NOT NULL
            DROP TABLE #sDataSet_SetCashTransferRefund;		
    END;
GO
