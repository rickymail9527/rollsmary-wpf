SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[SetPokerSettlement]
    (	@pPokerTranRID BIGINT,	
		@pPokaiAppRID VARCHAR(36),
		@pPokerInsTranXML XML,			
		@pAgentListXML   XML,
		@pPokerInsRatioXML XML,
		@pActionType     CHAR(1),  -- S-保險結算, L-離場 , F-完結
		@pMainCompNo    INT=10,
		@pUpdBy			BIGINT, 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT	
    )
AS 
    BEGIN
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

	DECLARE @sPokerInsuranceRatioXML XML;

	DECLARE @result TABLE(
		RowID BIGINT
	)
	SELECT * FROM @result 
	RETURN;
	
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




	DECLARE @vPokerInsuranceTranTable TABLE(
		PokerInsTranRID	bigint,	
		CapitalChipAmt	numeric(18, 4),
		BalChipAmt	numeric(18, 4),
		WinLossAmt	numeric(18, 4)
	);
	IF @pPokerInsTranXML IS NOT NULL
        BEGIN
            INSERT INTO @vPokerInsuranceTranTable(
                PokerInsTranRID,	
				CapitalChipAmt,
				BalChipAmt,
				WinLossAmt	
            )
            SELECT PokerInsTranRID        = T.tmp.value('@PokerInsTranRID', 'VARCHAR(14)'),   
				   CapitalChipAmt = T.tmp.value('@CapitalChipAmt',   'NUMERIC(18,4)'),
				   BalChipAmt = T.tmp.value('@BalChipAmt',   'NUMERIC(18,4)'),
				   WinLossAmt = T.tmp.value('@WinLossAmt',   'NUMERIC(18,4)')				
            FROM @pPokerInsTranXML.nodes('/DataSet/Record') T(tmp);
        END;





	DECLARE @vAgentListTable TABLE(
		AgentCodeIn VARCHAR(14),
		RecStatus VARCHAR(10),
		CapitalAmt NUMERIC(18,4),
		ChipAmt NUMERIC(18,4),
		tableChipAmt numeric(18,4),
		WinLossAmt NUMERIC(18,4)
	);
	  IF @pAgentListXML IS NOT NULL
        BEGIN
            INSERT INTO @vAgentListTable(
               AgentCodeIn,
			   RecStatus,
			   CapitalAmt,
			   ChipAmt,
			   tableChipAmt,
			   WinLossAmt
            )
            SELECT AgentCodeIn        = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   RecStatus  = T.tmp.value('@RecStatus',   'VARCHAR(10)'),
				   CapitalAmt = T.tmp.value('@CapitalAmt',   'NUMERIC(18,4)'),
				   ChipAmt = T.tmp.value('@ChipAmt',   'NUMERIC(18,4)'),
				   tableChipAmt = T.tmp.value('@tableChipAmt',   'NUMERIC(18,4)'),
				   WinLossAmt = T.tmp.value('@WinLossAmt',   'NUMERIC(18,4)')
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

		--(1) 結算 完結  Update Insurance Tran
		IF @pActionType='S' OR @pActionType='F' BEGIN 
		
					
				     UPDATE pit 
					 SET BalChipAmt=pitt.BalChipAmt,
						 WinLossAmt=pitt.WinLossAmt,
						 RecStatus='T',
						 UpdBy=@pUpdBy,
						 UpdDT=@sNow	
					 FROM @vPokerInsuranceTranTable pitt 
					 INNER JOIN dbo.PokerInsuranceTran pit ON pitt.PokerInsTranRID=pit.RowID	
			END

		--(2) 結算  Insert New Ratio
		IF @pActionType='S'  BEGIN  
			DECLARE @sPokerInsTranRID BIGINT
		
			EXEC spa.GetRowID @pMainCompNo, 'PokerInsuranceTran', @sPokerInsTranRID OUTPUT
		
			;WITH ctePokerInsuranceTran as (
				SELECT	pit.RowID AS PokerInsTranRID,
						MAX(pit.SeqNo) AS SeqNo  	
				FROM dbo.PokerInsuranceTran pit
				INNER JOIN @vPokerInsuranceTranTable pitt ON pitt.PokerInsTranRID=pit.RowID
				GROUP BY pit.RowID		
			) ,cteResult AS (
				SELECT @sPokerInsTranRID AS  RowID,
					    pit.PokerTranRID  AS PokerTranRID,
					    pit.PokerTranRefNo AS  PokerTranRefNo,
					   (ctepit.SeqNo +1) AS SeqNo,
					    pitt.BalChipAmt AS    CapitalChipAmt,
					    pitt.BalChipAmt AS BalChipAmt,
					    0 asWinLossAmt,
					    @sNow AS  StartDateTime,
					    NULL AS   EndDateTime,
					   'A' as RecStatus,
					    @pUpdBy AS   UpdBy,
					    @sNow AS  UpdDT,
					    @pUpdBy AS    CrtBy,
					    @sNow as  CrtTimestamp
				FROM ctePokerInsuranceTran ctepit
				INNER JOIN dbo.PokerInsuranceTran pit ON pit.RowID=ctepit.PokerInsTranRID
				INNER JOIN @vPokerInsuranceTranTable pitt ON ctepit.PokerInsTranRID=pitt.PokerInsTranRID		
			)
			INSERT INTO dbo.PokerInsuranceTran
			(
			    RowID,
			    PokerTranRID,
			    PokerTranRefNo,
			    SeqNo,
			    CapitalChipAmt,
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
				INNER JOIN dbo.PokerTranAgent pta ON pta.PokerTranRID=pt.RowID 
				INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn=pta.AgentCodeIn AND mal.wAgentLevel = 4 AND  pta.RecStatus='A' AND pta.RecStage='ACTIVE' 
				WHERE pt.RowID = @pPokerTranRID 
					OR pt.PokaiAppRID = @pPokaiAppRID
				GROUP BY mal.wLvlAgentCodeIn 
			)
			SELECT wLvlAgentCodeIn AS AgentCodeIn,
				   wPlayerCount * (CASE WHEN mae.wIsInsurePoker = 'Y' THEN 5 ELSE 0 END) AS Ratio
			INTO #tmpPokerInsuranceRatio
			FROM ctePokerTranAgentList ptal
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = ptal.wLvlAgentCodeIn
				
			SET @sPokerInsuranceRatioXML =
            (
                SELECT @sPokerInsTranRID AS PokerInsTranRID,
					   tpir.AgentCodeIn AS AgentCodeIn,
					   tpir.Ratio AS Ratio,
					   @pUpdBy AS UpdBy,
					   @sNow AS UpdDT,
					   @pUpdBy AS CrtBy,
					   @sNow AS CrtTimestamp,
					   'I' AS RecordState
				FROM #tmpPokerInsuranceRatio AS tpir
                FOR XML RAW('Record'), ROOT('DataSet')	
			)

		END

		--(3) 離場 完結 Update Poker Tran Agent
		IF @pActionType='L' AND @pActionType='F' BEGIN	

			UPDATE pta SET pta.RecStage=alt.RecStatus,							
							pta.CapitalAmt=alt.CapitalAmt,
							pta.TableChipAmt=alt.tableChipAmt,
							pta.ChipAmt =alt.ChipAmt,
							pta.WinLossAmt=alt.WinLossAmt,
							pta.UpdBy=@pUpdBy,
							pta.UpdDT=@sNow								
			FROM dbo.PokerTranAgent pta 
			INNER JOIN dbo.PokerTran pt ON pt.RowID=pta.PokerTranRID AND
										   (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)
			INNER JOIN @vAgentListTable alt ON alt.AgentCodeIn = pta.AgentCodeIn		
		--	WHERE pta.PokerTranRID=pt.RowID
		END

		--(4) 完結  Insert Settlement
		IF @pActionType='F' BEGIN	--- 完結 
		---結算
			;WITH cteAgentCommission AS(
				SELECT  pta.RowID AS PokerTranAgentRID,
						mal.wLvlAgentCodeIn AS UpLvAgentcodeIn ,
					   (pta.CapitalAmt-pta.ChipAmt)*pta.AgentCommRate AS Amount ,
					   pta.PokerTranRID	,
					   pta.PokerTranRefNo
						FROM dbo.PokerTranAgent pta
						INNER JOIN dbo.PokerTran pt ON pt.RowID=pta.PokerTranRID AND
										   (pt.PokaiAppRID=@pPokaiAppRID OR @pPokaiAppRID='') AND  (pt.RowID=@pPokerTranRID OR @pPokerTranRID=0)
						INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pta.AgentCodeIn 
						INNER JOIN RollsMary.dbo.mAgentLevel mal ON mal.wAgentCodeIn = ma.wAgentCodeIn AND mal.wAgentLevel=4
				--		WHERE pta.PokerTranRID=@pPokerTranRID			
				),
			cteCommissionResult AS (
			SELECT  					0 AS RowID,								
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
				)
			, cteAgentInsurance AS(
					SELECT pir.AgentCodeIn,
							pit.RowID AS PokerInsTranRID,
							pit.PokerTranRID,
							pit.PokerTranRefNo,
							pir.Ratio * pit.WinLossAmt AS Amount
					FROM  PokerInsuranceTran pit 
					INNER JOIN dbo.PokerInsuranceRatio pir ON pit.RowID=pir.PokerInsTranRID	
			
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
				), cteResult AS (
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
				  WHILE @sLoopStart<(SELECT MAX(RowNum) FROM #temp_PokerSettlementTranDtl)BEGIN
		
					EXEC spa.GetRowID @pMainCompNo, 'PokerSettlementTranDtl', @sRowID OUTPUT
					UPDATE #temp_PokerSettlementTranDtl SET RowID=@sRowID WHERE RowNum=@sLoopStart

				  SET @sLoopStart=@sLoopStart+1;

				  END

				  INSERT INTO dbo.PokerSettlementTranDtl
				  (
					  RowID,
					  PokerSettlementTranRID,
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
					   PokerSettlementTranRID,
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
			 WHILE @sLoopStart<(SELECT MAX(RowNum) FROM #temp_PokerSettlementTran) BEGIN
	 	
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


		 
	IF @sBeginTranCount = 0
		AND @@trancount > 0
	BEGIN			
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
