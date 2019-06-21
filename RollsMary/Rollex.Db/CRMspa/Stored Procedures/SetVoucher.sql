

	/****130- eIOUPenalty ****/
CREATE PROCEDURE [CRMspa].[SetVoucher]
    (
      @pXML XML ,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
    BEGIN
        SET NOCOUNT ON;

		--dbml
        --DECLARE @RtnResult AS TABLE
        --    (
        --      RowID BIGINT ,
        --      wCounterRID BIGINT ,
        --      wCorporateRID BIGINT ,
        --      wVoucherRefNo BIGINT ,
        --      wVoucherType NVARCHAR(50) ,
        --      wVoucherValue DECIMAL(18, 4) ,
        --      wVoucherCurrCode VARCHAR(3) ,
        --      wRemark NVARCHAR(300) ,
        --      wStatus CHAR(1) ,
        --      wUpdBy BIGINT ,
        --      wUpdDt DATETIME2(7)
        --    );
        --SELECT  *
        --FROM    @RtnResult;
        --RETURN;



        DECLARE @sThisTableName VARCHAR(50) = 'mCRMVoucher' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT;
			
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
                *
        INTO    #sDataSet_SetVoucher
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	RowID BIGINT ,
              wCounterRID BIGINT ,
              wCorporateRID BIGINT ,
              wVoucherRefNo BIGINT ,
              wVoucherType NVARCHAR(50) ,
              wVoucherValue DECIMAL(18, 4) ,
              wVoucherCurrCode VARCHAR(3),
			  wRemark NVARCHAR(300),
			  wStatus CHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7)
	    );

		

    
	     --better don't put everything within try, for example
	     --getting mSysTable value
	     --getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'I'
                BEGIN
				-- Set RowID by Sequence
                    UPDATE  #sDataSet_SetVoucher
                    SET     RowID = 0;
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sDataSet_SetVoucher;
                    WHILE @sRuningIndex <= @sRecCount
                        BEGIN
                            EXEC spa.GetRowID @pMainCompNo, @sThisTableName,
                                @sRowID OUTPUT;
					
                            UPDATE  #sDataSet_SetVoucher
                            SET     RowID = @sRowID
                            WHERE   wRowNum = @sRuningIndex;
                            SET @sRuningIndex = @sRuningIndex + 1;
                        END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eIOUPenalty
                    INSERT  INTO dbo.[mCRMVoucher]
                            ( [RowID] ,
                              [wCounterRID] ,
                              [wCorporateRID] ,
                              [wVoucherRefNo] ,
                              [wVoucherType] ,
                              [wVoucherValue] ,
                              [wVoucherCurrCode] ,
                              [wRemark] ,
                              [wStatus] ,
                              [wUpdBy] ,
                              [wUpdDt]
                            )
                            SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','N','') to get below string
                                    s.RowID ,
                                    s.wCounterRID ,
                                    s.wCorporateRID ,
                                    s.wVoucherRefNo ,
                                    s.wVoucherType ,
                                    s.wVoucherValue ,
                                    s.wVoucherCurrCode ,
                                    s.wRemark ,
                                    s.wStatus ,
                                    s.wUpdBy ,
                                    dbo.fnUTC8Now()
                            FROM    #sDataSet_SetVoucher s;


                END;
            ELSE
                IF @pActionType = 'U'
                    BEGIN
                        UPDATE  mcv
                        SET     -- Can use dbo.fnGetAllFieldNameInTable('eIOUPenalty','','N','N','Y','tmp') to get below string
                                mcv.wCounterRID = tmp.wCounterRID ,
                                mcv.wCorporateRID = tmp.wCorporateRID ,
                                mcv.wVoucherRefNo = tmp.wVoucherRefNo ,
                                mcv.wVoucherType = tmp.wVoucherType ,
                                mcv.wVoucherValue = tmp.wVoucherValue ,
                                mcv.wVoucherCurrCode = tmp.wVoucherCurrCode ,
                                mcv.wRemark = tmp.wRemark ,
                                mcv.wStatus = tmp.wStatus ,
                                mcv.wUpdBy = tmp.wUpdBy ,
                                mcv.wUpdDt = dbo.fnUTC8Now()
                        FROM    dbo.mCRMVoucher AS mcv
                                INNER JOIN #sDataSet_SetVoucher tmp ON mcv.RowID = tmp.RowID
                        WHERE   mcv.RowID = tmp.RowID;
                    END;
                ELSE
                    IF @pActionType = 'D'
                        BEGIN
                            DELETE  dbo.mCRMVoucher
                            WHERE   RowID IN (
                                    SELECT  RowID
                                    FROM    #sDataSet_SetVoucher );


                        END;


	
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

            SELECT  *
            FROM    #sDataSet_SetVoucher;
            RETURN;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
        EXEC sp_xml_removedocument @sDocHandle;

		
		
    END;