SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitRequestCageAction]
	@pCompNo			INT,
	@pRequestRID		BIGINT,
	@pResponseRemark	NVARCHAR(2000),
	@pAction			VARCHAR(1),
	@pSettleUUID		VARCHAR(30),
	@pUpdBy				BIGINT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode			INT = 0 OUTPUT,
	@pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE
	(
		RowID BIGINT
	)
	SELECT * FROM @sResult sr RETURN
	--*/

	DECLARE	
		@sRequest				XML,	
		@sBeginTranCount		INT = 0
    
	SET @sBeginTranCount = @@trancount;

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SET @sRequest = ''
		SELECT @sRequest = (
			SELECT 
				ptr.RowID,
                ptr.CompNo,
                ptr.CageCodeIn,
                ptr.TicketNumber,
				ptr.TickType,
                ptr.CrtTimestamp,
				ptr.ReferTable,
				ptr.ReferRID,
                ptr.AgentCodeIn,
                ptr.CustType,
                ptr.CustReferRID,
                ptr.CustName,
                ptr.CustTel,
                ptr.TranType,
                @pAction AS RecStatus,
                ptr.RequestRemark,
                @pResponseRemark AS ResponseRemark,
                ptr.UUID,
                @pSettleUUID AS SettleUUID,
                ptr.IsIVR,
				ptr.IVRPwd,
				ptr.ImportRID, -- added on 05/02/2020
                ptr.SeqNo,
                ptr.FollowBy,
                @pUpdBy AS UpdBy,
                ptr.UpdDT,
			    ptr.AuthAgentCodeIn,
				ptr.IVRType,
				ptr.TableTranRID,
				ptr.AppointmentCode,
				'U' AS RecordState
			FROM dbo.PitTranRequest ptr
			WHERE ptr.RowID = @pRequestRID
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		EXEC spa.SetPitTranRequest @sRequest, @pCompNo, @pTestMode, 'Y', NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
        	IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
        END

	END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pCompNo, @pCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sTmpShiftList') IS NOT NULL 
		DROP TABLE #sTmpShiftList

	IF OBJECT_ID('tempdb..#sShiftList') IS NOT NULL 
		DROP TABLE #sShiftList

	IF OBJECT_ID('tempdb..#sNonShiftCutTableList') IS NOT NULL 
		DROP TABLE #sNonShiftCutTableList

END

GO
