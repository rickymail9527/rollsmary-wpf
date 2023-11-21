SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRecover]
	/*
		exec [spa].[SetPitTranRecover] 80000000010046, 33000000010001, 10, 0, 0, ''
	*/
    @pPitTranRID    BIGINT,
	@pUpdBy			BIGINT,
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
        
	
    DECLARE  
        @sBeginTranCount INT          = 0,               
        @sUpdDT          DATETIME2(7) = dbo.fnUTC8Now(),  
		@sTableName		 VARCHAR(30) = 'PitTran',
		@sAgentLineGrp	 NVARCHAR(10) = '',
		@sOrgXMLStr		NVARCHAR(MAX),
        @sLogXMLStr		NVARCHAR(MAX),
		@sEnablePitLog	CHAR(1),
		@sSPName		VARCHAR(100) = OBJECT_NAME(@@PROCID)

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
		
    BEGIN TRY
        IF @sBeginTranCount = 0 
        BEGIN
        	BEGIN TRAN

			-- checking: PitTran -> RecStatus 唔係D 既就唔RECOVER
			IF (SELECT COUNT(*) FROM dbo.PitTran pt WHERE pt.RowID = @pPitTranRID AND pt.RecStatus <> 'D') > 0 BEGIN
				SET @pErrCode = 1;
				SET @pErrMsg = N'記錄沒有被刪除/已恢復, 所以不能恢愎此場面數';
				RAISERROR(@pErrMsg, 11, 1);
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

			UPDATE pt
			SET RecStatus = 'A', UpdBy = @pUpdBy, UpdDT = @sUpdDT
			FROM dbo.PitTran pt
			WHERE pt.RowID = @pPitTranRID	
			
			
			--Syn Record To Other LineGrp , AgentLineGrp = V 先Syn
			SELECT @sAgentLineGrp = wLineGrp 
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN dbo.PitTran pt ON pt.AgentCodeIn = ma.wAgentCodeIn
			WHERE pt.RowID = @pPitTranRID
			IF @sAgentLineGrp = 'V' 
			BEGIN
			EXEC RollsMary.spa.SynRecToOthLineGrp @pCompMainNo = @pMainCompNo ,    -- int
												   @pTableName = @sTableName ,     -- varchar(100)
												   @pRowId = @pPitTranRID ,        -- bigint
												   @pActionType = 'U' ,            -- varchar(10)
												   @pAgentLineGrp = @sAgentLineGrp , -- nvarchar(10)
												   @pSyncType = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'     -- varchar(10)
												   @pIsPostNow = 0 ,                -- bit
												   @pErrCode = @pErrCode OUTPUT ,   -- int
												   @pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)
			 IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;
			END
			--log--------------------------------------------------------------------------------------------------------------------------
			IF @sEnablePitLog = 'Y' BEGIN
			SELECT @sSPName = OBJECT_NAME(@@PROCID)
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
				swptl.PitStatus = 'A'			
				FROM @sNewPitTranLog swptl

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

					
					
			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
				   COMMIT;
		
			END	
		END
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
        SET @pErrMsg = @sCatchErrorMessage;
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			PRINT @pErrMsg  
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	
	
		END
		ELSE
				THROW
    END CATCH

END










GO
