SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetDeptRoomPriceAdjRemark]
	(
	 @pXML XML,
	 @pNonceToken VARCHAR(64),
	 @pMainCompNo INT,
	 @pReturnRowID CHAR(1) = 'Y',
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) = '' OUTPUT
	)	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE @vResult TABLE (
        wAffectedRowID    BIGINT
    )

	----------- dbml ------------
	--SELECT * FROM @vResult

	DECLARE @sBeginTranCount INT = 0,
			@sTotalUpdateRecord INT,
			@sLoopStart INT = 1 ,
			@sDocHandle INT,
			@sRoomRID BIGINT,
			@sDate DATE,
			@sPriceAdjRemark NUMERIC(18,4)

	SET @sBeginTranCount = @@TRANCOUNT;

	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
		   *
	INTO   #DataSet_SetRoomPriceAdjRemark
	FROM   OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH  (
			RowID BIGINT,
			wDate DATE,
			wPriceAdjRemark NUMERIC(18, 4)
	);

	SELECT @sTotalUpdateRecord = COUNT(*) FROM #DataSet_SetRoomPriceAdjRemark;
	
	BEGIN TRY 

		IF @sBeginTranCount = 0
		BEGIN 
		 BEGIN TRAN;
		END;
		
		WHILE(@sLoopStart <= @sTotalUpdateRecord)
		BEGIN
			SELECT 
				@sRoomRID = temp.RowID,
				@sDate = temp.wDate,
				@sPriceAdjRemark = temp.wPriceAdjRemark
			FROM
			 #DataSet_SetRoomPriceAdjRemark temp
			 WHERE wRowNum = @sLoopStart

			IF NOT EXISTS (SELECT RowID FROM dbo.eAllotmentHotelDaily ead WHERE ead.wRoomRid = @sRoomRID AND ead.wDate = @sDate) 
			BEGIN
				SET @pErrCode = 1001;
				SET @pErrMsg = N'沒有相關紀錄，不能繼續操作'
				RAISERROR(@pErrMsg, 11, 1)
			END
			ELSE BEGIN
				 UPDATE ead
				 SET 
					ead.wPriceAdjRemark = @sPriceAdjRemark
				 FROM dbo.eAllotmentHotelDaily ead
				 WHERE ead.wRoomRid = @sRoomRID AND ead.wDate = @sDate
		 
				INSERT INTO @vResult
				(
					wAffectedRowID
				)
				SELECT RowID FROM dbo.eAllotmentHotelDaily ead
				WHERE ead.wRoomRid = @sRoomRID AND ead.wDate = @sDate

				Set @sLoopStart = @sLoopStart + 1
			END
			IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
				COMMIT
			END;

			IF @pReturnRowID = 'Y'
			BEGIN
				SELECT wAffectedRowID FROM @vResult		
			END
		END
	END TRY
	BEGIN CATCH
	DECLARE @vErrorNum INT ,
                @vCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @vProcedureName VARCHAR(100) ,
                @vRtnCodeLog INT ,
                @vErrMessageLog NVARCHAR(4000);
	        
            SET @vErrorNum = ERROR_NUMBER();
            SET @vCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @vProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ', @vCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate != 0
                        ROLLBACK;
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
                END
            ELSE
                THROW;
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#DataSet_SetHotelBookingRequest') IS NOT NULL
        DROP TABLE #DataSet_SetHotelBookingRequest;

	IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
END
GO
