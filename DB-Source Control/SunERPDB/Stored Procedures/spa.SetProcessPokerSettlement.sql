SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPokerSettlement]
    (	@pPokerTranRID BIGINT,	
		@pPokaiAppRID VARCHAR(36),
		--@pPokerInsTranXML XML,
		@pPokerInsTranRID BIGINT,
		@pPokerInsBalChipAmt NUMERIC(18,4),	
		@pAgentListXML   XML,
		@pPokerInsRatioXML XML,
		@pActionType     CHAR(1),  -- S-保險結算 , L-離場 , F-完結, C-轉台
		@pMainCompNo    INT=10,
		@pUpdBy			BIGINT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT	
    )
AS 
    BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();
	DECLARE @sPokerTranAgentRoll XML,
	 @sPokerInsuranceRatioXML XML,
	 @sPokerTranCentreXML XML,
	 @sNewPokerInsTranRID BIGINT,
	 @sIsNewPokerInsurance CHAR(1) = 'Y',
	 @sPokerReserve XML;

	DECLARE @result TABLE(
		RowID BIGINT
	)
	--SELECT * FROM @result 
	--RETURN;

	CREATE TABLE #tmpPokerTranCentre(
		RowID bigint,
		PokerTranRID bigint,
		PokerTranRefNo varchar(20),
		PokerTranAgentRID bigint,
		AgentCodeIn varchar(14),
		CompNo int,
		CageCodeIn varchar(14),
		CrtBy	BIGINT,
		CrtTimestamp datetime2(7),
		PokerTranCentreRID BIGINT,
		UUID varchar(30),
		TranRefRID bigint,
		TranRefNo varchar(50),
		RecStatus varchar(10),
		RecType varchar(20),
		TranType VARCHAR(5),
		CurrCode varchar(3),
		SettlementRID bigint,
		Amount numeric(18, 4),
		ReqChipBAmt numeric(18, 4),
		ReqIOUAmt numeric(18, 4),
		ReqCashAmt numeric(18, 4),
		ChipAmt numeric(18, 4),
		SourceType varchar(15),
		HasIVR CHAR(1),
		UpdBy	BIGINT,
		UpdDT	DATETIME2(7),
        RecordState    VARCHAR(1)
	)
	
	CREATE TABLE #temp_PokerSettlementTranDtl(
		RowNum   int null,
		RowID	bigint null,
		PokerAgentRollRID	bigint null,	
		AgentCodeIn	varchar(14) null,
		SettleType	varchar(10) null,		
		PokerInsTranRID	bigint null,
		Amount	numeric(18, 4) null,
		UpdBy	bigint null,
		UpdDT	datetime2(7) null		,
		CrtBy	bigint	 null,
		CrtTimestamp	datetime2(7) null
	
	)

	CREATE TABLE  #temp_PokerSettlementTran(		
			RowNum   int ,
			RowID	BIGINT ,
			PokerAgentRollRID	bigint,			
			AgentCodeIn	varchar(14),
			CommissionAmt	numeric(18, 4),
			InsuranceWLAmt	numeric(18, 4),
			TotalAmt	numeric(18, 4),
			UpdBy	bigint,
			UpdDT	datetime2(7),
			CrtBy	bigint,
			CrtTimestamp	datetime2(7)	
	)

	CREATE TABLE #tmpPokerInsuranceRatio(
		AgentCodeIn VARCHAR(14),
		Ratio NUMERIC(12,6)
	);
	
 	CREATE TABLE #tempPokerAgentRoll(	
			PokerTranAgentRollRID    BIGINT,
			PokerAgentRollRID BIGINT,
			AgentCodeIn varchar(14),
            AuthAgentCodeIn varchar(14),
			CompNo			  INT,
			CageCodeIn		  VARCHAR(14),
			SeatID            INT,
			SeatType          VARCHAR(5),
			SysRemark nvarchar(200),
            SMSRemark nvarchar(200),
			RecStage varchar(10),
			CapitalAmt numeric(18,4),
			ChipAmt numeric(18,4),
			TableChipAmt numeric(18,4),
			WinLossAmt numeric(18,4),			
			StartDT datetime2(7),
			EndDT datetime2(7),
			IsOwner CHAR(1),
			UpdBy             BIGINT,
			UpdDT             datetime2(7),
		)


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
			UpdBy             BIGINT,
			UpdDT             DATETIME2(7),
			RecordState       VARCHAR(1)
		);


			
		IF @pAgentListXML IS NOT NULL
        BEGIN
					
            INSERT INTO #tempPokerAgentRoll(
			   PokerTranAgentRollRID  ,
			   PokerAgentRollRID,
               AgentCodeIn,
               AuthAgentCodeIn,
			   CompNo,
			   CageCodeIn,
			   SeatID,
			   SeatType,
               SysRemark,
               SMSRemark,
               RecStage,              
			   StartDT,
			   EndDT,		
			   UpdBy,
			   UpdDT
            )
            SELECT PokerTranAgentRollRID  = T.tmp.value('@PokerTranAgentRollRID', 'BIGINT'), 
				PokerAgentRollRID  = T.tmp.value('@PokerAgentRollRID', 'BIGINT'),
				   AgentCodeIn   = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
				   AuthAgentCodeIn  = T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)'),
				   CompNo  =   T.tmp.value('@CompNo', 'int'),
				   CageCodeIn  =   T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
				   SeatID  = T.tmp.value('@SeatID', 'INT'),
				   SeatType  = T.tmp.value('@SeatType', 'nvarchar(200)'),
				   SysRemark  = T.tmp.value('@SysRemark', 'nvarchar(200)'),
				   SMSRemark  = T.tmp.value('@SMSRemark', 'nvarchar(200)'),
                   RecStage  = T.tmp.value('@RecStage',   'VARCHAR(10)'),			
				   StartDT  = T.tmp.value('@StartDT',   'datetime2(7)'),
				   EndDT  = T.tmp.value('@EndDT',   'datetime2(7)'),				
				   UpdBy  = T.tmp.value('@UpdBy',   'BIGINT'),
				   UpdDT  = T.tmp.value('@UpdDT',   'datetime2(7)')
            FROM @pAgentListXML.nodes('/DataSet/Record') T(tmp);
        END;			

		DECLARE @vPokerInsRatioTable TABLE(
			RowNum INT,
			AgentCodeIn VARCHAR(14),
			Ratio  numeric(12, 6)	,
			RecordState   CHAR(1)
		);

	   IF @pPokerInsRatioXML IS NOT NULL
        BEGIN
            INSERT INTO @vPokerInsRatioTable(
               RowNum,
			   AgentCodeIn,
			   Ratio,
			   RecordState
            )
            SELECT RowNum       = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')),
                   AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   Ratio  = T.tmp.value('@Ratio',   'numeric(12, 6)') ,
				   RecordState　 = T.tmp.value('@RecordState',   'varchar(1)')      
            FROM @pPokerInsRatioXML.nodes('/DataSet/Record') T(tmp);
        END;



	    SET @pErrCode = 0;
        SET @pErrMsg  = NULL;

		
	    IF(@pPokerTranRID = 0) AND ISNULL(@pPokaiAppRID,'')=''
        BEGIN
            SET @pErrCode = 999;
            SET @pErrMsg = N'遊戲不能為空.';
            RETURN;
        END;
		  
		DECLARE @sBeginTranCount INT = 0,
				@sRowID BIGINT = 0,			
				@sTableName	VARCHAR(50) = 'PokerSettlementTran', -- For RowID
				@sLoopStart		INT	 = 1;
				
	
		BEGIN TRY;
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END;
        
		SELECT @pPokerInsTranRID = pit.RowID
		FROM dbo.PokerTran AS pt 
		INNER JOIN dbo.PokerInsuranceTran AS pit ON pit.PokerTranRID = pt.RowID AND pit.RecStatus = 'A'
		WHERE pt.PokaiAppRID = @pPokaiAppRID OR pt.RowID = @pPokerTranRID
		AND @pPokerInsTranRID <> pit.RowID

		--如果balance 不變, 不用結算及開新保險dtl
		/*		
		IF (SELECT pit.CapitalChipAmt
			FROM dbo.PokerInsuranceTran pit WHERE pit.RowID = @pPokerInsTranRID) = @pPokerInsBalChipAmt AND @pActionType IN ('S','L','C') BEGIN
			SET @sIsNewPokerInsurance = 'N';	    
			
			SET @sNewPokerInsTranRID = @pPokerInsTranRID;			                                                                                                                                           
		END		
		*/





	--玩家離枱		
	IF @pActionType='L' BEGIN			
		
	DECLARE @PokerTranAgentRollRID BIGINT
	SET @PokerTranAgentRollRID=(SELECT TOP 1 ptar.RowID FROM dbo.PokerTranAgentRoll ptar INNER JOIN #tempPokerAgentRoll tpar ON tpar.AgentCodeIn=ptar.AgentCodeIn AND ptar.RecStatus='A' ORDER BY ptar.StartDT DESC	 )

	IF  ISNULL(@PokerTranAgentRollRID,0)<>0 BEGIN

	WITH cteSetPokerTranAgentRoll AS(
	SELECT 	RowID,
			PokerTranRID,
			PokerAgentRollRID,
			AgentCodeIn,
			SeatID,
			SeatType,
			'T'  AS RecStatus,
			StartDT,
			@sNow AS EndDT,
			@pUpdBy as	UpdBy,
			@sNow as	UpdDT,
			'U' AS RecordState
			FROM dbo.PokerTranAgentRoll ptar
			WHERE RowID=@PokerTranAgentRollRID	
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
			UpdBy,
			UpdDT,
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
               sptar.UpdBy,
               sptar.UpdDT,
               sptar.RecordState FROM cteSetPokerTranAgentRoll sptar
			   			   
	SET @sPokerTranAgentRoll =
				(SELECT  dspta.RowNum,
                         dspta.RowID,
                         dspta.PokerTranRID,
                         dspta.PokerAgentRollRID,
                         dspta.AgentCodeIn,
                         dspta.SeatID,
                         dspta.SeatType,
                         dspta.RecStatus,
                         dspta.StartDT,
                         dspta.EndDT,
                         dspta.UpdBy,
                         dspta.UpdDT,
                         dspta.RecordState
					FROM @vDataSet_SetPokerTranAgentRoll AS dspta
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)
				
	EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,                 -- xml
				                               @pMainCompNo = @pMainCompNo,             -- int
				                               @pTestMode = 0,               -- int
				                               @pNonceToken = '',            -- varchar(64)
				                               @pErrCode = @pErrCode OUTPUT, -- int
				                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	




	

	END
	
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
			INNER JOIN #tempPokerAgentRoll tpar ON tpar.AgentCodeIn=pr.AgentCodeIn
			INNER JOIN dbo.PokerTran pt ON pt.RowID=pr.PokerTranRID
			WHERE (pt.PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='') AND 
				  (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0) 
				  AND pr.RecStage='ACTIVE' AND pr.RecStatus='T'

			 SELECT * FROM @vDataSet_SetPokerReserve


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

		

		
		--完結
		IF @pActionType='F' BEGIN
			UPDATE pt SET 
				pt.RecStatus = 'T', 
				pt.RecStage = 'FINISHED',
				pt.EndDT = @sNow,
				pt.UpdBy = @pUpdBy,
				pt.UpdDT = @sNow
			FROM dbo.PokerTran AS pt WHERE 
				(pt.PokaiAppRID = @pPokaiAppRID AND ISNULL(@pPokaiAppRID,'') <> '') OR (pt.RowID = @pPokerTranRID AND ISNULL(@pPokerTranRID,0) <> 0)					
				
		END		

		--Test
		--SELECT 3
		--(3) 完結 Insurance Credit
		/*IF @pActionType='F' BEGIN
			UPDATE pt SET 
			--	pt.RecStatus = 'T', 
		--		pt.RecStage = 'FINISHED',
				pt.EndDT = @sNow,
				pt.UpdBy = @pUpdBy,
				pt.UpdDT = @sNow
			FROM dbo.PokerTran AS pt WHERE 
				(pt.PokaiAppRID = @pPokaiAppRID AND ISNULL(@pPokaiAppRID,'') <> '') OR (pt.RowID = @pPokerTranRID AND ISNULL(@pPokerTranRID,0) <> 0)

			DECLARE @sInsuranceAgentCodeIn VARCHAR(14)
			SELECT @sInsuranceAgentCodeIn = mst.wValue FROM RollsMary.dbo.mSysTable AS mst 
			WHERE mst.wItemCode = 'POKER_INS_AGENTCODEIN'

			INSERT INTO #tmpPokerTranCentre
			(
			    RowID,
			    PokerTranRID,
			    PokerTranRefNo,
			    PokerTranAgentRID,
			    AgentCodeIn,
			    CompNo,
			    CageCodeIn,
			    CrtBy,
			    CrtTimestamp,
			    PokerTranCentreRID,
			    UUID,
			    TranRefRID,
			    TranRefNo,
			    RecStatus,
			    RecType,
				TranType,
			    CurrCode,
			    SettlementRID,
			    Amount,
			    ReqChipBAmt,
			    ReqIOUAmt,
				ReqCashAmt,
			    ChipAmt,
			    SourceType,
			    HasIVR,
			    UpdBy,
			    UpdDT,
			    RecordState
			)
			SELECT 0,
				pt.RowID,
				pt.RefNo,
				'',
				@sInsuranceAgentCodeIn,
				pt.CompNo,
				pt.CageCodeIn,
				@pUpdBy,
				@sNow,
				0,
				'',
				0,
				'',
				'A',
				'CREDIT',
				'',
				pt.CurrCode,
				0,
				@pPokerInsBalChipAmt,
				@pPokerInsBalChipAmt,
				0,
				0,
				@pPokerInsBalChipAmt,
				'',
				'N',
				@pUpdBy,
				@sNow,
				'I'
			FROM dbo.PokerInsuranceTran pit 
			INNER JOIN dbo.PokerTran AS pt ON pt.RowID = pit.PokerTranRID
			WHERE @pPokerInsTranRID = pit.RowID
		END
			*/
	
		--(4) 結算  Insert New Ratio	/*
		/*
		IF (@pActionType = 'S') AND @sIsNewPokerInsurance = 'Y' BEGIN  
			EXEC spa.GetRowID @pMainCompNo, 'PokerInsuranceTran', @sNewPokerInsTranRID OUTPUT
		 
			;WITH ctePokerInsuranceTran as (
				SELECT	pit.RowID AS PokerInsTranRID,
						MAX(pit2.SeqNo) AS SeqNo  	
				FROM dbo.PokerInsuranceTran pit
				INNER JOIN dbo.PokerInsuranceTran AS pit2 ON pit2.PokerTranRID=pit.PokerTranRID
				WHERE pit.RowID = @pPokerInsTranRID
				GROUP BY pit.RowID		
			) ,cteResult AS (
				SELECT @sNewPokerInsTranRID AS  RowID,
					    pit.PokerTranRID  AS PokerTranRID,
					    pit.PokerTranRefNo AS  PokerTranRefNo,
					   (ctepit.SeqNo +1) AS SeqNo,
					    @pPokerInsBalChipAmt AS CapitalChipAmt,
					    0 AS BalChipAmt,
					    0 asWinLossAmt,
					    @sNow AS  StartDateTime,
					    null AS EndDateTime,
					   'A' as RecStatus,
					    @pUpdBy AS   UpdBy,
					    @sNow AS  UpdDT,
					    @pUpdBy AS   CrtBy,
					    @sNow as  CrtTimestamp
				FROM ctePokerInsuranceTran ctepit
				INNER JOIN dbo.PokerInsuranceTran pit ON pit.RowID=ctepit.PokerInsTranRID		
			)
			INSERT INTO dbo.PokerInsuranceTran
			(
			    RowID,
			    PokerTranRID,
			    PokerTranRefNo,
			    SeqNo,
			    CapitalChipAmt,
				SysBalChipAmt,
			    BalChipAmt,
			    WinLossAmt,
			    StartDT,
			    EndDT,
			    RecStatus,
			    UpdBy,
			    UpdDT,
			    CrtBy,
			    CrtTimestamp
			)
			SELECT  cteResult.RowID,
                cteResult.PokerTranRID,
                cteResult.PokerTranRefNo,
                cteResult.SeqNo,
                cteResult.CapitalChipAmt,
				0,
                cteResult.BalChipAmt,
                cteResult.asWinLossAmt,
                cteResult.StartDateTime,
                cteResult.EndDateTime,
                cteResult.RecStatus,
                cteResult.UpdBy,
                cteResult.UpdDT,
                cteResult.CrtBy,
                cteResult.CrtTimestamp
			FROM cteResult
		
			--SET @sLoopStart=1
			--WHILE @sLoopStart <= (SELECT MAX(RowNum) FROM @vPokerInsRatioTable) BEGIN
			--DECLARE @sPokerInsuranceRatioRID BIGINT

			--INSERT INTO dbo.PokerInsuranceRatio
			--(
			--	PokerInsTranRID,
			--	AgentCodeIn,
			--	Ratio,
			--	UpdBy,
			--	UpdDT,
			--	CrtBy,
			--	CrtTimestamp
			--)
			--SELECT @sPokerInsTranRID,
			--		irt.AgentCodeIn,
			--		irt.Ratio,
			--		@pUpdBy,
			--		@sNow,
			--		@pUpdBy,
			--		@sNow
			--		FROM @vPokerInsRatioTable irt
			--		WHERE irt.RowNum=@sLoopStart

			--	SET @sLoopStart=@sLoopStart+1		                                                            
			--END

				DECLARE @sInsRatioTable TABLE (
							PokerInsTranRID BIGINT,
							AgentCodeIn VARCHAR(14),
							Ratio NUMERIC(12,6),
							UpdBy BIGINT,
							UpdDT DATETIME2(7),
							CrtBy BIGINT,
							CrtTimestamp  DATETIME2(7),
							RecordState CHAR(1)
					)

					;WITH cteInsertList AS(
					 SELECT DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
									  tpir.AgentCodeIn AS AgentCodeIn,
									  tpir.Ratio AS Ratio,
									  @pUpdBy AS UpdBy,
									  @sNow AS UpdDT,
									  @pUpdBy AS CrtBy,
									  @sNow  AS CrtTimestamp,
							    'I' AS RecordState
					  FROM @vPokerInsRatioTable AS tpir			
					  WHERE tpir.Ratio>0 AND tpir.RecordState='I'
						    OR tpir.RecordState='U' OR tpir.RecordState='N'
				)
					INSERT INTO @sInsRatioTable
					SELECT cteIl.PokerInsTranRID,
                           cteIl.AgentCodeIn,
                           cteIl.Ratio,
                           cteIl.UpdBy,
                           cteIl.UpdDT,
                           cteIl.CrtBy,
                           cteIl.CrtTimestamp,
                           cteIl.RecordState FROM cteInsertList cteIl

						   /*
				;WITH cteLevel4agentSummary AS (
					SELECT DISTINCT mal.wLvlAgentCodeIn FROM dbo.PokerTranAgent pta
					INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn  AND mal.wAgentLevel=4  
					WHERE  pta.RecStage='ACTIVE' AND  pta.PokerTranRID=@pPokerTranRID AND pta.RecStatus='A'
					)
					INSERT INTO @sInsRatioTable
					SELECT   @sNewPokerInsTranRID AS PokerInsTranRID,
							   tpir.AgentCodeIn AS AgentCodeIn,
							   tpir.Ratio AS Ratio,
							   @pUpdBy AS UpdBy,
							   @sNow AS UpdDT,
							   @pUpdBy AS CrtBy,
							   @sNow AS CrtTimestamp,
							   'I' AS RecordState
						FROM @vPokerInsRatioTable AS tpir
						left JOIN cteLevel4agentSummary ctel4as ON ctel4as.wLvlAgentCodeIn =tpir.AgentCodeIn
						WHERE tpir.Ratio>0	OR ctel4as.wLvlAgentCodeIn IS NOT NULL
					
									*/
			
			SET @sPokerInsuranceRatioXML =
            (
               SELECT PokerInsTranRID,AgentCodeIn,Ratio,UpdBy,UpdDT,CrtBy,CrtTimestamp,RecordState FROM @sInsRatioTable
				    FOR XML RAW('Record'), ROOT('DataSet')	
			)

		 EXEC spa.SetPokerInsuranceRatio @pXML = @sPokerInsuranceRatioXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;	

		END
		ELSE IF (@pActionType = 'S') AND @sIsNewPokerInsurance = 'N' BEGIN		
		
				DECLARE @sRatioTable TABLE (
					PokerInsTranRID BIGINT,
					AgentCodeIn VARCHAR(14),
					Ratio NUMERIC(12,6),
					UpdBy BIGINT,
					UpdDT DATETIME2(7),
					CrtBy BIGINT,
					CrtTimestamp  DATETIME2(7),
					RecordState CHAR(1)
				)

				;WITH cteInsertList AS(
					 SELECT DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
									  tpir.AgentCodeIn AS AgentCodeIn,
									  tpir.Ratio AS Ratio,
									  @pUpdBy AS UpdBy,
									  @sNow AS UpdDT,
									  @pUpdBy AS CrtBy,
									  @sNow  AS CrtTimestamp,
							    'I' AS RecordState
					  FROM @vPokerInsRatioTable AS tpir			
					  WHERE tpir.Ratio>0 AND tpir.RecordState='I'				
				),cteUpdateList AS(
				 SELECT DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
									  tpir.AgentCodeIn AS AgentCodeIn,
									  tpir.Ratio AS Ratio,
									  @pUpdBy AS UpdBy,
									  @sNow AS UpdDT,
									  (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
							          (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
							    'U' AS RecordState
					  FROM @vPokerInsRatioTable AS tpir		
					  LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = tpir.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID			
					  WHERE tpir.RecordState='U'				
				),cteDeleteList AS(
				 SELECT DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
									  tpir.AgentCodeIn AS AgentCodeIn,
									  tpir.Ratio AS Ratio,
									  @pUpdBy AS UpdBy,
									  @sNow AS UpdDT,
									 (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
									  (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
										 'D' AS RecordState
					  FROM @vPokerInsRatioTable AS tpir	
					  	  LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = tpir.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID				
					  WHERE tpir.RecordState='D'				
				),cteResult AS (
					SELECT cteil.PokerInsTranRID,
                           cteil.AgentCodeIn,
                           cteil.Ratio,
                           cteil.UpdBy,
                           cteil.UpdDT,
                           cteil.CrtBy,
                           cteil.CrtTimestamp,
                           cteil.RecordState FROM cteInsertList cteil
				    UNION ALL 
					SELECT	cteul.PokerInsTranRID,
                            cteul.AgentCodeIn,
                            cteul.Ratio,
                            cteul.UpdBy,
                            cteul.UpdDT,
                            cteul.CrtBy,
                            cteul.CrtTimestamp,
                            cteul.RecordState FROM cteUpdateList cteul
				     UNION ALL 
					 SELECT ctedl.PokerInsTranRID,
                            ctedl.AgentCodeIn,
                            ctedl.Ratio,
                            ctedl.UpdBy,
                            ctedl.UpdDT,
                            ctedl.CrtBy,
                            ctedl.CrtTimestamp,
                            ctedl.RecordState FROM cteDeleteList ctedl				
				)	
					INSERT INTO @sRatioTable
					SELECT cteResult.PokerInsTranRID,
                           cteResult.AgentCodeIn,
                           cteResult.Ratio,
                           cteResult.UpdBy,
                           cteResult.UpdDT,
                           cteResult.CrtBy,
                           cteResult.CrtTimestamp,
                           cteResult.RecordState FROM cteResult
			
						/*
		    	
				;WITH cteLevel4agentSummary AS (
					SELECT DISTINCT mal.wLvlAgentCodeIn FROM dbo.PokerTranAgent pta
					INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn  AND mal.wAgentLevel=4  
					WHERE  pta.RecStage='ACTIVE' AND  pta.PokerTranRID=@pPokerTranRID AND pta.RecStatus='A'
				), cteRatioList as(
						 SELECT DISTINCT mal.wLvlAgentCodeIn,pir.AgentCodeIn FROM @vPokerInsRatioTable  pir
			 			 INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn=pir.AgentCodeIn  AND mal.wAgentLevel=4  
						 INNER JOIN  dbo.PokerTranAgent pta ON pta.AgentCodeIn = pir.AgentCodeIn AND pta.RecStage='ACTIVE'AND pta.PokerTranRID=@pPokerTranRID AND pta.RecStatus='A'
				),cteDeleteList AS(					
					  SELECT  DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
								   tpir.AgentCodeIn AS AgentCodeIn,
								   tpir.Ratio AS Ratio,
									@pUpdBy AS UpdBy,
							   @sNow AS UpdDT,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
							    'D' AS RecordState
						FROM @vPokerInsRatioTable AS tpir					
						LEFT JOIN cteRatioList cterl ON cterl.wLvlAgentCodeIn=tpir.AgentCodeIn 					
						LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = cterl.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID			
						LEFT JOIN cteLevel4agentSummary ctel4as ON ctel4as.wLvlAgentCodeIn = tpir.AgentCodeIn
						WHERE cterl.AgentCodeIn IS NULL AND tpir.Ratio=0	AND  ctel4as.wLvlAgentCodeIn IS NULL		
					),cteInsertList AS(
					  SELECT  DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
								   tpir.AgentCodeIn AS AgentCodeIn,
								   tpir.Ratio AS Ratio,
									@pUpdBy AS UpdBy,
							   @sNow AS UpdDT,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
							    'I' AS RecordState
						FROM @vPokerInsRatioTable AS tpir					
						LEFT JOIN cteRatioList cterl ON cterl.wLvlAgentCodeIn=tpir.AgentCodeIn 					
						LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = tpir.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID			
						WHERE pir.AgentCodeIn IS NULL AND tpir.Ratio>0	
					),cteUpdateList AS (
							  SELECT  DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
								   tpir.AgentCodeIn AS AgentCodeIn,
								   tpir.Ratio AS Ratio,
									@pUpdBy AS UpdBy,
							   @sNow AS UpdDT,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
							   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
							    'U' AS RecordState
						FROM @vPokerInsRatioTable AS tpir					
						LEFT JOIN cteRatioList cterl ON cterl.wLvlAgentCodeIn=tpir.AgentCodeIn 					
						LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = tpir.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID			
						WHERE pir.AgentCodeIn IS NOT NULL 	
					),
					cteResult AS (
					SELECT cteInsertList.PokerInsTranRID,
                           cteInsertList.AgentCodeIn,
                           cteInsertList.Ratio,
                           cteInsertList.UpdBy,
                           cteInsertList.UpdDT,
                           cteInsertList.CrtBy,
                           cteInsertList.CrtTimestamp,
                           cteInsertList.RecordState FROM cteInsertList
					UNION ALL
                    SELECT cteDeleteList.PokerInsTranRID,
                           cteDeleteList.AgentCodeIn,
                           cteDeleteList.Ratio,
                           cteDeleteList.UpdBy,
                           cteDeleteList.UpdDT,
                           cteDeleteList.CrtBy,
                           cteDeleteList.CrtTimestamp,
                           cteDeleteList.RecordState FROM cteDeleteList
					UNION ALL
                    SELECT cteUpdateList.PokerInsTranRID,
                           cteUpdateList.AgentCodeIn,
                           cteUpdateList.Ratio,
                           cteUpdateList.UpdBy,
                           cteUpdateList.UpdDT,
                           cteUpdateList.CrtBy,
                           cteUpdateList.CrtTimestamp,
                           cteUpdateList.RecordState FROM cteUpdateList
					)
					INSERT INTO @sRatioTable
					SELECT cteResult.PokerInsTranRID,
                           cteResult.AgentCodeIn,
                           cteResult.Ratio,
                           cteResult.UpdBy,
                           cteResult.UpdDT,
                           cteResult.CrtBy,
                           cteResult.CrtTimestamp,
                           cteResult.RecordState FROM cteResult
				
				*/
				
		   -- 	;WITH cteRatioList as(
					--	 SELECT DISTINCT mal.wLvlAgentCodeIn,pir.AgentCodeIn FROM @vPokerInsRatioTable  pir
			 	--		 INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn=pir.AgentCodeIn  AND mal.wAgentLevel=4  
					--	 INNER JOIN  dbo.PokerTranAgent pta ON pta.AgentCodeIn = pir.AgentCodeIn AND pta.RecStage='ACTIVE'AND pta.PokerTranRID=@pPokerTranRID AND pta.RecStatus='A'
					--)
				 -- --INSERT INTO @sRatioTable
				 -- SELECT  DISTINCT @sNewPokerInsTranRID AS PokerInsTranRID,
					--		   tpir.AgentCodeIn AS AgentCodeIn,
					--		   tpir.Ratio AS Ratio,
					--		    @pUpdBy AS UpdBy,
					--	   @sNow AS UpdDT,
					--	   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
					--	   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
					--	   (CASE WHEN  (cterl.AgentCodeIn IS  NULL AND tpir.Ratio=0) THEN 'D' ELSE  (CASE WHEN cterl.AgentCodeIn IS NULL AND tpir.Ratio>0 THEN 'I' ELSE 'U' END) END) AS RecordState
					--FROM @vPokerInsRatioTable AS tpir					
					--LEFT JOIN cteRatioList cterl ON cterl.wLvlAgentCodeIn=tpir.AgentCodeIn 					
					--LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = cterl.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID	
				 
				-- RETURN;

				SET @sPokerInsuranceRatioXML =
				(								
					SELECT PokerInsTranRID,AgentCodeIn,Ratio,UpdBy,UpdDT,CrtBy,CrtTimestamp,RecordState FROM @sRatioTable
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)
	
	
			 EXEC spa.SetPokerInsuranceRatio @pXML = @sPokerInsuranceRatioXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;  	
							   
		END
	
		
		*/
		
		IF @pActionType='E' BEGIN	--- 完結 Settlement 
		---結算

		DECLARE @pCommAgentCodeIn  VARCHAR(14),@pInsuranceAgentCodeIn VARCHAR(14);

		SELECT @pCommAgentCodeIn=wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode='POKER_COMM_AGENTCODEIN'
		
		SELECT @pInsuranceAgentCodeIn=wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode='POKER_INS_AGENTCODEIN'


			;WITH ctePokerTranAgentRoll AS(
				SELECT DISTINCT ptar.PokerTranRID,ptar.PokerAgentRollRID 
				FROM dbo.PokerTran pt
				INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID
				WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						  AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)			
			),cteAgentCommission AS(
				SELECT  par.RowID AS PokerAgentRollRID,
						mal.wLvlAgentCodeIn AS UpLvAgentcodeIn ,
					    par.CapitalAmt*par.AgentCommRate/100 AS Amount 					
					FROM PokerTran pt	
						INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID					
						INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID =par.RowID
						INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=par.AgentCodeIn 
						INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = ma.wAgentCodeIn AND mal.wAgentLevel=3
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)
				--		WHERE pta.PokerTranRID=@pPokerTranRID			
				),
				cteCommissionResult AS (
					SELECT  	0 AS RowID,		
								cteUlc.PokerAgentRollRID AS PokerAgentRollRID,		
								cteUlc.UpLvAgentcodeIn AS AgentCodeIn,
								'COMMISSION' AS SettleType,
								0 AS PokerInsTranRID,
								cteUlc.Amount AS Amount,
								@pUpdBy AS CrtBy,
								@sNow AS CrtTimestamp,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT	
					 FROM cteAgentCommission cteUlc
				),
				cteCommpanyCommission AS(
					SELECT  par.RowID AS PokerAgentRollRID,
						@pCommAgentCodeIn AS UpLvAgentcodeIn ,
					   par.CapitalAmt*par.CompCommRate/100 AS Amount
					
			    	FROM PokerTran pt	
						INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID					
						INNER JOIN dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID =par.RowID
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)								
				),
				cteCommpanyCommissioResult AS (
						SELECT   0 AS RowID,	
								cteUlc.PokerAgentRollRID AS PokerAgentRollRID,
								cteUlc.UpLvAgentcodeIn AS AgentCodeIn,
								'COMMISSION' AS SettleType,							
								0 AS PokerInsTranRID,
								cteUlc.Amount AS Amount,
								@pUpdBy AS CrtBy,
								@sNow AS CrtTimestamp,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT	
					    FROM cteCommpanyCommission cteUlc					
				), 
			cteAgentInsurance AS(
					SELECT pir.AgentCodeIn,
							pit.RowID AS PokerInsTranRID,
							pit.PokerTranRID,
							pit.PokerTranRefNo,
							(pir.Ratio / 100) * pit.WinLossAmt AS Amount
					FROM  PokerInsuranceTran pit 
					INNER JOIN dbo.PokerInsuranceRatio pir ON pit.RowID=pir.PokerInsTranRID	
					INNER JOIN dbo.PokerTran pt ON pt.RowID=pit.PokerTranRID
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)					
			),cteInsuranceResult AS (		
					SELECT  
					0 AS RowID,
			    	0 AS PokerAgentRollRID,
					cteAi.AgentCodeIn AS AgentCodeIn,
					'INSURANCE' AS SettleType,				
					cteAi.PokerInsTranRID AS PokerInsTranRID,
					cteAi.Amount AS Amount,
					@pUpdBy AS CrtBy,
					@sNow AS CrtTimestamp,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM cteAgentInsurance cteAi
			), cteCompanyInsuranceRatio AS(
					SELECT pit.RowID AS PokerInsTranRID,
							(100-SUM(ISNULL(pir.Ratio,0))) AS CompanyRatio  
					FROM dbo.PokerTran pt
					INNER JOIN dbo.PokerInsuranceTran pit  ON pt.RowID=pit.PokerTranRID
					LEFT  JOIN dbo.PokerInsuranceRatio pir ON pir.PokerInsTranRID=pit.RowID
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)		
					GROUP BY pit.RowID			
				),
			cteCompanyInsurance AS(
					SELECT @pInsuranceAgentCodeIn AS AgentCodeIn,
							pit.RowID AS PokerInsTranRID,
							pit.PokerTranRID,
							pit.PokerTranRefNo,
							(ctecir.CompanyRatio / 100) * pit.WinLossAmt AS Amount
					FROM  PokerInsuranceTran pit 
					INNER JOIN cteCompanyInsuranceRatio ctecir ON pit.RowID=ctecir.PokerInsTranRID	
					INNER JOIN dbo.PokerTran pt ON pt.RowID=pit.PokerTranRID
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)					
			),cteCompanyInsuranceResult AS (		
					SELECT  
					0 AS RowID,
					0 AS PokerAgentRollRID,				
					cteAi.AgentCodeIn AS AgentCodeIn,
					'INSURANCE' AS SettleType,			
					cteAi.PokerInsTranRID AS PokerInsTranRID,
					cteAi.Amount AS Amount,
					@pUpdBy AS CrtBy,
					@sNow AS CrtTimestamp,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM cteCompanyInsurance cteAi
				),  cteResult AS (
				 select   RowID,
						PokerAgentRollRID,
						AgentCodeIn,
						SettleType,
						PokerInsTranRID,
						Amount,
						UpdBy,
						UpdDT,
						CrtBy,
						CrtTimestamp
				FROM cteCommissionResult
				 UNION ALL 
				 SELECT   RowID,
				    PokerAgentRollRID,
				    AgentCodeIn,
				    SettleType,
				    PokerInsTranRID,
				    Amount,
				    UpdBy,
				    UpdDT,
				    CrtBy,
				    CrtTimestamp
				FROM cteInsuranceResult							
				UNION ALL
                SELECT   RowID,
				    PokerAgentRollRID,
				    AgentCodeIn,
				    SettleType,
				    PokerInsTranRID,
				    Amount,
				    UpdBy,
				    UpdDT,
				    CrtBy,
				    CrtTimestamp
				 FROM cteCommpanyCommissioResult	
				 UNION ALL
				 SELECT   RowID,
				    PokerAgentRollRID,
				    AgentCodeIn,
				    SettleType,
				    PokerInsTranRID,
				    Amount,
				    UpdBy,
				    UpdDT,
				    CrtBy,
				    CrtTimestamp
				 FROM cteCompanyInsuranceResult		                  
				 )				
				INSERT INTO #temp_PokerSettlementTranDtl
				(
				    RowNum,
				    RowID,
				    PokerAgentRollRID,
				    AgentCodeIn,
				    SettleType,
				    PokerInsTranRID,
				    Amount,
				    UpdBy,
				    UpdDT,
				    CrtBy,
				    CrtTimestamp
				)								
				SELECT ROW_NUMBER() OVER(ORDER BY (select 0)) AS RowNum,
					RowID,
				    PokerAgentRollRID,
				    AgentCodeIn,
				    SettleType,
				    PokerInsTranRID,
				    Amount,
				    UpdBy,
				    UpdDT,
				    CrtBy,
				    CrtTimestamp		
				  FROM cteResult
				  

				  SET @sLoopStart=1 
				  WHILE @sLoopStart<=(SELECT MAX(RowNum) FROM #temp_PokerSettlementTranDtl)BEGIN
		
					EXEC spa.GetRowID @pMainCompNo, 'PokerSettlementTranDtl', @sRowID OUTPUT
					UPDATE #temp_PokerSettlementTranDtl SET RowID=@sRowID WHERE RowNum=@sLoopStart

				  SET @sLoopStart=@sLoopStart+1;

				  END

				  INSERT INTO dbo.PokerSettlementTranDtl
				  (
					  RowID,
					  PokerAgentRollRID,
					  AgentCodeIn,
					  SettleType,				
					  PokerInsTranRID,
					  Amount,
					  CrtBy,
					  CrtTimestamp,
					  UpdBy,
					  UpdDT
				  )
				SELECT RowID,
					   PokerAgentRollRID,
					   AgentCodeIn,
					   SettleType,					
					   PokerInsTranRID,
					   Amount,
					   CrtBy,
					   CrtTimestamp,
					   UpdBy,
					   UpdDT
				FROM #temp_PokerSettlementTranDtl


			;WITH ctePokerTranAgentRoll AS(
				SELECT DISTINCT ptar.PokerTranRID,ptar.PokerAgentRollRID 
				FROM dbo.PokerTran pt
				INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerTranRID=pt.RowID
				WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						  AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)			
			), cteAgentSettlementTranCommissionAmt AS (
					SELECT pstd.PokerAgentRollRID,
						   pstd.AgentCodeIn,							
						   SUM(pstd.Amount)	AS CommissionAmt					   
					 FROM dbo.PokerSettlementTranDtl pstd
					 INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=pstd.PokerAgentRollRID
					 INNER JOIN dbo.PokerTran pt ON pt.RowID=ptar.PokerTranRID  AND	 (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)					 
					 WHERE SettleType='COMMISSION' 
					 GROUP BY pstd.AgentCodeIn,pstd.PokerAgentRollRID
				), cteAgentSettlementTranInsuranceAmt AS (
					SELECT  pstd.PokerAgentRollRID,
							pstd.AgentCodeIn,							
						    SUM(Amount)	AS InsuranceWLAmt				  
					 FROM dbo.PokerSettlementTranDtl  pstd
					 INNER JOIN ctePokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=pstd.PokerAgentRollRID
					 INNER JOIN dbo.PokerTran pt ON pt.RowID=ptar.PokerTranRID  AND	 (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)	
					 WHERE SettleType='INSURANCE' 
					 GROUP BY pstd.AgentCodeIn,pstd.PokerAgentRollRID
					 ),
				cteResult AS (
			  SELECT  0  AS RowID,					 
					  PokerAgentRollRID AS PokerAgentRollRID,
					  AgentCodeIn AS 	AgentCodeIn,
		  			  CommissionAmt	AS	CommissionAmt,
						0 AS	InsuranceWLAmt,
						CommissionAmt AS	TotalAmt,
						@pUpdBy AS	UpdBy,
						@sNow AS	UpdDT,
						@pUpdBy AS	CrtBy,
						@sNow	CrtTimestamp		
				FROM cteAgentSettlementTranCommissionAmt
				UNION ALL
				  SELECT  0  AS RowID,
						  PokerAgentRollRID AS PokerAgentRollRID,
						  AgentCodeIn AS 	AgentCodeIn,
		  				 0	AS	CommissionAmt,
						InsuranceWLAmt AS	InsuranceWLAmt,
						InsuranceWLAmt AS	TotalAmt,
						@pUpdBy AS	UpdBy,
						@sNow AS	UpdDT,
						@pUpdBy AS	CrtBy,
						@sNow	CrtTimestamp		
				FROM cteAgentSettlementTranInsuranceAmt		
				),cteResultV2 AS (
				  SELECT  0  AS RowID,
					  ISNULL(astca.PokerAgentRollRID,asuia.PokerAgentRollRID) AS PokerAgentRollRID,				
					  ISNULL(astca.AgentCodeIn,asuia.AgentCodeIn)    AS 	AgentCodeIn,
		  			  ISNULL( astca.CommissionAmt,0)	AS	CommissionAmt,
					  ISNULL( asuia.InsuranceWLAmt,0) AS	InsuranceWLAmt,
					  (ISNULL( astca.CommissionAmt,0)+ISNULL( asuia.InsuranceWLAmt,0)) AS TotalAmt,
						@pUpdBy AS	UpdBy,
						@sNow AS	UpdDT,
						@pUpdBy AS	CrtBy,
						@sNow	CrtTimestamp		
				FROM cteAgentSettlementTranCommissionAmt astca
				FULL JOIN  cteAgentSettlementTranInsuranceAmt asuia ON astca.AgentCodeIn=asuia.AgentCodeIn
				
				)
				INSERT INTO #temp_PokerSettlementTran
				(
					RowNum,
					RowID,
					PokerAgentRollRID,
					AgentCodeIn,
					CommissionAmt,
					InsuranceWLAmt,
					TotalAmt,
					UpdBy,
					UpdDT,
					CrtBy,
					CrtTimestamp
				)	
				SELECT ROW_NUMBER() OVER(ORDER BY (select 0)) AS RowNum,
					  cteR.RowID,
                      cteR.PokerAgentRollRID,                  
                      cteR.AgentCodeIn,
                      cteR.CommissionAmt,
                      cteR.InsuranceWLAmt,
                      cteR.TotalAmt,
                      cteR.UpdBy,
                      cteR.UpdDT,
                      cteR.CrtBy,
                      cteR.CrtTimestamp
					  FROM cteResultV2 cteR

	
			 SET @sLoopStart=1;
			 WHILE @sLoopStart<=(SELECT MAX(RowNum) FROM #temp_PokerSettlementTran) BEGIN
	 	
					EXEC spa.GetRowID @pMainCompNo, 'PokerSettlementTran', @sRowID OUTPUT
					UPDATE #temp_PokerSettlementTran SET RowID=@sRowID WHERE RowNum=@sLoopStart

			 SET @sLoopStart=@sLoopStart+1;
			 END

			 INSERT INTO dbo.PokerSettlementTran
			 (
				 RowID,				
				 PokerAgentRollRID,
				 AgentCodeIn,
				 CommissionAmt,
				 InsuranceWLAmt,
				 TotalAmt,
				 UpdBy,
				 UpdDT,
				 CrtBy,
				 CrtTimestamp
			 )
			SELECT RowID,
				   PokerAgentRollRID,
				   AgentCodeIn,
				   CommissionAmt,
				   InsuranceWLAmt,
				   TotalAmt,
				   UpdBy,
				   UpdDT,
				   CrtBy,
				   CrtTimestamp
			FROM #temp_PokerSettlementTran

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

	 IF OBJECT_ID('tempdb..#temp_PokerSettlementTranDtl') IS NOT NULL
		DROP TABLE #temp_PokerSettlementTranDtl
	 IF OBJECT_ID('tempdb..#temp_PokerSettlementTran') IS NOT NULL
		DROP TABLE #temp_PokerSettlementTran
		 IF OBJECT_ID('tempdb..#tempPokerAgentRoll') IS NOT NULL
		DROP TABLE #tempPokerAgentRoll
    END;

	








GO
