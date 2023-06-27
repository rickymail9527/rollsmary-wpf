SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPersonProfile_New]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- FOR DBML
	--SELECT CAST(0 AS BIGINT) RowID
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'PersonProfile', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)

			
	CREATE TABLE #sDataSet_SetPersonProfile(
			RowNum INT,
			[RowID] [bigint] NOT NULL ,
			[LastCName] [nvarchar] (30) NOT NULL,
			[FirstCName] [nvarchar] (30)  NOT NULL,			
			[LastEName] [nvarchar] (30) NOT NULL,
			[FirstEName] [nvarchar] (30)  NOT NULL,
			[NickName] [nvarchar] (40) NOT NULL,
			[Pinyin] [nvarchar] (30)  NOT NULL,
			[Sex] [char] (1) NOT NULL,
			[BirthDate] [date] NOT NULL,
			[IDType] [varchar] (50)  NOT NULL,
			[Nationality] [varchar] (30) NOT NULL,
			[PlaceOfBirth] [varchar] (3) NULL,
			[IDNo] [varchar] (50)   NOT NULL,
			[PlaceOfIssue] [varchar] (14)  NOT NULL,
			[PassptExpiry] [date] NOT NULL,
			[RecStatus] [char] (1) NOT NULL,
			[CrtBy] [bigint] NOT NULL,
			[CrtTimestamp] [datetime2] NOT NULL,
			[UpdBy] [bigint] NOT NULL,
			[UpdDT] [datetime2] NOT NULL,
			[AuthBy] [bigint] NOT NULL,
			[ProvinceCode] [varchar] (14) NOT NULL,
			[CityCode] [varchar] (14)  NOT NULL,
			[CountyCode] [varchar] (14)  NOT NULL,
			[StreetCode] [varchar] (14)  NOT NULL,
			[WrittenLang] [varchar] (50)  NOT NULL,
			[Lang1] [varchar] (50)  NOT NULL,
			[Lang2] [varchar] (50)  NOT NULL,
			[RecRemark] [varchar] (500)  NOT NULL,
			[PermanentCounty] [varchar] (50)  NOT NULL,
			[PermanentCity] [varchar] (30) NOT NULL,
			[InternalRemark] [varchar] (200) NOT NULL,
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

		INSERT INTO #sDataSet_SetPersonProfile
		(
		    RowNum,
		    RowID,
		    LastCName,
		    FirstCName,
			LastEName,
		    FirstEName,
		    NickName,
		    Pinyin,
		    Sex,
		    BirthDate,
		    IDType,
		    Nationality,
		    PlaceOfBirth,
		    IDNo,
		    PlaceOfIssue,
		    PassptExpiry,
		    RecStatus,
		    CrtBy,
		    CrtTimestamp,
		    UpdBy,
		    UpdDT,
		    AuthBy,
		    ProvinceCode,
		    CityCode,
		    CountyCode,
		    StreetCode,
		    WrittenLang,
		    Lang1,
		    Lang2,
		    RecRemark,
		    PermanentCounty,
		    PermanentCity,
		    InternalRemark,
		    RecordState
		)
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID,
                LastCName,
                FirstCName,
				LastEName,
                FirstEName,
                NickName,
                Pinyin,
                Sex,
                BirthDate,
                IDType,
                Nationality,
                PlaceOfBirth,
                IDNo,
                PlaceOfIssue,
                PassptExpiry,
                RecStatus,
                CrtBy,
                CrtTimestamp,
                UpdBy,
                UpdDT,
                AuthBy,
                ProvinceCode,
                CityCode,
                CountyCode,
                StreetCode,
                WrittenLang,
                Lang1,
                Lang2,
                RecRemark,
                PermanentCounty,
                PermanentCity,
                InternalRemark,
                RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',				
			[LastCName] [nvarchar] (30) '$.LastCName',			
			[FirstCName] [nvarchar] (30) '$.FirstCName',			
			[LastEName] [nvarchar] (30) '$.LastEName',			
			[FirstEName] [nvarchar] (30) '$.FirstEName',			
			[NickName] [nvarchar] (40) '$.NickName',			
			[Pinyin] [nvarchar] (30)  '$.Pinyin',			
			[Sex] [char] (1) '$.Sex',			
			[BirthDate] [date] '$.BirthDate',			
			[IDType] [varchar] (50)  '$.IDType',			
			[Nationality] [varchar] (30)'$.Nationality',			
			[PlaceOfBirth] [varchar] (3) '$.PlaceOfBirth',			
			[IDNo] [varchar] (50)   '$.IDNo',			
			[PlaceOfIssue] [varchar] (14)  '$.PlaceOfIssue',			
			[PassptExpiry] [date]'$.PassptExpiry',			
			[RecStatus] [char] (1) '$.RecStatus',			
			[CrtBy] [bigint]'$.CrtBy',			
			[CrtTimestamp] [datetime2] '$.CrtTimestamp',			
			[UpdBy] [bigint] '$.UpdBy',			
			[UpdDT] [datetime2] '$.UpdDT',			
			[AuthBy] [bigint] '$.AuthBy',			
			[ProvinceCode] [varchar] (14)'$.ProvinceCode',			
			[CityCode] [varchar] (14) '$.CityCode',			
			[CountyCode] [varchar] (14)  '$.CountyCode',			
			[StreetCode] [varchar] (14)  '$.StreetCode',			
			[WrittenLang] [varchar] (50) '$.WrittenLang',			
			[Lang1] [varchar] (50)  '$.Lang1',			
			[Lang2] [varchar] (50) '$.Lang2',			
			[RecRemark] [varchar] (500) '$.RecRemark',
			[PermanentCounty] [varchar] (50)  '$.PermanentCounty',			
			[PermanentCity] [varchar] (30) '$.PermanentCity',			
			[InternalRemark] [varchar] (200) '$.InternalRemark',			
			RecordState VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonProfile))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonProfile WHERE RowNum = @sLoopStart) = 'I' BEGIN
				
					INSERT INTO dbo.PersonProfile_New
					(
					    LastCName,
					    FirstCName,
						LastEName,
					    FirstEName,
					    NickName,
					    Pinyin,
					    Sex,
					    BirthDate,
					    IDType,
					    Nationality,
					    PlaceOfBirth,
					    IDNo,
					    PlaceOfIssue,
					    PassptExpiry,
					    RecStatus,
					    CrtBy,
					    CrtTimestamp,
					    UpdBy,
					    UpdDT,
					    AuthBy,
					    ProvinceCode,
					    CityCode,
					    CountyCode,
					    StreetCode,
					    WrittenLang,
					    Lang1,
					    Lang2,
					    RecRemark,
					    PermanentCounty,
					    PermanentCity,
					    InternalRemark
					)										
					SELECT			
                       sdsspp.LastCName,
                       sdsspp.FirstCName,
					   sdsspp.LastEName,
                       sdsspp.FirstEName,
                       sdsspp.NickName,
                       sdsspp.Pinyin,
                       sdsspp.Sex,
                       sdsspp.BirthDate,
                       sdsspp.IDType,
                       sdsspp.Nationality,
                       sdsspp.PlaceOfBirth,
                       sdsspp.IDNo,
                       sdsspp.PlaceOfIssue,
                       sdsspp.PassptExpiry,
                       sdsspp.RecStatus,
                       sdsspp.CrtBy,
                       sdsspp.CrtTimestamp,
                       sdsspp.UpdBy,
                       sdsspp.UpdDT,
                       sdsspp.AuthBy,
                       sdsspp.ProvinceCode,
                       sdsspp.CityCode,
                       sdsspp.CountyCode,
                       sdsspp.StreetCode,
                       sdsspp.WrittenLang,
                       sdsspp.Lang1,
                       sdsspp.Lang2,
                       sdsspp.RecRemark,
                       sdsspp.PermanentCounty,
                       sdsspp.PermanentCity,
                       sdsspp.InternalRemark 
					FROM
						 #sDataSet_SetPersonProfile AS sdsspp
					WHERE 
						RowNum = @sLoopStart

				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfile WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						 pp
					SET
                        pp.LastCName=tmp.LastCName,
                        pp.FirstCName=tmp.FirstCName,
					    pp.LastEName=tmp.LastEName,
                        pp.FirstEName=tmp.FirstEName,
                        pp.NickName=tmp.NickName,
                        pp.Pinyin=tmp.Pinyin,
                        pp.Sex=tmp.Sex,
                        pp.BirthDate=tmp.BirthDate,
                        pp.IDType=tmp.IDType,
                        pp.Nationality=tmp.Nationality,
                        pp.PlaceOfBirth=tmp.PlaceOfBirth,
                        pp.IDNo=tmp.IDNo,
                        pp.PlaceOfIssue=tmp.PlaceOfIssue,
                        pp.PassptExpiry=tmp.PassptExpiry,
                        pp.RecStatus=tmp.RecStatus,
                        pp.UpdBy=tmp.UpdBy,
                        pp.UpdDT=tmp.UpdDT,
                        pp.AuthBy=tmp.AuthBy,
                        pp.ProvinceCode=tmp.ProvinceCode,
                        pp.CityCode=tmp.CityCode,
                        pp.CountyCode=tmp.CountyCode,
                        pp.StreetCode=tmp.StreetCode,
                        pp.WrittenLang=tmp.WrittenLang,
                        pp.Lang1=tmp.Lang1,
                        pp.Lang2=tmp.Lang2,
                        pp.RecRemark=tmp.RecRemark,
                        pp.PermanentCounty=tmp.PermanentCounty,
                        pp.PermanentCity=tmp.PermanentCity,
                        pp.InternalRemark=tmp.InternalRemark										
					FROM dbo.PersonProfile_New AS pp
					INNER JOIN #sDataSet_SetPersonProfile AS tmp 
						ON tmp.RowID = r.RowID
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
			FROM #sDataSet_SetPersonProfile		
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
