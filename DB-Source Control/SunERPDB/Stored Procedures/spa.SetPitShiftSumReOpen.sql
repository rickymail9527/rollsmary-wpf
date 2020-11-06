SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitShiftSumReOpen]
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),	
	@pUpdBy			BIGINT,	
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	CREATE TABLE #sPitTranRoll (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		PitDate			DATE, 
		CrtTimestamp	DATETIME2(7), 
		Rolling			NUMERIC(18,4), 
		WinLoss			NUMERIC(18,4), 
		TableAmt		NUMERIC(18,4), 
		TmpTableAmt		NUMERIC(18,4), 
		UUID			VARCHAR(30), 
		RecStatus		CHAR(1), 
		IsShiftSum		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	DECLARE @vDataSet_OnUpdatePitTran TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT
    );

	DECLARE	
		@sRoll					XML,
		@sPitTranXML			XML,
		@sPitTranRollXML		XML,
		@sPitTranCapitalXML		XML,
		@sCurEndDate			DATETIME2(7) = dbo.fnShiftCurrEndDT(),		
		@sBeginTranCount		INT = 0,
		@sCurrPitDate			DATE,
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sAgentCodeIn           VARCHAR(14)   = ''
		
    
	SET @sBeginTranCount = @@trancount;	

	SELECT @sCurrPitDate = ps.PitDate FROM dbo.PitShift ps
	WHERE 
		ps.CompNo = @pCompNo
		AND ps.CageCodeIn = @pCageCodeIn
		AND ps.EndDT = @sCurEndDate

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		INSERT INTO #sPitTranRoll
		(
		    RowID,
		    PitTranRID,
		    PitDate,
		    CrtTimestamp,
		    Rolling,
		    WinLoss,
		    TableAmt,
		    TmpTableAmt,
		    UUID,
		    RecStatus,
		    IsShiftSum,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
		SELECT 
			ptr.RowID,
            ptr.PitTranRID,
            ptr.PitDate,
            ptr.CrtTimestamp,
            ptr.Rolling,
            ptr.WinLoss,
            ptr.TableAmt,
			ptr.TmpTableAmt,
            ptr.UUID,
            'T' AS RecStatus,
            ptr.IsShiftSum,
            @pUpdBy AS UpdBy,
            ptr.UpdDT,
			'U'
		FROM dbo.PitTran pt
		INNER JOIN dbo.PitTranRoll ptr
			ON pt.RowID = ptr.PitTranRID
		WHERE
			pt.RecStatus = 'A'
			AND ptr.RecStatus = 'A'
			AND ptr.IsShiftSum = 'N'
			AND pt.CompNo = @pCompNo
			AND pt.CageCodeIn = @pCageCodeIn
			AND ptr.PitDate = @sCurrPitDate


		INSERT INTO #sPitTranRoll
		(
		    RowID,
		    PitTranRID,
		    PitDate,
		    CrtTimestamp,
		    Rolling,
		    WinLoss,
		    TableAmt,
		    TmpTableAmt,
		    UUID,
		    RecStatus,
		    IsShiftSum,
		    UpdBy,
		    UpdDT,
		    RecordState
		)
		SELECT 
			0 AS RowID,
            sptr.PitTranRID,
            sptr.PitDate,
            sptr.CrtTimestamp,
            sptr.Rolling,
            0 AS WinLoss,
            0 AS TableAmt,
            sptr.TmpTableAmt,
            sptr.UUID,
            'A' AS RecStatus,
            sptr.IsShiftSum,
            sptr.UpdBy,
            sptr.UpdDT,
            'I'
		FROM #sPitTranRoll sptr

		--SELECT * FROM #sShiftList ssl
		SET @sRoll = ''
		SELECT @sRoll = (
			SELECT 
				sptr.RowID,
                sptr.PitTranRID,
                sptr.PitDate,
                sptr.CrtTimestamp,
                sptr.Rolling,
                sptr.WinLoss,
                sptr.TableAmt,
                sptr.TmpTableAmt,
                sptr.UUID,
                sptr.RecStatus,
                sptr.IsShiftSum,
                sptr.UpdBy,
                sptr.UpdDT,
                sptr.RecordState
			FROM #sPitTranRoll sptr
			FOR XML RAW('Record'),
			ROOT('DataSet')
			);

		-- 清空 winloss
		EXEC spa.SetPitTranRoll @pXML = @sRoll,                 -- xml
		                        @pMainCompNo = @pCompNo,             -- int
		                        @pTestMode = @pTestMode,               -- int
		                        @pNonceToken = NULL,            -- varchar(64)
		                        @pErrCode = @pErrCode OUTPUT, -- int
		                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
	 
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- Set返未開始圍數
		EXEC spa.SetPitShiftSumPeriod @pCompNo = @pCompNo,                 -- int
		                              @pCageCodeIn = @pCageCodeIn,            -- varchar(14)
		                              @pSetShiftSum = 'N',           -- char(1)
		                              @pUpdBy = @pUpdBy,                  -- bigint
		                              @pTestMode = @pTestMode,               -- int
		                              @pErrCode = @pErrCode OUTPUT, -- int
		                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		-- 將新更期的數, 搬回本更
		-- PitTran, PitTranRoll, PitTranCapital
		--SET @sPitTranXML = ''
		--SELECT @sPitTranXML = (
		--	SELECT 
		--		pt.RowID,
  --              pt.CompNo,
  --              pt.CageCodeIn,
  --              pt.CrtTimestamp,
  --              @sCurrPitDate AS PitDate,
  --              pt.PitYear,
  --              pt.PitMonth,
  --              pt.CheckInDT,
  --              pt.CheckOutDT,
  --              pt.AgentCodeIn,
  --              pt.PitAuthType,
  --              pt.AgentType,
  --              pt.MDAgentType,
  --              pt.RollTranNo,
  --              pt.AgentStaffName,
  --              pt.CurrCode,
  --              pt.ChipCode,
  --              pt.PlayType,
  --              pt.FxRate,
  --              pt.OperateType,
  --              pt.RouteUsrID,
  --              pt.Remark,
  --              pt.SMSRemark,
		--		pt.AdmissionID,
  --              pt.RecStatus,
  --              pt.UpdBy,
  --              pt.UpdDT 
		--	FROM dbo.PitTran pt
		--	WHERE 
		--		pt.RecStatus IN ('A', 'P')
		--		AND pt.CompNo = @pCompNo
		--		AND pt.CageCodeIn = @pCageCodeIn
		--		AND pt.PitDate > @sCurrPitDate
		--	FOR XML RAW('Record'),
		--	ROOT('DataSet')
		--	);
        
		--INSERT INTO @vDataSet_OnUpdatePitTran(RowID) 
		--EXEC spa.SetPitTran @pXML = @sPitTranXML,          -- xml
		--                    @pActionType = 'U',            -- char(1)
		--                    @pMainCompNo = @pCompNo,       -- int
		--                    @pTestMode = @pTestMode,       -- int
		--                    @pNonceToken = NULL,           -- varchar(64)
		--                    @pErrCode = @pErrCode OUTPUT,  -- int
		--                    @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		
		--IF @pErrCode > 0 BEGIN
		--	SET @pErrCode = 1;
		--	RAISERROR (@pErrMsg, 16, 1);
		--END


		--SET @sPitTranRollXML = ''
		--SELECT @sPitTranRollXML = (
		--	SELECT 
		--		ptr.RowID,
  --              ptr.PitTranRID,
  --              @sCurrPitDate AS PitDate,
  --              ptr.PitYear,
  --              ptr.PitMonth,
  --              ptr.CrtTimestamp,
  --              ptr.Rolling,
  --              ptr.WinLoss,
  --              ptr.TmpTableAmt,
  --              ptr.TableAmt,
  --              ptr.UUID,
  --              ptr.RecStatus,
  --              ptr.IsShiftSum,
  --              ptr.UpdBy,
  --              ptr.UpdDT,
		--		'U' AS RecordState
		--	FROM dbo.PitTranRoll ptr
		--	INNER JOIN dbo.PitTran pt
		--		ON pt.RowID = ptr.PitTranRID
		--	WHERE 
		--		ptr.PitDate > @sCurrPitDate
		--		AND pt.CompNo = @pCompNo
		--		AND pt.CageCodeIn = @pCageCodeIn
		--	FOR XML RAW('Record'),
		--	ROOT('DataSet')
		--	);

		--EXEC spa.SetPitTranRoll @pXML = @sPitTranRollXML,     -- xml
		--                        @pMainCompNo = @pCompNo,      -- int
		--                        @pTestMode = @pTestMode,      -- int
		--                        @pNonceToken = NULL,          -- varchar(64)
		--                        @pErrCode = @pErrCode OUTPUT, -- int
		--                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		--IF @pErrCode > 0 BEGIN
		--	SET @pErrCode = 1;
		--	RAISERROR (@pErrMsg, 16, 1);
		--END


		--SET @sPitTranCapitalXML = ''
		--SELECT @sPitTranCapitalXML = (
		--	SELECT 
		--		ptc.RowID,
  --              ptc.PitTranRID,
  --              ptc.SeqNo,
  --              @sCurrPitDate AS PitDate,
  --              ptc.PitYear,
  --              ptc.PitMonth,
  --              ptc.CrtTimestamp,
  --              ptc.RecType,
  --              ptc.LeaveAction,
  --              ptc.Amt,
  --              ptc.AmtType,
  --              ptc.IsAddCapital,
  --              ptc.RecStatus,
  --              ptc.UUID,
  --              ptc.UpdBy,
  --              ptc.UpdDT,
  --              ptc.VoidUUID,
  --              ptc.VoidBy,
  --              ptc.VoidDT,
		--		'U' AS RecordState
		--	FROM dbo.PitTranCapital ptc
		--	INNER JOIN dbo.PitTran pt
		--		ON pt.RowID = ptc.PitTranRID
		--	WHERE 
		--		ptc.PitDate > @sCurrPitDate
		--		AND pt.CompNo = @pCompNo
		--		AND pt.CageCodeIn = @pCageCodeIn
		--	FOR XML RAW('Record'),
		--	ROOT('DataSet')
		--	);

		--EXEC spa.SetPitTranCapital @pXML = @sPitTranCapitalXML,  -- xml
		--                           @pMainCompNo = @pCompNo,      -- int
		--                           @pTestMode = @pTestMode,      -- int
		--                           @pNonceToken = NULL,          -- varchar(64)
		--                           @pErrCode = @pErrCode OUTPUT, -- int
		--                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		--IF @pErrCode > 0 BEGIN
		--	SET @pErrCode = 1;
		--	RAISERROR (@pErrMsg, 16, 1);
		--END


		--2019-03-31 PitTran加上行程Rollsmary.dbo.eTripDtl綁定（調用SetProcessTripActionFlow ）
    	--有參考原本的參考 原本的spa.SetWinLoss_PLACE Line 1299
	    -- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
	    -- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
		--IF NOT EXISTS (SELECT 1
		--						FROM RollsMary.dbo.eTrip AS et 
		--						INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn =  et.wAgentCodeIn
		--						INNER JOIN @vDataSet_OnUpdatePitTran upt ON pt.RowID = upt.RowID
		--						WHERE  pt.CheckInDT BETWEEN et.wStartDateTime AND et.wEndDateTime
		--					)
		--    BEGIN
		--	--update wEndDateTime  eTrip
		--	DECLARE @sTripXML NVARCHAR(MAX),
		--			@pFlowGuid UNIQUEIDENTIFIER = NEWID();

		--	SET @sTripXML = (SELECT TOP 1
		--						et.RowID,
		--						et.wAgentCodeIn,
		--						et.wTripTitle,
		--						et.wLocationGrp,
		--						et.wStartDateTime,
		--						DATEADD(HOUR, 24, et.wEndDateTime) AS wEndDateTime,
		--						et.wType,
		--						et.wTripType,
		--						et.wRemark,
		--						et.wStatus,
		--						et.wCreateDateTime,
		--						et.wCreateBy,
		--						@pUpdBy AS wUpdBy,
		--						@sUpdDT AS wUpdDt,
		--						'U' AS RecordState
		--					FROM RollsMary.dbo.eTrip AS et
		--					INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn =  et.wAgentCodeIn
		--					INNER JOIN @vDataSet_OnUpdatePitTran upt ON pt.RowID = upt.RowID
		--					WHERE pt.CheckInDT BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime)
		--						  AND et.wStatus <> 'T'
		--					FOR XML RAW('Record'), ROOT('DataSet')
		--					);

		--	EXEC RollsMary.spa.SetTrip
		--		@pXML = @sTripXML,		   -- xml
		--		@pMainCompNo = @pCompNo,  -- int
		--		@pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
		--		@pTestMode = 0,			   -- int
		--		@pNonceToken = '',		   -- varchar(64)
		--		@pReturnResultSet = 'N',	   -- char(1)
		--		@pErrCode = @pErrCode OUTPUT, -- int
		--		@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

		--	IF @pErrCode > 0 BEGIN
		--	  SET @pErrCode = 1;
		--	  RAISERROR (@pErrMsg, 16, 1);
		--    END
		--END;

		DECLARE @sTripDtlXMLStr NVARCHAR(MAX) -- 
		SELECT @sTripDtlXMLStr = ( SELECT spt.AgentCodeIn AS wAgentCodeIn,'PitTran' AS wTableName, spt.RowID AS wTableRid,'MARY' AS wFromType,  
								spt.CheckInDT AS wStartDateTime,  
								spt.CheckOutDT AS wEndDateTime, 
								'A' AS wStatus, 'U' AS RecordState,
								spt.UpdBy AS wUpdBy, spt.UpdDT AS wUpdDt,  'SUNERP.spa.SetPitShiftSumReOpen' AS wCreateSrc, spt.CompNo AS wCompNo
								FROM dbo.PitTran spt 
								INNER JOIN @vDataSet_OnUpdatePitTran upt ON spt.RowID = upt.RowID
						FOR XML RAW('Record'),ROOT('DataSet'))

		EXEC [RollsMary].[spa].[SetProcessTripActionFlow] @sTripDtlXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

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

END

GO
