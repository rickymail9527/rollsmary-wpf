CREATE PROCEDURE [spa].[SetHotelDailyCheckInRecord]
    (
      @pXML XML,
      @pActionType CHAR(1) , -- I/U/D
      @pMainCompNo INT ,
      @pNonceToken VARCHAR(64),
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT,
      @pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;			
	
	---SELECT * FROM eHotelCheckIn;

			DECLARE @sThisTableName VARCHAR(50) = 'eHotelCheckIn' , -- For RowID
				@sBeginTranCount INT = 0 ,
				@sRecCount INT = 0 ,
				@sRuningIndex INT = 1 ,
				@sRowID BIGINT = 0 ,
				@sDocHandle INT;
				
	        
			DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
			SET @sBeginTranCount = @@trancount;
			SELECT  @pErrCode = 0 ,
					@pErrMsg = '';
	    
			EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    	    
			SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ) ,
					*
			INTO    #sDataSet_SeteHotelCheckIn
			FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
					RowID BIGINT,
					wPrice NUMERIC(18, 4),
					wCost NUMERIC(18, 4),
					wUpdBy BIGINT,
					wIncludeBreakfast CHAR(1)
				);

					BEGIN TRY
	
					IF @sBeginTranCount = 0
						BEGIN
							BEGIN TRAN;
						END;
	        
						IF @pActionType = 'U'
							BEGIN

								Update ebr
								SET ebr.wTotalAmount = ((ebr.wTotalAmount-hc.wPrice)+tmp.wPrice)
									,ebr.wTotalCost = ((ebr.wTotalCost-hc.wCost)+tmp.wCost) 
								FROM eBookingRoom ebr
								INNER JOIN eHotelCheckIn hc ON hc.wRoomBookingRid = ebr.RowID 
								INNER JOIN #sDataSet_SeteHotelCheckIn tmp ON hc.RowID = tmp.RowID

								UPDATE  met
								SET   
										met.wPrice =tmp.wPrice,
										met.wCost=tmp.wCost,
										met.wUpdDt= dbo.fnUTC8Now(),
										met.wUpdBy=tmp.wUpdBy
										--,met.wIncludeBreakfast=tmp.wIncludeBreakfast				Need Confirmation 
															
								FROM    dbo.eHotelCheckIn AS met
										INNER JOIN #sDataSet_SeteHotelCheckIn tmp ON met.RowID = tmp.RowID
								WHERE   met.RowID = tmp.RowID;
							END;
	
						IF @sBeginTranCount = 0 AND @@trancount > 0
						BEGIN
							COMMIT;
						END;

							-- Return RowID affected
					IF @pReturnResultSet = 'Y'
						SELECT  RowID
						FROM    #sDataSet_SeteHotelCheckIn;

						RETURN;
						END TRY
						BEGIN CATCH
							DECLARE @sErrorNum INT ,
								@sCatchErrorMessage NVARCHAR(4000) ,
								@xstate INT ,
								@sProcedureName VARCHAR(100) ,
								@sRtnCodeLog INT ,
								@sErrMessageLog NVARCHAR(4000);
	        
							SELECT  @sErrorNum = ERROR_NUMBER() ,
									@sCatchErrorMessage = ERROR_MESSAGE() ,
									@xstate = XACT_STATE() ,
									@sProcedureName = OBJECT_NAME(@@PROCID);
			
							IF ISNULL(@pErrCode, 0) = 0
								BEGIN
									SET @pErrCode = 999;
								END;
							SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
													@sCatchErrorMessage);
			
							IF @sBeginTranCount = 0
								AND ( @xstate = 1
										OR @xstate = -1
									)
								BEGIN
								-- transaction created within this sp
									ROLLBACK;
								END;
	        
							-- Write Log
							EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
								@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
						END CATCH;
	
			EXEC sp_xml_removedocument @sDocHandle;	

			IF OBJECT_ID('tempdb..#sDataSet_SeteHotelCheckIn') IS NOT NULL DROP TABLE #sDataSet_SeteHotelCheckIn;
		
END;