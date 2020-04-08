SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentAuthAccess]
    (
	/*
	 版面: 版面：戶口-->戶口列表-->新增授權人-->Save 

	 DECLARE @xml XML,  @xmlDtl XML,@pErrMsg nvarchar(200);
	 SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wAgentCodeIn="1000010180" wAuTypeCode="AU_COMM" wValue="Y" wUpdBy = "1" wUpdDt="2017-8-28 11:00"/></DataSet>')
     exec [spa].[SetAgentAuthAccess] @xml, 10,0,'', '', @pErrMsg output
	 select @pErrMsg;

	*/
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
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

    DECLARE @sThisTableName VARCHAR(50) = 'mAgentAuthAccess' ,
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
    INTO    #sDataSet_SetAgentAuthAccess
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT, wAgentCodeIn VARCHAR(14), wAuTypeCode VARCHAR(25), wValue CHAR(1), wUpdBy BIGINT, wUpdDt DATETIME2
	);        

    BEGIN TRY	                
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
        		
		--wValue為Y的才insert到mAgentAuthAccess，否則不Insert
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetAgentAuthAccess ds
					LEFT JOIN dbo.mAgentAuthAccess maaaa ON maaaa.wAgentCodeIn = ds.wAgentCodeIn AND maaaa.wAuTypeCode = ds.wAuTypeCode
					WHERE   maaaa.RowID IS NULL AND ds.wValue = 'Y')
            BEGIN
				INSERT INTO dbo.mAgentAuthAccess (wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
				SELECT ds.wAgentCodeIn, ds.wAuTypeCode, ds.wValue, ds.wUpdBy, ds.wUpdDt
				FROM #sDataSet_SetAgentAuthAccess ds
				LEFT JOIN dbo.mAgentAuthAccess maaaa ON maaaa.wAgentCodeIn = ds.wAgentCodeIn AND maaaa.wAuTypeCode = ds.wAuTypeCode
				WHERE   maaaa.RowID IS NULL AND ds.wValue = 'Y'
            END;
			
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetAgentAuthAccess ds
					INNER JOIN dbo.mAgentAuthAccess maaaa ON maaaa.wAgentCodeIn = ds.wAgentCodeIn AND maaaa.wAuTypeCode = ds.wAuTypeCode)
        BEGIN
            UPDATE maaaa
			SET maaaa.wValue = ds.wValue, maaaa.wUpdBy = ds.wUpdBy, maaaa.wUpdDt = ds.wUpdDt
			FROM #sDataSet_SetAgentAuthAccess ds
			INNER JOIN dbo.mAgentAuthAccess maaaa ON maaaa.wAgentCodeIn = ds.wAgentCodeIn AND maaaa.wAuTypeCode = ds.wAuTypeCode
        END;
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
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
