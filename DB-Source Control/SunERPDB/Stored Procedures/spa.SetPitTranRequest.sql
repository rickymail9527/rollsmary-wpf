SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequest]
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pIsReturnRID	CHAR(1) = 'Y',
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitTranRequest', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTranRequest TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), 
		TickType			VARCHAR(5), 
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10), 
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		CustTel				VARCHAR(20), 
		TranType			VARCHAR(20), 
		RecStatus			CHAR(1), 
		RequestRemark		NVARCHAR(2000), 
		ResponseRemark		NVARCHAR(2000), 
		UUID				VARCHAR(30), 
		SettleUUID			VARCHAR(30), 
		IsIVR				CHAR(1),
		IVRPwd				VARCHAR(500),
		ImportRID			BIGINT,
		SeqNo				INT,
		FollowBy			BIGINT,
		AuthAgentCodeIn		VARCHAR(14), -- added on 12/02/2020
		IVRType				VARCHAR(20), -- added on 12/02/2020
		TableTranRID		BIGINT, -- added on 12/02/2020
		AppointmentCode		VARCHAR(14),  -- added on 12/02/2020
		SourceType			VARCHAR(15),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTranRequest
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    TicketNumber,
		TickType,
		ReferTable,
		ReferRID,
		AgentCodeIn,
	    CustType,
	    CustReferRID,
	    CustName,
	    CustTel,
	    TranType,
	    RecStatus,
	    RequestRemark,
	    ResponseRemark,
	    UUID,
	    SettleUUID,
	    IsIVR,
		IVRPwd,
		ImportRID,
		SeqNo,
		FollowBy,
		AuthAgentCodeIn, -- added on 12/02/2020
		IVRType, -- added on 12/02/2020
		TableTranRID, -- added on 12/02/2020
		AppointmentCode, -- added on 12/02/2020
		SourceType,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		RowID			= T.tmp.value('@RowID',				'BIGINT'), 
		CompNo			= T.tmp.value('@CompNo',			'INT'), 
		CageCodeIn		= T.tmp.value('@CageCodeIn',		'VARCHAR(14)'), 
		TicketNumber	= T.tmp.value('@TicketNumber',		'VARCHAR(10)'), 
		TickType        = T.tmp.value('@TickType',          'VARCHAR(5)'),
		ReferTable		= T.tmp.value('@ReferTable',		'VARCHAR(30)'), 
		ReferRID		= T.tmp.value('@ReferRID',			'BIGINT'), 
		AgentCodeIn		= T.tmp.value('@AgentCodeIn',		'VARCHAR(14)'), 
		CustType		= T.tmp.value('@CustType',			'VARCHAR(10)'), 
		CustReferRID	= T.tmp.value('@CustReferRID',		'BIGINT'), 
		CustName		= T.tmp.value('@CustName',			'NVARCHAR(50)'), 
		CustTel			= T.tmp.value('@CustTel',			'VARCHAR(20)'), 
		TranType		= T.tmp.value('@TranType',			'VARCHAR(20)'), 
		RecStatus		= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		RequestRemark	= T.tmp.value('@RequestRemark',		'NVARCHAR(2000)'), 
		ResponseRemark	= T.tmp.value('@ResponseRemark',	'NVARCHAR(2000)'), 
		UUID			= T.tmp.value('@UUID',				'VARCHAR(30)'), 
		SettleUUID		= T.tmp.value('@SettleUUID',		'VARCHAR(30)'), 
		IsIVR			= T.tmp.value('@IsIVR',				'CHAR(1)'),
		IVRPwd			= T.tmp.value('@IVRPwd',			'VARCHAR(500)'),
		ImportRID		= T.tmp.value('@ImportRID',			'BIGINT'),  
		SeqNo			= T.tmp.value('@SeqNo',				'INT'), 
		FollowBy		= T.tmp.value('@FollowBy',			'BIGINT'),
		AuthAgentCodeIn	= T.tmp.value('@AuthAgentCodeIn',	'VARCHAR(14)'),  -- added on 12/02/2020
		IVRType			= T.tmp.value('@IVRType',			'VARCHAR(14)'),  -- added on 12/02/2020
		TableTranRID	= T.tmp.value('@TableTranRID',		'BIGINT'), -- added on 12/02/2020
		AppointmentCode	= T.tmp.value('@AppointmentCode',	'VARCHAR(14)'),  -- added on 12/02/2020
		SourceType		= T.tmp.value('@SourceType',		'VARCHAR(15)'), 
		UpdBy			= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',				'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',		'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
				        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPitTranRequest))
			BEGIN

				IF (SELECT RecordState FROM @vDataSet_SetPitTranRequest WHERE wRowNum = @sLoopStart) = 'I' BEGIN
								
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					INSERT INTO dbo.PitTranRequest
					(
					    RowID,
					    CompNo,
					    CageCodeIn,
					    TicketNumber,
						TickType,
					    CrtTimestamp,
						ReferTable,
						ReferRID,
						AgentCodeIn,
					    CustType,
					    CustReferRID,
					    CustName,
					    CustTel,
					    TranType,
					    RecStatus,
					    RequestRemark,
					    ResponseRemark,
					    UUID,
					    SettleUUID,
					    IsIVR,
						IVRPwd,
						ImportRID,
						SeqNo,
						FollowBy,
						AuthAgentCodeIn, -- added on 12/02/2020
						IVRType, -- added on 12/02/2020
						TableTranRID, -- added on 12/02/2020
						AppointmentCode, -- added on 12/02/2020
						SourceType,
					    UpdBy,
					    UpdDT
					)
					SELECT
                        @sRowID,                        
                        CompNo,
                        CageCodeIn,
                        TicketNumber,
						TickType,
						dbo.fnUTC8Now(),
						ReferTable,
						ReferRID,
						AgentCodeIn,
                        CustType,
                        CustReferRID,
                        CustName,
                        CustTel,
                        TranType,
                        RecStatus,
                        RequestRemark,
                        ResponseRemark,
                        UUID,
                        SettleUUID,
                        IsIVR,
						IVRPwd,
						ImportRID,
						SeqNo,
						FollowBy,
						AuthAgentCodeIn, -- added on 12/02/2020
						IVRType, -- added on 12/02/2020
						TableTranRID, -- added on 12/02/2020
						AppointmentCode, -- added on 12/02/2020
						ISNULL(SourceType, 'PITPAD'),
                        UpdBy,
                        @sUpdDt
					FROM
						@vDataSet_SetPitTranRequest 
					WHERE 
						wRowNum = @sLoopStart

					UPDATE @vDataSet_SetPitTranRequest SET RowID = @sRowID WHERE wRowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRequest where wRowNum = @sLoopStart) = 'U' BEGIN						

					UPDATE 
						ptr
					SET 
					    IsIVR = tmp.IsIVR,
						IVRPwd = tmp.IVRPwd,
						RecStatus = tmp.RecStatus,
						RequestRemark = tmp.RequestRemark,
						ResponseRemark = tmp.ResponseRemark,
						SettleUUID = tmp.SettleUUID,
						ptr.FollowBy = tmp.FollowBy,
						AuthAgentCodeIn = ISNULL(tmp.AuthAgentCodeIn, ptr.AuthAgentCodeIn), -- added on 12/02/2020
						IVRType = ISNULL(tmp.IVRType, ptr.IVRType), -- added on 12/02/2020
						TableTranRID = ISNULL(tmp.TableTranRID, ptr.TableTranRID), -- added on 12/02/2020
						AppointmentCode = ISNULL(tmp.AppointmentCode, ptr.AppointmentCode), -- added on 12/02/2020
						ptr.SourceType = ISNULL(tmp.SourceType, ptr.SourceType),
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitTranRequest ptr
					INNER JOIN @vDataSet_SetPitTranRequest tmp 
						ON tmp.wRowNum = @sLoopStart 
						AND tmp.RowID = ptr.RowID

				END
				ELSE IF (SELECT RecordState FROM @vDataSet_SetPitTranRequest where wRowNum = @sLoopStart) = 'D' BEGIN
					
        			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);

				END

				-- Add Msg
				DECLARE 
					@mCompNo		INT,
					@mCageCodeIn	VARCHAR(14),
					@mFollowBy		BIGINT,
					@mRecStatus		CHAR(1),
					@mReferRID		BIGINT
                    
				SELECT 
					@mCompNo = CompNo, 
					@mCageCodeIn = CageCodeIn, 
					@mFollowBy = FollowBy,
					@mRecStatus = RecStatus,
					@mReferRID = RowID
				FROM @vDataSet_SetPitTranRequest 
				WHERE 
					wRowNum = @sLoopStart

				EXEC spa.SetPitNotificationMsg @mCompNo, @mCageCodeIn, 'CAGE', @mFollowBy, 0, @mRecStatus, @mReferRID, @pTestMode, @pErrCode OUTPUT, @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID = RowID
			FROM @vDataSet_SetPitTranRequest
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
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH
		   

END






GO
