SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCashTransferRefund]
    (
      @pXML XML ,
      @pMainCompNo INT ,
	  @pReturnResultSet CHAR(1) = 'N' ,
	  @pNonceToken	VARCHAR(64), 
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
    )
AS 
    BEGIN
        SET NOCOUNT ON;
				                 
		
        DECLARE @sThisTableName VARCHAR(50) = 'eCashTransferRefund' , -- For RowID 
            @sBeginTranCount INT = 0 ,
			@sLoopStart INT = 1,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT,
			@sRefNo VARCHAR(30);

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
			,wTransferGUID	VARCHAR(30)
			,wCrtBy	bigint
			,wCrtDt	DATETIME2(7)
			,wUpdBy	bigint
			,wUpdDt	DATETIME2(7)
			,wCounterRid BIGINT
			,wCancelReason NVARCHAR(200)
			,RecordState VARCHAR(1)

        );
        
        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetCashTransferRefund))
				BEGIN

					IF (SELECT RecordState FROM #sDataSet_SetCashTransferRefund WHERE wRowNum = @sLoopStart) = 'I' 
					BEGIN
						-- Set RowID by Sequence
								
						SET @sRowID = 0;
						EXEC spq.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                    

						EXEC RollsMary.spa.GetAutoGenRefNo @pCompNo = 0,       -- int
						                                   @pLocationGrp = '', -- varchar(15)
						                                   @pType = 'CASH_REFUND',        -- varchar(20)
						                                   @rtn = @sRefNo OUTPUT  -- varchar(15)
						                                    
                        IF EXISTS (SELECT 1 FROM dbo.eCashTransferRefund ectr WHERE wRefNo = @sRefNo)
                            THROW 50001, N'退存卡轉賬單號已存在!', 1;

						UPDATE  #sDataSet_SetCashTransferRefund
						SET     RowID = @sRowID,
								wRefNo = @sRefNo
						WHERE   wRowNum = @sLoopStart;
						   		        
                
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
									,wTransferGUID
									,wCrtBy
									,wCrtDt
									,wUpdBy
									,wUpdDt
									,wCounterRid
									,wCancelReason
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
								,wTransferGUID
								,wCrtBy
								,dbo.fnUTC8Now() AS wCrtDt
								,wUpdBy
								,dbo.fnUTC8Now() AS wUpdDt
								,wCounterRid
								,wCancelReason
						FROM    #sDataSet_SetCashTransferRefund s
						WHERE 
							wRowNum = @sLoopStart
					END;
					ELSE IF (SELECT RecordState FROM #sDataSet_SetCashTransferRefund where wRowNum = @sLoopStart) = 'U' 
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
							,wTransferGUID			= tmp.wTransferGUID		
							,wCrtBy					= tmp.wCrtBy				
							,wCrtDt					= tmp.wCrtDt				
							,wUpdBy					= tmp.wUpdBy				
							,wUpdDt					= dbo.fnUTC8Now() 
							,wCounterRid			= tmp.wCounterRid
							,wCancelReason			= tmp.wCancelReason	
							FROM    dbo.eCashTransferRefund AS d
									INNER JOIN #sDataSet_SetCashTransferRefund tmp ON d.RowID = tmp.RowID
							WHERE   d.RowID = tmp.RowID
							AND tmp.wRowNum = @sLoopStart
					END;

					Set @sLoopStart = @sLoopStart + 1
				END

				;WITH cteRefundRefRID AS (
					SELECT wRefRID FROM #sDataSet_SetCashTransferRefund ds
					GROUP BY wRefRID
				), cteRefundAmt AS (
					select ectr.wRefRID, SUM(ectr.wAmount) AS wAmount FROM dbo.eCashTransferRefund ectr
					INNER JOIN cteRefundRefRID ds
					ON ds.wRefRID = ectr.wRefRID					
					WHERE ectr.wStatus IN ('P','C','A')
					GROUP BY ectr.wRefRID
				), cteTranAmt AS (
					SELECT ra.* FROM cteRefundAmt ra
					INNER JOIN dbo.eCashTransfer ct
					ON ra.wRefRID = ct.RowID
					WHERE ra.wAmount > ct.wInAmount
				)

				SELECT * 
				INTO #sCashTransferChecking
				FROM cteTranAmt
				
				IF (SELECT COUNT(*) FROM #sCashTransferChecking) > 0
				BEGIN
					SET @pErrMsg = N'申請總金額已大於存卡轉帳單金額, 請確認申請的金額再提交'
					SET @pErrCode = 50002
				    RAISERROR (@pErrMsg, 16, 1);
				END
                

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                BEGIN
                    SELECT  RowID
                    FROM    #sDataSet_SetCashTransferRefund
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
