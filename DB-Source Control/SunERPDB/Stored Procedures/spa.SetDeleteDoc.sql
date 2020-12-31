SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetDeleteDoc]
/*
	Description:
	************
	call API 版面如下 : 
	現金借貸 -- @pRedisKeyString = RefNo of CashLoanControl
			
	Remarks: 
	********
	

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pRefTable			VARCHAR(50),
	@pRedisKeyString	VARCHAR(50), -- for go to kill redis, type is string
	@pRedisKeyRID		BIGINT, -- for go to kill redis, type is bigint
	@pMainCompNo		INT,
	@pIsReturnRID		CHAR(1),
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	
		
	--DECLARE
	--@pBaseJson			NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
	--@pJson				NVARCHAR(MAX) = N'[{"Guid":"20200601144139692_1000_PIT"}]',
	--@pRefTable			VARCHAR(50)=N'CashLoanControl',
	--@pRedisKeyString	VARCHAR(50)= 'A146156',
	--@pRedisKeyRID		BIGINT= 0,
	--@pMainCompNo		INT = 10,
	--@pIsReturnRID		CHAR(1) = 'Y',
 --   @pErrCode			INT = 0 ,
 --   @pErrMsg			NVARCHAR(200) 

	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT
		)
		select * from @sResult return
		
	*/

	
	DECLARE
	@sBeginTranCount			INT = 0,
	@sTestMode					INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	@sNonceToken				VARCHAR(64)

	

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);


	DECLARE @vDataSet_DeleteDocument TABLE (
		wGuid				VARCHAR(30)
	);



	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END


	INSERT INTO @vDataSet_DeleteDocument
	(
	    wGuid
	)
	SELECT
    Guid
	FROM OPENJSON(@pJson) WITH (
		Guid				VARCHAR(30)			'$.Guid'
	)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		
		-- 1.1 data validation 
		IF (SELECT COUNT(1) FROM @vDataSet_DeleteDocument AS vdsdd
			INNER JOIN RollsMary_Doc.dbo.eDocument AS ed
			ON vdsdd.wGuid = ed.wGuid
			WHERE ed.wStatus != 'A') > 0 BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR(@pErrMsg, 11, 1);
		END


		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- 1.3  handle Documents , call RollsMary_Doc.spa.SetDocument (INSERT)

		IF (
			SELECT COUNT(1)
			FROM @vDataSet_DeleteDocument AS vdsdd
		) > 0 
		BEGIN
			

			UPDATE ed 
			SET wStatus = 
			IIF(ed.wCategory = 'AgentMD', 'T', 'D')
			FROM RollsMary_Doc.dbo.eDocument ed
			INNER JOIN @vDataSet_DeleteDocument AS vdsdd
			ON ed.wGuid = vdsdd.wGuid
			where ed.wRefTable = @pRefTable
			AND ed.wStatus = 'A'

		END
		



	 -- Return RowID affected
	 IF @pIsReturnRID = 'Y' BEGIN
		 SELECT ed.RowID
		 FROM RollsMary_Doc.dbo.eDocument ed
		 INNER JOIN @vDataSet_DeleteDocument AS vdsdd
		 ON ed.wGuid = vdsdd.wGuid
		 where ed.wRefTable = @pRefTable
		 AND ed.wStatus = 'D'
	 END
	 
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
            COMMIT;	
        END
	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	
END
GO
