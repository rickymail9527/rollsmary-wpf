SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****130- eIOUPenalty ****/
CREATE PROCEDURE [spa].[SetSettleTranAdminMode]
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

		/*
			版面：出糧管理、綜合出糧管理 Admin mode
		*/
		
		--dbml
     --   DECLARE @RtnResult AS TABLE
     --       (
     --         wYearMth VARCHAR(6) ,
     --         wAgentCodeIn VARCHAR(14) ,
     --         wUpdBy BIGINT ,
     --         wAuthBy BIGINT,
			  --wInputShift varchar(1),
			  --wCompNo INT
     --       );
     --   SELECT  *
     --   FROM    @RtnResult;
     --   RETURN;

        DECLARE @sThisTableName VARCHAR(50) = 'eSettleTran' , -- For RowID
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
	    
	    --  eIOUPenalty
        SELECT  *
        INTO    #sDataSet_SetSettleTranAdminMode
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
	    	wYearMth VARCHAR(6) ,  wAgentCodeIn VARCHAR(14),wUpdBy BIGINT ,wAuthBy BIGINT,wInputShift VARCHAR(1),wCompNo INT
	    );

    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
        BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
            IF @pActionType = 'U'
                BEGIN
					DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now() ;
				-- Set RowID by Sequence
                    UPDATE  est
                    SET     est.wStatus = 'C' ,
                            est.wUpdBy = tmp.wUpdBy,
							est.wPaidBy = tmp.wUpdBy,
                            est.wUpdDt = @sNow,
							est.wPaidDt = @sNow,
							est.wPaidShift = tmp.wInputShift,
							est.wPaidCompNo = tmp.wCompNo,
                            est.wAuthBy = tmp.wAuthBy
                    FROM    dbo.eSettleTran est
                            LEFT JOIN #sDataSet_SetSettleTranAdminMode AS tmp ON tmp.wYearMth = est.wYearMth
                                                              AND tmp.wAgentCodeIn = est.wAgentCodeIn
                    WHERE   est.wYearMth = tmp.wYearMth
                            AND est.wAgentCodeIn = tmp.wAgentCodeIn
                            AND est.wStatus = 'O';
                    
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
GO
