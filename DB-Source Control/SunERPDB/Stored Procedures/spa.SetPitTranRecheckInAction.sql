SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRecheckInAction]
	/*
		exec [spa].[SetPitTranRecheckInAction] 80000000010046, 33000000010001, 10, 0, 0, ''
	*/
    @pPitTranRID    BIGINT ,
	@pCageCodeIn	VARCHAR(14),
	@pUpdBy			BIGINT ,
	@pInputType		VARCHAR(10),
	@pMacAddress	VARCHAR(100),
    @pMainCompNo    INT,
    @pTestMode      INT, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    
        SET @pErrCode = 0;
        SET @pErrMsg  = '';
        
		CREATE TABLE #sPitTran (
		RowID			BIGINT,
		CompNo			INT,
		CageCodeIn		VARCHAR(14),
		AgentCodeIn		varchar(14),
		CurrCode		VARCHAR(3),
		RollTranNo		VARCHAR(14),
		IsNextShiftCheckOut	CHAR(1), -- new temptable field (added on 24/05/2019)
		OperateType	 varchar(5),
		AgentType		varchar(15),
		UpdBy			BIGINT,
		RecStatus		CHAR(1)
		)

		
		CREATE TABLE #sPitTranSMS
    (
        RowID         BIGINT,
        PitTranRID    BIGINT,
        CrtTimestamp  DATETIME2(7),
        InputType     VARCHAR(10),
        CheckInSMS    CHAR(1),
        CheckOutSMS   CHAR(1),
        EditSMS       CHAR(1),
        AddCapitalSMS CHAR(1),
        PotentialSMS  CHAR(1),
        FollowSMS     CHAR(1),
        RecStatus     CHAR(1),
        UUID          VARCHAR(30),
        MacAddress    VARCHAR(100),
        UpdBy         BIGINT,
        UpdDT         DATETIME2(7),
        RecordState   CHAR(1)
    );
		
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

