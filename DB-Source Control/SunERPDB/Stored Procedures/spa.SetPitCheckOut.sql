SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitCheckOut]
	@pXML			XML,
    @pMainCompNo	INT,     
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,		
		@sXML_SMS				XML,
		@sXML_Pit				XML,
		@sXML_SMSQue			XML,
		@sXML_TripSMSQue		XML,
		@sXML_MDTripSMSQue		XML,
		@sXML_CASHCUSTSMSQue	XML,
		@sUUID					VARCHAR(30),
		@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
		@sCheckOutDT			DATETIME2(7),
		@sJsonSMSQueRequest		NVARCHAR(4000),
		@sSysWinLoss			NUMERIC(18,4) = 0,
		@sCurrWinLoss			NUMERIC(18,4) = 0,
		@sPittranRID			BIGINT,
		@sCapitalAmt			NUMERIC(18,4),
		@sLeaveAmt				NUMERIC(18,4),
		@sIsSetTripSMSQue		CHAR(1) = 'N',
		@sIsSetMDTripSMSQue		CHAR(1) = 'N',
		@sOrgXMLStr				NVARCHAR(MAX),
        @sLogXMLStr				NVARCHAR(MAX),
		@sEnablePitLog			CHAR(1),
		@sCheckoutPitDate		DATE,
		@sPitCompNo				INT,
		@sPitCageCodeIn			VARCHAR(14),
		@sAgentCodeIn           VARCHAR(14)   = '',
		@sCheckInDT             DATETIME2(7),
		@sUpdBy                 BIGINT,
		@sInputType				VARCHAR(10),
		@sPitTranPitDate        DATE,
		@sAgentLineGrp			NVARCHAR(10),
		@sTableName				VARCHAR(30) = 'PitTran'

		SET @sCheckOutDT = CONVERT(datetime2(0), @sUpdDT) -- TRIM 走秒數後既位, 咁就唔會比FRONTEND 蓋走

	DECLARE @vDataSet_SetPitTranTemp TABLE(
		PitTranRID			BIGINT,
		InputType			VARCHAR(10),		
		MacAddress			VARCHAR(100),
		CapitalAmt			NUMERIC(18,4),
		LeaveAmt			NUMERIC(18,4),
		IsNextShiftCheckOut CHAR(1),
		UpdBy				BIGINT
    );

	CREATE TABLE #sResult (
		RowID		BIGINT
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sPitTranSMS (
		RowID			BIGINT, 
		PitTranRID		BIGINT, 
		CrtTimestamp	DATETIME2(7),
		InputType		VARCHAR(10), 
		CheckInSMS		CHAR(1), 
		CheckOutSMS		CHAR(1), 
		EditSMS			CHAR(1), 
		AddCapitalSMS	CHAR(1), 
		PotentialSMS	CHAR(1), 
		FollowSMS		CHAR(1), 
		RecStatus		CHAR(1), 
		UUID			VARCHAR(30), 
		MacAddress	VARCHAR(100), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),
		RecordState		CHAR(1)
	)

	CREATE TABLE #sPitTranSMSQue (
		RowID			BIGINT,
		AgentCodeIn		VARCHAR(14), 
		UUID			VARCHAR(30), 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sWinLoss ( 
		WinLoss			NUMERIC(18,4)
	)

	DECLARE @sOrgPitTranLog AS TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), UUID VARCHAR(30), PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType VARCHAR(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark NVARCHAR(1000), 
		LeaveRemark NVARCHAR(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18, 4), RollingAmt NUMERIC(18, 4), TableAmt NUMERIC(18, 4), 
		TmpTableAmt NUMERIC(18, 4), TableUpAmt NUMERIC(18, 4), AuthName NVARCHAR(100), CustName NVARCHAR(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT DATETIME2(7), StartDT DATETIME2(7), EndDT DATETIME2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18, 4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 -- added on 11/12/2020
		CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), 
		CityCode VARCHAR(14), CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), 
		IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10),
		PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)

	DECLARE @sNewPitTranLog AS TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), AgentCodeIn VARCHAR(14), UUID VARCHAR(30), PitAuthType VARCHAR(10), 
		AgentType VARCHAR(15), TableRID BIGINT, SeatType VARCHAR(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark NVARCHAR(1000), 
		LeaveRemark NVARCHAR(400), CurrCode VARCHAR(3), WinLoss NUMERIC(18, 4), RollingAmt NUMERIC(18, 4), TableAmt NUMERIC(18, 4), 
		TmpTableAmt NUMERIC(18, 4), TableUpAmt NUMERIC(18, 4), AuthName NVARCHAR(100), CustName NVARCHAR(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType VARCHAR(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT DATETIME2(7), StartDT DATETIME2(7), EndDT DATETIME2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18, 4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
		CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), 
		CityCode VARCHAR(14), CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), 
		IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10),
		PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)

	INSERT INTO @vDataSet_SetPitTranTemp
	(	    
	    PitTranRID,
		InputType,		
		MacAddress,  
		CapitalAmt,
		LeaveAmt,  
		IsNextShiftCheckOut,
	    UpdBy
	)
	SELECT
		PitTranRID		= T.tmp.value('@PitTranRID',	'BIGINT'), 		
		InputType		= T.tmp.value('@InputType',		'VARCHAR(10)'), 		
		MacAddress		= T.tmp.value('@MacAddress',	'VARCHAR(100)'), 
		CapitalAmt		= T.tmp.value('@CapitalAmt',	'NUMERIC(18,4)'), 
		LeaveAmt		= T.tmp.value('@LeaveAmt',		'NUMERIC(18,4)'), 
		IsNextShiftCheckOut	= T.tmp.value('@IsNextShiftCheckOut',	'CHAR(1)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@PitTranRID', 'BIGINT') IS NOT NULL

	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

		SELECT 
			@sPitCompNo = pt.CompNo,
			@sPitCageCodeIn = pt.CageCodeIn,
			@sPittranRID = spt.pittranRID,
			@sCapitalAmt = spt.CapitalAmt,
			@sLeaveAmt = spt.LeaveAmt,
			@sInputType = spt.InputType,
			@sAgentCodeIn = pt.AgentCodeIn,
			@sCheckInDT = pt.CheckInDT, 
			@sUpdBy = spt.UpdBy,
			@sPitTranPitDate = pt.PitDate
		FROM @vDataSet_SetPitTranTemp spt
		INNER JOIN dbo.PitTran pt
			ON spt.PitTranRID = pt.RowID


		SELECT 
			@sCheckoutPitDate = ps.PitDate
		FROM dbo.PitShift ps
		WHERE 
			ps.CompNo = @sPitCompNo
			AND ps.CageCodeIn = @sPitCageCodeIn
			AND ps.EndDT = dbo.fnShiftCurrEndDT()
		
		--下更離場就將個Pidate +1
		SELECT @sCheckoutPitDate = DATEADD(DAY, 1, @sCheckoutPitDate)
		FROM @vDataSet_SetPitTranTemp
		WHERE ISNULL(IsNextShiftCheckOut, 'N') = 'Y'

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		IF @sCheckoutPitDate < @sPitTranPitDate
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'離場更期不得早於入場更期';
			RAISERROR(@pErrMsg, 16, 1);
		END;
		
		SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
		IF @sEnablePitLog = 'Y' BEGIN
		INSERT INTO @sOrgPitTranLog
		(
		    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
			LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
			Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
			-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
			CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
			IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
		)
		EXEC spq.GetPitTranForLog @pPitTranRID = @sPittranRID -- bigint
		END
			
			INSERT INTO #sWinLoss
			(
				WinLoss
			)
			EXEC spa.CalWinLoss @pPitTranRID = @sPittranRID,  -- bigint
								@pTableAmt = 0, -- numeric(18, 4)
								@pIsRecal = 'Y',     -- char(1)
								@pCapitalAmt = @sCapitalAmt	,
								@pLeaveAmt = @sLeaveAmt,
								@pPitDate = @sCheckoutPitDate
		
			SELECT @sSysWinLoss = ISNULL(swl.WinLoss, 0) FROM #sWinLoss swl

		
			SELECT TOP 1 @sCurrWinLoss = ptr.WinLoss 
			FROM dbo.PitTranRoll ptr
			INNER JOIN @vDataSet_SetPitTranTemp vdssptt
			ON ptr.PitTranRID = vdssptt.PitTranRID 
			WHERE ptr.recstatus = 'A'  ORDER BY ptr.UpdDT desc
		
			IF @sCurrWinLoss != @sSysWinLoss AND @sInputType IN ('MARY', 'PITPAD')
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'上下數不相符';
				RAISERROR(@pErrMsg, 16, 1);
			END;
				
			SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')

			;WITH ctePitTranSMS AS (
				SELECT 
					TOP 1
					0 AS RowID,
					pt.PitTranRID,
					dbo.fnUTC8Now() AS CrtTimestamp,
					pt.InputType,						
					'N' AS CheckInSMS,
					'Y' AS CheckOutSMS,
					'N' AS EditSMS,
					'N' AS AddCapitalSMS,
					ISNULL(pts.PotentialSMS, 'N') AS PotentialSMS,
					ISNULL(pts.FollowSMS, 'N') AS FollowSMS,
					'A' AS RecStatus,
					@sUUID AS UUID,
					pt.MacAddress,
					pt.UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
				FROM @vDataSet_SetPitTranTemp pt
				LEFT JOIN dbo.PitTranSMS pts
					ON pts.PitTranRID = pt.PitTranRID
					AND pts.RecStatus = 'A'
				ORDER BY pts.CrtTimestamp DESC

				UNION ALL
                    
				SELECT 
					pts.RowID,
                    pts.PitTranRID,
                    pts.CrtTimestamp,
                    pts.InputType,
                    pts.CheckInSMS,
                    pts.CheckOutSMS,
                    pts.EditSMS,
                    pts.AddCapitalSMS,
                    pts.PotentialSMS,
                    pts.FollowSMS,
                    'T' AS RecStatus,
                    pts.UUID,
					pts.MacAddress,
                    pts.UpdBy,
                    pts.UpdDT,
					'U' AS RecordState
				FROM @vDataSet_SetPitTranTemp pt
				INNER JOIN dbo.PitTranSMS pts
					ON pts.PitTranRID = pt.PitTranRID
				WHERE 
					pts.RecStatus = 'A'
			)
			INSERT INTO #sPitTranSMS
			(
				RowID,
				PitTranRID,
				CrtTimestamp,
				InputType,
				CheckInSMS,
				CheckOutSMS,
				EditSMS,
				AddCapitalSMS,
				PotentialSMS,
				FollowSMS,
				RecStatus,
				UUID,
				MacAddress,
				UpdBy,
				UpdDT,
				RecordState
			)
			SELECT 
				pr.RowID,
                pr.PitTranRID,
				pr.CrtTimestamp,
                pr.InputType,              
                pr.CheckInSMS,
                pr.CheckOutSMS,
                pr.EditSMS,
                pr.AddCapitalSMS,
                pr.PotentialSMS,
                pr.FollowSMS,
                pr.RecStatus,
                pr.UUID,
				pr.MacAddress,
                pr.UpdBy,
                pr.UpdDT,
                pr.RecordState 
			FROM ctePitTranSMS pr
				

			SET @sXML_SMS = '';					
			SELECT @sXML_SMS = (
				SELECT 
					spts.RowID,
                    spts.PitTranRID,
                    spts.CrtTimestamp,
                    spts.InputType,
                    spts.CheckInSMS,
                    spts.CheckOutSMS,
                    spts.EditSMS,
                    spts.AddCapitalSMS,
                    spts.PotentialSMS,
                    spts.FollowSMS,
                    spts.RecStatus,
                    spts.UUID,
					spts.MacAddress,
                    spts.UpdBy,
                    spts.UpdDT,
                    spts.RecordState
				FROM #sPitTranSMS spts

				FOR XML RAW('Record'),
					ROOT('DataSet')
				);
				
			EXEC spa.SetPitTranSMS @pXML = @sXML_SMS,                 -- xml
				                    @pMainCompNo = @pMainCompNo,             -- int
									@pTestMode = @pTestMode,
				                    @pNonceToken = '',            -- varchar(64)
				                    @pErrCode = @pErrCode OUTPUT, -- int
				                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END
			
			IF (SELECT 
					pt.RecStatus
				FROM dbo.PitTran pt
				INNER JOIN @vDataSet_SetPitTranTemp vdssptt
					ON vdssptt.PitTranRID = pt.RowID) = 'T'
			BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'已離場';
				RAISERROR(@pErrMsg, 16, 1);
			END

				
			-- 離場update
			SET @sXML_Pit = ''
			SELECT @sXML_Pit = (
				SELECT 
					pt.RowID,
                    pt.CompNo,
                    pt.CageCodeIn,
                    pt.CrtTimestamp,
                    pt.PitDate,
                    pt.PitYear,
                    pt.PitMonth,
                    pt.CheckInDT,
					@sCheckoutPitDate AS CheckOutPitDate,
                    @sCheckOutDT AS CheckOutDT,
                    pt.AgentCodeIn,
                    pt.PitAuthType,
                    pt.AgentType,
                    pt.MDAgentType,
                    pt.RollTranNo,
					pt.RollTranSection,
                    pt.AgentStaffName,
                    pt.CurrCode,
                    pt.ChipCode,
                    pt.PlayType,
                    pt.FxRate,
                    pt.OperateType,
                    pt.RouteUsrID,
                    pt.Remark,
                    pt.SMSRemark,
					pt.AdmissionID,
                    'T' AS RecStatus,
					pt.IsNextShiftCheckIn,
					ISNULL(CASE WHEN vdssptt.IsNextShiftCheckOut IN ('', ' ') THEN 'N' ELSE vdssptt.IsNextShiftCheckOut END, 'N') AS IsNextShiftCheckOut,
                    vdssptt.UpdBy,
                    @sUpdDT AS UpdDT,
					pt.MemberClubCode,
					pt.MemberCodeID,
					pt.PitRemark
				FROM dbo.PitTran pt
				INNER JOIN @vDataSet_SetPitTranTemp vdssptt
					ON vdssptt.PitTranRID = pt.RowID

				FOR XML RAW('Record'),
					ROOT('DataSet')
				);	

			INSERT INTO #sResult
			EXEC spa.SetPitTran @pXML = @sXML_Pit,                 -- xml
			                    @pActionType = 'U',            -- char(1)
			                    @pMainCompNo = @pMainCompNo,             -- int
			                    @pTestMode = @pTestMode,               -- int
			                    @pNonceToken = '',            -- varchar(64)
			                    @pErrCode = @pErrCode OUTPUT, -- int
			                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
				
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

		--2019-03-31 PitTran加上行程Rollsmary.dbo.eTripDtl綁定（調用SetProcessTripActionFlow ）
    	--有參考原本的參考 原本的spa.SetWinLoss_PLACE Line 1299
	    -- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
	    -- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30

		--IF NOT EXISTS (SELECT 1
		--						FROM RollsMary.dbo.eTrip AS et
		--						WHERE et.wAgentCodeIn = @sAgentCodeIn
		--							AND @sCheckInDT BETWEEN et.wStartDateTime AND et.wEndDateTime
		--					)
		--BEGIN
		--	--update wEndDateTime  eTrip
		--	DECLARE @sTripXML NVARCHAR(MAX),
		--			@pFlowGuid UNIQUEIDENTIFIER = NEWID();

		--	SET @sTripXML = (   SELECT TOP 1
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
		--						@sUpdBy AS wUpdBy,
		--						@sUpdDT AS wUpdDt,
		--						'U' AS RecordState
		--					FROM RollsMary.dbo.eTrip AS et
		--					WHERE et.wAgentCodeIn = @sAgentCodeIn
		--							AND @sCheckInDT BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime)
		--							AND et.wStatus <> 'T'
		--					FOR XML RAW('Record'), ROOT('DataSet')
		--					);

		--	EXEC RollsMary.spa.SetTrip
		--		@pXML = @sTripXML,		   -- xml
		--		@pMainCompNo = @pMainCompNo,  -- int
		--		@pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
		--		@pTestMode = 0,			   -- int
		--		@pNonceToken = '',		   -- varchar(64)
		--		@pReturnResultSet = 'N',	   -- char(1)
		--		@pErrCode = @pErrCode OUTPUT, -- int
		--		@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

		--	IF @pErrCode > 0 BEGIN
		--	  RAISERROR (@pErrMsg, 16, 1);
		--    END
		--END;
		

		  DECLARE @sTripDtlXMLStr NVARCHAR(MAX) -- 
		  SELECT @sTripDtlXMLStr = ( SELECT spt.AgentCodeIn AS wAgentCodeIn,'PitTran' AS wTableName, spt.RowID AS wTableRid,'MARY' AS wFromType,  
									spt.CheckInDT AS wStartDateTime,  
									spt.CheckOutDT AS wEndDateTime, 
									'A' AS wStatus, 'U' AS RecordState,
									spt.UpdBy AS wUpdBy, spt.UpdDT AS wUpdDt,  'SUNERP.spa.SetPitCheckOut' AS wCreateSrc, spt.CompNo AS wCompNo
									FROM dbo.PitTran spt
									INNER JOIN @vDataSet_SetPitTranTemp vdssptt ON vdssptt.PitTranRID = spt.RowID
							FOR XML RAW('Record'),ROOT('DataSet'))

		  EXEC [RollsMary].[spa].[SetProcessTripActionFlow] @sTripDtlXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

		  IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		  END

			--SMSQue
			--DECLARE @sAgentCodeIn VARCHAR(14) = ''
			DECLARE @sVarCompNo  VARCHAR(10) = '', @sVarUpdBy  VARCHAR(30) = ''
			DECLARE @sCompNo  INT = 0
			DECLARE @sCageCodeIn  VARCHAR(14) = ''
			DECLARE @sRowID  VARCHAR(30) = ''
			--@supdBy BIGINT;
			
		
			;WITH ctePitTranSMSQue AS
			(
			SELECT pt.RowID,
			pt.AgentCodeIn,
			pt.CompNo,
			pt.CageCodeIn
			 FROM dbo.PitTran pt
			INNER JOIN @vDataSet_SetPitTranTemp vdssptt
			ON vdssptt.PitTranRID = pt.RowID
			)
			SELECT 
			@sAgentCodeIn = cptsmsq.AgentCodeIn,
			@sRowID = CONVERT(varchar(30), cptsmsq.RowID),
			@sVarCompNo = CONVERT(varchar(10), cptsmsq.CompNo),
			@sCompNo = cptsmsq.CompNo,
			@sCageCodeIn = cptsmsq.CageCodeIn,
			@sVarUpdBy = CONVERT(varchar(30), @sUpdBy) 	
			FROM ctePitTranSMSQue cptsmsq

			DECLARE @pIsSend CHAR(1);
			EXEC spq.GetSMSPitTranTripChecking @pRowID = @sPitTranRID,               -- bigint
												@pUUID = @sUUID,               -- varchar(30)
												@pIsSend = @pIsSend OUTPUT -- char(1)
				

			SELECT @sIsSetTripSMSQue = 'Y' 
			--FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) 
			WHERE  @pIsSend = 'Y';
			--AND( wAgentIdentity = 'GAMBLERS' OR wAgentIdentity = 'CREDIT_GAMBLERS')
				
			SELECT @sIsSetMDTripSMSQue = 'Y' 
			--FROM RollsMary.dbo.fnGetAgentIdentity(@sAgentCodeIn) 
			WHERE @pIsSend = 'Y';
			--AND (wAgentIdentity = 'GAMBLERS' OR wAgentIdentity = 'CREDIT_GAMBLERS')

			SET @sJsonSMSQueRequest = N'{"pSMSType":"PITTRAN","pAgentCodeIn":"'+@sAgentCodeIn+'","pRowID":'+@sRowID+',"pUUID":"'+@sUUID+'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'+@sVarCompNo+',"pCageCodeIn":"'+@sCageCodeIn+'","pUpdBy":'+@sVarUpdBy+'}';

			SET @sXML_SMSQue =
			(
				SELECT 0 AS RowID,
						@sCompNo AS CompNo,
						'PITTRAN' AS SMSType,
						vdssptt.PitTranRID AS ReferRID,
						@sUUID AS UUID,
						@sJsonSMSQueRequest AS JsonRequest,
						'' AS JsonContent,
						'O' AS RecStatus,
						GETDATE() AS CrtDT,
						vdssptt.UpdBy AS CrtBy,
						GETDATE() AS UpdDT,
						vdssptt.UpdBy AS UpdBy,
						'' AS Response,
						5 AS Priority,
						GETDATE() AS ActionDT
				FROM @vDataSet_SetPitTranTemp vdssptt
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
									@pActionType = 'I',
									@pMainCompNo = 99,
									@pTestMode = 0,
									@pIsReturnRID = 'N',
									@pNonceToken = '',
									@pErrCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT;

			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--現金客離場SMS - 因為離場後於即出..需補發
			IF	(EXISTS (SELECT 1 FROM dbo.SMSPending sp WHERE sp.SMSType = 'PITTRAN_CASHCUST_CHECKOUT' AND sp.TableName = 'PITTRAN' AND sp.RefRID = @sRowID AND sp.RecStatus = 'O'))
			BEGIN
				SET @sXML_CASHCUSTSMSQue = (
					SELECT --TOP 1
						0 AS RowID,
						@sCompNo AS CompNo,
						'PITTRAN_CASHCUST_CHECKOUT' AS SMSType,
						vdssptt.PitTranRID AS ReferRID,
						@sUUID AS UUID,
						@sJsonSMSQueRequest AS JsonRequest,
						'' AS JsonContent,
						'O' AS RecStatus,
						GETDATE() AS CrtDT,
						vdssptt.UpdBy AS CrtBy,
						GETDATE() AS UpdDT,
						vdssptt.UpdBy AS UpdBy,
						'' AS Response,
						5 AS Priority,
						GETDATE() AS ActionDT
					FROM  @vDataSet_SetPitTranTemp vdssptt
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC sunerp.spa.SetSMSQueProcs @pXML = @sXML_CASHCUSTSMSQue,
										@pActionType = 'I',
										@pMainCompNo = 99,
										@pTestMode = 0,
										@pIsReturnRID = 'N',
										@pNonceToken = '',
										@pErrCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT;

				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END

				UPDATE sp SET 
					sp.RecStatus = 'C',
					sp.SendDateTime = GETDATE(),
					sp.UpdDT = GETDATE()
				FROM dbo.SMSPending sp 
				WHERE sp.SMSType = 'PITTRAN_CASHCUST_CHECKOUT' 
				AND sp.TableName = 'PITTRAN' 
				AND sp.RefRID = @sRowID 
				AND sp.RecStatus = 'O'
			END

			--Trip SMSQue
			IF @sIsSetTripSMSQue = 'Y' BEGIN				
			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"PITTRAN_TRIP","pAgentCodeIn":"'+@sAgentCodeIn+'","pRowID":'+@sRowID+',"pUUID":"'+@sUUID+'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'+@sVarCompNo+',"pCageCodeIn":"'+@sCageCodeIn+'","pUpdBy":'+@sVarUpdBy+'}';

				SET @sXML_TripSMSQue =
				(
				SELECT 0 AS RowID,
							@sCompNo AS CompNo,
							'PITTRAN_TRIP' AS SMSType,
							vdssptt.PitTranRID AS ReferRID,
							@sUUID AS UUID,
							@sJsonSMSQueRequest AS JsonRequest,
							'' AS JsonContent,
							'O' AS RecStatus,
							GETDATE() AS CrtDT,
							vdssptt.UpdBy AS CrtBy,
							GETDATE() AS UpdDT,
							vdssptt.UpdBy AS UpdBy,
							'' AS Response,
							5 AS Priority,
							GETDATE() AS ActionDT
					FROM @vDataSet_SetPitTranTemp vdssptt
					FOR XML RAW('Record'), ROOT('DataSet')
				);
				EXEC spa.SetSMSQueProcs @pXML = @sXML_TripSMSQue,
												@pActionType = 'I',
												@pMainCompNo = 99,
												@pTestMode = 0,
												@pIsReturnRID = 'N',
												@pNonceToken = '',
												@pErrCode = @pErrCode OUTPUT,
												@pErrMsg = @pErrMsg OUTPUT;
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
     
		END

		--MDTrip SMSQue
			IF @sIsSetMDTripSMSQue = 'Y' BEGIN				
			SET @sJsonSMSQueRequest
				= N'{"pSMSType":"MD_TRIP","pAgentCodeIn":"'+@sAgentCodeIn+'","pRowID":'+@sRowID+',"pUUID":"'+@sUUID+'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'+@sVarCompNo+',"pCageCodeIn":"'+@sCageCodeIn+'","pUpdBy":'+@sVarUpdBy+'}';

				SET @sXML_MDTripSMSQue =
				(
				SELECT 0 AS RowID,
							@sCompNo AS CompNo,
							'MD_TRIP' AS SMSType,
							vdssptt.PitTranRID AS ReferRID,
							@sUUID AS UUID,
							@sJsonSMSQueRequest AS JsonRequest,
							'' AS JsonContent,
							'O' AS RecStatus,
							GETDATE() AS CrtDT,
							vdssptt.UpdBy AS CrtBy,
							GETDATE() AS UpdDT,
							vdssptt.UpdBy AS UpdBy,
							'' AS Response,
							5 AS Priority,
							GETDATE() AS ActionDT
					FROM @vDataSet_SetPitTranTemp vdssptt
					FOR XML RAW('Record'), ROOT('DataSet')
				);
				EXEC spa.SetSMSQueProcs @pXML = @sXML_MDTripSMSQue,
												@pActionType = 'I',
												@pMainCompNo = 99,
												@pTestMode = 0,
												@pIsReturnRID = 'N',
												@pNonceToken = '',
												@pErrCode = @pErrCode OUTPUT,
												@pErrMsg = @pErrMsg OUTPUT;
     			IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
		END

		IF EXISTS(SELECT 1 FROM #sPitTranSMS WHERE CheckOutSMS = 'Y')
		BEGIN
			EXEC 
				[RollsMary].[spa].[SetQueProcsSMSPitTran10MLoss] 
				@pRowID = @sPitTranRID, 
				@pUUID = @sUUID
		END

		-- 轉做que行
		--EXEC spa.UpdateAgentTypeRatio @pAgentCodeIn = @sAgentCodeIn,           -- varchar(14)
		--                              @pYear = '',                  -- varchar(4)
		--                              @pMonth = '',                 -- varchar(2)
		--                              @pDate = @sCheckoutPitDate,        -- date
		--                              @pCompNo = @sCompNo,                 -- int
		--                              @pCageCodeIn = @sCageCodeIn,            -- varchar(14)
		--                              @pMainCompNo = @pMainCompNo,             -- int
		--                              @pMainCageCodeIn = @sCageCodeIn,        -- varchar(14)
		--                              @pErrCode = @pErrCode OUTPUT, -- int
		--                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		--		IF @pErrCode > 0 BEGIN
		--			RAISERROR (@pErrMsg, 16, 1);
		--		END
		
		EXEC RollsMary.spa.SetQueProcsAgentTypeRatio @pAgentCodeIn = @sAgentCodeIn, @pDate = @sCheckoutPitDate,  @pCompNo = @sCompNo, @pCageCodeIn = @sCageCodeIn

		--寫log
		
		IF @sEnablePitLog = 'Y' BEGIN
			INSERT INTO @sNewPitTranLog
			(
			    RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, 
				LeaveRemark, CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, 
				Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
				-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
				CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, 
				IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			)
			SELECT 
			RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, 
			CurrCode, WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, 
			UpdBy, UpdDT, StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType,
			-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
			CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, 
			PitDate, CheckoutPitDate, Contact, OBJECT_NAME(@@PROCID) AS SPName, @sInputType AS InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			FROM @sOrgPitTranLog



				UPDATE swptl SET
				swptl.UpdBy = @sUpdBy,
				swptl.UUID = @sUUID,
				swptl.EndDT = @sCheckOutDT,
				swptl.UpdDT = @sUpdDT,
				swptl.PitStatus = 'T',
				swptl.IsNextShiftCheckOut = ISNULL(CASE WHEN vdssptt.IsNextShiftCheckOut IN ('', ' ') THEN 'N' ELSE vdssptt.IsNextShiftCheckOut END, 'N'),
				swptl.CheckoutPitDate = @sCheckoutPitDate
				FROM @sNewPitTranLog swptl
				INNER JOIN @vDataSet_SetPitTranTemp vdssptt
					ON vdssptt.PitTranRID = swptl.PitTranRID

			SET @sOrgXMLStr = (
			SELECT 
			tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID, 
			tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt, 
			tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, 
			tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType, 
			tempXML.CustBirthDate, tempXML.CustType,
			-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
			tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, 
			tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, tempXML.CheckoutPitDate, tempXML.Contact, '' AS SPName, '' AS InputType,
			tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

			SET @sLogXMLStr = (
			SELECT 
			tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID, 
			tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt, 
			tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, 
			tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType, 
			tempXML.CustBirthDate, tempXML.CustType,
			-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
			tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, 
			tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, tempXML.CheckoutPitDate, tempXML.Contact, tempXML.SPName, tempXML.InputType,
			tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sNewPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			



			EXEC spa.ProcessPitTranLog @pXML = @sLogXMLStr,      -- xml
			                           @pOldXML = @sOrgXMLStr,   -- xml
			                           @pActionType = 'I', -- char(1)
			                           @pMainCompNo = @pMainCompNo,  -- int
			                           @pNonceToken = NULL, -- varchar(64)
			                           @pRtnRowID = 0,    -- bigint
			                           @pErrCode = @pErrCode OUTPUT , -- int
									   @pErrMsg = @pErrMsg OUTPUT;    -- nvarchar(200)
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
		END
		--Syn Record To Other LineGrp , AgentLineGrp = V 先Syn
		SELECT @sAgentLineGrp = wLineGrp 
		FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @sAgentCodeIn
		IF @sAgentLineGrp = 'V' BEGIN
			EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @pMainCompNo ,             -- int
											   @pTableName = @sTableName ,             -- varchar(100)
											   @pRowId = @sPitTranRID ,                  -- bigint
											   @pActionType = 'U' ,            -- varchar(10)
											   @pAgentLineGrp = @sAgentLineGrp ,         -- nvarchar(10)
											   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
											   @pIsPostNow = 0 ,           -- bit
											   @pErrCode = @pErrCode OUTPUT , -- int
											   @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END

		DECLARE @qAgentCodeIn varchar(14),
				@qFmDate DATE,
				@qToDate DATE,
				@qCompNo INT,
				@qCageCodeIn VARCHAR(14)

		SELECT TOP 1 
				@qAgentCodeIn = pt.AgentCodeIn, 
				@qFmDate = pt.PitDate, 
				@qToDate = pt.CheckOutPitDate, 
				@qCompNo = pt.CompNo, 
				@qCageCodeIn = pt.CageCodeIn 
		FROM dbo.PitTran pt
		INNER JOIN @vDataSet_SetPitTranTemp vdssptt
			ON vdssptt.PitTranRID = pt.RowID

		EXEC Rollsmary.spa.SetQueProcsRecalRollDay
				@pAgentCodeIn = @qAgentCodeIn, -- varchar(14)
				@pFmDate = @qFmDate,			-- date
				@pToDate = @qToDate,			-- date
				@pCompNo = @qCompNo,			-- int
				@pCageCodeIn = @qCageCodeIn; -- varchar(14)

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
		--Return
		SELECT 
			pt.RowID,
			pt.CageCodeIn 
		FROM #sResult sr
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = sr.RowID
		
    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL 
		DROP TABLE #sPitTranSMS
	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL 
		DROP TABLE #sResult
	IF OBJECT_ID('tempdb..#sPitTranSMSQue') IS NOT NULL 
		DROP TABLE #sPitTranSMSQue
	IF OBJECT_ID('tempdb..#sWinLoss') IS NOT NULL 
		DROP TABLE #sWinLoss

END







GO
