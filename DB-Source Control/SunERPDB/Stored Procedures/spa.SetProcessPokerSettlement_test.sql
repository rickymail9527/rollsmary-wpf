SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPokerSettlement_test]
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

	DECLARE @sPokerInsuranceRatioXML XML;
	DECLARE @sPokerTranCentreXML XML;
	DECLARE @sNewPokerInsTranRID BIGINT
	DECLARE @sIsNewPokerInsurance CHAR(1) = 'Y'  ;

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
		PokerSettlementTranRID	bigint null,
		PokerTranRID	bigint null,
		PokerTranRefNo	varchar(20) null,
		AgentCodeIn	varchar(14) null,
		SettleType	varchar(10) null,
		PokerTranAgentRID	bigint null,	
		PokerInsTranRID	bigint null,
		Amount	numeric(18, 4) null,
		CrtBy	bigint	 null,
		CrtTimestamp	datetime2(7) null,
		UpdBy	bigint null,
		UpdDT	datetime2(7) null		
	)

	CREATE TABLE  #temp_PokerSettlementTran(		
			RowNum   int ,
			RowID	BIGINT ,
			PokerTranRID	bigint,
			PokerTranRefNo	varchar(20),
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


	--DECLARE @vPokerInsuranceTranTable TABLE(
	--	PokerInsTranRID	bigint,	
	--	CapitalChipAmt	numeric(18, 4),
	--	BalChipAmt	numeric(18, 4),
	--	WinLossAmt	numeric(18, 4)
	--);
	--IF @pPokerInsTranXML IS NOT NULL
 --       BEGIN
 --           INSERT INTO @vPokerInsuranceTranTable(
 --               PokerInsTranRID,	
	--			CapitalChipAmt,
	--			BalChipAmt,
	--			WinLossAmt	
 --           )
 --           SELECT PokerInsTranRID        = T.tmp.value('@PokerInsTranRID', 'VARCHAR(14)'),   
	--			   CapitalChipAmt = T.tmp.value('@CapitalChipAmt',   'NUMERIC(18,4)'),
	--			   BalChipAmt = T.tmp.value('@BalChipAmt',   'NUMERIC(18,4)'),
	--			   WinLossAmt = T.tmp.value('@WinLossAmt',   'NUMERIC(18,4)')				
 --           FROM @pPokerInsTranXML.nodes('/DataSet/Record') T(tmp);
 --       END;





	DECLARE @vAgentListTable TABLE(
		AgentCodeIn VARCHAR(14),
		RecStage VARCHAR(10),
		CapitalAmt NUMERIC(18,4),
		ChipAmt NUMERIC(18,4),
		TableChipAmt numeric(18,4),
		WinLossAmt NUMERIC(18,4)
	);
	  IF @pAgentListXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentListTable(
               AgentCodeIn,
			   RecStage,
			   --CapitalAmt,
			   --ChipAmt,
			   TableChipAmt--,
			   --WinLossAmt
            )
            SELECT AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   RecStage  = T.tmp.value('@RecStage',   'VARCHAR(10)'),
				   --CapitalAmt = T.tmp.value('@CapitalAmt',   'NUMERIC(18,4)'),
				   --ChipAmt = T.tmp.value('@ChipAmt',   'NUMERIC(18,4)'),
				   TableChipAmt = T.tmp.value('@TableChipAmt',   'NUMERIC(18,4)')--,
				   --WinLossAmt = T.tmp.value('@WinLossAmt',   'NUMERIC(18,4)')
            FROM @pAgentListXML.nodes('/DataSet/Record') T(tmp);
        END;

		

		DECLARE @vPokerInsRatioTable TABLE(
			RowNum INT,
			AgentCodeIn VARCHAR(14),
			Ratio  numeric(12, 6)	
		);

	   IF @pPokerInsRatioXML IS NOT NULL
        BEGIN
            INSERT INTO @vPokerInsRatioTable(
               RowNum,
			   AgentCodeIn,
			   Ratio
            )
            SELECT RowNum       = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')),
                   AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   Ratio  = T.tmp.value('@Ratio',   'numeric(12, 6)')               
            FROM @pPokerInsRatioXML.nodes('/DataSet/Record') T(tmp);
        END;



	   --IF @pPokerInsRatioXML IS NOT NULL
    --    BEGIN
    --        INSERT INTO @vPokerInsRatioTable(
    --           RowNum,
			 --  AgentCodeIn,
			 --  Ratio
    --        )
    --        SELECT RowNum       = ROW_NUMBER() OVER (ORDER BY T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')),
    --               AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
    --               Ratio  = T.tmp.value('@Ratio',   'numeric(12, 6)')               
    --        FROM @pPokerInsRatioXML.nodes('/DataSet/Record') T(tmp);
    --    END;




	    SET @pErrCode = 0;
        SET @pErrMsg  = NULL;
		  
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

		IF (SELECT pit.CapitalChipAmt
			FROM dbo.PokerInsuranceTran pit WHERE pit.RowID = @pPokerInsTranRID) = @pPokerInsBalChipAmt AND @pActionType IN ('S','L','C') BEGIN
			SET @sIsNewPokerInsurance = 'N';	    
			
			SET @sNewPokerInsTranRID = @pPokerInsTranRID;
			                                                                                                                                           
		END

		--(1) 結算 完結  Update Insurance Tran
		IF @sIsNewPokerInsurance = 'Y' BEGIN		
			UPDATE pit 
			SET BalChipAmt = @pPokerInsBalChipAmt,
				 WinLossAmt = @pPokerInsBalChipAmt - pit.CapitalChipAmt,
				 RecStatus= 'T',
				 UpdBy=@pUpdBy,
				 UpdDT=@sNow,
				 EndDT = @sNow
			FROM dbo.PokerInsuranceTran pit WHERE @pPokerInsTranRID = pit.RowID	
		END

		--(2) 離場 完結 Update Poker Tran Agent
		IF @pActionType='L' OR @pActionType = 'F' OR @pActionType = 'C' BEGIN	
			--FUND_OUT
			IF @pActionType <> 'C' BEGIN
				--SET @sPokerTranCentreXML = (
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
				    ChipAmt,
				    SourceType,
				    HasIVR,
				    UpdBy,
				    UpdDT,
				    RecordState
				)
				SELECT 0 AS RowID,
					pt.RowID AS PokerTranRID,
					pt.RefNo AS PokerTranRefNo,
					pta.RowID AS PokerTranAgentRID,
					pta.AgentCodeIn AS AgentCodeIn,
					pt.CompNo AS CompNo,
					pt.CageCodeIn AS CageCodeIn,
					@pUpdBy AS CrtBy,
					@sNow AS CrtTimestamp,
					0 AS PokerTranCentreRID,
					'' AS UUID,
					0 AS TranRefRID,
					'' AS TranRefNo,
					'A' AS RecStatus,
					'FUND_OUT' AS RecType,
					'' AS TranType,
					pt.CurrCode AS CurrCode,
					0 AS SettlementRID,
					alt.TableChipAmt AS Amount,
					0 AS ReqChipBAmt,
					0 AS ReqIOUAmt,
					alt.TableChipAmt AS ChipAmt,
					'' AS SourceType,
					'N' AS HasIVR,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT,
					'I' AS RecordState
				FROM @vAgentListTable alt
				INNER JOIN dbo.PokerTranAgent pta ON alt.AgentCodeIn = pta.AgentCodeIn	AND pta.RecStatus = 'A' AND pta.RecStage='ACTIVE'
				INNER JOIN dbo.PokerTran pt ON pt.RowID = pta.PokerTranRID AND
				(pt.PokaiAppRID = @pPokaiAppRID OR @pPokaiAppRID = '') AND (pt.RowID = @pPokerTranRID OR @pPokerTranRID = 0)
				WHERE alt.RecStage = 'TERM'
				--	FOR XML RAW('Record'), ROOT('DataSet')	
				--)
			END

			UPDATE pta SET pta.RecStage = alt.RecStage,
							pta.RecStatus = 'T',							
							--pta.CapitalAmt = alt.CapitalAmt,
							pta.TableChipAmt = alt.TableChipAmt,
							pta.EndDT = @sNow,
							--pta.ChipAmt = alt.ChipAmt,
							pta.WinLossAmt = alt.TableChipAmt - pta.ChipAmt, --alt.WinLossAmt,
							pta.UpdBy = @pUpdBy,
							pta.UpdDT = @sNow	
			FROM @vAgentListTable alt							
			INNER JOIN dbo.PokerTranAgent pta ON alt.AgentCodeIn = pta.AgentCodeIn AND pta.RecStatus = 'A' AND pta.RecStage='ACTIVE'
			INNER JOIN dbo.PokerTran pt ON pt.RowID = pta.PokerTranRID AND
				(pt.PokaiAppRID = @pPokaiAppRID OR @pPokaiAppRID = '') AND (pt.RowID = @pPokerTranRID OR @pPokerTranRID = 0)
			WHERE alt.RecStage = 'TERM'

			IF @pActionType='F' BEGIN
				UPDATE pta SET 
								pta.RecStatus = 'T',							
								--pta.CapitalAmt = alt.CapitalAmt,
								--pta.ChipAmt = alt.ChipAmt,
								pta.UpdBy = @pUpdBy,
								pta.UpdDT = @sNow	
				FROM dbo.PokerTranAgent pta
				INNER JOIN dbo.PokerTran pt ON pt.RowID = pta.PokerTranRID AND
					(pt.PokaiAppRID = @pPokaiAppRID OR @pPokaiAppRID = '') AND (pt.RowID = @pPokerTranRID OR @pPokerTranRID = 0)
				WHERE pta.RecStatus = 'A' 
			END
		END

		--Test
		--SELECT 3
		--(3) 完結 Insurance Credit
		IF @pActionType='F' BEGIN
			UPDATE pt SET 
				pt.RecStatus = 'T', 
				pt.RecStage = 'FINISHED',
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

		IF @pActionType='L' OR @pActionType='F' BEGIN
			SET @sPokerTranCentreXML = (
				SELECT 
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
					 ChipAmt,
					 SourceType,
					 HasIVR,
					 UpdBy,
					 UpdDT,
					 RecordState
				FROM #tmpPokerTranCentre AS tptc
				FOR XML RAW('Record'), ROOT('DataSet')	
			)

			EXEC spa.SetPokerTranCentre @pXML = @sPokerTranCentreXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;     
		END

		--(4) 結算  Insert New Ratio
		IF (@pActionType = 'S' OR @pActionType = 'L' OR @pActionType = 'C') AND @sIsNewPokerInsurance = 'Y' BEGIN  
			EXEC spa.GetRowID @pMainCompNo, 'PokerInsuranceTran', @sNewPokerInsTranRID OUTPUT
		
			;WITH ctePokerInsuranceTran as (
				SELECT	pit.RowID AS PokerInsTranRID,
						MAX(pit.SeqNo) AS SeqNo  	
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
			;WITH ctePokerTranAgentList AS (
				SELECT 
					   mal.wLvlAgentCodeIn, COUNT(1) AS wPlayerCount
				FROM dbo.PokerTran pt
				INNER JOIN dbo.PokerTranAgent pta ON pta.PokerTranRID=pt.RowID AND pta.RecStatus='A' AND pta.RecStage='ACTIVE' 
				INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn AND mal.wAgentLevel = 4
				WHERE pt.RowID = @pPokerTranRID 
					OR pt.PokaiAppRID = @pPokaiAppRID
				GROUP BY mal.wLvlAgentCodeIn 
			)
			INSERT INTO #tmpPokerInsuranceRatio
			(
			    AgentCodeIn,
				Ratio
			)
			SELECT wLvlAgentCodeIn AS AgentCodeIn,
				   wPlayerCount * (CASE WHEN mae.wIsInsurePoker = 'Y' THEN 5 ELSE 0 END) AS Ratio
			FROM ctePokerTranAgentList ptal
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ptal.wLvlAgentCodeIn
				
			SET @sPokerInsuranceRatioXML =
            (
                SELECT @sNewPokerInsTranRID AS PokerInsTranRID,
					   tpir.AgentCodeIn AS AgentCodeIn,
					   tpir.Ratio AS Ratio,
					   @pUpdBy AS UpdBy,
					   @sNow AS UpdDT,
					   @pUpdBy AS CrtBy,
					   @sNow AS CrtTimestamp,
					   'I' AS RecordState
				FROM @vPokerInsRatioTable AS tpir
                FOR XML RAW('Record'), ROOT('DataSet')	
			)

			 EXEC spa.SetPokerInsuranceRatio @pXML = @sPokerInsuranceRatioXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;

		END
		ELSE IF (@pActionType = 'S' OR @pActionType = 'L' OR @pActionType = 'C') AND @sIsNewPokerInsurance = 'N' BEGIN
		/*
			 ;WITH ctePokerTranAgentList AS (
				SELECT 
					   mal.wLvlAgentCodeIn, COUNT(1) AS wPlayerCount
				FROM dbo.PokerTran pt
				INNER JOIN dbo.PokerTranAgent pta ON pta.PokerTranRID=pt.RowID AND pta.RecStatus='A' AND pta.RecStage='ACTIVE' 
				INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn AND mal.wAgentLevel = 4
				WHERE pt.RowID = @pPokerTranRID 
					OR pt.PokaiAppRID = @pPokaiAppRID
				GROUP BY mal.wLvlAgentCodeIn 
			)
			INSERT INTO #tmpPokerInsuranceRatio
			(
			    AgentCodeIn,
				Ratio
			)
			SELECT wLvlAgentCodeIn AS AgentCodeIn,
				   wPlayerCount * (CASE WHEN mae.wIsInsurePoker = 'Y' THEN 5 ELSE 0 END) AS Ratio
			FROM ctePokerTranAgentList ptal
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ptal.wLvlAgentCodeIn
			*/
			IF (@pActionType = 'S') BEGIN
				SET @sPokerInsuranceRatioXML =
				(
				    SELECT @sNewPokerInsTranRID AS PokerInsTranRID,
						   tpir.AgentCodeIn AS AgentCodeIn,
						   tpir.Ratio AS Ratio,
						   @pUpdBy AS UpdBy,
						   @sNow AS UpdDT,
						   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @pUpdBy ELSE pir.CrtBy END) AS CrtBy,
						   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN @sNow ELSE pir.CrtTimestamp END) AS CrtTimestamp,
						   (CASE WHEN ISNULL(pir.AgentCodeIn,'') = '' THEN 'I' ELSE 'U' END) AS RecordState
					FROM @vPokerInsRatioTable AS tpir
					LEFT JOIN dbo.PokerInsuranceRatio AS pir ON pir.AgentCodeIn = tpir.AgentCodeIn AND pir.PokerInsTranRID = @sNewPokerInsTranRID
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)
			END ELSE IF (@pActionType = 'L') BEGIN
			/*
				SELECT @sNewPokerInsTranRID AS PokerInsTranRID,
						   pir.AgentCodeIn AS AgentCodeIn,
						   pir.Ratio AS Ratio,
						   @pUpdBy AS UpdBy,
						   @sNow AS UpdDT,
						   pir.CrtBy AS CrtBy,
						   pir.CrtTimestamp AS CrtTimestamp,
						   (CASE WHEN ISNULL(tpir.AgentCodeIn,'') = '' THEN 'D' ELSE 'U' END) AS RecordState
					FROM  dbo.PokerInsuranceRatio AS pir
					LEFT JOIN #tmpPokerInsuranceRatio AS tpir ON pir.AgentCodeIn = tpir.AgentCodeIn
					WHERE pir.PokerInsTranRID = @sNewPokerInsTranRID AND tpir.AgentCodeIn IS NULL
			*/

				SET @sPokerInsuranceRatioXML =
				(
				    SELECT @sNewPokerInsTranRID AS PokerInsTranRID,
						   pir.AgentCodeIn AS AgentCodeIn,
						   pir.Ratio AS Ratio,
						   @pUpdBy AS UpdBy,
						   @sNow AS UpdDT,
						   pir.CrtBy AS CrtBy,
						   pir.CrtTimestamp AS CrtTimestamp,
						   (CASE WHEN ISNULL(tpir.AgentCodeIn,'') = '' THEN 'D' ELSE 'U' END) AS RecordState
					FROM  dbo.PokerInsuranceRatio AS pir
					LEFT JOIN @vPokerInsRatioTable AS tpir ON pir.AgentCodeIn = tpir.AgentCodeIn
					WHERE pir.PokerInsTranRID = @sNewPokerInsTranRID AND tpir.AgentCodeIn IS NULL
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)                                     
			END
			
			 EXEC spa.SetPokerInsuranceRatio @pXML = @sPokerInsuranceRatioXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;            
		END

		--(5) 完結  Insert Settlement
		--/*
		IF @pActionType='F' BEGIN	--- 完結 
		---結算

		DECLARE @pCommAgentCodeIn  VARCHAR(14),@pInsuranceAgentCodeIn VARCHAR(14)

		SELECT @pCommAgentCodeIn=wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode='POKER_COMM_AGENTCODEIN'
		
		SELECT @pInsuranceAgentCodeIn=wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode='POKER_INS_AGENTCODEIN'


			;WITH cteAgentCommission AS(
				SELECT  pta.RowID AS PokerTranAgentRID,
						mal.wLvlAgentCodeIn AS UpLvAgentcodeIn ,
					   pta.CapitalAmt*pta.AgentCommRate/100 AS Amount ,
					   pta.PokerTranRID	,
					   pta.PokerTranRefNo
					FROM PokerTran pt	
						INNER JOIN dbo.PokerTranAgent pta ON pt.RowID=pta.PokerTranRID
						INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pta.AgentCodeIn 
						INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = ma.wAgentCodeIn AND mal.wAgentLevel=3
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)					
				--		WHERE pta.PokerTranRID=@pPokerTranRID			
				),
				cteCommissionResult AS (
					SELECT  	0 AS RowID,								
								cteUlc.PokerTranRID AS PokerTranRID,
								cteUlc.PokerTranRefNo AS PokerTranRefNo,
								cteUlc.UpLvAgentcodeIn AS AgentCodeIn,
								'COMMISSION' AS SettleType,
								cteUlc.PokerTranAgentRID AS PokerTranAgentRID,
								0 AS PokerInsTranRID,
								cteUlc.Amount AS Amount,
								@pUpdBy AS CrtBy,
								@sNow AS CrtTimestamp,
								@pUpdBy AS UpdBy,
								@sNow AS UpdDT	
					 FROM cteAgentCommission cteUlc
				),
				cteCommpanyCommission AS(
					SELECT  pta.RowID AS PokerTranAgentRID,
						@pCommAgentCodeIn AS UpLvAgentcodeIn ,
					   pta.CapitalAmt*pta.CompCommRate/100 AS Amount ,
					   pta.PokerTranRID	,
					   pta.PokerTranRefNo
			    	FROM PokerTran pt	
					INNER JOIN dbo.PokerTranAgent pta ON pt.RowID=pta.PokerTranRID
					WHERE    (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='')
						     AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)					
				
				),
				cteCommpanyCommissioResult AS (
						SELECT   0 AS RowID,								
								cteUlc.PokerTranRID AS PokerTranRID,
								cteUlc.PokerTranRefNo AS PokerTranRefNo,
								cteUlc.UpLvAgentcodeIn AS AgentCodeIn,
								'COMMISSION' AS SettleType,
								cteUlc.PokerTranAgentRID AS PokerTranAgentRID,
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
					cteAi.PokerTranRID AS PokerTranRID,
					cteAi.PokerTranRefNo AS PokerTranRefNo,
					cteAi.AgentCodeIn AS AgentCodeIn,
					'INSURANCE' AS SettleType,
					0 AS PokerTranAgentRID,
					cteAi.PokerInsTranRID AS PokerInsTranRID,
					cteAi.Amount AS Amount,
					@pUpdBy AS CrtBy,
					@sNow AS CrtTimestamp,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM cteAgentInsurance cteAi
			), cteCompanyInsuranceRatio AS(
					SELECT pit.RowID AS PokerInsTranRID,
							(100-SUM(pir.Ratio)) AS CompanyRatio  
					FROM dbo.PokerTran pt
					INNER JOIN dbo.PokerInsuranceTran pit  ON pt.RowID=pit.PokerTranRID
					INNER JOIN dbo.PokerInsuranceRatio pir ON pir.PokerInsTranRID=pit.RowID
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
					cteAi.PokerTranRID AS PokerTranRID,
					cteAi.PokerTranRefNo AS PokerTranRefNo,
					cteAi.AgentCodeIn AS AgentCodeIn,
					'INSURANCE' AS SettleType,
					0 AS PokerTranAgentRID,
					cteAi.PokerInsTranRID AS PokerInsTranRID,
					cteAi.Amount AS Amount,
					@pUpdBy AS CrtBy,
					@sNow AS CrtTimestamp,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT
					FROM cteCompanyInsurance cteAi
				),  cteResult AS (
				 select RowID,				
						PokerTranRID,
						PokerTranRefNo,	
						AgentCodeIn,
						SettleType,	
						PokerTranAgentRID,	
						PokerInsTranRID,	
						Amount,	
						CrtBy,	
						CrtTimestamp,	
						UpdBy,
						UpdDT
				FROM cteCommissionResult
				 UNION ALL 
				 SELECT RowID,				
						PokerTranRID,
						PokerTranRefNo,	
						AgentCodeIn,
						SettleType,	
						PokerTranAgentRID,	
						PokerInsTranRID,	
						Amount,	
						CrtBy,	
						CrtTimestamp,	
						UpdBy,
						UpdDT
				FROM cteInsuranceResult		
				UNION ALL
                SELECT RowID,				
						PokerTranRID,
						PokerTranRefNo,	
						AgentCodeIn,
						SettleType,	
						PokerTranAgentRID,	
						PokerInsTranRID,	
						Amount,	
						CrtBy,	
						CrtTimestamp,	
						UpdBy,
						UpdDT
				 FROM cteCommpanyCommissioResult		
				 UNION ALL
				 SELECT RowID,				
						PokerTranRID,
						PokerTranRefNo,	
						AgentCodeIn,
						SettleType,	
						PokerTranAgentRID,	
						PokerInsTranRID,	
						Amount,	
						CrtBy,	
						CrtTimestamp,	
						UpdBy,
						UpdDT
				 FROM cteCompanyInsuranceResult		
                  
				 )				
				INSERT INTO #temp_PokerSettlementTranDtl
				(   RowNum,
					RowID,		
					PokerTranRID,
					PokerTranRefNo,
					AgentCodeIn,
					SettleType,
					PokerTranAgentRID,
					PokerInsTranRID,
					Amount,
					CrtBy,
					CrtTimestamp,
					UpdBy,
					UpdDT
				)
				SELECT ROW_NUMBER() OVER(ORDER BY (select 0)) AS RowNum,
						RowID,		
						PokerTranRID,
						PokerTranRefNo,
						AgentCodeIn,
						SettleType,
						PokerTranAgentRID,
						PokerInsTranRID,
						Amount,
						CrtBy,
						CrtTimestamp,
						UpdBy,
						UpdDT		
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
					  PokerTranRID,
					  PokerTranRefNo,
					  AgentCodeIn,
					  SettleType,
					  PokerTranAgentRID,
					  PokerInsTranRID,
					  Amount,
					  CrtBy,
					  CrtTimestamp,
					  UpdBy,
					  UpdDT
				  )
				SELECT RowID,
					   PokerTranRID,
					   PokerTranRefNo,
					   AgentCodeIn,
					   SettleType,
					   PokerTranAgentRID,
					   PokerInsTranRID,
					   Amount,
					   CrtBy,
					   CrtTimestamp,
					   UpdBy,
					   UpdDT
				FROM #temp_PokerSettlementTranDtl


				;WITH cteAgentSettlementTranCommissionAmt AS (
					SELECT  AgentCodeIn,		
							PokerTranRID,
							PokerTranRefNo,		
						   SUM(Amount)	AS CommissionAmt					   
					 FROM dbo.PokerSettlementTranDtl pstd
					 INNER JOIN dbo.PokerTran pt ON pt.RowID=pstd.PokerTranRID AND
										   (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)
					 WHERE SettleType='COMMISSION' 
					 GROUP BY AgentCodeIn,PokerTranRID,PokerTranRefNo
				), cteAgentSettlementTranInsuranceAmt AS (
					SELECT AgentCodeIn,
							PokerTranRID,
							PokerTranRefNo,		
						   SUM(Amount)	AS InsuranceWLAmt				  
					 FROM dbo.PokerSettlementTranDtl
					 WHERE PokerTranRID=@pPokerTranRID AND SettleType='INSURANCE'
					 GROUP BY AgentCodeIn,PokerTranRID,PokerTranRefNo
				),
				cteResult AS (
			  SELECT  0  AS RowID,
					  PokerTranRID AS PokerTranRID,
					  PokerTranRefNo AS   PokerTranRefNo,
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
						  PokerTranRID AS PokerTranRID,
						  PokerTranRefNo AS   PokerTranRefNo,
						  AgentCodeIn AS 	AgentCodeIn,
		  				 0	AS	CommissionAmt,
						InsuranceWLAmt AS	InsuranceWLAmt,
						InsuranceWLAmt AS	TotalAmt,
						@pUpdBy AS	UpdBy,
						@sNow AS	UpdDT,
						@pUpdBy AS	CrtBy,
						@sNow	CrtTimestamp		
				FROM cteAgentSettlementTranInsuranceAmt		
				)
				INSERT INTO #temp_PokerSettlementTran
				(
					RowNum,
					RowID,
					PokerTranRID,
					PokerTranRefNo,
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
					   cteResult.RowID,
					   cteResult.PokerTranRID,
					   cteResult.PokerTranRefNo,
					   cteResult.AgentCodeIn,
					   cteResult.CommissionAmt,
					   cteResult.InsuranceWLAmt,
					   cteResult.TotalAmt,
					   cteResult.UpdBy,
					   cteResult.UpdDT,
					   cteResult.CrtBy,
					   cteResult.CrtTimestamp
					   FROM cteResult
	
			 SET @sLoopStart=1;
			 WHILE @sLoopStart<=(SELECT MAX(RowNum) FROM #temp_PokerSettlementTran) BEGIN
	 	
					EXEC spa.GetRowID @pMainCompNo, 'PokerSettlementTran', @sRowID OUTPUT
					UPDATE #temp_PokerSettlementTran SET RowID=@sRowID WHERE RowNum=@sLoopStart

			 SET @sLoopStart=@sLoopStart+1;
			 END
			 INSERT INTO dbo.PokerSettlementTran
			 (
				 RowID,
				 PokerTranRID,
				 PokerTranRefNo,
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
				   PokerTranRID,
				   PokerTranRefNo,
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
		--*/
		--test
		--SELECT 'END'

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
    END;
GO
