SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProgramCentreCustMemberClub]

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
			@sThisTableName		VARCHAR(50) = 'ProgramCentreCustMemberClub', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetProgramCentreCustMemberClub(
			RowNum INT,
			RowID BIGINT,
			ProgramCentreRID BIGINT,
			MemberClubCode VARCHAR(30),
			MemberCodeID VARCHAR(50),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			Remark NVARCHAR(2000),
			RecordState VARCHAR(1)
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

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetProgramCentreCustMemberClub (
				   RowNum,
				   RowID,
				   ProgramCentreRID,
				   MemberClubCode,
				   MemberCodeID,
				   UpdBy,
				   UpdDT,
				   Remark,
				   RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
                RowID,
				ProgramCentreRID,
				MemberClubCode,
				MemberCodeID,
				UpdBy,
				UpdDT,
				Remark,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID				BIGINT '$.RowID',
			ProgramCentreRID	BIGINT '$.ProgramCentreRID',
			MemberClubCode		VARCHAR(30) '$.MemberClubCode',
			MemberCodeID		VARCHAR(50) '$.MemberCodeID',
			UpdBy				BIGINT '$.UpdBy',
			UpdDT				DATETIME2(7) '$.UpdDT',
			Remark				NVARCHAR(2000) '$.Remark',
			RecordState			VARCHAR(1) '$.RecordState'
		)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetProgramCentreCustMemberClub))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetProgramCentreCustMemberClub WHERE RowNum = @sLoopStart) = 'I' BEGIN

					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.ProgramCentreCustMemberClub
					(
					    RowID,
						ProgramCentreRID,
						MemberClubCode,
						MemberCodeID,
						UpdBy,
						UpdDT,
						Remark
					)
					SELECT
						@sRowID,
						ProgramCentreRID,
						MemberClubCode,
						MemberCodeID,
						UpdBy, 
						@sUpdDt AS UpdDT,
						Remark
						
					FROM
						#sDataSet_SetProgramCentreCustMemberClub
					WHERE 
						RowNum = @sLoopStart

					UPDATE #sDataSet_SetProgramCentreCustMemberClub SET RowID = @sRowID WHERE RowNum = @sLoopStart
					
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentreCustMemberClub where RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						pccmc
					SET
						MemberClubCode	 = tmp.MemberClubCode,
						MemberCodeID	 = tmp.MemberCodeID,
						UpdBy			 = tmp.UpdBy, 
						UpdDT			 = @sUpdDt,
						Remark			 = tmp.Remark
						
					FROM dbo.ProgramCentreCustMemberClub pccmc
					INNER JOIN #sDataSet_SetProgramCentreCustMemberClub tmp 
						ON tmp.RowID = pccmc.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetProgramCentreCustMemberClub where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetProgramCentreCustMemberClub		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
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

	IF OBJECT_ID('tempdb..#sDataSet_SetCreditControlContact') IS NOT NULL
        DROP TABLE #sDataSet_SetCreditControlContact;
END
GO
