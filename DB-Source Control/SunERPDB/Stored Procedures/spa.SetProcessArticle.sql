SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessArticle] (

	/*
	
	DECLARE @pResultJson1 NVARCHAR(MAX),
			@pErrCode1 INT,
			@pErrMsg1 NVARCHAR(200);
	EXEC [spa].[SetProcessShoppingCartDtl] @pBaseJson = N'{"IsReturnResult":"Y","TestMode":0,"NonceToken":"","LastUpdDT":null}',                    -- nvarchar(max)
										   @pDtlJson = N'[{"RowID":0,"ShoppingCartRID":1,"BookingType":"LIMO","Point":200,"OrderJson":[{"LimoJson":[{"BookingDT":"2021-05-29T11:20:00+08:00","PassengerNum":3,"Remark":"testt4"}],"LimoDtlJson":[{"PointName":"星際酒店","Longitude":0.123,"Latitude":23.454,"SeqNo":1},{"PointName":"xx酒店","Longitude":1.123,"Latitude":23.454,"SeqNo":2}]}],"RecStatus":"A"}]',                     -- nvarchar(max)
										   @pMemberRID = 1,                     -- bigint
										   @pResultJson = @pResultJson1 OUTPUT, -- nvarchar(max)
										   @pErrCode = @pErrCode1 OUTPUT,       -- int
										   @pErrMsg = @pErrMsg1 OUTPUT          -- nvarchar(200)
										   SELECT @pErrCode1 , @pErrMsg1

	*/
	
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pContentJson	NVARCHAR(MAX),
	@pOperationType  VARCHAR(20),  -- 'INSERT'/'UPDATE'/'DELETE'
	@pDeleteArticleRID		BIGINT, -- @pOperationType = 'DELETE' 時 先PASS
	@pResultJson	NVARCHAR(MAX) OUTPUT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sBeginTranCount				INT = 0,
		@sNow							DATETIME2(7) = [dbo].[fnUTC8Now](),		
		@sArticleRowID					BIGINT,
		@sArticleJson					NVARCHAR(MAX),
		@pArticleResultJson				NVARCHAR(MAX),
		@sArticleContentJson			NVARCHAR(MAX),
		@sArticleContentResultJson		NVARCHAR(MAX),
		@sArticleFileJson				NVARCHAR(MAX),
		@sArticleFileResultJson			NVARCHAR(MAX),
		@sIsReturnResult				CHAR(1),
		@sLoopStart BIGINT=1 ,
		@sTestMode						INT = 0 -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test

	SET @sBeginTranCount = @@TRANCOUNT;

	SELECT 
		@pErrCode = 0,
		@pErrMsg = '';
	-- 

	-- Article
	CREATE TABLE #sArticleReturnRID ( 
	    RowID		BIGINT
	)

	CREATE TABLE #sArticleContentReturnRID ( 
	    RowID		BIGINT
	)

	CREATE TABLE #sArticleFileReturnRID ( 
	    RowID		BIGINT
	)
	
	CREATE TABLE #sArticle_DataSet(
		RowID			BIGINT,
		StartShowTime	DATETIME2(7), 
		EndShowTime		DATETIME2(7), 
		SeqNo			INT, 
		IsShown			BIT, 
		IsBanner		BIT, 
		IsPopup			BIT, 
		IsPublic		BIT, 
		LikeCount		INT, 
		ShareCount		INT, 
		ShowType		VARCHAR(20),
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #sArticleContent_DataSet(	 													  
		RowNum BIGINT IDENTITY(1,1),
		RowID			BIGINT, 
		ArticleRID		BIGINT, 
		Title			NVARCHAR(100), 
		SubTitle		NVARCHAR(100), 
		LangCode		VARCHAR(10), 
		RecContent		NVARCHAR(MAX), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT,
		FileJson		NVARCHAR(max),
		RecordState		VARCHAR(1)
	)

	CREATE TABLE #sArticleFile_DataSet(
		RowID			BIGINT, 
		ArticleRID		BIGINT,
		LangCode		VARCHAR(10),
		DocName			NVARCHAR(100),
		[Ordinal] [INT],
		FileSize		INT, 
		FileType		VARCHAR(20), 
		FileCategory	VARCHAR(50),
		RecStatus		CHAR(1),
		UpdBy			BIGINT,
		RecordState		VARCHAR(1)
	)

	SELECT *
    INTO #BaseJsonDataTable
    FROM dbo.fnGetBaseJson(@pBaseJson);

	IF EXISTS (SELECT 1 FROM #BaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
		@sIsReturnResult = ISNULL(b.IsReturnResult, 'N'),
        @sTestMode = ISNULL(b.TestMode, 0)
        FROM #BaseJsonDataTable b;
    END;


	

	BEGIN TRY
		-- checking first part 
		-- check @OperationType && @pDelelteRowID
		IF @pOperationType NOT IN ('INSERT','UPDATE','DELETE')
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = N'操作類別冇效';
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF @pOperationType = 'DELETE' AND @pDeleteArticleRID <= 0
		BEGIN
			SET @pErrCode = 1002;
			SET @pErrMsg = N'刪除記錄時需輸入 DeleteArticleRID';
			RAISERROR(@pErrMsg, 11, 1);
		END




		-- dataSet
		IF @pOperationType IN ('INSERT','UPDATE')
		BEGIN
			INSERT INTO #sArticle_DataSet
			(
				RowID,
				StartShowTime,
				EndShowTime,
				SeqNo,
				IsShown,
				IsBanner,
				IsPopup,
				IsPublic,
				LikeCount,
				ShareCount,
				ShowType,
				RecStatus,
				UpdBy,
				RecordState
			)
			SELECT
				RowID,
				StartShowTime,
				EndShowTime,
				SeqNo,
				IsShown,
				IsBanner,
				IsPopup,
				IsPublic,
				LikeCount,
				ShareCount,
				ShowType,
				RecStatus,
				UpdBy,
				RecordState
			FROM OPENJSON(@pJson)
			WITH(
				RowID			BIGINT			'$.RowID', 
				StartShowTime	DATETIME2(7)	'$.StartShowTime', 
				EndShowTime		DATETIME2(7)	'$.EndShowTime', 
				SeqNo			INT				'$.SeqNo', 
				IsShown			BIT				'$.IsShown', 
				IsBanner		BIT				'$.IsBanner', 
				IsPopup			BIT				'$.IsPopup', 
				IsPublic		BIT				'$.IsPublic', 
				LikeCount		INT				'$.LikeCount', 
				ShareCount		INT				'$.ShareCount', 
				ShowType		VARCHAR(20)		'$.ShowType',
				RecStatus		CHAR(1)			'$.RecStatus', 
				UpdBy			BIGINT			'$.UpdBy', 
				RecordState		VARCHAR(1)
			)

			INSERT INTO #sArticleContent_DataSet
			(
				RowID,
				ArticleRID,
				Title,
				SubTitle,
				LangCode,
				RecContent,
				RecStatus,
				UpdBy,
				FileJson,
				RecordState
			)
			SELECT 
				RowID,
				ArticleRID,
				Title,
				SubTitle,
				LangCode,
				RecContent,
				RecStatus,
				UpdBy,
				FileJson,
				RecordState 
			FROM OPENJSON(@pContentJson)
			WITH (
				RowID			BIGINT			'$.RowID', 
				ArticleRID		BIGINT			'$.ArticleRID', 
				Title			NVARCHAR(100)	'$.Title', 
				SubTitle		NVARCHAR(100)	'$.SubTitle', 
				LangCode		VARCHAR(10)		'$.LangCode', 
				RecContent		NVARCHAR(MAX)	'$.RecContent', 
				RecStatus		CHAR(1)			'$.RecStatus', 
				UpdBy			BIGINT			'$.UpdBy',		 				
				fileJson nvarchar(max) AS JSON,		
				RecordState		VARCHAR(1)
			)


		   	IF (SELECT COUNT(1) FROM #sArticleContent_DataSet) > 0 BEGIN 		 

			DECLARE @pArticleContentRID BIGINT;
			SET @sLoopStart =1   

			WHILE (@sLoopStart<=(SELECT MAX(sdsrac.RowNum)FROM #sArticleContent_DataSet
			AS sdsrac  )) BEGIN
				  DECLARE @sFileJson NVARCHAR(max) =(SELECT FileJson FROM 	#sArticleContent_DataSet WHERE RowNum=@sLoopStart)

				  DECLARE @sUpdBy BIGINT =	(SELECT UpdBy FROM 	#sArticleContent_DataSet WHERE RowNum=@sLoopStart)
					INSERT INTO #sArticleFile_DataSet
					(
						RowID,
						ArticleRID,
						LangCode,
						Ordinal,
						DocName,
						FileSize,
						FileType,
						FileCategory,
						RecStatus,
						UpdBy,
						RecordState
					)
					SELECT 
						RowID,
						ArticleRID,
						LangCode,
						Ordinal,
						DocName,
						FileSize,
						FileType,
						FileCategory,
						RecStatus,
						@sUpdBy UpdBy,
						RecordState 
					FROM OPENJSON(@sFileJson)
					WITH (
						RowID			BIGINT			'$.RowID', 
						ArticleRID		BIGINT			'$.ArticleRID', 
						LangCode		VARCHAR(10)		'$.LangCode', 
						DocName			NVARCHAR(100)	'$.DocName', 
						[Ordinal]       [INT] 	'$.Ordinal',
						FileSize		INT				'$.FileSize', 
						FileType		VARCHAR(20)		'$.FileType', 
						FileCategory	VARCHAR(50)		'$.FileCategory', 
						RecStatus		CHAR(1)			'$.RecStatus', 
						UpdBy			BIGINT			'$.UpdBy',
						RecordState		VARCHAR(1)
					)

							 
				  SET @sLoopStart=@sLoopStart+1
				  END
				  

			END


				  /*
			INSERT INTO #sArticleFile_DataSet
			(
				RowID,
				ArticleRID,
				LangCode,
				DocName,
				FileSize,
				FileType,
				FileCategory,
				RecStatus,
				UpdBy,
				RecordState
			)
			SELECT 
				RowID,
				ArticleRID,
				LangCode,
				DocName,
				FileSize,
				FileType,
				FileCategory,
				RecStatus,
				UpdBy,
				RecordState 
			FROM OPENJSON(@pFileJson)
			WITH (
				RowID			BIGINT			'$.RowID', 
				ArticleRID		BIGINT			'$.ArticleRID', 
				LangCode		VARCHAR(10)		'$.LangCode', 
				DocName			NVARCHAR(100)	'$.DocName', 
				FileSize		INT				'$.FileSize', 
				FileType		VARCHAR(20)		'$.FileType', 
				FileCategory	VARCHAR(50)		'$.FileCategory', 
				RecStatus		CHAR(1)			'$.RecStatus', 
				UpdBy			BIGINT			'$.UpdBy',
				RecordState		VARCHAR(1)
			)
					*/


			-- checking part 2
			-- Check in INSERT/UPDATE only 
			-- 1. if any dataset table from json is empty
			IF (SELECT COUNT(1) FROM #sArticle_DataSet) = 0 OR (SELECT COUNT(1) FROM #sArticleContent_DataSet) = 0 OR (SELECT COUNT(0) FROM #sArticleFile_DataSet) = 0
			BEGIN
				SET @pErrCode = 2001;
				SET @pErrMsg = N'所輸入的JSON 資料不能為空';
				RAISERROR(@pErrMsg, 11, 1);

			END

			IF (SELECT COUNT(0) FROM #sArticleContent_DataSet AS sacds WHERE sacds.Title = N'' ) > 0
			BEGIN
				SET @pErrCode = 2002;
				SET @pErrMsg = N'所輸入的標題不能為空';
				RAISERROR(@pErrMsg, 11, 1);

			END

			IF (SELECT COUNT(0) FROM #sArticleContent_DataSet AS sacds WHERE sacds.SubTitle = N'' ) > 0 
			BEGIN
				SET @pErrCode = 2003;
				SET @pErrMsg = N'所輸入的副標題不能為空';
				RAISERROR(@pErrMsg, 11, 1);
			END


			IF (SELECT COUNT(0) FROM #sArticleContent_DataSet AS sacds WHERE sacds.RecContent = N'' ) > 0 
			BEGIN
				SET @pErrCode = 2004;
				SET @pErrMsg = N'所輸入的廣告內容不能為空';
				RAISERROR(@pErrMsg, 11, 1);
			END

			-- check lookUpItem SUPREME_LANG
			IF ((
				SELECT COUNT(0) 
				FROM dbo.LookUpItem AS lui 
				INNER JOIN #sArticleContent_DataSet AS sacds
					ON lui.RecCode = sacds.LangCode
				WHERE 
				lui.RecType = 'SUPREME_LANG'
				AND lui.RecStatus = 'A'
			) < (
				SELECT COUNT(0)
				FROM #sArticleContent_DataSet AS sacds
			)) OR
			((SELECT COUNT(0) 
				FROM dbo.LookUpItem AS lui 
				INNER JOIN #sArticleFile_DataSet AS safds
					ON lui.RecCode = safds.LangCode
				WHERE 
				lui.RecType = 'SUPREME_LANG'
				AND lui.RecStatus = 'A'
			) < (
				SELECT COUNT(0)
				FROM #sArticleFile_DataSet AS safds
			))
			BEGIN
				SET @pErrCode = 2005;
				SET @pErrMsg = N'所輸入的語言代號無效';
				RAISERROR(@pErrMsg, 11, 1);
			END

			-- check if preivew file is absent
			IF 
			@pOperationType = 'INSERT' AND
			(	
				SELECT COUNT(0) FROM #sArticleFile_DataSet AS safds 
				WHERE safds.FileCategory = 'PREVIEW'
			) = 0
			BEGIN
				SET @pErrCode = 2006;
				SET @pErrMsg = N'首頁banner資源 不能為空';
				RAISERROR(@pErrMsg, 11, 1);

			END

			-- 
			IF (
				SELECT
				COUNT (0)
				FROM #sArticleFile_DataSet AS safds
				WHERE safds.DocName = ''
			) > 0 
			BEGIN
				SET @pErrCode = 2007;
				SET @pErrMsg = N'媒體檔案名稱 不能為空';
				RAISERROR(@pErrMsg, 11, 1);
			END

			-- fileType checking

			IF (
				SELECT
				COUNT(1)
				FROM #sArticle_DataSet AS sads
				WHERE sads.IsPopup = 1
			) > 0
			AND (
				SELECT
				COUNT(1)
				FROM #sArticleFile_DataSet AS safds
				WHERE safds.FileType NOT IN ('picture','gif')
			) > 0
			BEGIN
				SET @pErrCode = 2008;
				SET @pErrMsg = N'查數易啟動廣告 只能上載圖片';
				RAISERROR(@pErrMsg, 11, 1);

			END


			IF (
				SELECT
				COUNT(1)
				FROM #sArticleFile_DataSet AS safds
				WHERE safds.FileType NOT IN ('picture','gif','video')
			) > 0 
			BEGIN
				SET @pErrCode = 2009;
				SET @pErrMsg = N'有媒體檔案類型輸入錯誤';
				RAISERROR(@pErrMsg, 11, 1);
			END

			IF (
				SELECT
				COUNT(1)
				FROM #sArticle_DataSet AS sads
				WHERE sads.StartShowTime > sads.EndShowTime
			) > 0
			BEGIN
				SET @pErrCode = 2010;
				SET @pErrMsg = N'開始時間不能大於截止時間';
				RAISERROR(@pErrMsg, 11, 1);

			END

		END

		



		IF @pOperationType = 'DELETE'
		BEGIN
			-- Article Delete
			INSERT INTO #sArticle_DataSet
			(
			    RowID,
			    StartShowTime,
			    EndShowTime,
			    SeqNo,
			    IsShown,
			    IsBanner,
			    IsPopup,
			    IsPublic,
			    LikeCount,
			    ShareCount,
			    ShowType,
			    RecStatus,
			    UpdBy,
			    RecordState
			)
			SELECT
			a.RowID,
            a.StartShowTime,
            a.EndShowTime,
            a.SeqNo,
            a.IsShown,
            a.IsBanner,
            a.IsPopup,
            a.IsPublic,
            a.LikeCount,
            a.ShareCount,
            a.ShowType,
            'T' AS RecStatus,
            a.UpdBy,
			'D' AS RecordState
			FROM dbo.Article AS a 
			WHERE RowID = @pDeleteArticleRID

			-- ArticelContent delete 
			INSERT INTO #sArticleContent_DataSet
			(
			    RowID,
			    ArticleRID,
			    Title,
			    SubTitle,
			    LangCode,
			    RecContent,
			    RecStatus,
			    UpdBy,		   				
			    RecordState
			)
			SELECT
			ac.RowID,
            ac.ArticleRID,
            ac.Title,
            ac.SubTitle,
            ac.LangCode,
            ac.RecContent,
            'T' AS RecStatus,
            ac.UpdBy,
            'D' AS RecordState
			FROM dbo.ArticleContent AS ac
			WHERE ArticleRID = @pDeleteArticleRID

			-- ArticleFile Delete
			INSERT INTO #sArticleFile_DataSet
			(
			    RowID,
			    ArticleRID,
			    LangCode,
			    DocName,
			    FileSize,
			    FileType,
			    FileCategory,
			    RecStatus,
			    UpdBy,
			    RecordState
			)
			SELECT
			af.RowID,
            af.ArticleRID,
            af.LangCode,
            af.DocName,
            af.FileSize,
            af.FileType,
            af.FileCategory,
            'T' AS RecStatus,
            af.UpdBy,
            'D' AS RecordState
			FROM dbo.ArticleFile AS af
			WHERE af.ArticleRID = @pDeleteArticleRID


		END






		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END


		SET @sArticleJson = ''
		SELECT @sArticleJson = (
			SELECT
				sdds.RowID,
                sdds.StartShowTime,
                sdds.EndShowTime,
                sdds.SeqNo,
                sdds.IsShown,
                sdds.IsBanner,
                sdds.IsPopup,
                sdds.IsPublic,
                sdds.LikeCount,
                sdds.ShareCount,
				sdds.ShowType,
                sdds.RecStatus,
                sdds.UpdBy,
				@sNow AS UpdDT,
				CASE WHEN @pOperationType = 'DELETE'
					THEN sdds.RecordState
					ELSE
					CASE WHEN sdds.RowID <> 0 
						THEN 'U' 
						ELSE 'I' 
					END
				END AS RecordState
            FROM #sArticle_DataSet sdds
			FOR JSON PATH
		);

		-- set Article
		INSERT INTO #sArticleReturnRID
		(
		    RowID
		)
		EXEC spa.SetArticle @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                    @pJson = @sArticleJson,                       -- nvarchar(max)
		                    @pResultJson = @pArticleResultJson OUTPUT, -- nvarchar(max)
		                    @pErrCode = @pErrCode OUTPUT,       -- int
		                    @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

		IF @pErrCode > 0
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	
		
		SELECT TOP 1 @sArticleRowID = sarr.RowID FROM #sArticleReturnRID sarr		
		
		UPDATE sacds SET sacds.ArticleRID = @sArticleRowID
		FROM #sArticleContent_DataSet sacds
		WHERE sacds.ArticleRID = 0

		UPDATE safds SET safds.ArticleRID = @sArticleRowID
		FROM #sArticleFile_DataSet safds
		WHERE safds.ArticleRID = 0

		-- set Article Content
		SET @sArticleContentJson = ''
		SELECT @sArticleContentJson = (
			SELECT
				sacds.RowID,
                sacds.ArticleRID,
                sacds.Title,
                sacds.SubTitle,
                sacds.LangCode,
                sacds.RecContent,
                sacds.RecStatus,
                sacds.UpdBy,
				@sNow AS UpdDT,
				CASE WHEN @pOperationType = 'DELETE'
					THEN sacds.RecordState
					ELSE
					CASE WHEN sacds.RowID <> 0 
						THEN 'U' 
						ELSE 'I' 
				END
				END AS RecordState
            FROM #sArticleContent_DataSet sacds
			FOR JSON PATH
		);

		INSERT INTO #sArticleContentReturnRID
		(
		    RowID
		)
		EXEC spa.SetArticleContent @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                           @pJson = @sArticleContentJson,                       -- nvarchar(max)
		                           @pResultJson = @sArticleContentResultJson OUTPUT, -- nvarchar(max)
		                           @pErrCode = @pErrCode OUTPUT,       -- int
		                           @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

		IF @pErrCode > 0
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	

		
		-- set Article File
		SET @sArticleFileJson = ''
		SELECT @sArticleFileJson = (
			SELECT
				safds.RowID,
                safds.ArticleRID,
                safds.LangCode,
				safds.Ordinal,
                safds.DocName,
                safds.FileSize,
                safds.FileType,
                safds.FileCategory,
                safds.RecStatus,
                safds.UpdBy,
				@sNow AS UpdDT,
				CASE WHEN @pOperationType = 'DELETE'
					THEN safds.RecordState
					ELSE
					CASE WHEN safds.RowID <> 0 
						THEN 'U' 
						ELSE 'I' 
				END
				END AS RecordState
            FROM #sArticleFile_DataSet safds
			FOR JSON PATH
		);

		INSERT INTO #sArticleFileReturnRID
		(
		    RowID
		)
		EXEC spa.SetArticleFile @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                        @pJson = @sArticleFileJson,                       -- nvarchar(max)
		                        @pResultJson = @sArticleFileResultJson OUTPUT, -- nvarchar(max)
		                        @pErrCode = @pErrCode OUTPUT,       -- int
		                        @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

		IF @pErrCode > 0
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	

		--Return
		SET @pResultJson = ( SELECT RowID FROM #sArticleReturnRID FOR JSON PATH);
		
		IF @sIsReturnResult = 'Y' BEGIN
			SELECT
			RowID
			FROM #sArticleReturnRID
		END



		IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0
        BEGIN
            IF @sTestMode = 1
            BEGIN
                ROLLBACK;
            END
            ELSE
            BEGIN
                COMMIT;
            END
        END
	END TRY
	BEGIN CATCH
		DECLARE 
        @sErrorNum int,
        @sCatchErrorMessage nvarchar(4000),
        @xstate int,
        @sProcedureName varchar(100),
        @sRtnCodeLog int,
        @sErrMessageLog nvarchar(4000)
        
        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)
	
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END
            
        IF @pErrMsg = '' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			----ErrorMsg Handling
			--SET @pErrMsg = CONCAT('(', @pErrCode, ') ', @sCatchErrorMessage)
			--IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			--EXEC util.SetErrMsg 			
			--		@pErrCode = @pErrCode,			-- int
			--		@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

			---- Write Log
			--EXEC [util].[WriteErrorLog] @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

			-- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW
	END CATCH



	IF object_id('tempdb..#sReturnRID') IS NOT NULL
		DROP TABLE #sReturnRID
	IF object_id('tempdb..#sArticle_DataSet') IS NOT NULL
		DROP TABLE #sArticle_DataSet
	IF object_id('tempdb..#sShoppingCartRID') IS NOT NULL
		DROP TABLE #sShoppingCartRID
	-- 

END
GO
