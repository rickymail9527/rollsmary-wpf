SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitRequestAction]
	/*
	 -- 1. TickType分A/B --> 以accountType分, B-->黑卡, 會優先
	 -- 2. OP #35688 帳房出碼判斷新增
	2. 
	如果戶口是黑卡
	但是有特批凍結服務  = 不能特批排隊 (轉回A票號)
	有欠M100天(凍結服務) = 不能特批排隊 (轉回A票號)
	有欠M100天(凍結服務), 但是有特批解凍服務 = 可以有特批排隊服務
	***************************************************************************
	*/
	@pXML			XML,
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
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
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sUUID					VARCHAR(30),
		@sTicketNo				VARCHAR(10),
		@sPitRequestXML			XML,
		@sPitRequestDtlXML		XML,
		@sCompNo				INT,
		@sCageCodeIn			VARCHAR(14),
		@sTickType				VARCHAR(5),
		@sAgentCodeIn			VARCHAR(14)

	

	DECLARE @vDataSet_SetPitRequest TABLE(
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
		SourceType			VARCHAR(15),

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

	CREATE TABLE #sPitRequestList (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), 
		TickType			VARCHAR(5), -- added on 14/11/2019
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
		ImportRID			BIGINT, -- added on 05/02/2020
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
	)

	CREATE TABLE #sPitRequestDtlList (
		RequestSeqNo		INT,
		RowID				BIGINT, 
		PitTranRequestRID	BIGINT,
		ShowType			VARCHAR(5), 
		RollTranNo			VARCHAR(14), 
		RollType			VARCHAR(20),
		ReferNo				VARCHAR(30), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4),
		ToAgentCodeIn		varchar(14),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)

	-- added on 22/07/2020
	CREATE TABLE #sTempTransfer (
		ToAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sPitTranRequestRID (
		RowID			BIGINT
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetPitRequest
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
		AuthAgentCodeIn,  -- added on 12/02/2020
		IVRType,  -- added on 12/02/2020
		TableTranRID,  -- added on 12/02/2020
		AppointmentCode,  -- added on 12/02/2020
		SourceType,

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
		RowID				= T.tmp.value('@RowID',				'BIGINT'), 
		CompNo				= T.tmp.value('@CompNo',			'INT'), 
		CageCodeIn			= T.tmp.value('@CageCodeIn',		'VARCHAR(14)'), 
		TicketNumber		= T.tmp.value('@TicketNumber',		'VARCHAR(10)'), 
		TickType            = T.tmp.value('@TickType',          'VARCHAR(5)'),
		ReferTable			= T.tmp.value('@ReferTable',		'VARCHAR(30)'), 
		ReferRID			= T.tmp.value('@ReferRID',			'BIGINT'), 
		AgentCodeIn			= T.tmp.value('@AgentCodeIn',		'VARCHAR(14)'), 
		CustType			= T.tmp.value('@CustType',			'VARCHAR(10)'), 
		CustReferRID		= T.tmp.value('@CustReferRID',		'BIGINT'), 
		CustName			= T.tmp.value('@CustName',			'NVARCHAR(50)'), 
		CustTel				= T.tmp.value('@CustTel',			'VARCHAR(20)'), 
		TranType			= T.tmp.value('@TranType',			'VARCHAR(20)'), 
		RecStatus			= T.tmp.value('@RecStatus',			'CHAR(1)'), 
		RequestRemark		= T.tmp.value('@RequestRemark',		'NVARCHAR(2000)'), 
		ResponseRemark		= T.tmp.value('@ResponseRemark',	'NVARCHAR(2000)'), 
		UUID				= T.tmp.value('@UUID',				'VARCHAR(30)'), 
		SettleUUID			= T.tmp.value('@SettleUUID',		'VARCHAR(30)'), 
		IsIVR				= T.tmp.value('@IsIVR',				'CHAR(1)'),
		IVRPwd				= T.tmp.value('@IVRPwd',			'VARCHAR(500)'),
		SeqNo				= T.tmp.value('@SeqNo',				'INT'), 
		FollowBy			= T.tmp.value('@FollowBy',			'BIGINT'),
		AuthAgentCodeIn		= T.tmp.value('@AuthAgentCodeIn',	'VARCHAR(14)'),   -- added on 12/02/2020
		IVRType				= T.tmp.value('@IVRType',	'VARCHAR(20)'),   -- added on 12/02/2020
		TableTranRID		= T.tmp.value('@TableTranRID',		'BIGINT'),  -- added on 12/02/2020
		AppointmentCode		= T.tmp.value('@AppointmentCode',	'VARCHAR(14)'),  -- added on 12/02/2020
		SourceType			= T.tmp.value('@SourceType',		'VARCHAR(15)'),
		 

		RequestDtlRowID		= T.tmp.value('@RequestDtlRowID',	'BIGINT'), 
		PitTranRequestRID	= T.tmp.value('@PitTranRequestRID', 'BIGINT'), 
		ShowType			= T.tmp.value('@ShowType',			'VARCHAR(5)'),
		RollTranNo			= T.tmp.value('@RollTranNo',		'VARCHAR(14)'), 
		RollType			= T.tmp.value('@RollType',			'VARCHAR(20)'), 
		ReferNo				= T.tmp.value('@ReferNo',			'VARCHAR(30)'), 
		CurrCode			= T.tmp.value('@CurrCode',			'VARCHAR(3)'), 
		Amt					= T.tmp.value('@Amt',				'NUMERIC(18,4)'),
		ToAgentCodeIn		= T.tmp.value('@ToAgentCodeIn',		'VARCHAR(14)'),
		UpdBy				= T.tmp.value('@UpdBy',				'BIGINT'), 
		UpdDT				= T.tmp.value('@UpdDT',				'DATETIME2(7)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL


	SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM @vDataSet_SetPitRequest
    
	-- 加彩 / 入場的存卡分開新1條	
	--UPDATE vdsspr SET vdsspr.SeqNo = vdsspr.SeqNo + 1
	--FROM @vDataSet_SetPitRequest vdsspr
	--WHERE 
	--	vdsspr.TranType IN ('CHECKIN', 'ADDCAPITAL')
	--	AND vdsspr.RollType = 'CHIPI' -- updated on 28/11/2019

	
	-- Set Data to Insert
	INSERT INTO #sPitRequestDtlList
	(
	    RequestSeqNo,
	    RowID,
	    PitTranRequestRID,
	    ShowType,
	    RollTranNo,
		RollType,
	    ReferNo,
	    CurrCode,
	    Amt,
		ToAgentCodeIn,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		vdsspr.SeqNo,
		vdsspr.RequestDtlRowID,
		vdsspr.PitTranRequestRID,
		vdsspr.ShowType,
		vdsspr.RollTranNo, 
		vdsspr.RollType,
		vdsspr.ReferNo,
		vdsspr.CurrCode,
		vdsspr.Amt,
		vdsspr.ToAgentCodeIn,
		vdsspr.UpdBy,
		vdsspr.UpdDT,
		CASE WHEN vdsspr.RequestDtlRowID = 0 THEN 'I' ELSE 'U' END
	FROM @vDataSet_SetPitRequest vdsspr
	WHERE 
		vdsspr.RequestDtlRowID IS NOT NULL
	

	INSERT INTO #sPitRequestList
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
		ImportRID, -- added on 05/02/2020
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
		DISTINCT
		vdsspr.RowID,
		vdsspr.CompNo,
		vdsspr.CageCodeIn,
		vdsspr.TicketNumber,
		CASE WHEN ma.wAccountType IN ('A04', 'G06', 'S02') THEN 'B' ELSE 'A' END,
		vdsspr.ReferTable,
		vdsspr.ReferRID,
		vdsspr.AgentCodeIn,
		vdsspr.CustType,
		vdsspr.CustReferRID,
		vdsspr.CustName,
		vdsspr.CustTel,
		vdsspr.TranType,
		vdsspr.RecStatus,
		vdsspr.RequestRemark,
		vdsspr.ResponseRemark,
		vdsspr.UUID,
		vdsspr.SettleUUID,
		vdsspr.IsIVR,
		vdsspr.IVRPwd,
		0 AS ImportRID, -- added on 05/02/2020
		vdsspr.SeqNo,
		vdsspr.FollowBy,
		vdsspr.AuthAgentCodeIn, -- added on 12/02/2020
		vdsspr.IVRType, -- added on 12/02/2020
		vdsspr.TableTranRID, -- added on 12/02/2020
		vdsspr.AppointmentCode, -- added on 12/02/2020
		ISNULL(vdsspr.SourceType, 'PITPAD'),
		vdsspr.UpdBy,
		vdsspr.UpdDT,
		CASE WHEN vdsspr.RowID = 0 THEN 'I' ELSE 'U' END
	FROM @vDataSet_SetPitRequest vdsspr
	INNER JOIN RollsMary.dbo.mAgent ma ON vdsspr.AgentCodeIn = ma.wAgentCodeIn


	

	;WITH cteFreezeService AS (
		SELECT mai.wAgentCodeIn, mai.wType 
		FROM RollsMary.dbo.mAgentIdentity mai 
		INNER JOIN RollsMary.dbo.mDepartment dm	
			ON mai.wDeptRid = dm.RowID 
			AND dm.wCode = 'MEMBER'
		WHERE 
			mai.wAgentCodeIn = @sAgentCodeIn
			AND mai.wType IN  ('DE_FREEZE_GIFT','DE_FREEZE_SERVICE','FREEZE_GIFT','FREEZE_SERVICE') 
			AND mai.wValue = 'Y'
	)
	, ctePitRequestListWithNoTickTypeChecking AS (
		SELECT cfs.wAgentCodeIn , cfs.wType 
        FROM #sPitRequestList sprl 
		INNER JOIN cteFreezeService cfs
			ON cfs.wAgentCodeIn = sprl.AgentCodeIn
	)
	, ctePitDE_FREEZE_SERVICEAgentCodeIn AS (
		SELECT 
			cprl.wAgentCodeIn,
            cprl.wType 
		FROM ctePitRequestListWithNoTickTypeChecking cprl
		WHERE
			cprl.wType = 'DE_FREEZE_SERVICE'
	)
	, cteIOU_OVER100DAYSAgentCodeIn AS (
		SELECT alss.AgentCodeIn 
        FROM #sPitRequestList sprl 
		INNER JOIN dbo.AgentLabelSnapshot alss 
			ON sprl.AgentCodeIn = alss.AgentCodeIn
		WHERE alss.LabelCode = 'IOU_OVER100DAYS'
	)
	UPDATE sprl
	SET TickType = 'A' 
	FROM #sPitRequestList sprl
	LEFT JOIN cteFreezeService cfs 
		ON cfs.wAgentCodeIn = sprl.AgentCodeIn 
		AND cfs.wType = 'FREEZE_SERVICE'
	LEFT JOIN cteIOU_OVER100DAYSAgentCodeIn alss 
		ON alss.AgentCodeIn = sprl.AgentCodeIn
	LEFT JOIN ctePitDE_FREEZE_SERVICEAgentCodeIn cpd 
		ON cpd.wAgentCodeIn = sprl.AgentCodeIn 
	WHERE 
		TickType = 'B'
		AND cpd.wAgentCodeIn IS NULL
		AND (cfs.wAgentCodeIn IS NOT NULL OR alss.AgentCodeIn IS NOT NULL)

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		/*
		OP 38285 PitPad帳房票單功能
		存 - 貨幣 / 金額 / 備註 / IVR
		取 - 貨幣 / 金額 / 備註 / IVR
		轉 - 貨幣 / 金額 / 轉帳戶口 / 備註 / IVR
		新增 還款 貨幣 / 金額  / IVR

		*/
		--checking---------------------------------------
		IF (SELECT COUNT(1) FROM @vDataSet_SetPitRequest AS vdsspr
		WHERE vdsspr.RequestDtlRowID = 0
		AND (vdsspr.TranType IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER', 'RETURN')  
		AND (ISNULL(vdsspr.Amt, 0) <= 0 OR ISNULL(vdsspr.CurrCode, '') = ''))
		) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'貨幣 / 金額 未填入 ';
			RAISERROR(@pErrMsg, 11, 1);
		END;

		IF (SELECT COUNT(1) FROM @vDataSet_SetPitRequest AS vdsspr
		WHERE vdsspr.RequestDtlRowID = 0
		AND (vdsspr.TranType IN ('TRANSFER')  
		AND (ISNULL(vdsspr.ToAgentCodeIn, '') = ''))
		) > 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N' 轉帳戶口 未填入 ';
			RAISERROR(@pErrMsg, 11, 1);
		END;

		IF (SELECT COUNT(1) FROM #sPitRequestList WHERE SourceType = 'QRCODE' AND RecStatus = 'I' AND ISNULL(UpdBy,0) = 0) > 0
		BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N' 經手人不正確 請重新輸入 ';
			RAISERROR(@pErrMsg, 11, 1);
		END


		-- checking
		-- INSERT / 要update 既 dtl
		INSERT INTO #sTempTransfer
		(
			ToAgentCodeIn
		)
		SELECT
		vdsspr.ToAgentCodeIn
		FROM @vDataSet_SetPitRequest AS vdsspr
		WHERE
        vdsspr.TranType = 'TRANSFER'

		-- PitTranRequestDtl 本身冇UPDATE 既DATA
		SELECT  TOP (1)
		@sTicketNo = vdsspr.TicketNumber,
		@sUUID = vdsspr.UUID
		FROM @vDataSet_SetPitRequest AS vdsspr

		INSERT INTO #sTempTransfer
		(
			ToAgentCodeIn
		)
		SELECT
		ptrd.ToAgentCodeIn
		FROM dbo.PitTranRequestDtl AS ptrd
		INNER JOIN dbo.PitTranRequest AS spr
			ON  spr.RowID = ptrd.PitTranRequestRID
		LEFT JOIN @vDataSet_SetPitRequest AS vdsspr 
			ON spr.RowID = vdsspr.RowID
		WHERE 
		spr.TranType = 'TRANSFER'
		AND
        spr.TicketNumber = @sTicketNo
		AND 
		spr.UUID = @sUUID
		AND
		ptrd.ToAgentCodeIn <> ''
		AND
		vdsspr.RowID IS NULL
		


		IF 
		(
			SELECT TOP (1)
			ToAgentCodeIn
			FROM #sTempTransfer AS stt
			GROUP BY stt.ToAgentCodeIn 
			HAVING COUNT(1) > 1 ) IS NOT NULL
		BEGIN
			SET @pErrCode = 4;
			SET @pErrMsg = N'轉帳時，不可多次轉帳給同一個戶口';
			RAISERROR(@pErrMsg, 11, 1);
		END



        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			SELECT TOP 1 @sCompNo = sprl.CompNo, @sCageCodeIn = sprl.CageCodeIn, @sTickType = 'PTR_' + sprl.TickType FROM #sPitRequestList sprl
			
			SET @sUUID = ''
			SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')
			SET @sTicketNo = ''
			exec [spa].[GetAutoGenRefNo] @sCompNo, @sCageCodeIn, '', @sTickType, @sTicketNo output;
			        
			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sPitRequestList))
			BEGIN

				SET @sPitRequestXML = ''
				SELECT @sPitRequestXML = (
					SELECT 
						sprl.wRowNum,
						sprl.RowID,
						sprl.CompNo,
						sprl.CageCodeIn,
						CASE WHEN sprl.RecordState = 'I' THEN @sTicketNo ELSE sprl.TicketNumber END AS TicketNumber,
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
						ISNULL(sprl.UUID, @sUUID) AS UUID,
						sprl.SettleUUID,
						sprl.IsIVR,
						sprl.IVRPwd,
						sprl.ImportRID, -- added on 05/02/2020
						sprl.SeqNo,
						sprl.FollowBy,
						sprl.AuthAgentCodeIn, -- added on 12/02/2020
						sprl.IVRType, -- added on 12/02/2020
						sprl.TableTranRID, -- added on 12/02/2020
						sprl.AppointmentCode, -- added on 12/02/2020
						sprl.SourceType,
						sprl.UpdBy,
						sprl.UpdDT,
						sprl.RecordState 
					FROM #sPitRequestList sprl 
					WHERE wRowNum = @sLoopStart
				FOR XML RAW('Record'),
						ROOT('DataSet'));

				INSERT INTO #sPitTranRequestRID	(RowID)
				EXEC spa.SetPitTranRequest @pXML = @sPitRequestXML,                 -- xml
				                           @pMainCompNo = @pMainCompNo,             -- int
				                           @pTestMode = 0,               -- int
				                           @pIsReturnRID = 'Y',           -- char(1)
				                           @pNonceToken = NULL,            -- varchar(64)
				                           @pErrCode = @pErrCode OUTPUT, -- int
				                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				
				SELECT @sRowID = sptrr.RowID FROM #sPitTranRequestRID sptrr
								
				UPDATE sprdl SET sprdl.PitTranRequestRID = @sRowID
				FROM #sPitRequestDtlList sprdl
				INNER JOIN #sPitRequestList sprl
					ON sprl.SeqNo = sprdl.RequestSeqNo
				WHERE 
					sprl.wRowNum = @sLoopStart
				
				SET @sPitRequestDtlXML = ''
				SELECT @sPitRequestDtlXML = (
					SELECT 
                        sprdl.RowID,
                        sprdl.PitTranRequestRID,
						sprdl.ShowType,
                        sprdl.RollTranNo,
						sprdl.RollType,
                        sprdl.ReferNo,
                        sprdl.CurrCode,
                        sprdl.Amt,
						sprdl.ToAgentCodeIn,
						'' AS SettleUUID,
                        sprdl.UpdBy,
                        sprdl.UpdDT,
                        sprdl.RecordState 
					FROM #sPitRequestDtlList sprdl
					WHERE 
						sprdl.PitTranRequestRID = @sRowID
					FOR XML RAW('Record'),
					ROOT('DataSet'));

				EXEC spa.SetPitTranRequestDtl @pXML = @sPitRequestDtlXML,                 -- xml
				                              @pMainCompNo = @pMainCompNo,             -- int
				                              @pTestMode = 0,               -- int
				                              @pIsReturnRID = 'N',           -- char(1)
				                              @pNonceToken = NULL,            -- varchar(64)
				                              @pErrCode = @pErrCode OUTPUT, -- int
				                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1
	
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
		   
	IF OBJECT_ID('tempdb..#sPitRequestList') IS NOT NULL 
		DROP TABLE #sPitRequestList

	IF OBJECT_ID('tempdb..#sPitRequestDtlList') IS NOT NULL 
		DROP TABLE #sPitRequestDtlList

	IF OBJECT_ID('tempdb..#sPitTranRequestRID') IS NOT NULL 
		DROP TABLE #sPitTranRequestRID

	IF OBJECT_ID('tempdb..#sTempTransfer') IS NOT NULL 
		DROP TABLE #sTempTransfer
	
END






GO
