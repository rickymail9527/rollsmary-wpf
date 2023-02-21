SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[EditShiftSumProcess]
/*
	Description:
	************
	This SP is used to update a particular PitTranRoll Record 

	Remarks: 
	********
	
	Example Execution:
	******************

	*/
	@pPitTranRollRID			BIGINT,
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

	DECLARE @sOrgPitTranLog AS TABLE (
	RowID  BIGINT,
	PitTranRID  BIGINT,
	CompNo  INT,
	CageCodeIn  varchar(14),
	AgentCodeIn  varchar(14),
	UUID  varchar(30),
	PitAuthType  varchar(10),
	AgentType  varchar(15),
	TableRID  BIGINT,
	SeatType  varchar(5),
	SeatID   INT,
	SeatStatus CHAR(1),
	CapitalRemark   nvarchar(1000),
	LeaveRemark   nvarchar(400),
	CurrCode   varchar(3),
	WinLoss   numeric(18, 4),
	RollingAmt   numeric(18, 4),
	TableAmt   numeric(18, 4),
	TmpTableAmt   numeric(18, 4),
	TableUpAmt   numeric(18, 4),
	AuthName   nvarchar(50),
	CustName   nvarchar(50),
	FromFollowBy BIGINT,
	ToFollowBy BIGINT,
	OperateType   varchar(5),
	Remark	   NVARCHAR(500),
	SMSRemark	   NVARCHAR(500),
	FollowBy   BIGINT,
	UpdBy   BIGINT,
	UpdDT   datetime2(7),
	StartDT   datetime2(7),
	EndDT   datetime2(7),
	PitStatus CHAR(1),
	CustNickName NVARCHAR(50), -- added on 10/02/2020
	CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
	ChangeSeatType CHAR(1), -- added on 18/02/2020
	CustBirthDate		DATE, -- added on 29/06/2020
	CustType			VARCHAR(10) -- added on 29/06/2020
	
	)

	DECLARE @sNewPitTranLog AS TABLE (
	RowID  BIGINT,
	PitTranRID  BIGINT,
	CompNo  INT,
	CageCodeIn  varchar(14),
	AgentCodeIn  varchar(14),
	UUID  varchar(30),
	PitAuthType  varchar(10),
	AgentType  varchar(15),
	TableRID  BIGINT,
	SeatType  varchar(5),
	SeatID   INT,
	SeatStatus CHAR(1),
	CapitalRemark   nvarchar(1000),
	LeaveRemark   nvarchar(400),
	CurrCode   varchar(3),
	WinLoss   numeric(18, 4),
	RollingAmt   numeric(18, 4),
	TableAmt   numeric(18, 4),
	TmpTableAmt   numeric(18, 4),
	TableUpAmt   numeric(18, 4),
	AuthName   nvarchar(50),
	CustName   nvarchar(50),
	FromFollowBy BIGINT,
	ToFollowBy BIGINT,
	OperateType   varchar(5),
	Remark	   NVARCHAR(500),
	SMSRemark	   NVARCHAR(500),
	FollowBy   BIGINT,
	UpdBy   BIGINT,
	UpdDT   datetime2(7),
	StartDT   datetime2(7),
	EndDT   datetime2(7),
	PitStatus CHAR(1),
	CustNickName NVARCHAR(50),  -- added on 10/02/2020				
	CapitalAmt NUMERIC(18,4), -- added on 18/02/2020
	ChangeSeatType CHAR(1), -- added on 18/02/2020
	CustBirthDate		DATE, -- added on 29/06/2020
	CustType			VARCHAR(10) -- added on 29/06/2020
	)

	SELECT @sPitTranRID = pt.RowID FROM dbo.pittran pt
	INNER JOIN dbo.pittranRoll ptr ON pt.RowID = ptr.PitTranRID
	WHERE ptr.RowID = @pPitTranRollRID

	SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 , @pErrMsg = '';
	SET NOCOUNT ON;	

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
				RowID,
				PitTranRID,
				CompNo,
				CageCodeIn,
				AgentCodeIn,
				UUID,
				PitAuthType,
				AgentType,
				TableRID,
				SeatType,
				SeatID,
				SeatStatus,
				CapitalRemark,
				LeaveRemark,
				CurrCode,
				WinLoss,
				RollingAmt,
				TableAmt,
				TmpTableAmt,
				TableUpAmt,
				AuthName,
				CustName,
				FromFollowBy,
				ToFollowBy,
				OperateType,
				Remark,
				SMSRemark,
				FollowBy,		
				UpdBy,
				UpdDT,
				StartDT,
				EndDT,
				PitStatus,
				CustNickName,
				CapitalAmt, -- added on 18/02/2020
				ChangeSeatType, -- added on 18/02/2020
				CustBirthDate, -- added on 29/06/2020
				CustType -- added on 29/06/2020
			)
			EXEC spq.GetPitTranForLog @pPitTranRID = @sPitTranRID -- bigint
			END

			-- simple update by PitTranRoll RowID
			UPDATE dbo.PitTranRoll
				SET WinLoss = @pWinLoss,
					TableAmt = @pTableAmt,
					UpdBy = @pUpdBy,
					UpdDT = dbo.fnUTC8Now()
			FROM dbo.PitTranRoll ptr
			WHERE ptr.RowID = @pPitTranRollRID 
			-- end of main logic

			
		IF @sEnablePitLog = 'Y' BEGIN		
		INSERT INTO @sNewPitTranLog
		(
		    RowID,
		    PitTranRID,
		    CompNo,
		    CageCodeIn,
		    AgentCodeIn,
		    UUID,
		    PitAuthType,
		    AgentType,
		    TableRID,
		    SeatType,
		    SeatID,
		    SeatStatus,
		    CapitalRemark,
		    LeaveRemark,
		    CurrCode,
		    WinLoss,
		    RollingAmt,
		    TableAmt,
		    TmpTableAmt,
		    TableUpAmt,
		    AuthName,
		    CustName,
		    FromFollowBy,
		    ToFollowBy,
		    OperateType,
			Remark,
			SMSRemark,
		    FollowBy,
		    UpdBy,
		    UpdDT,
		    StartDT,
		    EndDT,
			PitStatus,
			CustNickName,
			CapitalAmt, -- added on 18/02/2020
			ChangeSeatType, -- added on 18/02/2020
			CustBirthDate, -- added on 29/06/2020
			CustType -- added on 29/06/2020
		)
		SELECT RowID,
               PitTranRID,
               CompNo,
               CageCodeIn,
               AgentCodeIn,
               UUID,
               PitAuthType,
               AgentType,
               TableRID,
               SeatType,
               SeatID,
               SeatStatus,
               CapitalRemark,
               LeaveRemark,
               CurrCode,
               WinLoss,
               RollingAmt,
               TableAmt,
               TmpTableAmt,
               TableUpAmt,
               AuthName,
               CustName,
               FromFollowBy,
               ToFollowBy,
               OperateType,
			   Remark,
			   SMSRemark,
               FollowBy,
               UpdBy,
               UpdDT,
               StartDT,
               EndDT,
			   PitStatus,
			   CustNickName,
			   CapitalAmt, -- added on 18/02/2020
			   ChangeSeatType, -- added on 18/02/2020
			   CustBirthDate, -- added on 29/06/2020
			   CustType -- added on 29/06/2020
			   FROM @sOrgPitTranLog

		UPDATE swptl 
		SET swptl.WinLoss =  @pWinLoss,
		swptl.TableAmt = @pTableAmt,
		swptl.UpdBy = @pUpdBy,
		swptl.UpdDT = dbo.fnUTC8Now()
		FROM @sNewPitTranLog swptl
		
                     
		

		SET @sOrgXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
                                      tempXML.UUID,
                                      tempXML.PitAuthType,
                                      tempXML.AgentType,
                                      tempXML.TableRID,
                                      tempXML.SeatType,
                                      tempXML.SeatID,
									  tempXML.SeatStatus,
                                      tempXML.CapitalRemark,
                                      tempXML.LeaveRemark,
                                      tempXML.CurrCode,
                                      tempXML.WinLoss,
                                      tempXML.RollingAmt,
                                      tempXML.TableAmt,
                                      tempXML.TmpTableAmt,
                                      tempXML.TableUpAmt,
                                      tempXML.AuthName,
                                      tempXML.CustName,
									  tempXML.FromFollowBy,
									  tempXML.ToFollowBy,
                                      tempXML.OperateType,
									  tempXML.Remark,
									  tempXML.SMSRemark,
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.PitStatus,
									  tempXML.CustNickName,
									  tempXML.CapitalAmt, -- added on 18/02/2020
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
									  FROM @sOrgPitTranLog AS tempXML	FOR XML RAW('Record'),ROOT('DataSet'));			

			SET @sLogXMLStr = (SELECT tempXML.RowID,
									  tempXML.PitTranRID,
                                      tempXML.CompNo,
                                      tempXML.CageCodeIn,
                                      tempXML.AgentCodeIn,
                                      tempXML.UUID,
                                      tempXML.PitAuthType,
                                      tempXML.AgentType,
                                      tempXML.TableRID,
                                      tempXML.SeatType,
                                      tempXML.SeatID,
									  tempXML.SeatStatus,
                                      tempXML.CapitalRemark,
                                      tempXML.LeaveRemark,
                                      tempXML.CurrCode,
                                      tempXML.WinLoss,
                                      tempXML.RollingAmt,
                                      tempXML.TableAmt,
                                      tempXML.TmpTableAmt,
                                      tempXML.TableUpAmt,
                                      tempXML.AuthName,
                                      tempXML.CustName,
									  tempXML.FromFollowBy,
									  tempXML.ToFollowBy,
                                      tempXML.OperateType,
									  tempXML.Remark,
									  tempXML.SMSRemark,
                                      tempXML.FollowBy,
                                      tempXML.UpdBy,
                                      tempXML.UpdDT,
                                      tempXML.StartDT,
                                      tempXML.EndDT,
									  tempXML.PitStatus,
									  tempXML.CustNickName,
									  tempXML.CapitalAmt, -- added on 18/02/2020
									  tempXML.ChangeSeatType, -- added on 18/02/2020
									  tempXML.CustBirthDate, -- added on 29/06/2020
									  tempXML.CustType -- added on 29/06/2020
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
	

END
GO
