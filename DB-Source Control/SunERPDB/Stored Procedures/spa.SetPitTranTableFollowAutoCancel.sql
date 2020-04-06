SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranTableFollowAutoCancel]
	@pCompNo INT,
	@pCageCodeIn	VARCHAR(14),
	@pFollowBy		BIGINT,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
		@sPitTranTableFollowXML XML; -- prepare XML variable

	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
		
        SET @sPitTranTableFollowXML = ''

		-- get Last records with 'A' of different TableRID in the cage
		-- cte 
		;WITH cteTempPitTranTableFollow AS(
			SELECT 
			ROW_NUMBER() OVER(PARTITION BY pttf.TableRID ORDER BY pttf.CrtTimestamp DESC) AS RowNum, 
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
			WHERE
			pttf.CompNo = @pCompNo
			AND
			pttf.CageCodeIn = @pCageCodeIn
			AND
			pttf.FollowBy = @pFollowBy
			AND
			pttf.RecStatus = 'A'
		), 
		-- this table is used to get the  Last records with RecStatus 'A' of different TableRID
		cteLastPitTranTableFollow AS (
			SELECT 
			ctpttra.RowID,
            ctpttra.CompNo,
            ctpttra.CageCodeIn,
            ctpttra.CrtTimestamp,
            ctpttra.TableRID,
            ctpttra.FollowBy,
            ctpttra.RecStatus,
            ctpttra.StartDT,
            ctpttra.UpdBy,
            ctpttra.UpdDT 
			FROM cteTempPitTranTableFollow ctpttra
			WHERE ctpttra.RowNum = 1
		)
		SELECT @sPitTranTableFollowXML = (
			SELECT
			0 AS RowID,
            clpttf.CompNo,
            clpttf.CageCodeIn,
            clpttf.CrtTimestamp,
            clpttf.TableRID,
            clpttf.FollowBy,
            'T' AS RecStatus,
            @sUpdDt AS StartDT,
            @pFollowBy AS UpdBy,
            @sUpdDt AS UpdDT,
			'I'	AS RecordState
			FROM cteLastPitTranTableFollow clpttf
			FOR XML RAW('Record'),
					ROOT('DataSet'));


		EXEC spa.SetPitTranTableFollow @pXML = @sPitTranTableFollowXML,                 -- xml
		                               @pMainCompNo = @pMainCompNo,             -- int
		                               @pTestMode = 0,               -- int
		                               @pNonceToken = NULL,            -- varchar(64)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		-- unused logic commented on 24/06/2019
		--UPDATE pttf
		--SET 
		--pttf.RecStatus = 'T',
		--pttf.UpdBy = @pFollowBy,
		--pttf.UpdDT = @sUpdDt
		--FROM
		--dbo.PitTranTableFollow pttf
		--WHERE
		--pttf.CompNo = @pCompNo
		--AND
		--pttf.CageCodeIn = @pCageCodeIn
		--AND
		--pttf.FollowBy = @pFollowBy
		--AND
		--pttf.RecStatus = 'A'
       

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
END


GO
