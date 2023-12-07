SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetNextShiftPitTranRoll]
/*
	Description:
	************
	This SP is used to insert a particular PitTranRoll Record for 下更離場

	Remarks: 
	********
	
	
	Example Execution:
	******************

	*/
	@pPitTranRID	BIGINT,
	@pPitDate		DATE,
	@pWinLoss		NUMERIC(18,4),
	@pTableAmt		NUMERIC(18,4),
	@pUpdBy			BIGINT,
	@pMainCompNo	INT,
	@pTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN


    DECLARE 
    @sBeginTranCount	INT = 0,
	@sEnablePitLog CHAR(1),
	@sOrgXMLStr NVARCHAR(MAX),
    @sLogXMLStr NVARCHAR(MAX),
	@sPitTranRID BIGINT

	CREATE TABLE #sPitTranRoll
    (
        RowID        BIGINT,
        PitTranRID   BIGINT,
        PitDate      DATE,
        CrtTimestamp DATETIME2(7),
        Rolling      NUMERIC(18, 4),
        WinLoss      NUMERIC(18, 4),
		TableAmt     NUMERIC(18, 4),     
		TmpTableAmt  NUMERIC(18, 4),     
        UUID         VARCHAR(30),
        RecStatus    CHAR(1),
        IsShiftSum   CHAR(1),
        UpdBy        BIGINT,
        UpdDT        DATETIME2(7),
        RecordState  CHAR(1)
    );

	DECLARE @sOrgPitTranLog AS TABLE (
		RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn varchar(14), AgentCodeIn varchar(14), UUID varchar(30), PitAuthType varchar(10), 
		AgentType varchar(15), TableRID BIGINT, SeatType varchar(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark nvarchar(1000), 
		LeaveRemark nvarchar(400), CurrCode varchar(3), WinLoss numeric(18, 4), RollingAmt numeric(18, 4), TableAmt numeric(18, 4), 
		TmpTableAmt numeric(18, 4), TableUpAmt numeric(18, 4), AuthName nvarchar(100), CustName nvarchar(50), FromFollowBy BIGINT, 
		ToFollowBy BIGINT, OperateType varchar(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
		UpdDT datetime2(7), StartDT datetime2(7), EndDT datetime2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), 
		ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10),
		-- OP# 27099 [場面V3] 新增操作記錄版面 -- added on 11/12/2020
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



	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 , @pErrMsg = '';
	SET NOCOUNT ON;	

	DECLARE @sUUID VARCHAR(30),
	@sNow DATETIME2(7) = dbo.fnUTC8Now(),
	@sRolling NUMERIC(18,4),
	@sXML_Roll   XML;

	SET @sUUID = Rollsmary.dbo.fnGetGuid(@pMainCompNo, 'PIT');
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;
			--Get PitTranLog Table 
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


			
		
 

		   SELECT TOP 1 @sRolling = Rolling FROM dbo.PitTranRoll
		   WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' ORDER BY CrtTimestamp DESC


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
			SELECT 0,
			@pPitTranRID, 
			@pPitDate,
			@sNow,
			ISNULL(@sRolling, 0),
			@pWinLoss,	
			@pTableAmt,
			0,		
			@sUUID,
			'A',
			'N',
			@pUpdBy,
			@sNow,
			'I'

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
           SELECT TOP 1 RowID,
                        PitTranRID,
                        PitDate,
                        CrtTimestamp,
                        Rolling,
                        WinLoss,
						TableAmt,
                        TmpTableAmt,                  
                        UUID,
                        'T',
                        IsShiftSum,
                        @pUpdBy,
                        @sNow ,
						'U'
						FROM dbo.PitTranRoll
		   WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' AND IsShiftSum = 'N' ORDER BY CrtTimestamp DESC



			SET @sXML_Roll = '';
            SELECT
                @sXML_Roll = (
                   SELECT RowID,
                          PitTranRID,
                          PitDate,
                          CrtTimestamp,
                          Rolling,
                          WinLoss,
						  TmpTableAmt,
                          TableAmt,             
                          UUID,
                          RecStatus,
                          IsShiftSum,
                          UpdBy,
                          UpdDT,
                          RecordState FROM #sPitTranRoll
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

		    EXEC spa.SetPitTranRoll @pXML = @sXML_Roll,                 -- xml
		                            @pMainCompNo = @pMainCompNo,             -- int
		                            @pTestMode = @pTestMode,               -- int
		                            @pNonceToken = '',            -- varchar(64)
		                            @pErrCode = @pErrCode OUTPUT, -- int
		                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		    IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END	
			

			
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
		PitDate, CheckoutPitDate, Contact, OBJECT_NAME(@@PROCID) AS SPName, 'MARY' AS InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
		FROM @sOrgPitTranLog

		UPDATE swptl 
		SET swptl.WinLoss =  @pWinLoss,
		swptl.TableAmt = @pTableAmt,
		swptl.UpdBy = @pUpdBy,
		swptl.UpdDT = dbo.fnUTC8Now(),
		swptl.PitTranRollPitDate = sptr.PitDate,
		swptl.WinLossOld = sptr.WinLoss,
		swptl.TableAmtOld = sptr.TableAmt
		FROM @sNewPitTranLog swptl 
		LEFT JOIN #sPitTranRoll AS sptr
			ON swptl.PitTranRID = sptr.PitTranRID
			AND sptr.RowID <> 0
			AND sptr.RecStatus = 'T' 
                     
		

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
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;
            SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
            BEGIN
                IF @xstate <> 0
                    ROLLBACK;
        
				-- Write Log
                EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE
                THROW;
        END CATCH;

		IF OBJECT_ID('tempdb..#sPitTranRoll') IS NOT NULL
        DROP TABLE #sPitTranRoll;
	

END



GO
