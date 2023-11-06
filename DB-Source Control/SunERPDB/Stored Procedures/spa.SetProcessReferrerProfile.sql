SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessReferrerProfile]
	@pBaseJson				NVARCHAR(MAX),
	@pReferrerJson			NVARCHAR(MAX),
	@pReferrerIDJson		NVARCHAR(MAX),
	@pReferrerExtJson		NVARCHAR(MAX),
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) = '' OUTPUT
AS
BEGIN

	--SELECT 
	--	@pBaseJson = N'{"TestMode":0,"NonceToken":""}',
	--	@pReferrerJson = N'[{"RowID":50000000010000,"ReferrerName":"ACS", "NickName":"","BirthDate":"1991-01-01","Nationality":"","ProvinceCode":"","CityCode":"","CountyCode":"","Sex":"M","Remark":"Test","RecStatus":"A"}]',
	--	@pReferrerIDJson = N'[{"RowID":50000000010000,"IDType":"HKID","IDNo":"A1525555","IDNationality":"","IDName":"ACS"}]',
	--	@pReferrerExtJson = N'[{"RowID":50000000010000,"ExtType":"EMAIL","ExtValue":"acs@google.com","DialCode":"","RecordState":"U"},{"RowID":0,"ExtType":"TEL","ExtValue":"22223333","DialCode":"852","RecordState":"I"}]',
	--	@pUpdBy = 36000000010000,
	--	@pMainCompNo = 50


	/*
		DECLARE @sResult TABLE (
		RowID			BIGINT,
	*/


	SET NOCOUNT ON;
	DECLARE 
		@sBeginTranCount		INT = 0,
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64), -- added on 28/08/2019
		@sMainCompNo			INT = @pMainCompNo,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(), 
		@sUpdBy					BIGINT = @pUpdBy,
		@sActionType			VARCHAR(1),
		@sJson					NVARCHAR(MAX) = '',
		@sXML					XML,
		@sReferrerProfileRowId	BIGINT = 0

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sTmpReferrerProfile 
	(
        RowID			BIGINT, 
		ReferrerName	NVARCHAR(50), 
		NickName		NVARCHAR(50), 
		BirthDate		DATE, 
		Nationality		VARCHAR(3), 
		ProvinceCode	VARCHAR(14), 
		CityCode		VARCHAR(14), 
		CountyCode		VARCHAR(14), 
		Sex				CHAR(1), 
		Remark			NVARCHAR(500),
		RecStatus		CHAR(1), 
		UpdBy			BIGINT
    )

	CREATE TABLE #sTmpReferrerID
	(
		RowID				BIGINT,
		ReferrerProfileRID	BIGINT,
		IDType				VARCHAR(10),
		IDNo				VARCHAR(30),
		IDNationality		VARCHAR(3),
		IDName				NVARCHAR(50),
		UpdBy				BIGINT,
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #sTmpReferrerExt 
	(
		RowID				BIGINT, 
		ReferrerProfileRID	BIGINT,
		ExtType				VARCHAR(30), 
		ExtValue			NVARCHAR(200), 
		DialCode			VARCHAR(5),
		UpdBy				BIGINT,
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #sReferrerProfileRowId
    (
        RowID BIGINT
    )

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
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'
	)

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO #sTmpReferrerProfile
	(
	    RowID,
	    ReferrerName,
	    NickName,
	    BirthDate,
	    Nationality,
	    ProvinceCode,
	    CityCode,
	    CountyCode,
	    Sex,
	    Remark,
	    RecStatus,
	    UpdBy
	)
	SELECT
	    RowID,
        ReferrerName,
        NickName,
        BirthDate,
        Nationality,
        ProvinceCode,
        CityCode,
        CountyCode,
        Sex,
        Remark,
        RecStatus,
		@sUpdBy
	FROM OPENJSON(@pReferrerJson) WITH (
		RowID               BIGINT			'$.RowID',
		ReferrerName		NVARCHAR(50)	'$.ReferrerName',
		NickName			NVARCHAR(50)	'$.NickName',
		BirthDate           DATE			'$.BirthDate',
		Nationality         VARCHAR(3)		'$.Nationality', 
		ProvinceCode		VARCHAR(14)		'$.ProvinceCode', 
		CityCode			VARCHAR(14)		'$.CityCode', 
		CountyCode			VARCHAR(14)		'$.CountyCode',
		Sex					CHAR(1)			'$.Sex',
		Remark				NVARCHAR(500)	'$.Remark',
		RecStatus			CHAR(1)			'$.RecStatus'	
	)

	INSERT INTO #sTmpReferrerID
	(
	    RowID,
	    ReferrerProfileRID,
	    IDType,
	    IDNo,
	    IDNationality,
	    IDName,
	    UpdBy,
	    RecordState
	)
	SELECT      
		RowID,
        0,
        IDType,
        IDNo,
        IDNationality,
        IDName,
		@pUpdBy,
        CASE WHEN ISNULL(RowID, 0) = 0 THEN 'I' ELSE 'U' END
    FROM OPENJSON(@pReferrerIDJson) WITH (
		RowID					BIGINT			'$.RowID',
		IDType					VARCHAR(10)		'$.IDType',
		IDNo					VARCHAR(30)		'$.IDNo',
		IDNationality			VARCHAR(3)		'$.IDNationality',
		IDName					NVARCHAR(50)	'$.IDName'
	)

	INSERT INTO #sTmpReferrerExt
	(
	    RowID,
	    ReferrerProfileRID,
	    ExtType,
	    ExtValue,
		DialCode,
	    UpdBy,
	    RecordState
	)
	SELECT      
		RowID,
        0,
        ExtType,
        ExtValue,
		DialCode,
		@sUpdBy,
        RecordState
    FROM OPENJSON(@pReferrerExtJson) WITH (
		RowID					BIGINT			'$.RowID',
		ExtType					VARCHAR(30)		'$.ExtType',
		ExtValue				NVARCHAR(200)	'$.ExtValue',
		DialCode				VARCHAR(5)		'$.DialCode',
		RecordState				VARCHAR(1)		'$.RecordState'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY

		IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- Checking
		SELECT @sActionType = CASE WHEN strp.RowID = 0 THEN 'I' ELSE 'U' END 
		FROM #sTmpReferrerProfile strp

		SET @sJson = ''
		SELECT @sJson = 
			( 
				SELECT 
					strp.RowID,
                    strp.ReferrerName,
                    strp.NickName,
                    strp.BirthDate,
                    strp.Nationality,
                    strp.ProvinceCode,
                    strp.CityCode,
                    strp.CountyCode,
                    strp.Sex,
                    strp.Remark,
					ISNULL(rp.IVRPwd, '') AS IVRPwd,
                    strp.RecStatus,
                    strp.UpdBy,
					@sNow AS UpdDT
				FROM #sTmpReferrerProfile strp
				LEFT JOIN dbo.ReferrerProfile rp
					ON rp.RowID = strp.RowID
				FOR JSON PATH, INCLUDE_NULL_VALUES)

		INSERT INTO #sReferrerProfileRowId
		(
		    RowID
		)
		EXEC spa.SetReferrerProfile @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                            @pJson = @sJson,                 -- nvarchar(max)
		                            @pActionType = @sActionType,            -- char(1)
		                            @pMainCompNo = @sMainCompNo,             -- int
		                            @pIsReturnRID = 'Y',           -- char(1)
		                            @pErrCode = @pErrCode OUTPUT, -- int
		                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

		SELECT @sReferrerProfileRowId = RowID FROM #sReferrerProfileRowId

		UPDATE stri SET stri.ReferrerProfileRID = @sReferrerProfileRowId
		FROM #sTmpReferrerID stri WHERE stri.ReferrerProfileRID = 0
		
		UPDATE stre SET stre.ReferrerProfileRID = @sReferrerProfileRowId
		FROM #sTmpReferrerExt stre WHERE stre.ReferrerProfileRID = 0

		SET @sJson = ''
		SELECT @sJson = 
			( 
				SELECT 
					stri.RowID,
                    stri.ReferrerProfileRID,
                    stri.IDType,
                    stri.IDNo,
                    stri.IDNationality,
                    stri.IDName,
                    stri.UpdBy,
					@sNow AS UpdDT,
                    stri.RecordState
				FROM #sTmpReferrerID stri
				FOR JSON PATH, INCLUDE_NULL_VALUES)


		EXEC spa.SetReferrerID @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                       @pJson = @sJson,                 -- nvarchar(max)
		                       @pMainCompNo = @sMainCompNo,             -- int
		                       @pReturnResultSet = 'N',       -- char(1)
		                       @pErrCode = @pErrCode OUTPUT, -- int
		                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;


		SET @sJson = ''
		SELECT @sJson = 
			( 
				SELECT 
					stre.RowID,
                    stre.ReferrerProfileRID,
                    stre.ExtType,
                    stre.ExtValue,
                    stre.UpdBy,
					@sNow AS UpdDT,
                    stre.RecordState
				FROM #sTmpReferrerExt stre
				WHERE stre.ExtType <> 'TEL'
				FOR JSON PATH, INCLUDE_NULL_VALUES)


		EXEC spa.SetReferrerExt @pBaseJson = @pBaseJson,             -- nvarchar(max)
		                        @pJson = @sJson,                 -- nvarchar(max)
		                        @pMainCompNo = @sMainCompNo,             -- int
		                        @pIsReturnRID = 'N',           -- char(1)
		                        @pErrCode = @pErrCode OUTPUT, -- int
		                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;

		IF (SELECT COUNT(stre.RowID) FROM #sTmpReferrerExt stre WHERE stre.ExtType = 'TEL') > 0
		BEGIN
			SET @sXML = '';
			SELECT @sXML = (
				SELECT 
					stre.RowID,
					'REFERRER' AS wType,
					'' AS wUserLineGrp,
                    stre.DialCode AS wDialCode,
					stre.ExtValue AS wTel,
					'' AS wSMSGrp,
					0 AS wSeq,
					'N' AS wSunBinding,
                    stre.UpdBy AS wUpdBy,
					@sNow AS wUpdDt,
					'A' AS wStatus,
                    stre.RecordState,
					@sReferrerProfileRowId AS wReferrerRid
				FROM #sTmpReferrerExt stre
				WHERE stre.ExtType = 'TEL'
				FOR XML RAW('Record'), ROOT('DataSet')) 

			EXEC RollsMary.spa.SetUsrSMSTel @pXML = @sXML,                 -- xml
                      @pMainCompNo = @sMainCompNo,             -- int
                      @pNonceToken = '',            -- varchar(64)
                      @pErrCode = @pErrCode OUTPUT, -- int
                      @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
                      @pRtnTable = 'N'               -- char(1)

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END

		SELECT @sReferrerProfileRowId AS RowID

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
				COMMIT;
        END

	END TRY
    BEGIN CATCH
		DECLARE 
			@sErrorNum				INT ,
            @sCatchErrorMessage		NVARCHAR(4000) ,
            @xstate					INT ,
            @sProcedureName			VARCHAR(100) ,
            @sRtnCodeLog			INT ,
            @sErrMessageLog			NVARCHAR(4000),
			@sErrorMessage			NVARCHAR(4000);
        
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

	IF OBJECT_ID('tempdb..#sTmpReferrerProfile') IS NOT NULL
        DROP TABLE #sTmpReferrerProfile

	IF OBJECT_ID('tempdb..#sTmpReferrerID') IS NOT NULL
        DROP TABLE #sTmpReferrerID

	IF OBJECT_ID('tempdb..#sTmpReferrerExt') IS NOT NULL
        DROP TABLE #sTmpReferrerExt

	IF OBJECT_ID('tempdb..#sReferrerProfileRowId') IS NOT NULL
        DROP TABLE #sReferrerProfileRowId
END
GO