DECLARE @sBeginTranCount INT = 0,
        @sUpdDT DATETIME2(7) = dbo.fnUTC8Now(),
        @sPitTranStatus CHAR(1) = 'T',
        @sRollTranStatus CHAR(1) = 'C',
        @sOrgXMLStr NVARCHAR(MAX),
        @sLogXMLStr NVARCHAR(MAX),
        @sEnablePitLog CHAR(1) = 'N',
        @sIsNextShiftCheckOut CHAR(1),
        @sXML_SMS XML,
        @sUUID VARCHAR(30),
        @sXML_SMSQue XML,
        @sXML_TripSMSQue XML,
        @sXML_MDTripSMSQue XML,
        @sIsSetSMSQue            CHAR(1)       = 'N',
        @sIsSetTripSMSQue        CHAR(1)       = 'N',
        @sIsSetMDTripSMSQue      CHAR(1)       = 'N',
        @sJsonTripSMSQueRequest NVARCHAR(4000),
        @sJsonSMSQueRequest NVARCHAR(4000);
	
        SET @sBeginTranCount = @@trancount;
		
		

		INSERT INTO #sPitTran
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    AgentCodeIn,
		    CurrCode,
		    RollTranNo,
		    IsNextShiftCheckOut,
		    OperateType,
		    AgentType,
		    UpdBy,
		    RecStatus
		)
		SELECT 
		RowID,
		CompNo,
		CageCodeIn,
		AgentCodeIn,
		CurrCode,
		RollTranNo,
		IsNextShiftCheckOut,
		OperateType,
		AgentType,
		UpdBy,
		RecStatus
		FROM dbo.PitTran
		WHERE RowID = @pPitTranRID

		
		SELECT @sRollTranStatus = wStatus FROM RollsMary.dbo.eRollTran ert
		INNER JOIN #sPitTran spt 
		ON 
		spt.RollTranNo = ert.RowID 

        BEGIN TRY

		
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN
		END
		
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
		EXEC spq.GetPitTranForLog @pPitTranRID = @pPitTranRID -- bigint
		END
		IF (SELECT RecStatus FROM #sPitTran) != 'T' BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'客人尚未離場,不能再次入場.'
		RAISERROR (@pErrMsg, 11, 1)
		END
		IF @sRollTranStatus = 'C' BEGIN
		SET @pErrCode = 1
		SET @pErrMsg = N'客人轉碼卡已離場,不能再次入場.'
		RAISERROR (@pErrMsg, 11, 1)
		END

		IF @sRollTranStatus = 'O' AND (SELECT RecStatus FROM #sPitTran) = 'T' 
		BEGIN
		UPDATE dbo.pittran 
		SET 
			RecStatus = 'A' , 
			UpdBy = @pUpdBy, 
			UpdDT = @sUpdDT,
			CheckOutDT = NULL,
			CheckOutPitDate = NULL -- reset CheckOutPitDate regardless of IsNextShiftCheckOut
		WHERE RowID = @pPitTranRID

		-- check IsNextShiftCheckOut flag
		SELECT  
			@sIsNextShiftCheckOut = spt.IsNextShiftCheckOut 
		FROM #sPitTran spt

			IF @sIsNextShiftCheckOut = 'Y'
			BEGIN
			UPDATE dbo.pittran 
			SET 
				IsNextShiftCheckOut = 'N' -- reset to 'N'
			WHERE RowID = @pPitTranRID
			END

		DECLARE
        @sCheckInSMS      CHAR(1) = 'N',
        @sAddCapitalSMS   CHAR(1) = 'N'
  

		SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')

		DECLARE @sCount_PitTranCapital INT = 0

	   	SELECT @sCount_PitTranCapital = ISNULL(SUM(CASE WHEN RecStatus = 'A' THEN 1 ELSE 0 END),0)
		FROM dbo.PitTranCapital  WHERE PitTranRID = @pPitTranRID
		AND RecType = 'CAPITAL' AND RecStatus = 'A'

	
			IF @sCount_PitTranCapital = 1 OR @sCount_PitTranCapital = 0 BEGIN
				SET @sCheckInSMS = 'Y' 
			END
			ELSE 
				BEGIN IF @sCount_PitTranCapital > 1
					SET @sAddCapitalSMS = 'Y' 
				END

		--PitTranSMS
			;WITH ctePitTranSMS AS (
				SELECT 
					0 AS RowID,
					@pPitTranRID AS PitTranRID,
					dbo.fnUTC8Now() AS CrtTimestamp,
					@pInputType AS InputType,						
					@sCheckInSMS AS CheckInSMS,
					'N' AS CheckOutSMS, --N
					'Y' AS EditSMS, 
					@sAddCapitalSMS AS AddCapitalSMS,
					pts.PotentialSMS AS PotentialSMS,
					pts.FollowSMS AS FollowSMS,
					'A' AS RecStatus,
					@sUUID AS UUID,
					@pMacAddress AS MacAddress,
					@pUpdBy AS UpdBy,
					@sUpdDT AS UpdDT,
					'I' AS RecordState
					FROM dbo.PitTranSMS pts
				WHERE 
					 pts.PitTranRID = @pPitTranRID AND pts.RecStatus = 'A' 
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
                    @sUpdDT AS UpdDT,
					'U' AS RecordState
				FROM dbo.PitTranSMS pts
				WHERE 
					 pts.PitTranRID = @pPitTranRID AND pts.RecStatus = 'A' 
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
									@pTestMode = @pTestMode, --int
				                    @pNonceToken = '',            -- varchar(64)
				                    @pErrCode = @pErrCode OUTPUT, -- int
				                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)exec spa,
			
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END

			--SMSQue
			  SELECT @sIsSetSMSQue = 'Y'
        FROM #sPitTranSMS
        WHERE
            RecStatus = 'A'
            AND (
                    CheckInSMS = 'Y'
                    OR CheckOutSMS = 'Y'
                    OR AddCapitalSMS = 'Y'
                    OR EditSMS = 'Y'
                );

        DECLARE @pIsSend CHAR(1);
        EXEC spq.GetSMSPitTranTripChecking
            @pRowID = @pPitTranRID,     -- bigint
            @pUUID = @sUUID,            -- varchar(30)
            @pIsSend = @pIsSend OUTPUT; -- char(1)
		

		DECLARE 
		@sCompNo                 INT,
        @sCageCodeIn             VARCHAR(14),
        @sUpdBy                  BIGINT,
		@sAgentCodeIn		     VARCHAR(14)

		SELECT
        @sCompNo = CompNo,
        @sCageCodeIn = CageCodeIn,
        @sUpdBy = UpdBy,
		@sAgentCodeIn = AgentCodeIn
    FROM #sPitTran;

       

        SELECT
            @sIsSetTripSMSQue = 'Y'
        --FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
        WHERE
            @sIsSetSMSQue = 'Y'
            AND @pIsSend = 'Y';
            --AND (
            --        wAgentIdentity = 'GAMBLERS'
            --        OR wAgentIdentity = 'CREDIT_GAMBLERS'
            --    );

        SELECT
            @sIsSetMDTripSMSQue = 'Y'
        --FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn)
        WHERE
            @sIsSetSMSQue = 'Y'
			AND @pIsSend = 'Y';
            --AND (
            --        wAgentIdentity = 'GAMBLERS'
            --        OR wAgentIdentity = 'CREDIT_GAMBLERS'
            --    );


        DECLARE @sVarCompNo VARCHAR(10) = '';
        DECLARE @sRowID VARCHAR(30) = '';
        DECLARE @sVarUpdBy VARCHAR(30) = '';


        SELECT
            @sVarCompNo = CONVERT(VARCHAR(10), @sCompNo);
        SELECT
            @sRowID = CONVERT(VARCHAR(30), @pPitTranRID);
        SELECT
            @sVarUpdBy = CONVERT(VARCHAR(30), @sUpdBy);



        --場面SMSQue
			IF @sIsSetSMSQue = 'Y'
			BEGIN
			    SET @sJsonSMSQueRequest
			        = N'{"pSMSType":"PITTRAN","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
			          + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
			          + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_SMSQue = (
			                           SELECT --TOP 1
			                               0 AS RowID,
			                               spt.CompNo AS CompNo,
			                               'PITTRAN' AS SMSType,
			                               @pPitTranRID AS ReferRID,
			                               @sUUID AS UUID,
			                               @sJsonSMSQueRequest AS JsonRequest,
			                               '' AS JsonContent,
			                               'O' AS RecStatus,
			                               GETDATE() AS CrtDT,
			                               @pUpdBy AS CrtBy,
			                               GETDATE() AS UpdDT,
			                               @pUpdBy AS UpdBy,
			                               '' AS Response,
			                               5 AS Priority,
			                               GETDATE() AS ActionDT
										   FROM #sPitTran spt
									   LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = spt.AgentCodeIn
									   WHERE mst.wValue IS NULL
			                           FOR XML RAW('Record'), ROOT('DataSet')
			                       );
			END;

			--Trip SMSQue
			IF @sIsSetTripSMSQue = 'Y'
			BEGIN
			    SET @sJsonTripSMSQueRequest
			        = N'{"pSMSType":"PITTRAN_TRIP","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID
			          + N',"pUUID":"' + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":'
			          + @sVarCompNo + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_TripSMSQue = (
			                               SELECT --TOP 1
			                                   0 AS RowID,
			                                   spt.CompNo AS CompNo,
			                                   'PITTRAN_TRIP' AS SMSType,
			                                   @pPitTranRID  AS ReferRID,
			                                   @sUUID AS UUID,
			                                   @sJsonTripSMSQueRequest AS JsonRequest,
			                                   '' AS JsonContent,
			                                   'O' AS RecStatus,
			                                   GETDATE() AS CrtDT,
			                                   @pUpdBy AS CrtBy,
			                                   GETDATE() AS UpdDT,
			                                   @pUpdBy AS UpdBy,
			                                   '' AS Response,
			                                   5 AS Priority,
			                                   GETDATE() AS ActionDT
			                              FROM #sPitTran spt
										   LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = spt.AgentCodeIn
										   WHERE mst.wValue IS NULL
			                               FOR XML RAW('Record'), ROOT('DataSet')
			                           );
			END;

			--MDTrip SMSQue
			IF @sIsSetMDTripSMSQue = 'Y'
			BEGIN
			    SET @sJsonTripSMSQueRequest
			        = N'{"pSMSType":"MD_TRIP","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + @sRowID + N',"pUUID":"'
			          + @sUUID + N'","pRefNoBPlay":null,"pCageCName":null,"pCageEName":null,"pCompNo":' + @sVarCompNo
			          + N',"pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + @sVarUpdBy + N'}';

			    SET @sXML_MDTripSMSQue = (
			                                 SELECT --TOP 1
			                                     0 AS RowID,
			                                     spt.CompNo AS CompNo,
			                                     'MD_TRIP' AS SMSType,
			                                    @pPitTranRID AS ReferRID,
			                                     @sUUID AS UUID,
			                                     @sJsonTripSMSQueRequest AS JsonRequest,
			                                     '' AS JsonContent,
			                                     'O' AS RecStatus,
			                                     GETDATE() AS CrtDT,
			                                     @pUpdBy AS CrtBy,
			                                     GETDATE() AS UpdDT,
			                                     @pUpdBy AS UpdBy,
			                                     '' AS Response,
			                                     5 AS Priority,
			                                     GETDATE() AS ActionDT
			                                 FROM #sPitTran spt
											 LEFT JOIN Rollsmary.dbo.mSysTable mst ON mst.wItemCode IN('PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3') AND mst.wValue = spt.AgentCodeIn
											 WHERE mst.wValue IS NULL
			                                 FOR XML RAW('Record'), ROOT('DataSet')
			                             );
			END;

			IF @sIsSetSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_SMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;

			IF @sIsSetTripSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_TripSMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;

			IF @sIsSetMDTripSMSQue = 'Y'
			BEGIN
			    EXEC spa.SetSMSQueProcs
			        @pXML = @sXML_MDTripSMSQue,
			        @pActionType = 'I',
			        @pMainCompNo = 99,
			        @pTestMode = 0,
			        @pIsReturnRID = 'N',
			        @pNonceToken = '',
			        @pErrCode = @pErrCode OUTPUT,
			        @pErrMsg = @pErrMsg OUTPUT;
			    IF @pErrCode > 0
			    BEGIN
			        RAISERROR(@pErrMsg, 16, 1);
			    END;
			END;
		END
		
		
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
			PitDate, CheckoutPitDate, Contact, OBJECT_NAME(@@PROCID) AS SPName, @pInputType AS InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			FROM @sOrgPitTranLog



				UPDATE swptl SET
				swptl.UpdBy = @pUpdBy,
				swptl.EndDT = NULL,
				swptl.UpdDT = @sUpdDT,
				swptl.PitStatus = 'A',
				swptl.CheckOutPitDate = NULL,
				swptl.IsNextShiftCheckOut = CASE WHEN @sIsNextShiftCheckOut = 'Y' THEN 'N' ELSE swptl.IsNextShiftCheckOut END
				FROM @sNewPitTranLog swptl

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
			PRINT @pErrMsg  
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
				THROW
    END CATCH

			IF OBJECT_ID('tempdb..#sPitTran') IS NOT NULL
			 DROP TABLE #sPitTran;

			IF OBJECT_ID('tempdb..#sPitTranSMS') IS NOT NULL
			 DROP TABLE #sPitTranSMS;

END
















GO
