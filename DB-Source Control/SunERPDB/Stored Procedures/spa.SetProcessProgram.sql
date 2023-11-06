SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessProgram]
/*
*/
(
    @pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pDtlJson       NVARCHAR(MAX),
	@pCompJson      NVARCHAR(MAX),
	@pCommJson      NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'Program', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sProgramRID            BIGINT = 0,
		@sMaxRefNo              VARCHAR(14),
		@sJson				    NVARCHAR(MAX),
		@sDtlJson				    NVARCHAR(MAX),
		@sCompJson				    NVARCHAR(MAX),
		@sCommJson				    NVARCHAR(MAX),
		@sGroupJson				    NVARCHAR(MAX),
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	    @sNonceToken VARCHAR(64); -- added on 28/08/2019

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetProgramGroup  TABLE
    (
        RowID               BIGINT,   
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		GroupName           NVARCHAR(200),
		StartDate           DATE,
		EndDate             DATE,
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
    );


    DECLARE @vDataSet_SetProgram  TABLE
    (
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramGroupRID     BIGINT,
		RefNo               VARCHAR(14),
		ProgramName         NVARCHAR(200),
		RecStatus           CHAR(1),
		CurrCode            VARCHAR(3),
		ShowType            VARCHAR(5),
		CapitalType         VARCHAR(10),
		CapitalAmt          NUMERIC(18,4),
		RollingMultipleSet  VARCHAR(50),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		RecordState         VARCHAR(1)
    );

			  
    DECLARE @vDataSet_SetProgramDtl  TABLE
    (
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		ProgramRID          BIGINT,
		ProgramDtlName      NVARCHAR(20),
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		RecordState         VARCHAR(1)
    );


	  DECLARE @vDataSet_SetProgramCompSet  TABLE
    (
        RowID               BIGINT,    
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		ProgramDtlRID       BIGINT,
		ProgramDtlName      NVARCHAR(20),
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
    );

			  
    DECLARE @vDataSet_SetProgramCommSet TABLE
    (
        RowID               BIGINT,    
		CrtTimestamp        DATETIME2(7),
		CommRate            NUMERIC(12,6),
		RewardsRate         NUMERIC(12,6),
		ProgramDtlRID       BIGINT,
	    ProgramDtlName      NVARCHAR(20),
		RangeStart          INT,
		RangeEnd            INT,
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7),
		RecordState         VARCHAR(1)
    );

	CREATE TABLE #sProgramRID (
		RowID BIGINT
	)

	CREATE TABLE #sProgramDtl (
		RowID BIGINT,
		ProgramDtlName      NVARCHAR(20)
	)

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

	IF @pJSON <>''
	BEGIN
		INSERT INTO @vDataSet_SetProgram
		(
			RowID,    
			CrtTimestamp,
			ProgramGroupRID,
			RefNo,
			ProgramName,
			RecStatus,
			CurrCode,
			ShowType,
			CapitalType,
			CapitalAmt,
			RollingMultipleSet,
			UpdBy,
			UpdDt,
			RecordState
		)   
		SELECT RowID,    
			   CrtTimestamp,
			   ProgramGroupRID,
			   RefNo,
			   ProgramName,
			   RecStatus,
			   CurrCode,
			   ShowType,
			   CapitalType,
			   CapitalAmt,
			   RollingMultipleSet,
			   UpdBy,
			   UpdDt,
			   RecordState
		FROM OPENJSON(@pJSON)
			WITH
			(
			RowID               BIGINT  '$.RowID',    
			CrtTimestamp        DATETIME2(7)  '$.CrtTimestamp',
			ProgramGroupRID     BIGINT  '$.ProgramGroupRID',
			RefNo               VARCHAR(14)  '$.RefNo',
			ProgramName         NVARCHAR(200)  '$.ProgramName',
			RecStatus           CHAR(1)  '$.RecStatus',
			CurrCode            VARCHAR(3)  '$.CurrCode',
			ShowType            VARCHAR(5)  '$.ShowType',
			CapitalType         VARCHAR(10)  '$.CapitalType',
			CapitalAmt          NUMERIC(18,4)  '$.CapitalAmt',
			RollingMultipleSet  VARCHAR(50)  '$.RollingMultipleSet',
			UpdBy               BIGINT  '$.UpdBy',
			UpdDt               DATETIME2(7)  '$.UpdDT',
			RecordState         VARCHAR(1)  '$.RecordState'
			);
	END;


	IF @pDtlJson <>'' BEGIN
		INSERT INTO @vDataSet_SetProgramDtl
		(
			RowID,    
			CrtTimestamp,
			ProgramRID,
			ProgramDtlName,
			RecStatus,
			UpdBy,
			UpdDt,
			RecordState
		)   
		SELECT  RowID,    
				CrtTimestamp,
				ProgramRID,
				ProgramDtlName,
				RecStatus,
				UpdBy,
				UpdDt,
				RecordState
		 FROM OPENJSON(@pDtlJson)
			WITH
			(
			RowID               BIGINT  '$.RowID',    
			CrtTimestamp        DATETIME2(7)  '$.CrtTimestamp',
			ProgramRID          BIGINT  '$.ProgramRID',
			ProgramDtlName      NVARCHAR(20)  '$.ProgramDtlName',
			RecStatus           CHAR(1)  '$.RecStatus',
			UpdBy               BIGINT  '$.UpdBy',
			UpdDt               DATETIME2(7)  '$.UpdDT',
			RecordState         VARCHAR(1)  '$.RecordState'
			);
	END;


	IF @pCompJson <> '' BEGIN

		 INSERT INTO @vDataSet_SetProgramCompSet 
		(
			RowID,    
			CompNo,
			CageCodeIn,
			CrtTimestamp,
			ProgramDtlRID,
			ProgramDtlName,
			UpdBy,
			UpdDT,
			RecordState
		)   
		SELECT  RowID,    
				CompNo,
				CageCodeIn,
				CrtTimestamp,
				ProgramDtlRID,
				ProgramDtlName,
				UpdBy,
				UpdDT,
				RecordState
		FROM OPENJSON(@pCompJson)
			WITH
			(
			RowID               BIGINT  '$.RowID',    
			CompNo              INT  '$.CompNo',
			CageCodeIn          VARCHAR(14)  '$.CageCodeIn',
			CrtTimestamp        DATETIME2(7)  '$.CrtTimestamp',
			ProgramDtlRID       BIGINT  '$.ProgramDtlRID',
			ProgramDtlName      NVARCHAR(20)  '$.ProgramDtlName',
			UpdBy               BIGINT  '$.UpdBy',
			UpdDT               DATETIME2(7)  '$.UpdDT',
			RecordState         VARCHAR(1) '$.RecordState'
			);
		END;

		IF @pCommJson <> '' BEGIN

			INSERT INTO @vDataSet_SetProgramCommSet 
		(
			RowID,    
			CrtTimestamp,
			CommRate,
			RewardsRate,
			ProgramDtlRID,
			ProgramDtlName,
			RangeStart,
			RangeEnd,
			UpdBy,
			UpdDT,
			RecordState
		)   
		SELECT  
				RowID,    
				CrtTimestamp,
				CommRate,
				RewardsRate,
				ProgramDtlRID,
				ProgramDtlName,
				RangeStart,
				RangeEnd,
				UpdBy,
				UpdDT,
				RecordState
		FROM OPENJSON(@pCommJson)
			WITH
			(
			RowID               BIGINT  '$.RowID',    
			CrtTimestamp        DATETIME2(7)  '$.CrtTimestamp',
			CommRate            NUMERIC(12,6)  '$.CommRate',
			RewardsRate         NUMERIC(12,6)  '$.RewardsRate',
			ProgramDtlRID       BIGINT  '$.ProgramDtlRID',
			ProgramDtlName      NVARCHAR(20)  '$.ProgramDtlName',
			RangeStart          INT  '$.RangeStart',
			RangeEnd            INT  '$.RangeEnd',
			UpdBy               BIGINT  '$.UpdBy',
			UpdDT               DATETIME2(7)  '$.UpdDT',
			RecordState         VARCHAR(1)  '$.RecordState'
			);
		END;

	-- 
	


	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM @vDataSet_SetProgram p)
		BEGIN
		    
		    IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgram dssp
				      inner JOIN dbo.Program p ON dssp.RowID = p.RowID 
					  INNER JOIN dbo.ProgramCentre pc ON dssp.RowID = pc.ProgramRID AND pc.RecStatus  = 'P'
					  WHERE dssp.RecStatus = 'R'
					  )
			BEGIN
			SET @pErrCode=1004;
		    SET @pErrMsg=N'Not All Program Agent are ready to be finished';
		    RETURN;
		    END

		    IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgram dssp 
		    INNER JOIN dbo.ProgramGroup pg ON dssp.ProgramGroupRID = pg.RowID AND pg.RecStatus = 'P'
			WHERE dssp.RecStatus = 'A'
			)
			BEGIN
			SET @pErrCode=1005;
		    SET @pErrMsg=N'The Program Group is not set to be ready';
		    RETURN;
		    END

		     IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgram dssp
				      inner JOIN dbo.Program p ON dssp.RowID = p.RowID 
					  INNER JOIN dbo.ProgramCentre pc ON dssp.RowID = pc.ProgramRID AND pc.RecStatus IN ('P','A','R')
					  WHERE dssp.RecStatus = 'S'
					  )
			BEGIN
			SET @pErrCode=1006;
		    SET @pErrMsg=N'Not All Program Agent are settled';
		    RETURN;
		    END

			IF EXISTS(SELECT 1 FROM  @vDataSet_SetProgram dssp
				      inner JOIN dbo.Program p ON dssp.RowID = p.RowID 
					  INNER JOIN dbo.ProgramCentre pc ON dssp.RowID = pc.ProgramRID AND pc.RecStatus IN ('P','A','R','S')
					  WHERE dssp.RecordState = 'D'
					  )
			BEGIN
			SET @pErrCode=1007;
		    SET @pErrMsg=N'Not All Program Agent are terminated';
		    RETURN;
		    END


			IF (SELECT COUNT(1) FROM @vDataSet_SetProgram dssp WHERE dssp.CapitalAmt <= 0) > 0
			BEGIN
				SET @pErrCode=1008;
				SET @pErrMsg=N'要求本金不能少於或等於 0';
				RAISERROR(@pErrMsg, 11, 1);
				

			END


			SELECT TOP 1 
				@sProgramRID = ISNULL(p.RowID, 0)
			FROM @vDataSet_SetProgram p

			IF @sProgramRID=0
		    BEGIN
			   IF EXISTS(SELECT 1 FROM dbo.Program p)
			   BEGIN
			      SELECT @sMaxRefNo = (SELECT RefNo FROM dbo.Program WHERE CrtTimestamp = (SELECT  MAX(CrtTimestamp) FROM dbo.Program))
				  set    @sMaxRefNo = RIGHT(@sMaxRefNo,LEN(@sMaxRefNo)-1) + 1
			      UPDATE @vDataSet_SetProgram SET RefNo = ('P'+ RIGHT('000000' + cast( @sMaxRefNo as varchar(6)), 6))
			   END
			   ELSE 
			   BEGIN
			      UPDATE @vDataSet_SetProgram SET RefNo = 'P000001'
			   END

			END
		    
			SET @sJson = ''
		 SELECT @sJson =
		( SELECT  RowID,    
			      CrtTimestamp,
				  ProgramGroupRID,
			      RefNo,
				  ProgramName,
				  RecStatus,
			      CurrCode,
				  ShowType,
			      CapitalType,
			      CapitalAmt,
				  RollingMultipleSet,
				  UpdBy,
				  UpdDt,
				  RecordState
				  FROM @vDataSet_SetProgram 
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sProgramRID ( RowID )
				EXEC spa.SetProgram @pJSON = @sJson,                 -- nvarchar(max)
									@pMainCompNo = @pMainCompNo,             -- int
									@pTestMode = @sTestMode,               -- int
									@pNonceToken = @sNonceToken,            -- varchar(64)
									@pIsReturnRID = 'Y',           -- char(1)
									@pErrCode = @pErrCode OUTPUT, -- int
									@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
						
				SELECT @sProgramRID = RowID FROM #sProgramRID

				IF EXISTS(SELECT 1 FROM @vDataSet_SetProgram dssp WHERE dssp.RecStatus = 'A')
				BEGIN
				    INSERT INTO @vDataSet_SetProgramGroup
				    (
				        RowID,
				        CompNo,
				        CageCodeIn,
				        CrtTimestamp,
				        GroupName,
				        StartDate,
				        EndDate,
				        RecStatus,
				        UpdBy,
				        UpdDT,
				        RecordState
				    )
				    SELECT 
					    pg.RowID,
						pg.CompNo,
						pg.CageCodeIn,
						pg.CrtTimestamp,
						pg.GroupName,
						pg.StartDate,
						pg.EndDate,
						'A' AS RecStatus,
						dssp.UpdBy,
						dssp.UpdDt,
						'U' AS RecordState
					FROM dbo.ProgramGroup pg
					INNER JOIN @vDataSet_SetProgram dssp ON pg.RowID = dssp.ProgramGroupRID 

						SET @sGroupJson = ''
					 SELECT @sGroupJson =
					( SELECT  RowID,
				              CompNo,
				              CageCodeIn,
				              CrtTimestamp,
				              GroupName,
				              StartDate,
				              EndDate,
				              RecStatus,
				              UpdBy,
				              UpdDT,
				              RecordState
							  FROM @vDataSet_SetProgramGroup
							  FOR JSON PATH, INCLUDE_NULL_VALUES)
						
							EXEC spa.SetProgramGroup @pJSON = @sGroupJson,                 -- nvarchar(max)
												@pMainCompNo = @pMainCompNo,             -- int
												@pTestMode = @sTestMode,               -- int
												@pNonceToken = @sNonceToken,            -- varchar(64)
												@pIsReturnRID = 'N',           -- char(1)
												@pErrCode = @pErrCode OUTPUT, -- int
												@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							IF @pErrCode > 0
							BEGIN
								RAISERROR(@pErrMsg, 16, 1);
							END;	
				END
		END

		IF EXISTS(SELECT 1 FROM @vDataSet_SetProgramDtl pd)
		BEGIN
		     UPDATE @vDataSet_SetProgramDtl SET ProgramRID = @sProgramRID

			 SET @sDtlJson = ''
		 SELECT @sDtlJson =
		( SELECT  RowID,    
			      CrtTimestamp,
			      ProgramRID,
			      ProgramDtlName,
			      RecStatus,
			      UpdBy,
			      UpdDt,
			      RecordState
				  FROM @vDataSet_SetProgramDtl
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sProgramDtl ( RowID, ProgramDtlName )
				EXEC spa.SetProgramDtl @pJSON = @sDtlJson,                 -- nvarchar(max)
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @sTestMode,               -- int
									   @pNonceToken = @sNonceToken,            -- varchar(64)
									   @pIsReturnRID = 'Y',           -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

		END
        
		IF EXISTS(SELECT 1 FROM @vDataSet_SetProgramCompSet pd)
		BEGIN

		        UPDATE dsspcps SET dsspcps.ProgramDtlRID = pd.RowID
				FROM @vDataSet_SetProgramCompSet dsspcps
				INNER JOIN #sProgramDtl pd ON pd.ProgramDtlName = dsspcps.ProgramDtlName
				WHERE ISNULL(dsspcps.ProgramDtlRID,0) = 0 AND ISNULL(dsspcps.RowID,0) = 0

				DECLARE @sCountCageCodeIn int = (SELECT COUNT(DISTINCT(CageCodeIn)) FROM @vDataSet_SetProgramCompSet WHERE RecordState='I');
				DECLARE @sCountAll  INT = (SELECT COUNT(CompNo) FROM @vDataSet_SetProgramCompSet WHERE RecordState='I');

				IF @sCountCageCodeIn <> @sCountAll 
				BEGIN
				SET @pErrCode=999;
		        SET @pErrMsg=N'Repeated CompNo is not allowed';
		        RETURN;
				END

				IF EXISTS (SELECT 1 FROM @vDataSet_SetProgramCompSet WHERE RecordState ='D')
				BEGIN
				    SET @sCompJson = ''
		 SELECT @sCompJson =
		( SELECT  RowID,    
			      CompNo,
			      CageCodeIn,
			      CrtTimestamp,
			      ProgramDtlRID,
			      ProgramDtlName,
			      UpdBy,
			      UpdDT,
			      RecordState
				  FROM @vDataSet_SetProgramCompSet WHERE RecordState ='D'
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

				EXEC spa.SetProgramCompSet @pJSON = @sCompJson,                 -- nvarchar(max)
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @sTestMode,               -- int
									   @pNonceToken = @sNonceToken,            -- varchar(64)
									   @pIsReturnRID = 'N',           -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			    END


				
		        IF EXISTS(SELECT 1 FROM #sProgramRID p
				          INNER JOIN dbo.Programdtl pd ON pd.ProgramRID = p.RowID
						  INNER JOIN dbo.ProgramCompSet pcs ON pcs.ProgramDtlRID = pd.RowID
						  INNER JOIN @vDataSet_SetProgramCompSet pcs2 ON pcs.CompNo = pcs2.CompNo AND pcs.CageCodeIn = pcs2.CageCodeIn 
						  WHERE pcs2.RecordState = 'I'
			    )
				BEGIN
				SET @pErrCode=999;
		        SET @pErrMsg=N'Repeated CompNo is not allowed';
		        RETURN;
				END

		     
			 SET @sCompJson = ''
		 SELECT @sCompJson =
		( SELECT  RowID,    
			      CompNo,
			      CageCodeIn,
			      CrtTimestamp,
			      ProgramDtlRID,
			      ProgramDtlName,
			      UpdBy,
			      UpdDT,
			      RecordState
				  FROM @vDataSet_SetProgramCompSet WHERE RecordState <> 'D'
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

				EXEC spa.SetProgramCompSet @pJSON = @sCompJson,                 -- nvarchar(max)
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @sTestMode,               -- int
									   @pNonceToken = @sNonceToken,            -- varchar(64)
									   @pIsReturnRID = 'N',           -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

		END
        
		IF EXISTS(SELECT 1 FROM @vDataSet_SetProgramCommSet pd)
		BEGIN

			    UPDATE dsspcms SET dsspcms.ProgramDtlRID = pd.RowID
				FROM @vDataSet_SetProgramCommSet dsspcms
				INNER JOIN #sProgramDtl pd ON pd.ProgramDtlName = dsspcms.ProgramDtlName
				WHERE ISNULL(dsspcms.ProgramDtlRID,0) = 0 AND ISNULL(dsspcms.RowID,0) = 0
		     
			 SET @sCommJson = ''
		 SELECT @sCommJson =
		( SELECT  RowID,    
			      CrtTimestamp,
			      CommRate,
			      RewardsRate,
			      ProgramDtlRID,
			      ProgramDtlName,
			      RangeStart,
			      RangeEnd,
			      UpdBy,
			      UpdDT,
			      RecordState
				  FROM @vDataSet_SetProgramCommSet
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

				EXEC spa.SetProgramCommSet @pJSON = @sCommJson,                 -- nvarchar(max)
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pTestMode = @sTestMode,               -- int
									   @pNonceToken = @sNonceToken,            -- varchar(64)
									   @pIsReturnRID = 'N',           -- char(1)
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

		End
		
		
    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			
			SELECT @sProgramRID AS RowID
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


	IF OBJECT_ID('tempdb..#sProgramRID') IS NOT NULL
        DROP TABLE #sProgramRID;

	IF OBJECT_ID('tempdb..#sProgramDtl') IS NOT NULL
        DROP TABLE #sProgramDtl;


END
GO
