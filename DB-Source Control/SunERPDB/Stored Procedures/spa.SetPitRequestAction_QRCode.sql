SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitRequestAction_QRCode]
	
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN

	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0, 
		@sUUID					VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo, 'QRR')

			
	DECLARE @vDataSet_SetPitRequestAction_QRCode TABLE(
		Seq					INT,
		AgentCodeIn			VARCHAR(14),
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CustName			NVARCHAR(50),
		TranType			VARCHAR(20),
		CurrCode			VARCHAR(3),
		Amount				NUMERIC(18,4),
		UpdBy				BIGINT,
		AppointmentCode		VARCHAR(14),
		RollType			VARCHAR(20),
		ShowType			VARCHAR(5)
	)


	DECLARE @vDataSet_SetPitRequest_QRCode TABLE(
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), -- added on 14/11/2019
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
		SeqNo				INT,
		FollowBy			BIGINT,
		AuthAgentCodeIn		VARCHAR(14), -- added on 12/02/2020
		IVRType				VARCHAR(20), -- added on 12/02/2020
		TableTranRID		BIGINT, -- added on 12/02/2020
		AppointmentCode		VARCHAR(14),  -- added on 12/02/2020

		-- Dtl
		RequestDtlRowID		BIGINT, 
		PitTranRequestRID	BIGINT, 
		ShowType			VARCHAR(5),
		RollTranNo			VARCHAR(14), 
		RollType			VARCHAR(20),
		ReferNo				VARCHAR(30), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4),
		ToAgentCodeIn		varchar(14),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );
		

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitRequestAction_QRCode
	(
	    Seq,
	    AgentCodeIn,
	    CompNo,
	    CageCodeIn,
	    CustName,
	    TranType,
	    CurrCode,
	    Amount,
	    UpdBy,
	    AppointmentCode,
	    RollType,
	    ShowType
	)
	SELECT	
		Seq					= T.tmp.value('@Seq',				'INT'), 
		AgentCodeIn			= T.tmp.value('@AgentCodeIn',		'varchar(14)'), 
		CompNo				= T.tmp.value('@CompNo',			'INT'), 
		CageCodeIn			= T.tmp.value('@CageCodeIn',		'VARCHAR(14)'), 
		CustName			= T.tmp.value('@CustName',			'NVARCHAR(50)'), 
		TranType			= T.tmp.value('@TranType',         'VARCHAR(20)'),
		CurrCode			= T.tmp.value('@CurrCode',			'VARCHAR(3)'), 
		Amount				= T.tmp.value('@Amount',			'NUMERIC(18,4)'), 
		UpdBy				= T.tmp.value('@UpdBy',				'BIGINT'),
		AppointmentCode		= T.tmp.value('@AppointmentCode',	'VARCHAR(14)'),
		RollType			= T.tmp.value('@RollType',			'VARCHAR(20)'),
		ShowType			= T.tmp.value('@ShowType',			'VARCHAR(5)')
		
    FROM @pXML.nodes('/DataSet/Record') T (tmp)


	INSERT INTO @vDataSet_SetPitRequest_QRCode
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
	    SeqNo,
	    FollowBy,
	    AuthAgentCodeIn,
	    IVRType,
	    TableTranRID,
	    AppointmentCode,
	    RequestDtlRowID,
	    PitTranRequestRID,
	    ShowType,
	    RollTranNo,
	    RollType,
	    ReferNo,
	    CurrCode,
	    Amt,
	    ToAgentCodeIn,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		   0 AS RowID,
		   qr.CompNo AS CompNo,
		   qr.CageCodeIn AS CageCodeIn,
		   '' AS TicketNumber,
		   '' AS TickType,
		   '' AS ReferTable,
		   '' AS ReferRID,
		   qr.AgentCodeIn AS AgentCodeIn,
		   'OTHER' AS CustType,
		   0 AS CustReferRID,
		   qr.CustName AS CustName,
		   '' AS CustTel,
		   qr.TranType AS TranType,
		   'I' AS RecStatus,
		   '' AS RequestRemark,
		   '' AS ResponseRemark,
		   @sUUID AS UUID,
		   '' AS SettleUUID,
		   'N' AS IsIVR,
		   '' AS IVRPwd,
		   qr.Seq AS SeqNo,
		   1000000000 AS FollowBy,
		   '' AS AuthAgentCodeIn,
		   '' AS IVRType,
		   0 AS TableTranRID,
		   qr.AppointmentCode AS AppointmentCode,
		   0 AS RequestDtlRowID,
		   0 AS PitTranRequestRID,
		   qr.ShowType AS ShowType,
		   '' AS RollTranNo,
		   qr.RollType AS RollType,
		   '' AS ReferNo,
		   qr.CurrCode AS CurrCode,
		   qr.Amount * 10000 AS Amt,
		   '' AS ToAgentCodeIn,
		   qr.UpdBy AS UpdBy,
		   GETDATE() AS UpdDT
	FROM @vDataSet_SetPitRequestAction_QRCode qr
	
	BEGIN TRY

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		DECLARE @sPitRequestXML NVARCHAR(MAX)
		SET @sPitRequestXML = ''
		SELECT @sPitRequestXML = (
			SELECT 
				sprl.RowID,
                sprl.CompNo,
                sprl.CageCodeIn,
                sprl.TicketNumber,
                sprl.TickType,
                sprl.ReferTable,
                sprl.ReferRID,
                sprl.AgentCodeIn,
                sprl.CustType,
                sprl.CustReferRID,
                sprl.CustName,
                sprl.CustTel,
                sprl.TranType,
                sprl.RecStatus,
                sprl.RequestRemark,
                sprl.ResponseRemark,
                sprl.UUID,
                sprl.SettleUUID,
                sprl.IsIVR,
                sprl.IVRPwd,
                sprl.SeqNo,
                sprl.FollowBy,
                sprl.AuthAgentCodeIn,
                sprl.IVRType,
                sprl.TableTranRID,
                sprl.AppointmentCode,
				'QRCODE' AS SourceType,
                sprl.RequestDtlRowID,
                sprl.PitTranRequestRID,
                sprl.ShowType,
                sprl.RollTranNo,
                sprl.RollType,
                sprl.ReferNo,
                sprl.CurrCode,
                sprl.Amt,
                sprl.ToAgentCodeIn,
                sprl.UpdBy,
                sprl.UpdDT
			FROM @vDataSet_SetPitRequest_QRCode sprl 
		FOR XML RAW('Record'),
				ROOT('DataSet'));

		EXEC spa.SetPitRequestAction @pXML = @sPitRequestXML,                 -- xml
		                             @pMainCompNo = @pMainCompNo,             -- int
		                             @pTestMode = @pTestMode,               -- int
		                             @pNonceToken = @pNonceToken,            -- varchar(64)
		                             @pErrCode = @pErrCode OUTPUT, -- int
		                             @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
	
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END
				


	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		Return ISNULL(@@IDENTITY,0)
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
