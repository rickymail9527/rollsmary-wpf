SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPersonalProfile]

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
			@sThisTableName		VARCHAR(50) = 'PersonProfile', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

	CREATE TABLE #sDataSet_SetPersonProfile(
			RowNum              INT,
			RowID			    BIGINT, 
		    CName		        NVARCHAR(50), 
		    NickName		    NVARCHAR(50), 
		    Sex		            CHAR(1), 
			BirthDate           DATE,
			Nationality         VARCHAR(3),
			Education           NVARCHAR(50),
		    BloodType		    VARCHAR(5), 
		    Marriage	        NVARCHAR(100), 
		    Mainhand		    VARCHAR(5), 
		    PreferenceContact	NVARCHAR(200), 
		    Height				INT, 
		    Weight			    INT, 
		    ShoeSize			INT, 
		    ClotherSize			VARCHAR(30), 
		    Measurements		NVARCHAR(200), 
		    RecStatus		    CHAR(1), 
		    UpdBy		        BIGINT, 
		    UpdDT			    DATETIME2(7), 
		    CrtBy			    BIGINT,
		    CrtTimestamp        DATETIME2(7),
			RecordState         VARCHAR(1)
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
		INSERT INTO #sDataSet_SetPersonProfile (
				RowNum,
				RowID, 
		        CName, 
				NickName, 
				Sex, 
				BirthDate,
			    Nationality,
			    Education,
				BloodType, 
				Marriage, 
				Mainhand, 
				PreferenceContact, 
				Height, 
				Weight, 
				ShoeSize, 
				ClotherSize, 
				Measurements, 
				RecStatus, 
				UpdBy, 
				UpdDT, 
				CrtBy,
				CrtTimestamp,
				RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID, 
		        CName, 
				NickName, 
				Sex, 
				BirthDate,
			    Nationality,
			    Education,
				BloodType, 
				Marriage, 
				Mainhand, 
				PreferenceContact, 
				Height, 
				Weight, 
				ShoeSize, 
				ClotherSize, 
				Measurements, 
				RecStatus, 
				UpdBy, 
				UpdDT, 
				CrtBy,
				CrtTimestamp,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			   BIGINT  '$.RowID',
			NickName           NVARCHAR(50) '$.NickName',
			CName              NVARCHAR(50) '$.CName',
			Sex	               CHAR(1) '$.Sex',
			BirthDate          DATE '$.BirthDate',
			Nationality        Varchar(3) '$.Nationality',
			Education          Nvarchar(50)  '$.Education',
			BloodType		   VARCHAR(5) '$.BloodType', 
			Marriage           NVARCHAR(100) '$.Marriage',
			Mainhand	       VARCHAR(5) '$.Mainhand',
			Height			   INT '$.Height',
			PreferenceContact  NVARCHAR(200) '$.PreferenceContact',
			Weight			   INT '$.Weight',
			ShoeSize		   INT '$.ShoeSize',
			ClotherSize        VARCHAR(30) '$.ClotherSize',
			Measurements       NVARCHAR(200) '$.Measurements',
			RecStatus	       CHAR(1) '$.RecStatus',
			UpdBy		       BIGINT '$.UpdBy', 
			UpdDT              DATETIME2(7) '$.UpdDT',
			CrtBy			   BIGINT '$.CrtBy',
			CrtTimestamp       DATETIME2(7) '$.CrtTimestamp',
			RecordState		   VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonProfile AS sdsspp))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonProfile AS sdsspp WHERE RowNum = @sLoopStart) = 'I' BEGIN

					SELECT @sRowID = r.RowID FROM #sDataSet_SetPersonProfile r WHERE RowNum = @sLoopStart
					IF @sRowID = 0 BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					END

					INSERT INTO dbo.PersonProfile
					(
					    RowID,
					    CName,
					    NickName,
					    Sex,
						BirthDate,
			            Nationality,
			            Education,
					    BloodType,
					    Marriage,
					    Mainhand,
					    PreferenceContact,
					    Height,
					    Weight,
					    ShoeSize,
					    ClotherSize,
					    Measurements,
					    RecStatus,
					    UpdBy,
					    UpdDT,
					    CrtBy,
					    CrtTimestamp
					)
					SELECT
						@sRowID,
						 CName,
					    NickName,
					    Sex,
						BirthDate,
			            Nationality,
			            Education,
					    BloodType,
					    Marriage,
					    Mainhand,
					    PreferenceContact,
					    Height,
					    Weight,
					    ShoeSize,
					    ClotherSize,
					    Measurements,
					    RecStatus,
					    UpdBy,
					    @sUpdDt,
					    CrtBy,
					    @sUpdDt
					FROM
						#sDataSet_SetPersonProfile AS sdsspp
					WHERE 
						RowNum = @sLoopStart

				    UPDATE #sDataSet_SetPersonProfile SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfile WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						pp
					SET
						pp.CName = tmp.CName,
						pp.NickName = tmp.NickName,
						pp.Sex = tmp.Sex,
						pp.BloodType = tmp.BloodType,
						pp.Marriage = tmp.Marriage,
						pp.Mainhand = tmp.Mainhand,
						pp.PreferenceContact = tmp.PreferenceContact,
						pp.Height = tmp.Height,
						pp.Weight = tmp.Weight,
						pp.ShoeSize = tmp.ShoeSize,
						pp.ClotherSize = tmp.ClotherSize,
						pp.Measurements = tmp.Measurements,
						pp.BirthDate = tmp.BirthDate,
						pp.Nationality = tmp.Nationality,
						pp.Education = tmp.Education,
					    pp.RecStatus = tmp.RecStatus,
					    pp.UpdDT = @sUpdDt,
					    pp.UpdBy = tmp.UpdBy
						
					FROM dbo.PersonProfile AS pp
					INNER JOIN #sDataSet_SetPersonProfile AS tmp
						ON pp.RowID = tmp.RowID
					WHERE tmp.RowNum = @sLoopStart 
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfile where RowNum = @sLoopStart) = 'D' BEGIN
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID 
			FROM #sDataSet_SetPersonProfile AS sdsspp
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonProfile') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonProfile;
END
GO
