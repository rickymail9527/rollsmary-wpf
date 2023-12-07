SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetCancelAppointmentPitRequest]
	/*
		Finance App
		13.7 Set Cancel Appointment Pit Request  戶口交易-取消戶口預約服務
		
		exec [apiSet].[Finance_SetCancelAppointmentPitRequest]
			N'[{"uuid":"20200908084026087_9700_PIT","cancelReason":"123"},{"uuid":"20200514143511660_8000_PIT","cancelReason":"456"}]', 
			 0, ''

		exec [apiSet].[Finance_SetCancelAppointmentPitRequest]
			N'[{"uuid":"20200930120024387_9700_PIT","cancelReason":"123"}]', 
			 0, ''
	*/
	@pBaseJson		NVARCHAR(MAX),
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT

AS
BEGIN
	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.
	SET NOCOUNT ON;
    

    SET @pErrCode = 0;
    SET @pErrMsg  = '';

	/*DBML*/
	--DECLARE  @sRtnLst AS TABLE(
	--	RecCount  BIGINT
	--)
	--SELECT * FROM @sRtnLst RETURN
	/*DBML*/

    DECLARE  
        @sBeginTranCount INT          = 0,               
        @sUpdDT          DATETIME2(7) = dbo.fnUTC8Now(),
		@sMainCompNo     INT		  = 99,
		@sRecCount		 INT		  = 0

    SET @sBeginTranCount = @@trancount;
		
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY UUID), 
	    *
	INTO
	    #sDataSet_SubData
	FROM OPENJSON(@pBaseJson) 
	WITH (
		uuid			NVARCHAR(100),
		cancelReason	NVARCHAR(2000)
	)



    BEGIN TRY

		/* Checking */
		SET @sRecCount = (SELECT COUNT(UUID) FROM #sDataSet_SubData);

		IF (SELECT COUNT(temp.UUID) 
			FROM (SELECT fapr.UUID 
					FROM dbo.FinanceAppsPitRequest fapr
					INNER JOIN  #sDataSet_SubData t ON t.uuid = fapr.UUID
					WHERE RequestType	= 'APPOINTMENT'
							AND RecStatus <> 'T'
					GROUP BY fapr.UUID)AS temp
			) <> @sRecCount 
		BEGIN
			SET @pErrCode = 1006;
			SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
			RAISERROR(@pErrMsg,16,1);
		END


        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN		

			UPDATE dbo.FinanceAppsPitRequest
			SET RecStatus = 'T',
				UpdBy = 1000000000,
				UpdDT = @sUpdDT
			FROM dbo.FinanceAppsPitRequest fapr
				INNER JOIN #sDataSet_SubData sil ON fapr.UUID = sil.uuid

			-- ref : [SUNERP].[apiSet].[SetPitTranRequest_ApiCancel] 
			;With ctePitRequest AS
			(
				SELECT ptra.UUID, sdssd.cancelReason FROM #sDataSet_SubData sdssd
				INNER JOIN dbo.FinanceAppsPitRequest falpr  ON sdssd.uuid = falpr.UUID
				Inner JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
			)
			UPDATE ptr
			SET 
				RecStatus = 'T',
				CancelReason = sil.cancelReason,
				UpdBy = 1000000000,
				UpdDT = @sUpdDT
			FROM dbo.PitTranRequest_Api ptr
				INNER JOIN ctePitRequest sil ON ptr.UUID = sil.uuid

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				   COMMIT;		
			END	
		END
				
		--SELECT
		--COUNT(1) AS RecCount
		--FROM #sDataSet_SubData 


		SELECT COUNT(temp.UUID) AS RecCount
			FROM (SELECT fapr.UUID 
					FROM dbo.FinanceAppsPitRequest fapr
					INNER JOIN  #sDataSet_SubData t ON t.uuid = fapr.UUID
					WHERE RequestType	= 'APPOINTMENT'
							AND RecStatus = 'T'
					GROUP BY fapr.UUID)AS temp


		
    END TRY

    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			PRINT @pErrMsg  
        -- Write Log
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
				THROW
    END CATCH

	IF object_id('tempdb..#sDataSet_SunData') IS NOT NULL
		DROP TABLE #sDataSet_SunData


END


GO
