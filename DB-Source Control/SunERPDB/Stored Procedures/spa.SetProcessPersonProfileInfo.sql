SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPersonProfileInfo]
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
			@sThisTableName		VARCHAR(50) = 'PersonProfile', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64),
			@sJson				 NVARCHAR(MAX),
			@sJsonDtl				 NVARCHAR(MAX),
			@sYearMth VARCHAR(6)

	CREATE TABLE #DataSet_SetPersonProfileInfo(
			RowNum INT,
			RowID bigint NOT NULL,
			LastCName nvarchar(30) NOT NULL,
			FirstCName nvarchar(30) NOT NULL,
			LastEName nvarchar(30) NOT NULL,
			FirstEName nvarchar(30) NOT NULL,
			NickName nvarchar(40) NOT NULL,
			Pinyin nvarchar(30) NOT NULL,
			Sex char(1) NOT NULL,
			BirthDate date NOT NULL,
			IDType varchar(50) NOT NULL,
			Nationality varchar(30) NOT NULL,
			PlaceOfBirth varchar(3) NULL,
			IDNo varchar(50) NOT NULL,
			PlaceOfIssue varchar(14) NOT NULL,
			PassptExpiry date NOT NULL,
			RecStatus char(1) NOT NULL,
			CrtBy bigint NOT NULL,
			CrtTimestamp datetime2 NOT NULL,
			UpdBy bigint NOT NULL,
			UpdDT datetime2 NOT NULL,
			AuthBy bigint NOT NULL,
			ProvinceCode varchar(14) NOT NULL,
			CityCode varchar(14) NOT NULL,
			CountyCode varchar(14) NOT NULL,
			StreetCode varchar(14) NOT NULL,
			WrittenLang varchar(50) NOT NULL,
			Lang1 varchar(50) NOT NULL,
			Lang2 varchar(50) NOT NULL,
			RecRemark varchar(500) NOT NULL,
			PermanentCounty varchar(50) NOT NULL,
			PermanentCity varchar(30) NOT NULL,
			InternalRemark varchar(200) NOT NULL,
			PreferenceContact nvarchar(200) NOT NULL,
			ExpireDatetime datetime2 NULL,
			TerminateDate datetime2 NULL,
			RecordState VARCHAR(1) NOT NULL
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

	
	CREATE TABLE #sPersonProfileRID (
		RowID BIGINT
	)

	CREATE TABLE #sPersonProfileDtlRID (
		RowID BIGINT
	)


	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END

		INSERT INTO #DataSet_SetPersonProfileInfo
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
		   PreferenceContact,
		   ExpireDatetime,
		   TerminateDate,
		   RecordState
		)			
        SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),  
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
		   PreferenceContact,
		   ExpireDatetime,
		   TerminateDate,
		   RecordState
        FROM OPENJSON(@pJson) WITH (			
			RowID bigint '$.RowID',
			LastCName [nvarchar] (30) '$.LastCName',
			FirstCName [nvarchar] (30) '$.FirstCName',
			LastEName [nvarchar] (30) '$.LastEName',
			FirstEName [nvarchar] (30) '$.FirstEName',
			NickName [nvarchar] (40) '$.NickName',
			Pinyin [nvarchar] (30) '$.Pinyin',
			Sex char(1) '$.Sex',
			BirthDate date '$.BirthDate',
			IDType [varchar] (50) '$.IDType',
			Nationality [varchar] (30) '$.Nationality',
			PlaceOfBirth [varchar] (3) '$.PlaceOfBirth',
			IDNo [varchar] (50) '$.IDNo',
			PlaceOfIssue [varchar] (14) '$.PlaceOfIssue',
			PassptExpiry date '$.PassptExpiry',
			RecStatus char(1) '$.RecStatus',
			CrtBy bigint '$.CrtBy',
			CrtTimestamp datetime2 '$.CrtTimestamp',
			UpdBy bigint '$.UpdBy',
			UpdDT datetime2 '$.UpdDT',
			AuthBy bigint '$.AuthBy',
			ProvinceCode [varchar] (14) '$.ProvinceCode',
			CityCode [varchar] (14) '$.CityCode',
			CountyCode [varchar] (14) '$.CountyCode',
			StreetCode [varchar] (14) '$.StreetCode',
			WrittenLang [varchar] (50) '$.WrittenLang',
			Lang1 [varchar] (50) '$.Lang1',
			Lang2 [varchar] (50) '$.Lang2',
			RecRemark [varchar] (500) '$.RecRemark',
			PermanentCounty [varchar] (50) '$.PermanentCounty',
			PermanentCity [varchar] (30) '$.PermanentCity',
			InternalRemark [varchar] (200) '$.InternalRemark',
			PreferenceContact nvarchar(200) '$.PreferenceContact',
			ExpireDatetime datetime2 '$.ExpireDatetime',
			TerminateDate datetime2 '$.TerminateDate',
			RecordState VARCHAR(1)'$.RecordState'
		)


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #DataSet_SetPersonProfileInfo))
			BEGIN


			IF (SELECT RecordState FROM #DataSet_SetPersonProfileInfo WHERE RowNum = @sLoopStart) = 'I' BEGIN			
				
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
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
					   FROM #DataSet_SetPersonProfileInfo
					   WHERE RowNum=@sLoopStart
							FOR JSON PATH, INCLUDE_NULL_VALUES);
				 

				   INSERT INTO #sPersonProfileRID ( RowID )		
				   EXEC spa.SetPersonProfile @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


					--// PersonProfileDtl
					SET @sJsonDtl = ''
					set @sJsonDtl =
					( SELECT  
						ppd.RowID,
                        ppd.PersonProfileRID,
                        ppd.Email,
                        ppd.QQ,
                        ppd.Facebook,
                        ppd.WeChat,
                        ppd.Whatsapp,
                        ppd.LineID,
                        ppd.OtherSocialMedia,
                        ppd.ContactMethod,
                        ppd.IsNameCardProvided,
                        ppd.Occupation,
                        ppd.WorkPost,
                        ppd.BloodType,
                        ppd.Marriage,
                        ppd.Mainhand,
                        dspp.PreferenceContact,
                        ppd.Height,
                        ppd.Weight,
                        ppd.ShoeSize,
                        ppd.ClotherSize,
                        ppd.Measurements,
                        ppd.Education,
                        ppd.RecStatus,
                        ppd.UpdBy,
                        ppd.UpdDT,
                        dspp.ExpireDatetime,
                        dspp.TerminateDate
						RecordState	
						FROM #DataSet_SetPersonProfileInfo dspp
						INNER JOIN SUNERP.dbo.PersonProfileDtl ppd ON ppd.PersonProfileRID= dspp.RowID
						WHERE RowNum=@sLoopStart
							FOR JSON PATH, INCLUDE_NULL_VALUES);

				   INSERT INTO #sPersonProfileDtlRID ( RowID )		
				   EXEC spa.SetPersonProfileDtl @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJsonDtl,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)											 			  

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPersonProfileInfo where RowNum = @sLoopStart) = 'U' BEGIN			

							
				 SET @sJson = ''
				 set @sJson =
				( SELECT  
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
						FROM #DataSet_SetPersonProfileInfo dspp
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);


				   INSERT INTO #sPersonProfileRID ( RowID )		
				   EXEC spa.SetPersonProfile @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


					--// PersonProfileDtl
					SET @sJsonDtl = ''
					set @sJsonDtl =
					( SELECT  
						ppd.RowID,
                        ppd.PersonProfileRID,
                        ppd.Email,
                        ppd.QQ,
                        ppd.Facebook,
                        ppd.WeChat,
                        ppd.Whatsapp,
                        ppd.LineID,
                        ppd.OtherSocialMedia,
                        ppd.ContactMethod,
                        ppd.IsNameCardProvided,
                        ppd.Occupation,
                        ppd.WorkPost,
                        ppd.BloodType,
                        ppd.Marriage,
                        ppd.Mainhand,
                        dspp.PreferenceContact,
                        ppd.Height,
                        ppd.Weight,
                        ppd.ShoeSize,
                        ppd.ClotherSize,
                        ppd.Measurements,
                        ppd.Education,
                        ppd.RecStatus,
                        ppd.UpdBy,
                        ppd.UpdDT,
                        dspp.ExpireDatetime,
                        dspp.TerminateDate,
						RecordState	
						FROM #DataSet_SetPersonProfileInfo dspp
						INNER JOIN SUNERP.dbo.PersonProfileDtl ppd ON ppd.PersonProfileRID= dspp.RowID
						WHERE RowNum=@sLoopStart
							FOR JSON PATH, INCLUDE_NULL_VALUES);

				   INSERT INTO #sPersonProfileDtlRID ( RowID )		
				   EXEC spa.SetPersonProfileDtl @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJsonDtl,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
											 

				END
				ELSE IF (SELECT RecordState FROM #DataSet_SetPersonProfileInfo where RowNum = @sLoopStart) = 'D' BEGIN
				

				 SET @sJson = ''
				 set @sJson =
				( SELECT  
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
						FROM #DataSet_SetPersonProfileInfo dspp
						WHERE RowNum=@sLoopStart
						  FOR JSON PATH, INCLUDE_NULL_VALUES);


				   INSERT INTO #sPersonProfileRID ( RowID )		
				   EXEC spa.SetPersonProfile @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJson,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


					--// PersonProfileDtl
					SET @sJsonDtl = ''
					set @sJsonDtl =
					( SELECT  
						ppd.RowID,
                        ppd.PersonProfileRID,
                        ppd.Email,
                        ppd.QQ,
                        ppd.Facebook,
                        ppd.WeChat,
                        ppd.Whatsapp,
                        ppd.LineID,
                        ppd.OtherSocialMedia,
                        ppd.ContactMethod,
                        ppd.IsNameCardProvided,
                        ppd.Occupation,
                        ppd.WorkPost,
                        ppd.BloodType,
                        ppd.Marriage,
                        ppd.Mainhand,
                        dspp.PreferenceContact,
                        ppd.Height,
                        ppd.Weight,
                        ppd.ShoeSize,
                        ppd.ClotherSize,
                        ppd.Measurements,
                        ppd.Education,
                        ppd.RecStatus,
                        ppd.UpdBy,
                        ppd.UpdDT,
                        dspp.ExpireDatetime,
                        dspp.TerminateDate,
						RecordState	
						FROM #DataSet_SetPersonProfileInfo dspp
						INNER JOIN SUNERP.dbo.PersonProfileDtl ppd ON ppd.PersonProfileRID= dspp.RowID
						WHERE RowNum=@sLoopStart
							FOR JSON PATH, INCLUDE_NULL_VALUES);

				   INSERT INTO #sPersonProfileDtlRID ( RowID )		
				   EXEC spa.SetPersonProfileDtl @pBaseJson =@pBaseJson,             -- nvarchar(max)
				                             @pJson =@sJsonDtl,                 -- nvarchar(max)
				                             @pMainCompNo = @pMainCompNo,             -- int
				                             @pIsReturnRID = 'Y',           -- char(1)
				                             @pErrCode = @pErrCode OUTPUT, -- int
				                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
											 

				END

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
			FROM #sPersonProfileRID		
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

	IF OBJECT_ID('tempdb..#DataSet_SetPersonProfileInfo') IS NOT NULL
        DROP TABLE #DataSet_SetPersonProfileInfo;

	IF OBJECT_ID('tempdb..#tmpDataSet_SetPersonProfileInfo') IS NOT NULL
			DROP TABLE #tmpDataSet_SetPersonProfileInfo;

	IF OBJECT_ID('tempdb..#sPersonProfileRID') IS NOT NULL
        DROP TABLE #sPersonProfileRID;

	IF OBJECT_ID('tempdb..#sPersonProfileDtlRID') IS NOT NULL
        DROP TABLE #sPersonProfileDtlRID;

		
END
GO
