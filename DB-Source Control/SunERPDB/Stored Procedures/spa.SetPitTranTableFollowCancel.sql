SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranTableFollowCancel]
	@pXML					XML,
	@pUpdBy					BIGINT,
    @pMainCompNo			INT,
	@pTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
		@sPitTranTableFollowXML XML; -- prepare XML variable

	CREATE TABLE #sPitTranTableFollowRID(
		RowID				BIGINT
	)


	INSERT INTO	#sPitTranTableFollowRID
	(
	    RowID
	)
	SELECT
	RowID			= T.tmp.value('@RowID', 'BIGINT')
	FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END		

		SET @sPitTranTableFollowXML = ''

		-- get the original records by their RowIDs
		-- no need the check for its RecStatus, coz it should be 'A'
		;WITH cteTempPitTranTableFollow AS(
			SELECT 
			pttf.RowID,
            pttf.CompNo,
            pttf.CageCodeIn,
            pttf.CrtTimestamp,
            pttf.TableRID,
            pttf.FollowBy,
            pttf.RecStatus,
            pttf.StartDT,
            pttf.UpdBy,
            pttf.UpdDT 
			FROM dbo.PitTranTableFollow pttf
			INNER JOIN #sPitTranTableFollowRID spttfr
				ON pttf.RowID = spttfr.RowID
		)
		SELECT @sPitTranTableFollowXML = (
			SELECT
				0 AS RowID,
				ctpttf.CompNo,
				ctpttf.CageCodeIn,
				ctpttf.CrtTimestamp,
				ctpttf.TableRID,
				ctpttf.FollowBy,
				'T' AS RecStatus,
				@sUpdDt AS StartDT,
				@pUpdBy AS UpdBy,
				@sUpdDt AS UpdDT,
				'I'	AS RecordState
				FROM cteTempPitTranTableFollow ctpttf
				FOR XML RAW('Record'),
						ROOT('DataSet'));

		EXEC spa.SetPitTranTableFollow @pXML = @sPitTranTableFollowXML,                 -- xml
		                               @pMainCompNo = @pMainCompNo,             -- int
		                               @pTestMode = 0,               -- int
		                               @pNonceToken = NULL,            -- varchar(64)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
  


       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
	DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
		SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
       IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;        
        -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sErrorMessage, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
        END CATCH;



		IF OBJECT_ID('tempdb..#sPitTranTableFollowRID') IS NOT NULL
		DROP TABLE #sPitTranTableFollowRID

END


GO
