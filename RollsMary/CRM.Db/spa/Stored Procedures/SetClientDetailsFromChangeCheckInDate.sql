CREATE PROCEDURE [spa].[SetClientDetailsFromChangeCheckInDate]
(
	@pXML XML ,  
    @pActionType CHAR(1) , -- I/U/D 
	@pMainCompNo INT=10,
	@pNonceToken VARCHAR(64),
	@pReturnResultSet CHAR(1) = 'N',
	@pRoomBookingRid BIGINT,
	@pNewRoomBookingRid BIGINT,
	@pUpdatedBy BIGINT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
--select * from ePassengerDetails;
DECLARE @sRowId BIGINT=0,@sRecCount INT=0,@sRuningIndex INT=1;

DECLARE @sBeginTranCount INT = 0

SET @sBeginTranCount = @@trancount;

SELECT * INTO #tmpClientDetails
FROM (SELECT
	wRowNum = ROW_NUMBER() OVER (ORDER BY RowID)
	  ,[RowID]
      ,[wBookingRid]
      ,[wCheckInServiceBookingRid]
      ,[wAirTicketGroupBookingRid]
      ,[wRoomBookingRid]
      ,[wCasinoCardRid]
      ,[wAirTicketBookingRid]
      
      ,[wClientTicketNo]
      ,[wAirlineId]
      ,[wDepartFlightNo]
      ,[wTakeOffDt]
      ,[wDestination]
      ,[wPrivatePlaneBookingId]
      ,[wClientBookingId]
      ,[wRequesterAcc]
      ,[wPersonRid]
      ,[wPersonTravelDocRid]
      ,[wRemark]
      ,[wStatus]
      ,[wCrtBy]
      ,[wCrtDt]
      ,[wUpdDt]
      ,[wUpdBy]
      ,[wType]
      ,[wIsValidDateLessThanSixMnth]
      ,[wRefRid]
  FROM [dbo].[ePassengerDetails] WHERE wRoomBookingRid=@pRoomBookingRid) CLI

---- Set RowID by Sequence		
UPDATE #tmpClientDetails SET [RowID] = 0;        
SELECT @sRecCount = COUNT(1)        
FROM #tmpClientDetails;        
WHILE @sRuningIndex <= @sRecCount        
BEGIN        
	
	EXEC spq.GetRowID @pMainCompNo, 'ePassengerDetails',@sRowId OUTPUT;	
		
	UPDATE #tmpClientDetails		
		SET RowID = @sRowId        
	WHERE wRowNum = @sRuningIndex;        
    
	SET @sRuningIndex = @sRuningIndex + 1;
END;    

BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END; 		        

					INSERT INTO [dbo].[ePassengerDetails]
							   ([RowID]
							   ,[wBookingRid]
							   ,[wCheckInServiceBookingRid]
							   ,[wAirTicketGroupBookingRid]
							   ,[wRoomBookingRid]
							   ,[wCasinoCardRid]
							   ,[wAirTicketBookingRid]
							   
							   ,[wClientTicketNo]
							   ,[wAirlineId]
							   ,[wDepartFlightNo]
							   ,[wTakeOffDt]
							   ,[wDestination]
							   ,[wPrivatePlaneBookingId]
							   ,[wClientBookingId]
							   ,[wRequesterAcc]
							   ,[wPersonRid]
							   ,[wPersonTravelDocRid]
							   ,[wRemark]
							   ,[wStatus]
							   ,[wCrtBy]
							   ,[wCrtDt]
							   ,[wUpdDt]
							   ,[wUpdBy]
							   ,[wType]
							   ,[wIsValidDateLessThanSixMnth]
							   ,[wRefRid])
					SELECT [RowID]
						  ,[wBookingRid]
						  ,[wCheckInServiceBookingRid]
						  ,[wAirTicketGroupBookingRid]
						  ,@pNewRoomBookingRid
						  ,[wCasinoCardRid]
						  ,[wAirTicketBookingRid]
						  
						  ,[wClientTicketNo]
						  ,[wAirlineId]
						  ,[wDepartFlightNo]
						  ,[wTakeOffDt]
						  ,[wDestination]
						  ,[wPrivatePlaneBookingId]
						  ,[wClientBookingId]
						  ,[wRequesterAcc]
						  ,[wPersonRid]
						  ,[wPersonTravelDocRid]
						  ,[wRemark]
						  ,[wStatus]
						  ,@pUpdatedBy
						  ,dbo.fnUTC8Now()
						  ,dbo.fnUTC8Now()
						  ,@pUpdatedBy
						  ,[wType]
						  ,[wIsValidDateLessThanSixMnth]
						  ,[wRefRid]
					FROM #tmpClientDetails

			IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;

          -- Return RowID affected
            IF @pReturnResultSet = 'Y'
                SELECT  RowID
                FROM    #tmpClientDetails;

		RETURN;
        END TRY
        BEGIN CATCH
            DECLARE @vErrorNum INT ,
                @vCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
@vProcedureName VARCHAR(100) ,
                @vRtnCodeLog INT ,
                @vErrMessageLog NVARCHAR(4000);
	        
			SET  @vErrorNum = ERROR_NUMBER();
			SET  @vCatchErrorMessage = ERROR_MESSAGE();
			SET  @xstate = XACT_STATE();
			SET  @vProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @vErrorNum, ') ',
                                  @vCatchErrorMessage);
			
			IF @sBeginTranCount = 0 BEGIN
				IF @xstate != 0
					ROLLBACK;
	            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @vProcedureName, @pErrMsg, @vRtnCodeLog OUTPUT, @vErrMessageLog OUTPUT;
			END
			ELSE
				THROW;

        END CATCH;
	
        --EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#tmpClientDetails') IS NOT NULL DROP TABLE #tmpClientDetails

END