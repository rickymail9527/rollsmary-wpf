SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequestCancel]
	@pCompNo	INT,
	@pUUID		VARCHAR(30),
	@pUpdBy		BIGINT,
	@pTestMode	INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode	INT = 0 OUTPUT,
	@pErrMsg	NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;

	IF (SELECT COUNT(ptr.RowID) FROM dbo.PitTranRequest ptr	WHERE ptr.UUID = @pUUID	AND ptr.RecStatus <> 'W') > 0 BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'操作處理中，不能取消'
		RAISERROR (@pErrMsg, 16, 1);
	END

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
                'T' AS RecStatus,
                ptr.RequestRemark,
                ptr.ResponseRemark,
                ptr.UUID,
                ptr.SettleUUID,
                ptr.IsIVR,
				ptr.IVRPwd,
				ptr.ImportRID, -- added on 05/02/2020
                ptr.SeqNo,
                ptr.FollowBy,
				ptr.AuthAgentCodeIn, -- added on 12/02/2020
				ptr.IVRType, -- added on 12/02/2020
				ptr.TableTranRID,
				ptr.AppointmentCode,
				ptr.SourceType,
                @pUpdBy AS UpdBy,
                ptr.UpdDT,
				'U' AS RecordState
			FROM dbo.PitTranRequest ptr
			WHERE ptr.UUID = @pUUID
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		EXEC spa.SetPitTranRequest @sRequest, @pCompNo, @pTestMode, 'N', NULL, @pErrCode OUTPUT, @pErrMsg OUTPUT
	 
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
			@sErrorMessage	NVARCHAR(4000);
        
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

END

GO
