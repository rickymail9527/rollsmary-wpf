SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetProcessPokerPlayerQueue]
    (	
		@pPokerTranAgentRollXML XML,
		@pPokerAgentRollXML XML,
		@pChipAmtLstXML  XML,
		@pLeaveAmtLstXML  XML,
	    @pMainCompNo INT,	
	    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@pErrCode    INT           = 0 OUTPUT,
		@pErrMsg     NVARCHAR(200) OUTPUT		
    )
AS 
    BEGIN
	-- for dbml
	--SELECT 0 AS RowID
	--RETURN;




	  DECLARE   @sThisTableName VARCHAR(50) = 'PokerAgentRoll', -- For RowID
				@sBeginTranCount INT = 0,
				@sRowID BIGINT = 0,
				@sAgentCodeIn VARCHAR(14),
				@sLoopStart INT = 1,
				@sNow DATETIME2 = dbo.fnUTC8Now(),
				@sNewPokerTranAgent BIT,
				@sPokerAgentRollRID BIGINT,
				@sUpdBy BIGINT,
				@sUpdDT datetime2(7),
				@sPokerAgentRoll AS XML,
				@sPokerTranAgentRoll AS XML,
				@sPokerTranCapital AS XML,
				@sCurrRow INT=0,
				@sPokerTranCapitalRID BIGINT;



    DECLARE @vDataSet_PokerTranCapital TABLE
    (
		   RowNum   int,
		   RowID BIGINT,
		   PokerAgentRollRID BIGINT,
		   SeqNo int,
		   CrtTimestamp datetime2(7),
		   RecType varchar(10),
		   LeaveAction varchar(10),
		   Amt numeric(18,4),
		   AmtType varchar(10),
		   IsAddCapital char(1),
		   RecStatus char(1),
		   UpdBy bigint,
		   UpdDT datetime2(7),
		   VoidBy bigint,
		   VoidDT datetime2(7),
		   RecordState CHAR(1)
    ); 
		

   DECLARE @sDataSet_SetPokerTranAgentRoll TABLE
    (
        --RowNum            BIGINT ,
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
				
    DECLARE @sDataSet_SetPokerAgentRoll TABLE
    (
        --RowNum            BIGINT ,
		RowID             BIGINT,
        AgentCodeIn       VARCHAR(14),
		AuthAgentCodeIn   VARCHAR(14),
		CurrCode          VARCHAR(3),
		ChipCode          VARCHAR(10),
		FxRate            NUMERIC(12, 6),
        CapitalAmt        NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        TableChipAmt      NUMERIC(18, 4),
        WinLossAmt        NUMERIC(18, 4),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
		SysRemark         NVARCHAR(200),
		SMSRemark         NVARCHAR(200),
        RecStatus         CHAR(1),
        RecStage          VARCHAR(10),
        CompCommRate      NUMERIC(18, 4),
        AgentCommRate     NUMERIC(18, 4),
        IsOwner           CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );
				
		CREATE TABLE #tempPokerAgentRoll(
			PokerAgentRollRID BIGINT,
			AgentCodeIn varchar(14),
            AuthAgentCodeIn varchar(14),
			CurrCode varchar(3),
		    ChipCode varchar(10),
		    FxRate numeric(12,6),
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

	CREATE TABLE #tempPokerTranAgentRoll
       (
        PokerTranAgentRollRID            BIGINT,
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
	


		IF @pPokerAgentRollXML IS NOT NULL
        BEGIN
            INSERT INTO #tempPokerAgentRoll(
			   PokerAgentRollRID,
               AgentCodeIn,
               AuthAgentCodeIn,
			   CurrCode,
		       ChipCode,
		       FxRate,
               SysRemark,
               SMSRemark,
               RecStage,
			   CapitalAmt,
			   StartDT,
			   EndDT,
			   UpdBy,
			   UpdDT
            )
            SELECT PokerAgentRollRID  = T.tmp.value('@PokerAgentRollRID', 'BIGINT'),
				   AgentCodeIn   = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
				   AuthAgentCodeIn  = T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)'),
				   CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		           ChipCode = T.tmp.value('@ChipCode', 'VARCHAR(10)'),
		           FxRate = T.tmp.value('@FxRate', 'numeric(12,6)'),
				   SysRemark  = T.tmp.value('@SysRemark', 'nvarchar(200)'),
				   SMSRemark  = T.tmp.value('@SMSRemark', 'nvarchar(200)'),
                   RecStage  = T.tmp.value('@RecStage',   'VARCHAR(10)'),
				   CapitalAmt  = T.tmp.value('@CapitalAmt',   'numeric(18,4)'),
				   StartDT  = T.tmp.value('@StartDT',   'datetime2(7)'),
				   EndDT  = T.tmp.value('@EndDT',   'datetime2(7)'),
				   UpdBy  = T.tmp.value('@UpdBy',   'BIGINT'),
				   UpdDT  = T.tmp.value('@UpdDT',   'datetime2(7)')
            FROM @pPokerAgentRollXML.nodes('/DataSet/Record') T(tmp);
        END;


        IF @pPokerTranAgentRollXML IS NOT NULL
        BEGIN
            INSERT INTO #tempPokerTranAgentRoll(
			   PokerTranAgentRollRID,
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
            SELECT PokerTranAgentRollRID  = T.tmp.value('@PokerTranAgentRollRID', 'BIGINT'),
			       PokerAgentRollRID = T.tmp.value('@PokerAgentRollRID', 'BIGINT'),
                   PokerTranRID = T.tmp.value('@PokerTranRID', 'BIGINT') ,
                   AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
                   SeatID = T.tmp.value('@SeatID', 'INT'),
		           SeatType = T.tmp.value('@SeatType', 'VARCHAR(5)'),
                   RecStatus = T.tmp.value('@RecStatus', 'CHAR(1)'),
                   StartDT = T.tmp.value('@StartDT', 'DATETIME2(7)'),
                   EndDT = T.tmp.value('@EndDT', 'DATETIME2(7)'),
                   UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
                   UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)') ,
                   RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)') 
            FROM @pPokerTranAgentRollXML.nodes('/DataSet/Record') T(tmp);
        END;

		CREATE TABLE #tempChipAmtList(
			PokerTranCapitalRID BIGINT,
			SeqNo INT,
			CrtDate  DATE,
			LeaveAction VARCHAR(10),
			Amt numeric(18,4),
			AmtType VARCHAR(10),
			VoidBy bigint,
			VoidDT datetime2(7),
			RecordState VARCHAR(1)
		)

		 IF @pChipAmtLstXML IS NOT NULL
        BEGIN
            INSERT INTO #tempChipAmtList(
			   PokerTranCapitalRID ,
               SeqNo,
               CrtDate,
               LeaveAction,
               Amt,
               AmtType,
			   VoidBy,
			   VoidDT,
			   RecordState      
            )
            SELECT PokerTranCapitalRID  = T.tmp.value('@PokerTranCapitalRID', 'BIGINT'),
				   SeqNo   = T.tmp.value('@SeqNo', 'int'),
				   CrtDate  = T.tmp.value('@CrtDate', 'Date'),
				   LeaveAction  = T.tmp.value('@LeaveAction', 'varchar(10)'),
				   Amt  = T.tmp.value('@Amount', 'numeric(18,4)'),
                   AmtType  = T.tmp.value('@Type',   'VARCHAR(10)'),	
				   VoidBy  = T.tmp.value('@VoidBy', 'bigint'),
                   VoidDT  = T.tmp.value('@VoidDT',   'datetime2(7)'),
				   RecordState=	T.tmp.value('@RecordState',   'VARCHAR(1)')		
            FROM @pChipAmtLstXML.nodes('/DataSet/Record') T(tmp);
        END;

		CREATE TABLE #tempLeaveAmtList(
			PokerTranCapitalRID BIGINT,
			SeqNo INT,
			CrtDate  DATE,
			LeaveAction VARCHAR(10),
			Amt numeric(18,4),
			AmtType VARCHAR(10),
			VoidBy bigint,
			VoidDT datetime2(7),
			RecordState VARCHAR(1)
		)


		 IF @pLeaveAmtLstXML IS NOT NULL
        BEGIN
            INSERT INTO #tempLeaveAmtList(
			   PokerTranCapitalRID,
               SeqNo,
               CrtDate,
               LeaveAction,
               Amt,
               AmtType,
			   VoidBy,
			   VoidDT,
			   RecordState      
            )
            SELECT PokerTranCapitalRID  = T.tmp.value('@PokerTranCapitalRID', 'BIGINT'),
				   SeqNo   = T.tmp.value('@SeqNo', 'int'),
				   CrtDate  = T.tmp.value('@CrtDate', 'Date'),
				   LeaveAction  = T.tmp.value('@LeaveAction', 'varchar(10)'),
				   Amt  = T.tmp.value('@Amount', 'numeric(18,4)'),
                   AmtType  = T.tmp.value('@Type',   'VARCHAR(10)'),
				   VoidBy  = T.tmp.value('@VoidBy', 'bigint'),
                   VoidDT  = T.tmp.value('@VoidDT',   'datetime2(7)'),
				   RecordState=	T.tmp.value('@RecordState',   'VARCHAR(1)')					   		
            FROM @pLeaveAmtLstXML.nodes('/DataSet/Record') T(tmp);
        END;

		
			UPDATE tpta SET tpta.ChipAmt=(SELECT SUM(Amt)AS ChipAmt FROM #tempChipAmtList tcal WHERE tcal.RecordState <>'D')	
							,tpta.TableChipAmt=(SELECT SUM(Amt)AS TableChipAmt FROM #tempLeaveAmtList tlal WHERE tlal.RecordState <>'D')  
			FROM #tempPokerAgentRoll tpta
		

		SELECT @sAgentCodeIn=tpta.AgentCodeIn FROM #tempPokerAgentRoll  tpta

		SELECT @sNewPokerTranAgent=COUNT(1) 
		FROM dbo.PokerTran pt 
		INNER JOIN dbo.PokerTranAgentRoll pta ON pt.RowID=pta.PokerTranRID
		WHERE pt.RecStatus='A' AND pta.RecStatus<>'T' 
			 AND pta.AgentCodeIn=@sAgentCodeIn
			 

		IF (@sNewPokerTranAgent>0) BEGIN
			SET @pErrCode=1001
			SET @pErrMsg='Record has existed.'
		RETURN;
		END
    SET @sBeginTranCount = @@trancount;
	 BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
		 IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		        

		--Process Insert PokerTranAgent 
		IF (@sNewPokerTranAgent=0) BEGIN
		
			EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT


			SET @sPokerAgentRollRID=@sRowID;
		

			INSERT INTO @sDataSet_SetPokerAgentRoll
			SELECT @sRowID ,             -- RowID - bigint
					@sAgentCodeIn,            -- AgentCodeIn - varchar(14)
				    tpta.AuthAgentCodeIn,            -- AuthAgentCodeIn - varchar(14)
					'' AS CurrCode,
					'' AS ChipCode,
					0 AS FxRate,
					tpta.CapitalAmt,          -- CapitalAmt - numeric(18, 4)
					tpta.ChipAmt,          -- ChipAmt - numeric(18, 4)
					tpta.TableChipAmt,          -- TableChipAmt - numeric(18, 4)
					CASE WHEN tpta.RecStage='TERM' THEN tpta.TableChipAmt -tpta.ChipAmt ELSE 0 END AS WinLossAmt,           -- WinLossAmt - numeric(18, 4)
					tpta.StartDT, -- StartDT - datetime2(7)
					tpta.EndDT, -- EndDT - datetime2(7)
					ISNULL(tpta.SysRemark,''),           -- SysRemark - nvarchar(200)
					ISNULL(tpta.SMSRemark,''),           -- SMSRemark - nvarchar(200)
					CASE WHEN tpta.RecStage='TERM' THEN 'T' ELSE 'A' END,            -- RecStatus - char(1)
					tpta.RecStage,            -- RecStage - varchar(10)
					NULL,          -- CompCommRate - numeric(18, 4)
					NULL,          -- AgentCommRate - numeric(18, 4)
					tpta.IsOwner,            -- IsOwner - char(1)
					0,             -- CrtBy - bigint
					@sNow, -- CrtTimestamp - datetime2(7)
					0,             -- UpdBy - bigint
					@sNow, -- UpdDT - datetime2(7)
					'I'             -- RecordState - varchar(1)
			FROM #tempPokerAgentRoll tpta 


			SET @sPokerAgentRoll =
				(SELECT dspta.RowID,
                        dspta.AgentCodeIn,
                        dspta.AuthAgentCodeIn,
						dspta.CurrCode,
					    dspta.ChipCode,
					    dspta.FxRate,
                        dspta.CapitalAmt,
                        dspta.ChipAmt,
                        dspta.TableChipAmt,
                        dspta.WinLossAmt,
                        dspta.StartDT,
                        dspta.EndDT,
                        ISNULL(dspta.SysRemark,'') AS SysRemark,
                        ISNULL(dspta.SMSRemark,'') AS SMSRemark,
                        dspta.RecStatus,
                        dspta.RecStage,
                        dspta.CompCommRate,
                        dspta.AgentCommRate,
                        ISNULL(dspta.IsOwner,'N') AS IsOwner,
                        dspta.CrtBy,
                        dspta.CrtTimestamp,
                        dspta.UpdBy,
                        dspta.UpdDT,
                        dspta.RecordState
					FROM @sDataSet_SetPokerAgentRoll AS dspta
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)


			EXEC spa.setPokerAgentRoll @pXML = @sPokerAgentRoll,     -- xml
		                           @pMainCompNo = 0,             -- int
		                           @pTestMode = 0,               -- int
		                           @pNonceToken = '',            -- varchar(64)
		                           @pErrCode = @pErrCode OUTPUT, -- int
		                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)   
		
	    
		EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sRowID OUTPUT

			INSERT INTO @sDataSet_SetPokerTranAgentRoll
			SELECT @sRowID ,             -- RowID - bigint
				   @sPokerAgentRollRID,
				   ISNULL(tpta.PokerTranRID,0),
				   tpta.AgentCodeIn,
				   tpta.SeatID,
				   tpta.SeatType,
				   tpta.RecStatus,
				   tpta.StartDT,
				   tpta.EndDT,
				   tpta.UpdBy,
				   tpta.UpdDT,
					'I'             -- RecordState - varchar(1)
			FROM #tempPokerTranAgentRoll tpta	


			SET @sPokerTranAgentRoll =
				(SELECT dspta.RowID,             -- RowID - bigint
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
					FROM @sDataSet_SetPokerTranAgentRoll AS dspta
				    FOR XML RAW('Record'), ROOT('DataSet')	
				)


			EXEC spa.setPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,     -- xml
		                           @pMainCompNo = 0,             -- int
		                           @pTestMode = 0,               -- int
		                           @pNonceToken = '',            -- varchar(64)
		                           @pErrCode = @pErrCode OUTPUT, -- int
		                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)  
						
	
		IF (SELECT  COUNT(1) FROM #tempChipAmtList)>0 OR (SELECT  COUNT(1) FROM #tempLeaveAmtList)>0 BEGIN
		
				;WITH cteChipAmtList AS(
					select   tcal.PokerTranCapitalRID AS RowID,                    -- RowID - bigint
							 @sPokerAgentRollRID AS PokerAgentRollRID,             -- PokerTranAgentRID - bigint
							 tcal.SeqNo,             -- SeqNo - int
							 @sNow AS CrtTimestamp, -- CrtTimestamp - datetime2(7)
							 'CAPITAL' AS RecType,            -- RecType - varchar(10)
							 '' AS LeaveAction,            -- LeaveAction - varchar(10)
							 tcal.amt AS Amt,          -- Amt - numeric(18, 4)
							 tcal.amtType AS AmtType,            -- AmtType - varchar(10)
							 'Y' AS IsAddCapital,            -- IsAddCapital - char(1)
							 'A' AS RecStatus,            -- RecStatus - char(1)
							 @sUpdBy AS UpdBy,             -- UpdBy - bigint
							 @sUpdDT AS UpdDT, -- UpdDT - datetime2(7)
							 tcal.VoidBy AS VoidBy,             -- VoidBy - bigint
							 tcal.VoidDT  AS VoidDT,-- VoidDT - datetime2(7)
							 tcal.RecordState
						FROM #tempChipAmtList tcal
					),cteLeaveAmtList AS(
						select  tlal.PokerTranCapitalRID AS RowID,                    -- RowID - bigint
							  @sPokerAgentRollRID AS PokerAgentRollRID,             -- PokerTranAgentRID - bigint
							 tlal.SeqNo,             -- SeqNo - int
							 @sNow AS CrtTimestamp, -- CrtTimestamp - datetime2(7)
							 'LEAVE' AS RecType,            -- RecType - varchar(10)
							 tlal.LeaveAction AS LeaveAction,            -- LeaveAction - varchar(10)
							 tlal.amt AS Amt,          -- Amt - numeric(18, 4)
							 tlal.amtType AS AmtType,            -- AmtType - varchar(10)
							 'N' AS IsAddCapital,            -- IsAddCapital - char(1)
							 'A' AS RecStatus,            -- RecStatus - char(1)
							 @sUpdBy AS UpdBy,             -- UpdBy - bigint
							 @sUpdDT AS UpdDT, -- UpdDT - datetime2(7)
							 tlal.VoidBy AS VoidBy,             -- VoidBy - bigint
							 tlal.VoidDT  AS VoidDT,-- VoidDT - datetime2(7)
							 tlal.RecordState
						FROM #tempLeaveAmtList tlal					
					),
					cteResult AS(
					SELECT * FROM cteChipAmtList ctCal
					UNION ALL
					SELECT * FROM cteLeaveAmtList ctlal
					)
					INSERT INTO @vDataSet_PokerTranCapital
					SELECT ROW_NUMBER() OVER(ORDER BY cteResult.SeqNo) AS RowNum,
						   cteResult.RowID,
						   cteResult.PokerAgentRollRID,
						   cteResult.SeqNo,
						   cteResult.CrtTimestamp,
						   cteResult.RecType,
						   cteResult.LeaveAction,
						   cteResult.Amt,
						   cteResult.AmtType,
						   cteResult.IsAddCapital,
						   cteResult.RecStatus,
						   cteResult.UpdBy,
						   cteResult.UpdDT,
						   cteResult.VoidBy,
						   cteResult.VoidDT,
						   cteResult.RecordState FROM cteResult

				

					SET @sPokerTranCapital =
						(SELECT dspta.RowID,
								dspta.PokerAgentRollRID,
								dspta.SeqNo,
								dspta.CrtTimestamp,
								dspta.RecType,
								dspta.LeaveAction,
								dspta.Amt,
								dspta.AmtType,
								dspta.IsAddCapital,
								dspta.RecStatus,
								dspta.UpdBy,
								dspta.UpdDT,
								dspta.VoidBy,
								dspta.VoidDT,
								dspta.RecordState
							FROM @vDataSet_PokerTranCapital AS dspta
							FOR XML RAW('Record'), ROOT('DataSet')	
						)
	
				EXEC spa.SetPokerAgentRollCapital @pXML = @sPokerTranCapital,     -- xml
										   @pMainCompNo = 0,             -- int
										   @pTestMode = 0,               -- int
										   @pNonceToken = '',            -- varchar(64)
										   @pErrCode = @pErrCode OUTPUT, -- int
										   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
			END          
			

						
		END
		
	

	    IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;


	 IF OBJECT_ID('tempdb..#tempPokerTranAgent') IS NOT NULL
		DROP TABLE #tempPokerTranAgent	 
	IF OBJECT_ID('tempdb..#tempChipAmtList') IS NOT NULL
		DROP TABLE #tempChipAmtList
	IF OBJECT_ID('tempdb..#tempLeaveAmtList') IS NOT NULL
		DROP TABLE #tempLeaveAmtList
	IF OBJECT_ID('tempdb..#tmpPokerTranCentre') IS NOT NULL
		DROP TABLE #tmpPokerTranCentre

				
    END;
	

	









GO
