SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTran]
	@pXML			XML,
    @pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PitTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now()

	DECLARE @vDataSet_SetPitTran TABLE(
        wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		PitDate				DATE,
		CheckInDT			DATETIME2(7), 
		CheckOutPitDate		DATE,
		CheckOutDT			DATETIME2(7), 
		AgentCodeIn			VARCHAR(14), 
		PitAuthType			VARCHAR(10), 
		AgentType			VARCHAR(15), 
		MDAgentType			VARCHAR(15), 
		RollTranNo			VARCHAR(14), 
		RollTranSection		INT,
		AgentStaffName		NVARCHAR(50), 
		CurrCode			VARCHAR(3), 
		ChipCode			VARCHAR(10), 
		PlayType			VARCHAR(10), 
		FxRate				NUMERIC(12,6), 
		OperateType			VARCHAR(5), 
		RouteUsrID			VARCHAR(50), 
		Remark				NVARCHAR(500), 
		SMSRemark			NVARCHAR(500), 
		AdmissionID			BIGINT, 
		RecStatus			CHAR(1), 
		IsNextShiftCheckIn	CHAR(1),
		IsNextShiftCheckOut	CHAR(1),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsEnableContact		CHAR(1),
		ContactType			VARCHAR(50),
		IsAnonymous			CHAR(1),
		AnonymousName		VARCHAR(5),
		MemberClubCode			VARCHAR(30), -- added on 02/11/2020
		MemberCodeID			VARCHAR(50), -- added on 02/11/2020
		PitRemark				NVARCHAR(500) -- added on 05/11/2021
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetPitTran
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    CheckInDT,
	    CheckOutPitDate,
	    CheckOutDT,
	    AgentCodeIn,
	    PitAuthType,
	    AgentType,
	    MDAgentType,
	    RollTranNo,
		RollTranSection,
	    AgentStaffName,
	    CurrCode,
	    ChipCode,
	    PlayType,
	    FxRate,
	    OperateType,
	    RouteUsrID,
	    Remark,
	    SMSRemark,
	    AdmissionID,
	    RecStatus,
	    IsNextShiftCheckIn,
	    IsNextShiftCheckOut,
	    UpdBy,
	    UpdDT,
		IsEnableContact,
		ContactType,
		IsAnonymous,
		AnonymousName,
		MemberClubCode, -- added on 02/11/2020
		MemberCodeID, -- added on 02/11/2020
		PitRemark  -- added on 05/11/2021
	)
	 SELECT
		RowID				= T.tmp.value('@RowID',					'BIGINT'), 
		CompNo				= T.tmp.value('@CompNo',				'INT'), 
		CageCodeIn			= T.tmp.value('@CageCodeIn',			'VARCHAR(14)'), 
		PitDate				= T.tmp.value('@PitDate',				'DATE'),
		CheckInDT			= T.tmp.value('@CheckInDT',				'DATETIME2(7)'), 
		CheckOutPitDate		= T.tmp.value('@CheckOutPitDate',		'DATE'),
		CheckOutDT			= T.tmp.value('@CheckOutDT',			'DATETIME2(7)'), 
		AgentCodeIn			= T.tmp.value('@AgentCodeIn',			'VARCHAR(14)'), 
		PitAuthType			= T.tmp.value('@PitAuthType',			'VARCHAR(10)'), 
		AgentType			= T.tmp.value('@AgentType',				'VARCHAR(15)'), 
		MDAgentType			= T.tmp.value('@MDAgentType',			'VARCHAR(15)'), 
		RollTranNo			= T.tmp.value('@RollTranNo',			'VARCHAR(14)'), 
		RollTranSection		= T.tmp.value('@RollTranSection',		'INT'), 
		AgentStaffName		= T.tmp.value('@AgentStaffName',		'NVARCHAR(50)'), 
		CurrCode			= T.tmp.value('@CurrCode',				'VARCHAR(3)'), 
		ChipCode			= T.tmp.value('@ChipCode',				'VARCHAR(10)'), 
		PlayType			= T.tmp.value('@PlayType',				'VARCHAR(10)'), 
		FxRate				= T.tmp.value('@FxRate',				'NUMERIC(12,6)'), 
		OperateType			= T.tmp.value('@OperateType',			'VARCHAR(5)'), 
		RouteUsrID			= T.tmp.value('@RouteUsrID',			'VARCHAR(50)'), 
		Remark				= T.tmp.value('@Remark',				'NVARCHAR(500)'), 
		SMSRemark			= T.tmp.value('@SMSRemark',				'NVARCHAR(500)'), 
		AdmissionID			= T.tmp.value('@AdmissionID',			'BIGINT'), 
		RecStatus			= T.tmp.value('@RecStatus',				'CHAR(1)'), 
		IsNextShiftCheckIn	= T.tmp.value('@IsNextShiftCheckIn',	'CHAR(1)'),
		IsNextShiftCheckOut	= T.tmp.value('@IsNextShiftCheckOut',	'CHAR(1)'),
		UpdBy				= T.tmp.value('@UpdBy',					'BIGINT'), 
		UpdDT				= T.tmp.value('@UpdDT',					'DATETIME2(7)'),
		IsEnableContact		= T.tmp.value('@IsEnableContact',		'CHAR(1)'),
		ContactType			= T.tmp.value('@ContactType',			'VARCHAR(50)'),
		IsAnonymous			= T.tmp.value('@IsAnonymous',			'CHAR(1)'),
		AnonymousName		= T.tmp.value('@AnonymousName',			'VARCHAR(5)'),
		MemberClubCode		= T.tmp.value('@MemberClubCode',		'VARCHAR(30)'),
		MemberCodeID		= T.tmp.value('@MemberCodeID',			'VARCHAR(50)'),
		PitRemark			= T.tmp.value('@PitRemark',			    'NVARCHAR(500)')-- added on 05/11/2021
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL



	CREATE TABLE #sPitShift (
		CompNo		INT,
		CageCodeIn	VARCHAR(14),
		PitDate		DATE,
		PitYear		VARCHAR(4),
		PitMonth	VARCHAR(2)
	)
    
	
	;WITH cteCompList AS (
		SELECT 
			DISTINCT
			vdsspt.CompNo,
			vdsspt.CageCodeIn,
			vdsspt.PitDate
		FROM @vDataSet_SetPitTran vdsspt
	)
	INSERT INTO #sPitShift
	(
	    CompNo,
	    CageCodeIn,
	    PitDate,
	    PitYear,
	    PitMonth
	)
	SELECT 
		ccl.CompNo,
        ccl.CageCodeIn,
        ccl.PitDate,
		ISNULL(pts.PitYear, YEAR(DATEADD(DAY, 1, ccl.PitDate))),
		ISNULL(pts.PitMonth, RIGHT('00' + CAST(MONTH(DATEADD(DAY, 1, ccl.PitDate)) AS VARCHAR(2)), 2))
	FROM cteCompList ccl
	LEFT JOIN dbo.PitShift pts 
		ON pts.CompNo = ccl.CompNo
		AND pts.CageCodeIn = ccl.CageCodeIn
		AND pts.PitDate = ccl.PitDate

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
        
        IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetPitTran SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetPitTran
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
				
				UPDATE @vDataSet_SetPitTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
                SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			
			-- MAIN Logic here, example here is inserting dataset to eChipTran
			INSERT INTO dbo.PitTran
			(
			    RowID,
			    CompNo,
			    CageCodeIn,
			    CrtTimestamp,
			    PitDate,
			    PitYear,
			    PitMonth,
			    CheckInDT,
			    CheckOutPitDate,
			    CheckOutDT,
			    AgentCodeIn,
			    PitAuthType,
			    AgentType,
			    MDAgentType,
			    RollTranNo,
				RollTranSection,
			    AgentStaffName,
			    CurrCode,
			    ChipCode,
			    PlayType,
			    FxRate,
			    OperateType,
			    RouteUsrID,
			    Remark,
			    SMSRemark,
			    AdmissionID,
			    RecStatus,
			    IsNextShiftCheckIn,
			    IsNextShiftCheckOut,
			    UpdBy,
			    UpdDT,
				IsEnableContact,
				ContactType,
				IsAnonymous,
				AnonymousName,
				MemberClubCode, -- added on 02/11/2020
				MemberCodeID, -- added on 02/11/2020
				PitRemark  -- added on 05/11/2021

			)
			SELECT
                vdsspt.RowID,
                vdsspt.CompNo,
                vdsspt.CageCodeIn,
				dbo.fnUTC8Now(),
                vdsspt.PitDate,
                ISNULL(sps.PitYear, ''),
				ISNULL(sps.PitMonth, ''),
                vdsspt.CheckInDT,
				vdsspt.CheckOutPitDate,
                vdsspt.CheckOutDT,
                vdsspt.AgentCodeIn,
                vdsspt.PitAuthType,
                vdsspt.AgentType,
                vdsspt.MDAgentType,
                vdsspt.RollTranNo,
				vdsspt.RollTranSection,
                vdsspt.AgentStaffName,
                vdsspt.CurrCode,
                vdsspt.ChipCode,
                vdsspt.PlayType,
                vdsspt.FxRate,
                vdsspt.OperateType,
                vdsspt.RouteUsrID,
                vdsspt.Remark,
                vdsspt.SMSRemark,
				vdsspt.AdmissionID,
                vdsspt.RecStatus,
				ISNULL(vdsspt.IsNextShiftCheckIn, 'N'),
				ISNULL(vdsspt.IsNextShiftCheckOut, 'N'),
                vdsspt.UpdBy,
                @sUpdDt,
				ISNULL(vdsspt.IsEnableContact, 'N'),
				ISNULL(vdsspt.ContactType, ''),
				ISNULL(vdsspt.IsAnonymous, 'N'),
				ISNULL(vdsspt.AnonymousName, ''),
				ISNULL(vdsspt.MemberClubCode,''), -- added on 02/11/2020
				ISNULL(vdsspt.MemberCodeID, ''), -- added on 02/11/2020
				vdsspt.PitRemark  -- added on 05/11/2021
			FROM
				@vDataSet_SetPitTran vdsspt
				INNER JOIN #sPitShift sps ON sps.CageCodeIn = vdsspt.CageCodeIn
				AND sps.CompNo = vdsspt.CompNo 
				AND sps.PitDate = vdsspt.PitDate
        END
        ELSE IF @pActionType = 'U' BEGIN
        	-- Comment field(s) not allow to update
        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				pt
            SET
				CompNo = tmp.CompNo, 
				CageCodeIn = tmp.CageCodeIn, 				
				PitDate = tmp.PitDate, 
				PitYear = ISNULL(sps.PitYear, ''), 
				PitMonth = ISNULL(sps.PitMonth, ''), 
				CheckInDT = tmp.CheckInDT, 
				CheckOutPitDate = tmp.CheckOutPitDate,
				CheckOutDT = tmp.CheckOutDT, 
				AgentCodeIn = tmp.AgentCodeIn, 
				PitAuthType = tmp.PitAuthType, 
				AgentType = tmp.AgentType, 
				MDAgentType = tmp.MDAgentType, 
				RollTranNo = tmp.RollTranNo, 
				RollTranSection = tmp.RollTranSection,
				AgentStaffName = tmp.AgentStaffName, 
				CurrCode = tmp.CurrCode, 
				ChipCode = tmp.ChipCode, 
				PlayType = tmp.PlayType, 
				FxRate = tmp.FxRate, 
				OperateType = tmp.OperateType, 
				RouteUsrID = tmp.RouteUsrID, 
				Remark = tmp.Remark, 
				SMSRemark = tmp.SMSRemark, 
				pt.AdmissionID = tmp.AdmissionID,
				RecStatus = tmp.RecStatus,
				IsNextShiftCheckIn = ISNULL(tmp.IsNextShiftCheckIn, pt.IsNextShiftCheckIn),
				IsNextShiftCheckOut = ISNULL(tmp.IsNextShiftCheckOut, pt.IsNextShiftCheckOut),
				UpdBy = tmp.UpdBy, 
				UpdDT = tmp.UpdDT,
				IsEnableContact = ISNULL(tmp.IsEnableContact, pt.IsEnableContact),
				ContactType = ISNULL(tmp.ContactType, pt.ContactType),
				IsAnonymous = ISNULL(tmp.IsAnonymous, pt.IsAnonymous),
				AnonymousName = ISNULL(tmp.AnonymousName, pt.AnonymousName),
				MemberClubCode = ISNULL(tmp.MemberClubCode, pt.MemberClubCode),
				MemberCodeID = ISNULL(tmp.MemberCodeID, pt.MemberCodeID),
				PitRemark = tmp.PitRemark
            FROM
            	dbo.PitTran pt
            INNER JOIN
            	@vDataSet_SetPitTran tmp ON pt.RowID = tmp.RowID
			INNER JOIN #sPitShift sps ON sps.CageCodeIn = tmp.CageCodeIn
				AND sps.CompNo = tmp.CompNo 
				AND sps.PitDate = tmp.PitDate
        END
        ELSE IF @pActionType = 'D' BEGIN
        	--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
   --         SET @pErrCode = 1;
			--RAISERROR ('Deleted operation is not allowed', 16, 1);

			UPDATE 
				pt
            SET				
				RecStatus = tmp.RecStatus
            FROM
            	dbo.PitTran pt
            INNER JOIN
            	@vDataSet_SetPitTran tmp ON pt.RowID = tmp.RowID
        END

		-- Return RowID affected
		SELECT
        	RowID = RowID
        FROM
        	@vDataSet_SetPitTran

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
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

	IF OBJECT_ID('tempdb..#sPitShift') IS NOT NULL
        DROP TABLE #sPitShift;
	   
	   

END













GO
