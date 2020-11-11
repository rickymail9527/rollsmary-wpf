SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentAuthAccess]
(
/*

	Finance App
	戶口新增授權人

	/*
		EXEC [apiSet].[Finance_SetAgentAuthAccess] N'{
			"RowID":"0",
			"wAgentCodeIn":"1000010180",
			"wAuTypeCode":"AU_COMM",
			"wValue":"Y",
			"wUpdBy": "1",
			"wUpdDt":"2017-8-28 11:00"
		}', 10,0,'', '', '22'

	*/
*/
	@pJson				NVARCHAR(MAX),
	@pMainCompNo		INT ,
	@pTestMode			INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken		VARCHAR(64) ,
	@pErrCode			INT = 0 OUTPUT ,
	@pErrMsg			NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sXMLStr				XML;

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
	*
	INTO  #sDataSet_AgentAuthAccess
	FROM OPENJSON(@pJson) 
	WITH (
		RowID			BIGINT, 
		wAgentCodeIn	VARCHAR(14), 
		wAuTypeCode		VARCHAR(25), 
		wValue			CHAR(1), 
		wUpdBy			BIGINT, 
		wUpdDt			DATETIME2
	);        

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; 
	--RETURN
	---------end result set--------

	BEGIN TRY
		BEGIN

			SET @sXMLStr = (SELECT (SELECT * FROM #sDataSet_AgentAuthAccess FOR XML RAW('Record'), TYPE) FOR XML PATH('DataSet'));

			EXEC Rollsmary.spa.SetAgentAuthAccess @pXML = @sXMLStr,                 -- xml
			                                      @pMainCompNo = @pMainCompNo,             -- int
			                                      @pTestMode = @pTestMode,               -- int
			                                      @pNonceToken = @pNonceToken,            -- varchar(64)
			                                      @pErrCode = @pErrCode OUTPUT, -- int
			                                      @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		
	
		END 

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	 IF object_id('tempdb..#sDataSet_AgentAuthAccess') IS NOT NULL
		DROP TABLE #sDataSet_AgentAuthAccess

END

--SELECT 'UEApps_SetAgentAuthAccess', @pErrMsg



GO
