SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[OPAPI_SetOperateTableHis]
    (
	/*
	 版面: 營運單記錄版面 ->  报数 Set
	DECLARE @xml XML,  @xmlDtl XML,@pErrMsg nvarchar(200);
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="10000001" wOperateTranRID="230306" wCurDateTime="2018-06-04 15:03:00.0000000" wTableName="T20003 T3009" wTableLimit="1-300(限紅350)" wStatus="A" wTableAmt="300(洗)" wWinLoss="200" wRolling="500"
								wUpdBy = "1"  wUpdDt="2017-8-28 11:00" RecordState="U"/></DataSet>')
     exec [apiSet].[OPAPI_SetOperateTableHis] @xml, 10,0,'','Y', '', @pErrMsg output
	 select @pErrMsg;

	*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'eOperateTableHis' ,
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
                *
        INTO    #sDataSet_SetOperateTableHis
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
         RowID BIGINT, wOperateTranRID BIGINT, wCurDateTime DATETIME2, wTableName NVARCHAR(100), wTableLimit NVARCHAR(100), wTableAmt NVARCHAR(100), wWinLoss DECIMAL, wRolling DECIMAL	,wStatus CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2, RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOperateTableHis
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetOperateTableHis
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetOperateTableHis

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetOperateTableHis
									 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
							BEGIN
								INSERT  INTO [dbo].[eOperateTableHis]
								( wOperateTranRID, wCurDateTime, wTableName, wTableLimit, wTableAmt, wWinLoss, wRolling, wStatus, wUpdBy, wUpdDt)
								SELECT  wOperateTranRID, wCurDateTime, wTableName, wTableLimit, wTableAmt, wWinLoss, wRolling,wStatus, wUpdBy, wUpdDt FROM #sDataSet_SetOperateTableHis
								WHERE   RecordState = 'I' AND wRowNum = @sCurrIndex;

								SELECT @sRowID = @@IDENTITY;
								UPDATE  #sDataSet_SetOperateTableHis
									SET RowID = @sRowID WHERE wRowNum = @sCurrIndex

							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	


                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetOperateTableHis
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE oth_t SET wOperateTranRID = tmp.wOperateTranRID, wCurDateTime = tmp.wCurDateTime, wTableName = tmp.wTableName, wTableLimit = tmp.wTableLimit, wTableAmt = tmp.wTableAmt, wWinLoss = tmp.wWinLoss, wRolling = tmp.wRolling, 
									wStatus = tmp.wStatus, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow 
					FROM [dbo].[eOperateTableHis] oth_t INNER JOIN #sDataSet_SetOperateTableHis tmp ON oth_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetOperateTableHis
						WHERE RecordState = 'D' )
                BEGIN			
	        		UPDATE  [dbo].[eOperateTableHis] SET wStatus = 'T' WHERE RowID IN (SELECT RowID FROM  #sDataSet_SetOperateTableHis);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	             
	        END
	
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_SetOperateTableHis
	
	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	        IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        	SET @pErrCode = 999;
	        END
	        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END
	        
	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH
	
	    EXEC sp_xml_removedocument @sDocHandle
	END

GO
