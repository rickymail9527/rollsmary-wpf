SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

								
CREATE PROCEDURE [spa].[SetProcessTerminateRollingApplication]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT=10,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN	
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(50) = '',
			@sThisTableName		VARCHAR(50) = 'RollingApplication', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64),
			@sJson				 NVARCHAR(MAX),
			@sYearMth VARCHAR(6)


		

	CREATE TABLE #tmpDataSet_SetRollingApplicationDtl(
			RowNum INT,				
			RollingApplicationDtlRID	bigint,
			UpdBy	bigint,		
			UpdDt	datetime2(7)
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)
	)

	INSERT INTO #baseInputDatatable(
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

	
	CREATE TABLE #sRollingApplicationDtl (
		RowID BIGINT
	)


	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END

		INSERT INTO #tmpDataSet_SetRollingApplicationDtl
		(
		    RowNum,
		    RollingApplicationDtlRID,
		    UpdBy,
		    UpdDt
		)	 		
        SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY    RollingApplicationDtlRID ),  
			   RollingApplicationDtlRID,
			   UpdBy,
			   UpdDt
        FROM OPENJSON(@pJson) WITH (	
			RollingApplicationDtlRID	bigint  '$.RollingApplicationDtlRID',
			UpdBy	bigint  '$.UpdBy',	
			UpdDt	datetime2(7)   '$.UpdDt'
		)

	
	

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;


		-- checking OP# 45317 
		-- 當狀態為「已使用」時，不可再修改成「中止」。
		IF (SELECT
			COUNT(1)
			FROM #tmpDataSet_SetRollingApplicationDtl dssrad
			INNER JOIN dbo.RollingApplicationDtl rad	
				ON rad.RowID=dssrad.RollingApplicationDtlRID
			INNER JOIN dbo.RollingApplication AS ra 
				ON ra.RowID = rad.RefRID
			WHERE
			ra.TokenStatus = 'C'
		) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'當Token狀態為「已使用」時，不可中止記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END


	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #tmpDataSet_SetRollingApplicationDtl))
			BEGIN


			

						  
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
						rad.RowID,
						rad.RefRID,
						rad.MainType,
						rad.RecStatus,
						rad.CrtTimestamp,
						rad.CreatedBy,
                        ISNULL(dssrad.UpdBy,0) AS  UpdBy,
                        ISNULL( dssrad.UpdDt,@sUpdDt) AS  UpdDt,
						'D' AS RecordState
				FROM #tmpDataSet_SetRollingApplicationDtl dssrad
				INNER JOIN sunerp.dbo.RollingApplicationDtl rad	ON rad.RowID=dssrad.RollingApplicationDtlRID
				WHERE RowNum=@sLoopStart
				 FOR JSON PATH, INCLUDE_NULL_VALUES);
				 
				 --INSERT INTO #sRollingApplicationDtl ( RowID )		
				 --EXEC spa.SetRollingApplicationDtl  @pBaseJson =@pBaseJson,             -- nvarchar(max)
				 --                            @pJson =@sJson,                 -- nvarchar(max)
				 --                            @pMainCompNo = @pMainCompNo,             -- int
				 --                            @pIsReturnRID = 'N',           -- char(1)
				 --                            @pErrCode = @pErrCode OUTPUT, -- int
				 --                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
						  
				UPDATE aga SET 
					aga.UpdDt = @sUpdDt,
					aga.RecStatus = IIF(ra.TokenStatus = 'P','T',aga.RecStatus)
				FROM #tmpDataSet_SetRollingApplicationDtl dssrad
				INNER JOIN sunerp.dbo.RollingApplicationDtl rad	ON rad.RowID=dssrad.RollingApplicationDtlRID
				INNER JOIN dbo.RollingApplication AS ra ON ra.RowID = rad.RefRID
				INNER JOIN dbo.AgentApplication AS aga ON aga.AppRID = ra.RowID AND aga.RecType = 'ROLLING_APP'

				UPDATE ra SET 
					ra.TokenStatus = 'T',
					ra.TokenUpdBy = dssrad.UpdBy,
					ra.TokenUpdDt = @sUpdDt
				FROM #tmpDataSet_SetRollingApplicationDtl dssrad
				INNER JOIN sunerp.dbo.RollingApplicationDtl rad	ON rad.RowID=dssrad.RollingApplicationDtlRID
				INNER JOIN dbo.RollingApplication AS ra ON ra.RowID = rad.RefRID
				

				Set @sLoopStart = @sLoopStart + 1
				
			
			END

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;


			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sRollingApplicationDtl		
		END
		

   
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;


	IF OBJECT_ID('tempdb..#tmpDataSet_SetRollingApplicationDtl') IS NOT NULL
			DROP TABLE #tmpDataSet_SetRollingApplicationDtl;

	IF OBJECT_ID('tempdb..#sRollingApplication') IS NOT NULL
        DROP TABLE #sRollingApplication;

		
END
GO
