SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProgramCentreTerminate]
/*
	Description:
	************
	版面 : 單場單次 - 客人編輯 --終止

	Remarks: 
	********

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pProgramCentreRID	BIGINT,
	@pRecStatus			CHAR(1),
	@pUpdBy				BIGINT,
	@pUpdDT				DATETIME2(7),
    @pMainCompNo		INT,
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN

	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount	INT = 0,
	@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
	@sJson				NVARCHAR(MAX),
	@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken		VARCHAR(64);


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sSetProgramCentre(
		RowID BIGINT, 
		CompNo INT, 
		CageCodeIn VARCHAR(14), 
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14), 
		ProgramGroupRID BIGINT,
		ProgramRID BIGINT,
		RefNo VARCHAR(30),
		CustType VARCHAR(10),
		CustomerRID BIGINT,
		CustName NVARCHAR(50),
		NickName NVARCHAR(50),
		IDType VARCHAR(10),
		IDNo VARCHAR(30),
		CustRemark NVARCHAR(500),
		RecStatus  CHAR(1),
		CurrCode VARCHAR(3),
		CapitalAmt NUMERIC(18,4),
		StartDate DATE,
		EndDate DATE,
		ExpFreeAmt  NUMERIC(18,4),
		Remark NVARCHAR(1000),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		RecordState VARCHAR(1)
	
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


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
		INSERT INTO  #sSetProgramCentre ( RowID ,
		                                 CompNo ,
		                                 CageCodeIn ,
		                                 CrtTimestamp ,
		                                 AgentCodeIn ,
		                                 ProgramGroupRID ,
		                                 ProgramRID ,
		                                 RefNo ,
		                                 CustType ,
		                                 CustomerRID ,
		                                 CustName ,
		                                 NickName ,
		                                 IDType ,
		                                 IDNo ,
		                                 CustRemark ,
		                                 RecStatus ,
		                                 CurrCode ,
		                                 CapitalAmt ,
		                                 StartDate ,
		                                 EndDate ,
		                                 ExpFreeAmt ,
		                                 Remark ,
										 UpdBy,
										 UpdDT,
		                                 RecordState )
		SELECT RowID ,
               CompNo ,
               CageCodeIn ,
               CrtTimestamp ,
               AgentCodeIn ,
               ProgramGroupRID ,
               ProgramRID ,
               RefNo ,
               CustType ,
               CustomerRID ,
               CustName ,
               NickName ,
               IDType ,
               IDNo ,
               CustRemark ,
               @pRecStatus ,
               CurrCode ,
               CapitalAmt ,
               StartDate ,
               EndDate ,
               ExpFreeAmt ,
               Remark,
               @pUpdBy ,
               @sUpdDt,
			   'U' 
			   FROM dbo.ProgramCentre WHERE RowID = @pProgramCentreRID
		
		SELECT @sJson =
		( SELECT    RowID,
					CompNo,
					CageCodeIn,
					CrtTimestamp,
					AgentCodeIn,
					ProgramGroupRID,
					ProgramRID,
					RefNo,
					CustType,
					CustomerRID,
					CustName,
					NickName,
					IDType,
					IDNo,
					CustRemark,
					RecStatus,
					CurrCode,
					CapitalAmt,
					StartDate,
					EndDate,
					ExpFreeAmt,
					Remark,
					UpdBy,
					UpdDT,
					RecordState 
				  FROM #sSetProgramCentre 
				  FOR JSON PATH, INCLUDE_NULL_VALUES)


		EXEC spa.SetProgramCentre @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                    @pJson = @sJson ,                 -- nvarchar(max)
				                    @pMainCompNo = @pMainCompNo ,             -- int
				                    @pIsReturnRID = 'N' ,           -- char(1)
				                    @pErrCode = @pErrCode OUTPUT , -- int
				                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

		-- OP# 42692 
		-- call [spa].[SetProcessTerminateRollingApplication]
		-- 當Program客人記錄狀態轉為「取消」」，自動將賬房Token狀態轉為「中止」
		SELECT @sJson =
		(
			SELECT
			rad.RowID AS RollingApplicationDtlRID,
			@pUpdBy AS UpdBy,
			@sUpdDt AS UpdDt
			FROM dbo.RollingApplication AS ra
			INNER JOIN dbo.RollingApplicationDtl AS rad ON  rad.RefRID = ra.RowID	AND rad.MainType='ONETOONE_CH_PROGRAM'
			INNER JOIN dbo.AgentApplication AS aa ON ra.RowID = aa.AppRID AND aa.RecType = 'ROLLING_APP'
			WHERE ra.ProgramCentreRID = @pProgramCentreRID 
			FOR JSON PATH
		)


		EXEC spa.SetProcessTerminateRollingApplication @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                                               @pJson = @sJson,                 -- nvarchar(max)
		                                               @pMainCompNo = @pMainCompNo,             -- int
		                                               @pIsReturnRID = 'N',           -- char(1)
		                                               @pErrCode = @pErrCode OUTPUT, -- int
		                                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
        BEGIN
            RAISERROR(@pErrMsg, 16, 1);
        END;



		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID FROM #sSetProgramCentre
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
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH



	IF OBJECT_ID('tempdb..#sSetProgramCentre') IS NOT NULL
		DROP TABLE #sSetProgramCentre
	
END
GO
