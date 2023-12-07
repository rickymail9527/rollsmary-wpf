SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPersonProfileDtl]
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
			@sThisTableName		VARCHAR(50) = 'PersonProfileDtl', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)


	CREATE TABLE #sDataSet_SetPersonProfileDtl(
			RowNum INT,
			[RowID] [bigint] NOT NULL,
			[PersonProfileRID] [bigint] NOT NULL,
			[Email] [nvarchar] (50)  NOT NULL,
			[QQ] [varchar] (30)  NOT NULL,
			[Facebook] [nvarchar] (30)  NOT NULL,
			[WeChat] [nvarchar] (30)  NOT NULL,
			[Whatsapp] [varchar] (50)  NOT NULL,
			[LineID] [varchar] (50)  NOT NULL,
			[OtherSocialMedia] [nvarchar] (30)  NOT NULL,
			[ContactMethod] [varchar] (50)  NOT NULL,
			[IsNameCardProvided] [char] (1)  NOT NULL,
			[Occupation] [nvarchar] (50)  NOT NULL,
			[WorkPost] [nvarchar] (50)   NOT NULL,
			[BloodType] [varchar] (5)   NOT NULL,
			[Marriage] [varchar] (20)   NOT NULL,
			[Mainhand] [varchar] (5)   NOT NULL,
			[PreferenceContact] [nvarchar] (200)   NOT NULL,
			[Height] [int] NOT NULL,
			[Weight] [int] NOT NULL,
			[ShoeSize] [int] NOT NULL,
			[ClotherSize] [int] NOT NULL,
			[Measurements] [nvarchar] (200)  NOT NULL,
			[Education] [nvarchar] (50) NOT NULL,
			RecStatus CHAR(1) NOT NULL,
			ExpireDatetime DATETIME2(7)  NULL,
			TerminateDate DATETIME2(7)  NULL,
			UpdBy BIGINT NOT NULL,
			UpdDT DATETIME2(7) NOT NULL,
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

		INSERT INTO #sDataSet_SetPersonProfileDtl
		(
		    RowNum,
		    RowID,
		    PersonProfileRID,
		    Email,
		    QQ,
		    Facebook,
		    WeChat,
		    Whatsapp,
		    LineID,
		    OtherSocialMedia,
		    ContactMethod,
		    IsNameCardProvided,
		    Occupation,
		    WorkPost,
		    BloodType,
		    Marriage,
		    Mainhand,
		    PreferenceContact,
		    Height,
		    Weight,
		    ShoeSize,
		    ClotherSize,
		    Measurements,
		    Education,
			RecStatus ,
			ExpireDatetime ,
			TerminateDate,
			UpdBy,
			UpdDT ,
		    RecordState
		)		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID,
                PersonProfileRID,
                Email,
                QQ,
                Facebook,
                WeChat,
                Whatsapp,
                LineID,
                OtherSocialMedia,
                ContactMethod,
                IsNameCardProvided,
                Occupation,
                WorkPost,
                BloodType,
                Marriage,
                Mainhand,
                PreferenceContact,
                Height,
                Weight,
                ShoeSize,
                ClotherSize,
                Measurements,
                Education,
				RecStatus,
				ExpireDatetime,
				TerminateDate,
				UpdBy,
				UpdDT,
                RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',		
			[PersonProfileRID] [bigint] '$.PersonProfileRID',	
			[Email] [nvarchar] (50) '$.Email',	
			[QQ] [varchar] (30) '$.QQ',	
			[Facebook] [nvarchar] (30)  '$.Facebook',	
			[WeChat] [nvarchar] (30)  '$.WeChat',	
			[Whatsapp] [varchar] (50)  '$.Whatsapp',	
			[LineID] [varchar] (50)  '$.LineID',	
			[OtherSocialMedia] [nvarchar] (30) '$.OtherSocialMedia',	
			[ContactMethod] [varchar] (50) '$.ContactMethod',	
			[IsNameCardProvided] [char] (1)  '$.IsNameCardProvided',	
			[Occupation] [nvarchar] (50)  '$.Occupation',	
			[WorkPost] [nvarchar] (50)   '$.WorkPost',	
			[BloodType] [varchar] (5) '$.BloodType',	
			[Marriage] [varchar] (20)  '$.Marriage',	
			[Mainhand] [varchar] (5) '$.Mainhand',	
			[PreferenceContact] [nvarchar] (200)  '$.PreferenceContact',	
			[Height] [int] '$.Height',	
			[Weight] [int] '$.Weight',	
			[ShoeSize] [int] '$.ShoeSize',	
			[ClotherSize] [int] '$.ClotherSize',	
			[Measurements] [nvarchar] (200)  '$.Measurements',	
			[Education] [nvarchar] (50)'$.Education',	
			RecStatus CHAR(1) '$.RecStatus',	
			ExpireDatetime DATETIME2(7) '$.ExpireDatetime',
			TerminateDate DATETIME2(7) '$.TerminateDate',
			UpdBy BIGINT '$.UpdBy',	
			UpdDT DATETIME2(7) '$.UpdDT',	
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
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonProfileDtl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonProfileDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN
			
					INSERT INTO dbo.PersonProfileDtl
					(
					    PersonProfileRID,
					    Email,
					    QQ,
					    Facebook,
					    WeChat,
					    Whatsapp,
					    LineID,
					    OtherSocialMedia,
					    ContactMethod,
					    IsNameCardProvided,
					    Occupation,
					    WorkPost,
					    BloodType,
					    Marriage,
					    Mainhand,
					    PreferenceContact,
					    Height,
					    Weight,
					    ShoeSize,
					    ClotherSize,
					    Measurements,
					    Education,
					    RecStatus,
					    UpdBy,
					    UpdDT,
					    ExpireDatetime,
					    TerminateDate
					)															
					SELECT			
                       stppd.PersonProfileRID,
                       stppd.Email,
                       stppd.QQ,
                       stppd.Facebook,
                       stppd.WeChat,
                       stppd.Whatsapp,
                       stppd.LineID,
                       stppd.OtherSocialMedia,
                       stppd.ContactMethod,
                       stppd.IsNameCardProvided,
                       stppd.Occupation,
                       stppd.WorkPost,
                       stppd.BloodType,
                       stppd.Marriage,
                       stppd.Mainhand,
                       stppd.PreferenceContact,
                       stppd.Height,
                       stppd.Weight,
                       stppd.ShoeSize,
                       stppd.ClotherSize,
                       stppd.Measurements,
                       stppd.Education,
					   stppd.RecStatus,
					   stppd.UpdBy,
					   stppd.UpdDT,
					   stppd.ExpireDatetime,
					   stppd.TerminateDate
					FROM
						 #sDataSet_SetPersonProfileDtl AS stppd
					WHERE 
						RowNum = @sLoopStart

				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfileDtl WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						 ppd
					SET
                       ppd.PersonProfileRID =tmp.PersonProfileRID,
                       ppd.Email=tmp.Email,
                       ppd.QQ=tmp.QQ,
                       ppd.Facebook=tmp.Facebook,
                       ppd.WeChat=tmp.WeChat,
                       ppd.Whatsapp=tmp.Whatsapp,
                       ppd.LineID=tmp.LineID,
                       ppd.OtherSocialMedia=tmp.OtherSocialMedia,
                       ppd.ContactMethod=tmp.ContactMethod,
                       ppd.IsNameCardProvided=tmp.IsNameCardProvided,
                       ppd.Occupation=tmp.Occupation,
                       ppd.WorkPost=tmp.WorkPost,
                       ppd.BloodType=tmp.BloodType,
                       ppd.Marriage=tmp.Marriage,
                       ppd.Mainhand=tmp.Mainhand,
                       ppd.PreferenceContact=tmp.PreferenceContact,
                       ppd.Height=tmp.Height,
                       ppd.Weight=tmp.Weight,
                       ppd.ShoeSize=tmp.ShoeSize,
                       ppd.ClotherSize=tmp.ClotherSize,
                       ppd.Measurements=tmp.Measurements,
                       ppd.Education=tmp.Education,
					   ppd.RecStatus=tmp.RecStatus,
					   ppd.UpdBy=tmp.UpdBy,
					   ppd.UpdDT=tmp.UpdDT,
					   ppd.TerminateDate=tmp.TerminateDate,
					   ppd.ExpireDatetime=tmp.ExpireDatetime
					FROM dbo.PersonProfileDtl AS ppd
					INNER JOIN #sDataSet_SetPersonProfileDtl AS tmp 
						ON tmp.RowID = r.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonProfileDtl where RowNum = @sLoopStart) = 'D' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
			
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sDataSet_SetPersonProfileDtl		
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

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonProfileDtl') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonProfileDtl;
END
GO
