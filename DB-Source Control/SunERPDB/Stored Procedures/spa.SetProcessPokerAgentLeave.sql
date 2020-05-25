SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessPokerAgentLeave]
    (	
		@pPokerTranAgentRID BIGINT,
		@pPokerReserveRID BIGINT,
		@pPokerTranRID VARCHAR(36),
		@pMainCompNo INT,
		@pUpdBy		BIGINT, 
		@pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pErrCode    INT     = 0 OUTPUT,
		@pErrMsg     NVARCHAR(200) OUTPUT
    )
AS 
    BEGIN	  

	   DECLARE  @sPokerTranAgentRoll XML,
				@sNow DATETIME2(7) = dbo.fnUTC8Now(),
				@sBeginTranCount INT = 0,
				@sRowID BIGINT = 0,
			    @sPokerReserve XML;	
				
	

    SET @sBeginTranCount = @@trancount;

	BEGIN TRY;
	IF @sBeginTranCount = 0
	BEGIN
		BEGIN TRAN
	END;
		
	
	--玩家離枱				
	IF  ISNULL(@pPokerTranAgentRID,0)<>0 BEGIN
			
	
		DECLARE @vDataSet_SetPokerTranAgentRoll TABLE
		(
			RowNum            BIGINT ,
			RowID             BIGINT,
			PokerTranRID      BIGINT,
			PokerAgentRollRID BIGINT,
			AgentCodeIn       VARCHAR(14),
			SeatID            INT,
			SeatType          VARCHAR(5),
			RecStatus         CHAR(1),
			StartDT           DATETIME2(7),
			EndDT             DATETIME2(7),

			ChipAmt           NUMERIC(18, 4),
			TableChipAmt      NUMERIC(18, 4),
			WinLossAmt        NUMERIC(18, 4),

			UpdBy             BIGINT,
			UpdDT             DATETIME2(7),
			CrtBy			  BIGINT,
			CrtTimestamp	  DATETIME2(7),
			PlayType		  VARCHAR(10),
			CustType		  VARCHAR(10),
			CustRid			  BIGINT,
			CustCName		  NVARCHAR(50),
			CustNickName	  NVARCHAR(50),
			SMSStage		  VARCHAR(10),
			RecordState       VARCHAR(1)
		);


	;WITH cteSetPokerTranAgentRoll AS(
			SELECT 	RowID,
					PokerTranRID,
					PokerAgentRollRID,
					AgentCodeIn,
					SeatID,
					SeatType,
					'T'  AS RecStatus,
					StartDT,
					@sNow AS EndDT,
					ptar.ChipAmt,
					ptar.TableChipAmt,
					ptar.WinLossAmt,
					@pUpdBy as	UpdBy,
					@sNow as	UpdDT,
					ptar.CrtBy,
					ptar.CrtTimestamp,
					ptar.PlayType,
					ptar.CustType,
					ptar.CustRid,
					ptar.CustCName,
					ptar.CustNickName,
					ptar.SMSStage,
					'U' AS RecordState
					FROM dbo.PokerTranAgentRoll ptar
					WHERE RowID=@pPokerTranAgentRID	
	)
		INSERT INTO @vDataSet_SetPokerTranAgentRoll
		(		    
		    RowID,
		    PokerTranRID,
		    PokerAgentRollRID,
		    AgentCodeIn,
		    SeatID,
		    SeatType,
		    RecStatus,
		    StartDT,
		    EndDT,
		    ChipAmt,
		    TableChipAmt,
		    WinLossAmt,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp,
		    PlayType,
		    CustType,
		    CustRid,
		    CustCName,
		    CustNickName,
		    SMSStage,
		    RecordState
		)
		SELECT sptar.RowID,
               sptar.PokerTranRID,
               sptar.PokerAgentRollRID,
               sptar.AgentCodeIn,
               sptar.SeatID,
               sptar.SeatType,
               sptar.RecStatus,
               sptar.StartDT,
               sptar.EndDT,
               sptar.ChipAmt,
               sptar.TableChipAmt,
               sptar.WinLossAmt,
               sptar.UpdBy,
               sptar.UpdDT,
               sptar.CrtBy,
               sptar.CrtTimestamp,
               sptar.PlayType,
               sptar.CustType,
               sptar.CustRid,
               sptar.CustCName,
               sptar.CustNickName,
               sptar.SMSStage,
               sptar.RecordState FROM cteSetPokerTranAgentRoll sptar
			   			   
		SET @sPokerTranAgentRoll =
					(SELECT  dspta.RowID,
                             dspta.PokerTranRID,
                             dspta.PokerAgentRollRID,
                             dspta.AgentCodeIn,
                             dspta.SeatID,
                             dspta.SeatType,
                             dspta.RecStatus,
                             dspta.StartDT,
                             dspta.EndDT,
                             dspta.ChipAmt,
                             dspta.TableChipAmt,
                             dspta.WinLossAmt,
                             dspta.UpdBy,
                             dspta.UpdDT,
                             dspta.CrtBy,
                             dspta.CrtTimestamp,
                             dspta.PlayType,
                             dspta.CustType,
                             dspta.CustRid,
                             dspta.CustCName,
                             dspta.CustNickName,
                             dspta.SMSStage,
                             dspta.RecordState
						FROM @vDataSet_SetPokerTranAgentRoll AS dspta
						FOR XML RAW('Record'), ROOT('DataSet')	
					)
				
			EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,             -- xml
												   @pMainCompNo = @pMainCompNo,  -- int
												   @pTestMode = 0,               -- int
												   @pNonceToken = '',            -- varchar(64)
												   @pErrCode = @pErrCode OUTPUT, -- int
												   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	
											   												 	

	END
	ELSE IF ISNULL(@pPokerReserveRID,0)<>0 BEGIN
		

				DECLARE @vDataSet_SetPokerReserve  TABLE
			(
				RowNum            BIGINT ,
				RowID             BIGINT,     
				GameType          VARCHAR(15),
				PokerAgentRollRID BIGINT,
				AgentCodeIn		  VARCHAR(14),
				CompNo		      INT,
				CageCodeIn        VARCHAR(14),
				PokaiAppRID	      VARCHAR(36),
				PokerTranRID	  BIGINT,
				PokerDate         DATE,
				ReservedDT        DATETIME2(7),
				ReservedCount     INT,
				RecStage          VARCHAR(10),
				CrtTimestamp      DATETIME2(7),
				CrtBy             BIGINT,
				UpdBy             BIGINT,
				UptDT             DATETIME2(7),
				RecordState       VARCHAR(1),
				IsInsertInvite    VARCHAR(1)
			);

			INSERT INTO @vDataSet_SetPokerReserve
			(			   
			    RowID,
			    GameType,
			    PokerAgentRollRID,
			    AgentCodeIn,
			    CompNo,
			    CageCodeIn,
			    PokaiAppRID,
			    PokerTranRID,
			    PokerDate,
			    ReservedDT,
			    ReservedCount,
			    RecStage,
			    CrtTimestamp,
			    CrtBy,
			    UpdBy,
			    UptDT,
			    RecordState,
			    IsInsertInvite
			)
			SELECT pr.RowID,
                   pr.GameType,
                   pr.PokerAgentRollRID,
                   pr.AgentCodeIn,
                   pr.CompNo,
				   pr.CageCodeIn,
				   pt.PokaiAppRID,
                   pr.PokerTranRID,
                   pr.PokerDate,
                   pr.ReservedDT,
                   pr.ReservedCount,              
                   'TERM',
                   pr.CrtTimestamp,
                   pr.UpdBy,
				   pr.CrtBy,
                   pr.UpdDT,
				   'U' AS RecordState,
				   'N' AS IsInsertInvite
			FROM dbo.PokerReserve pr		
			INNER JOIN dbo.PokerTran pt ON pt.RowID=pr.PokerTranRID
			WHERE pr.RowID=@pPokerReserveRID
				  AND pr.RecStage='ACTIVE' AND pr.RecStatus='T'

				  
			SET @sPokerReserve =
				(SELECT  dsspr.RowNum,
                         dsspr.RowID AS  PokerReserveRID,
                         dsspr.GameType,
                         dsspr.PokerAgentRollRID,
                         dsspr.AgentCodeIn,
                         dsspr.CompNo,
                         dsspr.CageCodeIn,
                         dsspr.PokaiAppRID,
                         dsspr.PokerTranRID,
                         dsspr.PokerDate,
                         dsspr.ReservedDT,
                         dsspr.ReservedCount,
                         dsspr.RecStage,
                         dsspr.CrtTimestamp,
                         dsspr.CrtBy,
                         dsspr.UpdBy,
                         dsspr.UptDT,
                         dsspr.RecordState,
                         dsspr.IsInsertInvite
					FROM @vDataSet_SetPokerReserve AS dsspr
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)

				
			EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
				                     @pMainCompNo = @pMainCompNo,             -- int
				                     @pTestMode = 0,               -- int
				                     @pNonceToken = '',            -- varchar(64)
				                     @pErrCode = @pErrCode OUTPUT, -- int
				                     @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				

		


	END
    
	
	


	IF @sBeginTranCount = 0
		AND @@trancount > 0
	BEGIN		
	--ROLLBACK	
		COMMIT
	END
	END TRY
	
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg
	END CATCH

    END;
	
GO
