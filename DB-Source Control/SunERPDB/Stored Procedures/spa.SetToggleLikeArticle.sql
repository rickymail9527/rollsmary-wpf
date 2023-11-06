SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetToggleLikeArticle] (
	/*
	Description:
	************
	SunSupreme 讚好/unlike 廣告  SP


	Remarks: 
	********

	
	
	Example Execution:
	******************
	DECLARE @pResultJson1 NVARCHAR(MAX),
        @pErrCode1 INT,
        @pErrMsg1 NVARCHAR(200);
		EXEC spa.SetToggleLikeArticle @pBaseJson = N'{"LastUpdDT":null,"IsReturnResult":"Y","TestMode":0,"NonceToken":""}',                    -- nvarchar(max)
									   @pArticleRID = 1,                    -- bigint
									   @pDialCode = '852',                     -- varchar(5)
									   @pTel = '77777777',                          -- varchar(50)
									   @pResultJson = @pResultJson1 OUTPUT, -- nvarchar(max)
									   @pErrCode = @pErrCode1 OUTPUT,       -- int
									   @pErrMsg = @pErrMsg1 OUTPUT          -- nvarchar(200)
	
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pArticleRID	BIGINT,
	@pDialCode		VARCHAR(5),
	@pTel			VARCHAR(50),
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
	@sBaseJson						NVARCHAR(MAX),
	@sArticleJson					NVARCHAR(MAX),
	@sArticleLikeJson					NVARCHAR(MAX),
	@sIsReturnResult				CHAR(1),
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

	CREATE TABLE #sArticleLike(
		RowID		BIGINT,
		ArticleRID	BIGINT,
		DialCode	VARCHAR(5),
		Tel			VARCHAR(50),
		LikedTime	DATETIME2(7),
		UnlikedTime	DATETIME2(7),
		IsLiked		BIT,
		RecordState CHAR(1)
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
		-- checking 


		IF (
			SELECT COUNT(1) 
			FROM dbo.Article AS a 
			WHERE 
			a.RowID = @pArticleRID
			AND a.RecStatus = 'A'
		) = 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'找不到相關廣告';
			RAISERROR (@pErrMsg, 16, 1); 
		END

		IF (@pDialCode = '' OR @pTel = '')
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'輸入的電話資料冇效';
			RAISERROR (@pErrMsg, 16, 1); 
		END



		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF (
			SELECT COUNT(1) 
			FROM dbo.ArticleLike AS al 
			WHERE 
			al.ArticleRID = @pArticleRID
			AND
            al.DialCode = @pDialCode
			AND
            al.Tel = @pTel
		) = 0
		BEGIN
			INSERT INTO #sArticleLike
			(
			    RowID,
			    ArticleRID,
			    DialCode,
			    Tel,
			    LikedTime,
			    UnlikedTime,
			    IsLiked,
			    RecordState
			)
			SELECT
			0 AS RowID,
			@pArticleRID AS ArticleRID,
			@pDialCode AS DialCode,
			@pTel AS Tel,
			@sNow AS LikedTime,
			NULL AS UnlikedTime,
			1 AS IsLiked,
			'I' AS RecordState

		END
		ELSE
        BEGIN
			INSERT INTO #sArticleLike
			(
			    RowID,
			    ArticleRID,
			    DialCode,
			    Tel,
			    LikedTime,
			    UnlikedTime,
			    IsLiked,
			    RecordState
			)
			SELECT
			al.RowID,
            al.ArticleRID,
            al.DialCode,
            al.Tel,
            CASE 
				WHEN al.IsLiked = 0 THEN @sNow 
				ELSE al.LikedTime
			END AS LikedTime,
            CASE 
				WHEN al.IsLiked = 1 THEN @sNow 
				ELSE al.UnlikedTime
			END AS UnlikedTime,
            CASE 
				WHEN al.IsLiked = 0 THEN 1
				ELSE 0
			END AS IsLiked,
			'U' AS RecordState
			FROM dbo.ArticleLike AS al
			WHERE 
			al.ArticleRID = @pArticleRID
			AND
            al.DialCode = @pDialCode
			AND
            al.Tel = @pTel

		END

		SET @sArticleLikeJson = ''
		SELECT @sArticleLikeJson = (
			SELECT
			RowID,
            ArticleRID,
            DialCode,
            Tel,
            LikedTime,
            UnlikedTime,
            IsLiked,
            RecordState
			FROM #sArticleLike
			FOR JSON PATH
		);

		-- set Article
		INSERT INTO #sArticleReturnRID
		(
		    RowID
		)
		EXEC spa.SetArticleLike @pBaseJson = @pBaseJson,                   -- nvarchar(max)
		                    @pJson = @sArticleLikeJson,                       -- nvarchar(max)
		                    @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
		                    @pErrCode = @pErrCode OUTPUT,       -- int
		                    @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)

		-- update count in Article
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
                CASE 
					WHEN al.IsLiked = 1 
					THEN sdds.LikeCount + 1 
					ELSE sdds.LikeCount - 1 
				END AS LikeCount,
                sdds.ShareCount,
				sdds.ShowType,
                sdds.RecStatus,
                sdds.UpdBy,
				@sNow AS UpdDT,
				'U' AS RecordState
            FROM dbo.Article AS sdds
			INNER JOIN dbo.ArticleLike AS al
				ON sdds.RowID = al.ArticleRID
			WHERE 
			sdds.RowID = @pArticleRID
			AND  
			al.DialCode = @pDialCode
			AND
            al.Tel = @pTel
			FOR JSON PATH
		);

		SET @sBaseJson = [dbo].[fnModifyIsReturnResult](@pBaseJson, 'N')
		EXEC spa.SetArticle @pBaseJson = @sBaseJson,                   -- nvarchar(max)
		                    @pJson = @sArticleJson,                       -- nvarchar(max)
		                    @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
		                    @pErrCode = @pErrCode OUTPUT,       -- int
		                    @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
		

		IF @pErrCode > 0
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);     
		END	

		SET @pResultJson = ( SELECT RowID FROM #sArticleReturnRID FOR JSON PATH);
		
		IF @sIsReturnResult = 'Y' BEGIN
			
			SELECT
            a.RowID AS ArticleRID,
			a.LikeCount,
			al.IsLiked
			FROM dbo.Article AS a
			INNER JOIN dbo.ArticleLike al
				ON a.RowID = al.ArticleRID
			WHERE
            al.DialCode = @pDialCode
			AND
            al.Tel = @pTel
			AND
            al.ArticleRID = @pArticleRID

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


END
GO
