SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[UpdatePitTranShiftDate_ByRowID]
	@pPitTranRID	BIGINT ,
	@pUpdBy			BIGINT,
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
	@sUUID					VARCHAR(30),
	@sUpdDT					DATETIME2(7) = dbo.fnUTC8Now(),
	@sIsNextShiftCheckIn		CHAR(1), -- added on 27/05/2019
	@sCurrShift DATETIME2(7),
	@sCurrPitDate DATE,
	@sOrgXMLStr		NVARCHAR(MAX),
    @sLogXMLStr		NVARCHAR(MAX),
	@sEnablePitLog	CHAR(1),
	@sSPName		VARCHAR(100) = OBJECT_NAME(@@PROCID)
		
	DECLARE 
	@sCageCodeIn VARCHAR(14);

	DECLARE @sOrgPitTranLog AS TABLE (
	RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn varchar(14), AgentCodeIn varchar(14), UUID varchar(30), PitAuthType varchar(10), 
	AgentType varchar(15), TableRID BIGINT, SeatType varchar(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark nvarchar(1000), LeaveRemark nvarchar(400), CurrCode varchar(3),
	WinLoss numeric(18, 4), RollingAmt numeric(18, 4), TableAmt numeric(18, 4), TmpTableAmt numeric(18, 4), TableUpAmt numeric(18, 4), AuthName nvarchar(100), 
	CustName nvarchar(50), FromFollowBy BIGINT, ToFollowBy BIGINT, OperateType varchar(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
	UpdDT datetime2(7), StartDT datetime2(7), EndDT datetime2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
	ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10), -- OP# 27099 -- added on 11/12/2020 
	CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), CityCode VARCHAR(14), 
	CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, 
	Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10), PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)

	DECLARE @sNewPitTranLog AS TABLE ( 
	RowID BIGINT, PitTranRID BIGINT, CompNo INT, CageCodeIn varchar(14), AgentCodeIn varchar(14), UUID varchar(30), PitAuthType varchar(10), 
	AgentType varchar(15), TableRID BIGINT, SeatType varchar(5), SeatID INT, SeatStatus CHAR(1), CapitalRemark nvarchar(1000), LeaveRemark nvarchar(400), CurrCode varchar(3),
	WinLoss numeric(18, 4), RollingAmt numeric(18, 4), TableAmt numeric(18, 4), TmpTableAmt numeric(18, 4), TableUpAmt numeric(18, 4), AuthName nvarchar(100), 
	CustName nvarchar(50), FromFollowBy BIGINT, ToFollowBy BIGINT, OperateType varchar(5), Remark NVARCHAR(500), SMSRemark NVARCHAR(500), FollowBy BIGINT, UpdBy BIGINT, 
	UpdDT datetime2(7), StartDT datetime2(7), EndDT datetime2(7), PitStatus CHAR(1), CustNickName NVARCHAR(50), CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
	ChangeSeatType CHAR(1), CustBirthDate DATE, CustType VARCHAR(10), -- OP# 27099 -- added on 11/12/2020 
	CustReferRID BIGINT, MemberClubCode NVARCHAR(200), CustRemark NVARCHAR(500), ID NVARCHAR(100), Nationality VARCHAR(3), ProvinceCode VARCHAR(14), CityCode VARCHAR(14), 
	CountyCode VARCHAR(14), CustomerRemark NVARCHAR(500), AdmissionID BIGINT, IsNextShiftCheckIn CHAR(1), IsNextShiftCheckOut CHAR(1), PitDate DATE, CheckoutPitDate DATE, 
	Contact NVARCHAR(2000), SPName VARCHAR(100), InputType VARCHAR(10), PitTranRollPitDate DATE, WinLossOld NUMERIC(18,4), TableAmtOld NUMERIC(18,4), PitRemark NVARCHAR(500)
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	SELECT @sCurrShift =  dbo.fnShiftCurrEndDT()
	;WITH ctePitDateDetail AS (
	SELECT 
	CompNo,
	CageCodeIn,
	IsNextShiftCheckIn -- added on 27/05/2019
	FROM dbo.PitTran WHERE RowID = @pPitTranRID)

	-- Current PitDate and save IsNewShiftCheckIn

	SELECT 
		@sCageCodeIn = cpdd.CageCodeIn,
		@sCurrPitDate = ps.PitDate,
		@sIsNextShiftCheckIn = cpdd.IsNextShiftCheckIn   -- added on 27/05/2019
	FROM dbo.PitShift ps
	INNER JOIN ctePitDateDetail cpdd
	ON cpdd.CompNo = ps.CompNo
	AND cpdd.CageCodeIn = ps.CageCodeIn
	AND @sCurrShift = ps.EndDT

	--SELECT @sIsNewShiftCheckIn = pt.IsNewShiftCheckIn 
	--FROM dbo.PitTran pt WHERE RowID = @pPitTranRID



	
	
	BEGIN TRY
			IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		--log--------------------------------------------------------------------------------------------------------------------------
		SELECT @sEnablePitLog = ItemValue FROM dbo.SysTable WHERE ItemCode = 'Is_Enable_PitLog'
		IF @sEnablePitLog = 'Y' BEGIN
		INSERT INTO @sOrgPitTranLog
		( 
		RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, 
		WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT,
		StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, -- added on 18/02/2020 
		ChangeSeatType, CustBirthDate, CustType, -- OP # 27099 [場面V3] 新增操作記錄版面 -- 11/12/2020 
		CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, 
		PitDate, CheckoutPitDate, Contact, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
		)
		EXEC spq.GetPitTranForLog @pPitTranRID = @pPitTranRID -- bigint
		END
		-----------------------------------------------------------------------------------------------------------------------------------

		DECLARE @sNextShiftPitDate DATE = DATEADD(DAY, 1, @sCurrPitDate) 
		-- TODO: check checkin flag
		--搬上更
		--PitTranRoll全部搬
			IF @sIsNextShiftCheckIn = 'Y' -- if else added on 27/05/2019
			BEGIN
			
				UPDATE dbo.PitTran SET PitDate = @sCurrPitDate, IsNextShiftCheckIn = 'N' , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE RowID = @pPitTranRID 
				UPDATE dbo.PitTranRoll SET PitDate = @sCurrPitDate , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID 
				UPDATE dbo.PitTranCapital SET PitDate = @sCurrPitDate , UpdDT = @sUpdDT, UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' AND PitDate = @sNextShiftPitDate
			END
			ELSE 
			BEGIN
			--搬下更 
			--PitTranRoll全部搬
				UPDATE dbo.PitTran 
					SET 
					PitDate = @sNextShiftPitDate, 
					IsNextShiftCheckIn = 'Y',
					UpdDT = @sUpdDT, 
					UpdBy = @pUpdBy
				WHERE RowID = @pPitTranRID
				UPDATE dbo.PitTranRoll 
					SET 
					PitDate = @sNextShiftPitDate ,
					UpdDT = @sUpdDT,
					UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID 
				UPDATE dbo.PitTranCapital 
					SET 
					PitDate = @sNextShiftPitDate,
					UpdDT = @sUpdDT,
					UpdBy = @pUpdBy
				WHERE PitTranRID = @pPitTranRID AND RecStatus = 'A' AND PitDate = @sCurrPitDate
			END
			--log--------------------------------------------------------------------------------------------------------------------------
			IF @sEnablePitLog = 'Y' BEGIN
			INSERT INTO @sNewPitTranLog
			(
			RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode, 
			WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT,
			StartDT, EndDT, PitStatus, CustNickName, CapitalAmt, -- added on 18/02/2020 
			ChangeSeatType, CustBirthDate, CustType, -- OP # 27099 [場面V3] 新增操作記錄版面 -- 11/12/2020 
			CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode, CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, 
			PitDate, CheckoutPitDate, Contact, SPName, InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			)
			SELECT RowID, PitTranRID, CompNo, CageCodeIn, AgentCodeIn, UUID, PitAuthType, AgentType, TableRID, SeatType, SeatID, SeatStatus, CapitalRemark, LeaveRemark, CurrCode,
			WinLoss, RollingAmt, TableAmt, TmpTableAmt, TableUpAmt, AuthName, CustName, FromFollowBy, ToFollowBy, OperateType, Remark, SMSRemark, FollowBy, UpdBy, UpdDT, StartDT, 
			EndDT, PitStatus, CustNickName, CapitalAmt, ChangeSeatType, CustBirthDate, CustType, CustReferRID, MemberClubCode, CustRemark, ID, Nationality, ProvinceCode, CityCode,
			CountyCode, CustomerRemark, AdmissionID, IsNextShiftCheckIn, IsNextShiftCheckOut, PitDate, CheckoutPitDate, Contact, @sSPName AS SPName,
			'MARY' AS InputType, PitTranRollPitDate, WinLossOld, TableAmtOld, PitRemark
			FROM @sOrgPitTranLog

			UPDATE swptl SET
				swptl.UpdBy = @pUpdBy,
				swptl.UpdDT = @sUpdDT,
				swptl.PitDate = pt.PitDate,
				swptl.IsNextShiftCheckIn = pt.IsNextShiftCheckIn
				FROM @sNewPitTranLog swptl
				INNER JOIN dbo.PitTran AS pt
				ON pt.RowID = @pPitTranRID

			SET @sOrgXMLStr = (
			SELECT tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType, tempXML.TableRID,
			tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss, tempXML.RollingAmt, tempXML.TableAmt,
			tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, 
			tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus, tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType,
			tempXML.CustBirthDate, tempXML.CustType, tempXML.CustReferRID, tempXML.MemberClubCode, tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode,
			tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, tempXML.AdmissionID, tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate,
			tempXML.CheckoutPitDate, tempXML.Contact, '' AS SPName, '' AS InputType, tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sOrgPitTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet')
			);

			SET @sLogXMLStr = (
			SELECT tempXML.RowID, tempXML.PitTranRID, tempXML.CompNo, tempXML.CageCodeIn, tempXML.AgentCodeIn, tempXML.UUID, tempXML.PitAuthType, tempXML.AgentType,
			tempXML.TableRID, tempXML.SeatType, tempXML.SeatID, tempXML.SeatStatus, tempXML.CapitalRemark, tempXML.LeaveRemark, tempXML.CurrCode, tempXML.WinLoss,
			tempXML.RollingAmt, tempXML.TableAmt, tempXML.TmpTableAmt, tempXML.TableUpAmt, tempXML.AuthName, tempXML.CustName, tempXML.FromFollowBy, tempXML.ToFollowBy, 
			tempXML.OperateType, tempXML.Remark, tempXML.SMSRemark, tempXML.FollowBy, tempXML.UpdBy, tempXML.UpdDT, tempXML.StartDT, tempXML.EndDT, tempXML.PitStatus,
			tempXML.CustNickName, tempXML.CapitalAmt, tempXML.ChangeSeatType, tempXML.CustBirthDate, tempXML.CustType, tempXML.CustReferRID, tempXML.MemberClubCode,
			tempXML.CustRemark, tempXML.ID, tempXML.Nationality, tempXML.ProvinceCode, tempXML.CityCode, tempXML.CountyCode, tempXML.CustomerRemark, tempXML.AdmissionID, 
			tempXML.IsNextShiftCheckIn, tempXML.IsNextShiftCheckOut, tempXML.PitDate, tempXML.CheckoutPitDate, tempXML.Contact, tempXML.SPName, tempXML.InputType,
			tempXML.PitTranRollPitDate, tempXML.WinLossOld, tempXML.TableAmtOld, tempXML.PitRemark
			FROM @sNewPitTranLog AS tempXML FOR XML RAW('Record'),ROOT('DataSet')
			);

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
		IF @sBeginTranCount = 0 AND @@trancount > 0
		BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END;

		SELECT @sCageCodeIn AS CageCodeIn
		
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
