SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomerExt]
	@pXML			XML,
	@pPitTranRID	BIGINT = 0,
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

	/*
		-- 21/01/2021
		-- @pPittranRID 唔係0 先落LOG ***
		SetCustomerExt 加PITTRANRID PARAM 之後 有幾個相關SP 同場面冇關:
		SetDeleteCustomer, 
		SetProcessCustomerManagment, 
		SetProcessPokerTranAgent
		呢幾個SP 入0 就OK
	*/

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'CustomerExt', -- For RowID
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
		@sOrgXMLStr				NVARCHAR(MAX),
        @sLogXMLStr				NVARCHAR(MAX),
		@sEnablePitLog			CHAR(1),
		@sSPName				VARCHAR(100) = OBJECT_NAME(@@PROCID),
		@sUpdBy					BIGINT,
		@sContact_Log			NVARCHAR(2000),
		@sCustomerRID			BIGINT,
		@sPitTranRID			BIGINT = @pPitTranRID -- RowID for log

	DECLARE @vDataSet_SetCustomerExt TABLE(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID				BIGINT, 
		CustomerRID			BIGINT, 		
		ExtType				VARCHAR(30), 
		ExtValue			NVARCHAR(200), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';


	INSERT INTO @vDataSet_SetCustomerExt
	(
	    RowID,
	    CustomerRID,
	    ExtType,
	    ExtValue,
	    UpdBy,
	    UpdDT,
		RecordState
	)	
	SELECT
		RowID			= T.tmp.value('@RowID',			'BIGINT'), 
		CustomerRID		= T.tmp.value('@CustomerRID',	'BIGINT'), 		
		ExtType			= T.tmp.value('@ExtType',		'VARCHAR(30)'), 
		ExtValue		= T.tmp.value('@ExtValue',		'NVARCHAR(200)'), 
		UpdBy			= T.tmp.value('@UpdBy',			'BIGINT'), 
		UpdDT			= T.tmp.value('@UpdDT',			'DATETIME2(7)'),
		RecordState		= T.tmp.value('@RecordState',	'CHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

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
	
	SELECT TOP 1 @sUpdBy = vdssce.UpdBy, 
	@sCustomerRID = vdssce.CustomerRID
	FROM @vDataSet_SetCustomerExt AS vdssce

	UPDATE vdssce
	SET vdssce.RecordState = CASE WHEN ce.ExtType IS NULL THEN 'I' ELSE vdssce.RecordState END
	FROM @vDataSet_SetCustomerExt vdssce
	LEFT JOIN dbo.CustomerExt ce
		ON ce.CustomerRID = vdssce.CustomerRID
		AND ce.ExtType = vdssce.ExtType

    
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END
				
				--only log when the current transaction is the only transaction---------------------------------------------------------
				IF @sBeginTranCount = 0 AND @sPitTranRID <> 0 BEGIN -- @sPitTranRID 唔係0 先落LOG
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
					EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint
					END
				END
				        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetCustomerExt))
				BEGIN
				
					-----------------------------------------------------------------------------------------------------------------
					IF (SELECT RecordState FROM @vDataSet_SetCustomerExt WHERE wRowNum = @sLoopStart) = 'I' BEGIN

						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

						INSERT INTO dbo.CustomerExt
						(
						    RowID,
						    CustomerRID,
						    CrtTimestamp,
						    ExtType,
						    ExtValue,
						    UpdBy,
						    UpdDT
						)						
						SELECT							
                            @sRowID,
                            CustomerRID,
							dbo.fnUTC8Now(),
                            ExtType,
                            ExtValue,
                            UpdBy,
                            @sUpdDt                            
						FROM
							@vDataSet_SetCustomerExt 
						WHERE 
							wRowNum = @sLoopStart

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerExt where wRowNum = @sLoopStart) = 'U' BEGIN						

						UPDATE 
							ce
						SET
							ce.ExtValue = tmp.ExtValue,
							UpdBy = tmp.UpdBy, 
							UpdDt = @sUpdDt
						FROM dbo.CustomerExt ce
						INNER JOIN @vDataSet_SetCustomerExt tmp 
							ON tmp.wRowNum = @sLoopStart 
							AND tmp.CustomerRID = ce.CustomerRID
							AND tmp.ExtType = ce.ExtType

					END
					ELSE IF (SELECT RecordState FROM @vDataSet_SetCustomerExt where wRowNum = @sLoopStart) = 'D' BEGIN

						--SET @pErrCode = 1;
						--RAISERROR ('Deleted operation is not allowed', 16, 1);
						DELETE ce
						FROM dbo.CustomerExt ce
						INNER JOIN @vDataSet_SetCustomerExt tmp 
						ON tmp.RowID = ce.RowID
						
					END

					Set @sLoopStart = @sLoopStart + 1
	
				END
			--only log when the current transaction is the only transaction--------------------------------------------------------------------------
			IF @sBeginTranCount = 0 AND @sPitTranRID <> 0 BEGIN -- @sPitTranRID 唔係0 先落LOG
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

				SELECT
				@sContact_Log = STRING_AGG(ce.ExtType + N':' + ce.ExtValue , N'、' )  WITHIN GROUP (ORDER BY ce.CrtTimestamp)
				from dbo.CustomerExt AS ce
				WHERE
				ce.CustomerRID = @sCustomerRID AND
				ce.ExtValue <> N''
				GROUP BY ce.CustomerRID

				UPDATE swptl SET
					swptl.Contact = @sContact_Log,
					swptl.UpdBy = @sUpdBy,
					swptl.UpdDT = @sUpdDt			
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
           IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;
		
    END TRY
    BEGIN CATCH
		        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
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
                END;
            ELSE
                THROW;
        END CATCH;
		   

END


GO
