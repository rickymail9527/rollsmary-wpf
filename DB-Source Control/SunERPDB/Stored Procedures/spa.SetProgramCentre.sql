SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramCentre]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'ProgramCentre', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetProgramCentre(
		RowNum				INT IDENTITY(1,1),
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14), 
		ProgramGroupRID		BIGINT,
		ProgramRID			BIGINT,
		RefNo				VARCHAR(30),
		CustType			VARCHAR(10),
		CustomerRID			BIGINT,
		CustName			NVARCHAR(50),
		NickName			NVARCHAR(50),
		IDType				VARCHAR(10),
		IDNo				VARCHAR(30),
		CustRemark			NVARCHAR(500),
		BirthDate			DATE,
		RecStatus			CHAR(1),
		CurrCode			VARCHAR(3),
		CapitalAmt			NUMERIC(18,4),
		StartDate			DATE,
		EndDate				DATE,
		ExpFreeAmt			NUMERIC(18,4),
		Remark				NVARCHAR(1000),
		ReferrerRID			BIGINT,
		ReferrerRecStatus	VARCHAR(1),
		UpdBy				BIGINT,
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #baseInputDatatable(
		TestMode	INT, 
		NonceToken	VARCHAR(64)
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

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetProgramCentre
		(
		    RowID,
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
		    BirthDate,
		    RecStatus,
		    CurrCode,
		    CapitalAmt,
		    StartDate,
		    EndDate,
		    ExpFreeAmt,
		    Remark,
		    ReferrerRID,
		    ReferrerRecStatus,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
        SELECT  
			RowID,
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
            BirthDate,
            RecStatus,
            CurrCode,
            CapitalAmt,
            StartDate,
            EndDate,
            ExpFreeAmt,
            Remark,
            ReferrerRID,
            ReferrerRecStatus,
            UpdBy,
            UpdDT,
            RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID					BIGINT			'$.RowID',
			CompNo					INT				'$.CompNo',
			CageCodeIn				VARCHAR(14)		'$.CageCodeIn',
			CrtTimestamp			DATETIME2(7)	'$.CrtTimestamp',
			AgentCodeIn				VARCHAR(14)		'$.AgentCodeIn', 
			ProgramGroupRID			BIGINT			'$.ProgramGroupRID',
			ProgramRID				BIGINT			'$.ProgramRID',
			RefNo					VARCHAR(30)		'$.RefNo',
			CustType				VARCHAR(10)		'$.CustType',
			CustomerRID				BIGINT			'$.CustomerRID',
			CustName				NVARCHAR(50)	'$.CustName',
			NickName				NVARCHAR(50)	'$.NickName',
			IDType					VARCHAR(10)		'$.IDType',
			IDNo					VARCHAR(30)		'$.IDNo',
			CustRemark				NVARCHAR(500)	'$.CustRemark',
			BirthDate				DATE			'$.BirthDate',
			RecStatus				CHAR(1)			'$.RecStatus', 
			CurrCode				VARCHAR(3)		'$.CurrCode',
			CapitalAmt				NUMERIC(18,4)	'$.CapitalAmt',
			StartDate				DATE			'$.StartDate',
			EndDate					DATE			'$.EndDate',
			ExpFreeAmt				NUMERIC(18,4)	'$.ExpFreeAmt',
			Remark					NVARCHAR(1000)	'$.Remark',
			ReferrerRID				BIGINT			'$.ReferrerRID',
			ReferrerRecStatus		VARCHAR(1)		'$.ReferrerRecStatus',
			UpdBy					BIGINT			'$.UpdBy',
			UpdDT					DATETIME2(7)	'$.UpdDT',
			RecordState				VARCHAR(1)		'$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetProgramCentre))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetProgramCentre WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT


					EXEC [spa].[GetAutoGenRefNo] @pCompNo = 0,       -- int
					                             @pCageCodeIn = '',  -- varchar(14)
					                             @pLocationGrp = '', -- varchar(15)
					                             @pType = 'PROGRAM',        -- varchar(20)
					                             @rtn = @sRefNo OUTPUT  -- varchar(15)

					INSERT INTO dbo.ProgramCentre
					(
					    RowID,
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
					    BirthDate,
					    RecStatus,
					    CurrCode,
					    CapitalAmt,
					    StartDate,
					    EndDate,
					    ExpFreeAmt,
					    Remark,
					    ReferrerRID,
					    ReferrerRecStatus,
					    UpdBy,
					    UpdDT
					)
					SELECT
						@sRowID,
						sdsspc.CompNo, 
						sdsspc.CageCodeIn, 
						@sUpdDt AS CrtTimestamp, 
						sdsspc.AgentCodeIn, 
						sdsspc.ProgramGroupRID,
					    sdsspc.ProgramRID,
					    @sRefNo AS RefNo,
					    sdsspc.CustType,
					    sdsspc.CustomerRID,
					    sdsspc.CustName,
					    sdsspc.NickName,
					    sdsspc.IDType,
						sdsspc.IDNo,
					    sdsspc.CustRemark,
						sdsspc.BirthDate,
						sdsspc.RecStatus, 
						sdsspc.CurrCode,
					    sdsspc.CapitalAmt,
					    sdsspc.StartDate,
					    sdsspc.EndDate,
					    sdsspc.ExpFreeAmt,
					    sdsspc.Remark,
						ISNULL(sdsspc.ReferrerRID, 0),
						ISNULL(sdsspc.ReferrerRecStatus, ''),
						sdsspc.UpdBy, 
						@sUpdDt AS UpdDT						
					FROM #sDataSet_SetProgramCentre sdsspc
					WHERE 
						sdsspc.RowNum = @sLoopStart

					UPDATE #sDataSet_SetProgramCentre SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentre where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						pc
					SET
						--ProgramGroupRID = tmp.ProgramGroupRID, -- 開數後不可修改已選的Program Group
						pc.ProgramRID			= tmp.ProgramRID,
						pc.RefNo				= tmp.RefNo,
						pc.CustType				= tmp.CustType,
						pc.CustomerRID			= tmp.CustomerRID,
						pc.CustName				= tmp.CustName,
						pc.NickName				= tmp.NickName,
						pc.IDType				= tmp.IDType,
						pc.IDNo					= tmp.IDNo,
						pc.CustRemark			= tmp.CustRemark,
						pc.BirthDate			= ISNULL(tmp.BirthDate, pc.BirthDate),
						pc.RecStatus			= tmp.RecStatus, 
						pc.CurrCode				= tmp.CurrCode,
						pc.CapitalAmt			= tmp.CapitalAmt,
						pc.StartDate			= tmp.StartDate,
						pc.EndDate				= tmp.EndDate,
						pc.ExpFreeAmt			= tmp.ExpFreeAmt,
						pc.Remark				= tmp.Remark,
						pc.ReferrerRID			= ISNULL(tmp.ReferrerRID, pc.ReferrerRID),
						pc.ReferrerRecStatus	= ISNULL(tmp.ReferrerRecStatus, pc.ReferrerRecStatus),
						pc.UpdBy				= tmp.UpdBy, 
						pc.UpdDT				= @sUpdDt						
					FROM dbo.ProgramCentre pc
					INNER JOIN #sDataSet_SetProgramCentre tmp 
						ON tmp.RowID = pc.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentre where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetProgramCentre		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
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

	IF OBJECT_ID('tempdb..#sDataSet_SetProgramCentre') IS NOT NULL
        DROP TABLE #sDataSet_SetProgramCentre;
END
GO
