SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetShareArticle] (
	/*
	Description:
	************
	SunSupreme 廣告分享  SP


	Remarks: 
	********
	
	
	Example Execution:
	******************
	
	DECLARE @pResultJson NVARCHAR(MAX),
			@pErrCode INT,
			@pErrMsg NVARCHAR(200);
	EXEC [spa].[SetShareArticle] @pBaseJson = N'{"LastUpdDT":null,"IsReturnResult":"Y","TestMode":0,"NonceToken":""}',                   -- nvarchar(max)
								  @pArticleRID = 3,                   -- bigint
								  @pResultJson = @pResultJson OUTPUT, -- nvarchar(max)
								  @pErrCode = @pErrCode OUTPUT,       -- int
								  @pErrMsg = @pErrMsg OUTPUT          -- nvarchar(200)
	
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pArticleRID	BIGINT,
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
	@sArticleJson					NVARCHAR(MAX),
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
			SELECT
			COUNT(1)
			FROM dbo.Article AS a
			WHERE a.RowID = @pArticleRID
			AND a.RecStatus = 'A'
		) = 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'找不到相關廣告';
			RAISERROR (@pErrMsg, 16, 1); 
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
                sdds.ShareCount + 1 AS ShareCount,
				sdds.ShowType,
                sdds.RecStatus,
                sdds.UpdBy,
				@sNow AS UpdDT,
				'U' AS RecordState
            FROM dbo.Article AS sdds
			WHERE sdds.RowID = @pArticleRID
			FOR JSON PATH
		);

		-- set Article
		INSERT INTO #sArticleReturnRID
		(
		    RowID
		)
		EXEC spa.SetArticle @pBaseJson = @pBaseJson,                   -- nvarchar(max)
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


END
GO
