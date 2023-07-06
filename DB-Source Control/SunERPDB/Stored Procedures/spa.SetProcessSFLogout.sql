SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSFLogout](
	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC [spa].[SetProcessSFLogout] @pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	*/
	@pErrCode					INT = 0 OUTPUT,
	@pErrMsg					NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	--/*
	DECLARE @sMainCompNo		INT = 95,
			@sQueXML			XML

	BEGIN TRY
		IF (
			SELECT COUNT(1) 
			FROM dbo.FinAppRefreshToken fart
			WHERE fart.RecStatus = 'A'
			AND fart.ExpireDateTime <= dbo.fnUTC8Now()
		) > 0
		BEGIN
			DECLARE @CurrentIndexTran bigint,
				@TotalCountTran BIGINT;

			SELECT ROW_NUMBER() OVER (ORDER BY fart.RowID) AS RowNumber,
				fart.RowID,
				fart.DialCode,
				fart.Tel,
				fart.AppType
			INTO #sExpireTokenLst
			FROM dbo.FinAppRefreshToken fart
			WHERE fart.RecStatus = 'A'
			AND fart.ExpireDateTime <= dbo.fnUTC8Now()

			SELECT @CurrentIndexTran = 1, @TotalCountTran = COUNT(1) FROM #sExpireTokenLst

			WHILE @CurrentIndexTran <= @TotalCountTran
			BEGIN
				SELECT @sQueXML = (
						SELECT setl.DialCode,
                               setl.Tel,
                               setl.AppType
						FROM #sExpireTokenLst setl
						WHERE setl.RowNumber = @CurrentIndexTran
						FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC [RollsMary].[spa].[SetQueProcs] 'SF_LOGOUT', @sQueXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;


				SET @CurrentIndexTran = @CurrentIndexTran + 1
			END

			--UPDATE fart
			--SET fart.RecStatus = 'T',
			--	fart.ExpireReasonCd = '1016',
			--	fart.UpdDT = dbo.fnUTC8Now()
			--FROM dbo.FinAppRefreshToken fart
			--INNER JOIN #sExpireTokenLst setl
			--	ON setl.RowID = fart.RowID

		END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	--*/
END 



GO
