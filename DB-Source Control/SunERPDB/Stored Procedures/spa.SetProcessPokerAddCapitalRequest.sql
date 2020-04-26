SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerAddCapitalRequest]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

	--for dbml		
	/*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

    DECLARE @sThisTableName VARCHAR(50) = 'PokerInsuranceTranDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();



				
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

	DECLARE @vDataSet_SetPokerReserve  TABLE
    (     
        PokerReserveRID   BIGINT,     
        GameType          VARCHAR(15),
		PokerAgentRollRID BIGINT,
		AgentCodeIn		  VARCHAR(14),
		CompNo		      INT,
		CageCodeIn        VARCHAR(14),
		PokerTranRID	  BIGINT,
        PokerDate         DATE,
        ReservedDT        DATETIME2(7),
        ReservedCount     INT,
        RecStage          VARCHAR(10),
        CrtTimestamp      DATETIME2(7),
		CrtBy             BIGINT,
		UpdBy             BIGINT,
		UptDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );


    DECLARE @vDataSet_PokerAddCapitalRequest TABLE
    (
        RowNum          BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID			BIGINT,     
		PokerTranRID    BIGINT,    
		PokaiAppRID		VARCHAR(36),
        CapitalType     VARCHAR(10),
        PokerAgentRollRID BIGINT,
        AgentCodeIn     VARCHAR(14),
        RecStage		VARCHAR(10),
        CapitalAmt		NUMERIC(18, 4), -- Chip B
		CapitalMAmt		NUMERIC(18, 4), -- IOU
		CapitalCashAmt	NUMERIC(18, 4), -- Cash
		BuyPokerAmt     NUMERIC(18,4),   --no commission buy poker
		ChipAmt		    NUMERIC(18, 4),
		CompCommRate    NUMERIC(12, 6),
        AgentCommRate   NUMERIC(12, 6),
        UpdBy           BIGINT,
		UUID			VARCHAR(30),
		HasIVR			CHAR(1),
		IVRPWD			varchar(64),
		SeatID            INT,
        SeatType          VARCHAR(5)
		--InsBalanceChipAmt NUMERIC(18, 4)
    );

	DECLARE @sPokerTranCentreXML XML,
	@sPokerTranAgentRoll XML,
	@sPokerAgentRoll XML,
    @sIsNewPokerInsurance CHAR(1) = 'Y',
	@sIOUCommRate NUMERIC(12,6) = 0,
	@sCashCommRate NUMERIC(12,6) = 0,
	@sPokerTranAgentRollRID BIGINT,
	@sUpdBy BIGINT=0,
	@sPokerReserve xml;

	SELECT @sIOUCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100 FROM RollsMary.dbo.mSysTable AS st WHERE st.wItemCode = 'POKER_IOU_COMMRATE';
	SELECT @sCashCommRate = CAST(st.wValue AS NUMERIC(12, 6)) / 100 FROM RollsMary.dbo.mSysTable AS st WHERE st.wItemCode = 'POKER_CASH_COMMRATE';

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

	 DECLARE @vDataSet_SetPokerAgentRoll  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
        AgentCodeIn       VARCHAR(14),
		AuthAgentCodeIn   VARCHAR(14),
		CompNo int,
		CageCodeIn varchar(14),
		CurrCode		  VARCHAR(3),
		ChipCode		  VARCHAR(10),
		FxRate			  NUMERIC(12,6),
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
	


	CREATE TABLE #tmpPokerTranCentre(
		RowID bigint,
		PokerAgentRollRID bigint,		
		AgentCodeIn varchar(14),
		CompNo int,
		CageCodeIn varchar(14),
		CageDate DATE,
		CageShift CHAR(1),
		CrtBy	BIGINT,
		CrtTimestamp datetime2(7),
		PokerCentreRID BIGINT,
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
		ReqNoCommAmt NUMERIC(18,4),
		ChipAmt numeric(18, 4),
		SourceType varchar(15),
		HasIVR CHAR(1),
		UpdBy	BIGINT,
		UpdDT	DATETIME2(7),
        RecordState    VARCHAR(1)
	)

	DECLARE @sReturnPokerAgentRollRID TABLE
    (
        RowID       BIGINT,
        AgentCodeIn VARCHAR(14),
        RecordState VARCHAR(1)
    );

    INSERT INTO @vDataSet_PokerAddCapitalRequest
    (	
        RowID,
		PokerTranRID,
		PokaiAppRID,
        CapitalType,
        PokerAgentRollRID,
        AgentCodeIn,
        RecStage,
		CapitalAmt,
		CapitalMAmt,
		CapitalCashAmt,
		BuyPokerAmt,
		ChipAmt,
        CompCommRate,
		AgentCommRate,
        UpdBy,
		UUID,
		HasIVR,
		IVRPWD,
		SeatID,
        SeatType
		--InsBalanceChipAmt
    )
    SELECT 
		   T.tmp.value('@RowID', 'BIGINT')					AS RowID,		
		   T.tmp.value('@PokerTranRID', 'BIGINT')	    	AS PokerTranRID,
		   T.tmp.value('@PokaiAppRID', 'varchar(36)')	    AS PokaiAppRID,   
	       T.tmp.value('@CapitalType', 'VARCHAR(10)')       AS CapitalType,
           T.tmp.value('@PokerAgentRollRID', 'BIGINT')   	AS PokerAgentRollRID,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')		AS AgentCodeIn,
           T.tmp.value('@RecStage', 'VARCHAR(10)')			AS RecStage,
		   T.tmp.value('@CapitalAmt', 'NUMERIC(18, 4)')		AS CapitalAmt,
		   T.tmp.value('@CapitalMAmt', 'NUMERIC(18, 4)')	AS CapitalMAmt,
		   T.tmp.value('@CapitalCashAmt', 'NUMERIC(18, 4)')	AS CapitalCashAmt,
		   T.tmp.value('@BuyPokerAmt', 'NUMERIC(18,4)')		AS BuyPokerAmt,
		   T.tmp.value('@ChipAmt','NUMERIC(18,4)')			AS ChipAmt,
           T.tmp.value('@CompCommRate', 'NUMERIC(12, 6)')   AS CompCommRate,
		   T.tmp.value('@AgentCommRate', 'NUMERIC(12, 6)')  AS AgentCommRate,
           T.tmp.value('@UpdBy', 'BIGINT')					AS UpdBy,
		   T.tmp.value('@UUID', 'VARCHAR(30)')				AS UUID,
		   T.tmp.value('@HasIVR', 'CHAR(1)')				AS HasIVR,
		   T.tmp.value('@IVRPWD','varchar(64)')				AS IVRPWD,
		   T.tmp.value('@SeatID','INT')						AS SeatID,
		   T.tmp.value('@SeatType','VARCHAR(5)')			AS SeatType
		   --T.tmp.value('@InsBalanceChipAmt', 'NUMERIC(18,4)') AS InsBalanceChipAmt
    FROM @pXML.nodes('/DataSet/Record')						AS T(tmp)
    --WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


		IF ( SELECT CASE WHEN ISNULL(PokerTranRID,0)=0  AND ISNULL(PokaiAppRID,'')!='' THEN 1 ELSE 0 END FROM @vDataSet_PokerAddCapitalRequest )=1 BEGIN
			UPDATE pacr SET PokerTranRID=pt.RowID 
			FROM  @vDataSet_PokerAddCapitalRequest pacr
			INNER JOIN dbo.PokerTran pt ON pt.RowID=pacr.PokerTranRID OR  pt.PokaiAppRID=pacr.PokaiAppRID
		END
    

	--SELECT * FROM @vDataSet_PokerAddCapitalRequest

	--IF  ISNULL((SELECT SUM(CASE when dspacr.PokerTranRID=ptar.PokerTranRID  THEN 0 ELSE 1 END) FROM  PokerTranAgentRoll ptar 		
	--	INNER JOIN @vDataSet_PokerAddCapitalRequest dspacr  ON dspacr.AgentCodeIn = ptar.AgentCodeIn AND ptar.RecStatus='A' ),0)>0 
	--	  BEGIN

	--		SET @pErrCode=1001
	--		SET @pErrMsg=N'玩家在其他賭枱.'
	--		RETURN;                                         																		
	--END

	
	--IF (SELECT COUNT(1) 
	--	FROM dbo.PokerTranAgentRoll ptar 
	--	INNER JOIN @vDataSet_PokerAddCapitalRequest dspacr ON dspacr.AgentCodeIn=ptar.AgentCodeIn AND ptar.RecStatus='A' AND dspacr.PokerTranRID = ptar.PokerTranRID
	--	WHERE ISNULL(dspacr.PokerAgentRollRID,0)=0
	--	)>0 BEGIN

	--		SET @pErrCode=1006
	--		SET @pErrMsg=N'玩家已經在枱.'
	--		RETURN;       
	--	END


		IF 
		(
		SELECT COUNT(1) FROM PokerTranAgentRoll ptar 
		INNER JOIN @vDataSet_PokerAddCapitalRequest dspacr ON dspacr.AgentCodeIn=ptar.AgentCodeIn AND ptar.RecStatus='A' 
		left JOIN dbo.PokerAgentRoll par ON par.RowID=ptar.PokerAgentRollRID
		WHERE par.RecStatus='T' AND par.RecStage='TERM'
		AND ptar.RecStatus='A'
		)>0 
		BEGIN

			SET @pErrCode=1007
			SET @pErrMsg=N'玩家在枱,但出碼卡已經離場'
			RETURN;       
		END


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
		DECLARE @sCapitalType VARCHAR(10) = ''
		DECLARE @sAgentCodeIn VARCHAR(14) = ''

		DECLARE @sInsuranceAgentCodeIn VARCHAR(14)
		SELECT @sInsuranceAgentCodeIn = mst.wValue FROM RollsMary.dbo.mSysTable AS mst 
		WHERE mst.wItemCode = 'POKER_INS_AGENTCODEIN'

		IF (SELECT COUNT(1)
		   FROM @vDataSet_PokerAddCapitalRequest r
		   LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ISNULL(r.AgentCodeIn,'')
		   WHERE CapitalType = 'FUND_IN' AND ma.wAgentCodeIn IS NULL) > 0 BEGIN
						SET @pErrCode = 2801
						SET @pErrMsg = N'戶口不正確'
						RETURN;
		END

		--UPDATE dspta SET 
		--	dspta.HasIVR = 'Y'
		--FROM @vDataSet_PokerAddCapitalRequest dspta
		--INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = dspta.AgentCodeIn AND dspta.IVRPWD = ma.wIVRPwd
		--WHERE CapitalType = 'FUND_IN'

		--IF (SELECT COUNT(1) FROM @vDataSet_PokerAddCapitalRequest dspta
		--	WHERE CapitalType = 'FUND_IN' AND ISNULL(dspta.IVRPWD,'') <> '' AND ISNULL(dspta.HasIVR,'N') = 'N') > 0 BEGIN
		--	SET @pErrCode = 2802
		--	SET @pErrMsg = N'IVR密碼驗證失敗'
		--	RETURN;
		--END

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;			

	--	SELECT * FROM @vDataSet_PokerAddCapitalRequest

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <=
              (
                  SELECT COUNT(*) FROM @vDataSet_PokerAddCapitalRequest
              )
              )
        BEGIN
			DECLARE @sPokerAgentRollRowID BIGINT = 0; 
			DECLARE @sPokerTranAgentStage VARCHAR(10);
			DECLARE @sNewActiveAgent CHAR(1) = 'N'
			DECLARE @sPokerTranRID BIGINT

			
			SELECT @sCapitalType = CapitalType, @sAgentCodeIn = AgentCodeIn
				    FROM @vDataSet_PokerAddCapitalRequest
				    WHERE RowNum = @sLoopStart

				IF ISNULL((SELECT PokerAgentRollRID FROM @vDataSet_PokerAddCapitalRequest),0) =0 BEGIN
					SELECT @sPokerAgentRollRowID= ISNULL(par.RowID,0),@sPokerTranAgentStage=par.RecStage
						FROM dbo.PokerAgentRoll par 
						INNER JOIN @vDataSet_PokerAddCapitalRequest dpacr ON dpacr.AgentCodeIn = par.AgentCodeIn  AND par.RecStatus='A'
						WHERE RowNum = @sLoopStart

                END  ELSE BEGIN

				SET @sPokerAgentRollRowID =(SELECT PokerAgentRollRID FROM @vDataSet_PokerAddCapitalRequest)
				SET @sPokerTranAgentStage=(SELECT RecStage FROM @vDataSet_PokerAddCapitalRequest)
				END
				       
			SET @sPokerTranRID= ISNULL((SELECT PokerTranRID FROM @vDataSet_PokerAddCapitalRequest WHERE RowNum = @sLoopStart),0);
		

--		SELECT @sPokerAgentRollRowID AS PokerAgentRollRowID,@sPokerTranRID AS  PokerTranRID


			IF @sCapitalType = 'FUND_IN'
			BEGIN
				IF @sPokerAgentRollRowID = 0 AND @sPokerTranRID>0   BEGIN
				---新增客人					
					
				
					EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sPokerAgentRollRowID OUTPUT;    


					WITH cteDayRate AS (
						SELECT wCurr AS wCurrCode
							,wToCurr AS wToCurrCode
							,wFxRate
						FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
					)
					INSERT INTO @vDataSet_SetPokerAgentRoll
					(
					    RowID,					   
					    AgentCodeIn,
						AuthAgentCodeIn,
						CompNo,
						CageCodeIn,
						CurrCode,
                        ChipCode,
                        FxRate,
					    CapitalAmt,
					    ChipAmt,
					    TableChipAmt,
					    WinLossAmt,
					    StartDT,
					    EndDT,
						SysRemark,
						SMSRemark,
					    RecStatus,
					    RecStage,
					    CompCommRate,
					    AgentCommRate,
					    IsOwner,
					    CrtBy,
					    CrtTimestamp,
					    UpdBy,
					    UpdDT,
						RecordState
					)
					SELECT @sPokerAgentRollRowID AS RowID,										
						dspta.AgentCodeIn,
						dspta.AgentCodeIn AS AuthAgentCodeIn,
						ISNULL(pt.CompNo,0) AS CompNo,
						ISNULL(pt.CageCodeIn,'') AS CageCodeIn,
						'HKD',
						CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end AS ChipCode,
						ISNULL(ctedr.wFxRate,0),
						0,
						ISNULL(dspta.ChipAmt,0),
						0,
						0,
						@sNow,
						NULL,
						'',
						'',
						'A',
						CASE WHEN ISNULL(dspta.CapitalAmt,0) <> 0 OR ISNULL(dspta.CapitalMAmt,0) <> 0 OR ISNULL(dspta.CapitalCashAmt,0) <> 0 OR ISNULL(dspta.ChipAmt,0) <> 0 THEN 'ACTIVE' ELSE dspta.RecStage END,
						CASE WHEN ISNULL(pa.ExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4)) END,
						CASE WHEN ISNULL(pa.ExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4)) END,
						'N',
						dspta.UpdBy,
						@sNow,
						dspta.UpdBy,
						@sNow,
						'I'
					FROM @vDataSet_PokerAddCapitalRequest dspta		
					LEFT JOIN PokerAgent AS pa ON pa.AgentCodeIn = dspta.AgentCodeIn
					LEFT JOIN dbo.PokerTran AS pt ON pt.RowID = dspta.PokerTranRID
					LEFT JOIN cteDayRate ctedr ON CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end=ctedr.wCurrCode
					LEFT JOIN dbo.SysTable                    AS compCR
					ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
					LEFT JOIN dbo.SysTable                    AS agentCR
					ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'	
					WHERE RowNum = @sLoopStart;

					                 
				UPDATE @vDataSet_PokerAddCapitalRequest SET PokerAgentRollRID=@sPokerAgentRollRowID  WHERE RowNum = @sLoopStart 

					
				SET @sPokerAgentRoll =
					(SELECT   dspta.RowID,
							  dspta.AgentCodeIn,
							  dspta.AuthAgentCodeIn,
							  dspta.CompNo,
							  dspta.CageCodeIn,
							  dspta.CurrCode,
							  dspta.ChipCode,
							  dspta.FxRate,
							  dspta.CapitalAmt,
							  dspta.ChipAmt,
							  dspta.TableChipAmt,
							  dspta.WinLossAmt,
							  dspta.StartDT,
							  dspta.EndDT,
							  dspta.SysRemark,
							  dspta.SMSRemark,
							  dspta.RecStatus,
							  dspta.RecStage,
							  dspta.CompCommRate,
							  dspta.AgentCommRate,
							  dspta.IsOwner,
							  dspta.UpdBy,
							  dspta.UpdDT,
							  dspta.CrtBy,
							  dspta.CrtTimestamp,                         
							  dspta.RecordState
						FROM @vDataSet_SetPokerAgentRoll AS dspta
						FOR XML RAW('Record'), ROOT('DataSet')	
					)
		
					--INSERT INTO @sReturnPokerAgentRollRID
					EXEC spa.SetPokerAgentRoll @pXML = @sPokerAgentRoll,                 -- xml
					                           @pMainCompNo = @pMainCompNo,             -- int
					                           @pTestMode = 0,               -- int
					                           @pNonceToken = '',            -- varchar(64)
					                           @pErrCode = @pErrCode OUTPUT, -- int
					                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
					

					EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sPokerTranAgentRollRID OUTPUT;  

					INSERT INTO @vDataSet_SetPokerTranAgentRoll
					(
					    RowID,
					    PokerAgentRollRID,
					    PokerTranRID,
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
					SELECT @sPokerTranAgentRollRID, 
						   @sPokerAgentRollRowID AS PokerAgentRollRID,
						   dspasr.PokerTranRID AS PokerTranRID,
						   dspasr.AgentCodeIn,
						   ISNULL(dspasr.SeatID,0) AS SeatID,
						   ISNULL(dspasr.SeatType,'') AS SeatType,
						   'A' AS RecStatus,
						   @sNow,
						   NULL,
						   dspasr.UpdBy,
						   @sNow,
						   'I'
						   FROM @vDataSet_PokerAddCapitalRequest dspasr 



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
				


				----Update PokerReserve
					BEGIN
						---加入枱 SET PokerReserve CONFIRM
						WITH 	ctePokerReserve AS(                         
						SELECT pr.RowID AS PokerReserveRID,
								   pr.GameType,
								   pr.PokerAgentRollRID,
								   pr.AgentCodeIn,
								   pr.CompNo,
								   pr.PokerTranRID,
								   pr.CageCodeIn,
								   pr.PokerDate,
								   pr.ReservedDT,
								   pr.ReservedCount,                   
								  'CONFIRM' AS RecStage,
								   pr.CrtTimestamp,
								   pr.CrtBy,
								   @sUpdBy AS UpdBy,
								   @sNow AS UptDT,                                     
								   'U' AS RecordState	 
							FROM dbo.PokerReserve pr
							WHERE pr.AgentCodeIn=@sAgentCodeIn AND pr.PokerTranRID=@sPokerTranRID AND (pr.RecStatus='A'	OR (pr.RecStatus='T' AND pr.RecStage='ACTIVE'))	
					   )
					   INSERT INTO @vDataSet_SetPokerReserve
						(			    
							PokerReserveRID,
							GameType,
							PokerAgentRollRID,
							AgentCodeIn,
							CompNo,
							CageCodeIn,
							PokerTranRID,
							PokerDate,
							ReservedDT,
							ReservedCount,
							RecStage,
							CrtTimestamp,
							CrtBy,
							UpdBy,
							UptDT,
							RecordState
						)			
						SELECT ctepr.PokerReserveRID,
							   ctepr.GameType,
							   ctepr.PokerAgentRollRID,
							   ctepr.AgentCodeIn,
							   ctepr.CompNo,                  
							   ctepr.CageCodeIn,
							   ctepr.PokerTranRID,
							   ctepr.PokerDate,
							   ctepr.ReservedDT,
							   ctepr.ReservedCount,                 
							   ctepr.RecStage,
							   ctepr.CrtTimestamp,
							   ctepr.CrtBy,
							   ctepr.UpdBy,
							   ctepr.UptDT,
							   ctepr.RecordState			
						FROM ctePokerReserve ctepr
					
					
			
						 SET @sPokerReserve =
								(SELECT dsspr.PokerReserveRID,
										dsspr.GameType,
										dsspr.PokerAgentRollRID,
										dsspr.AgentCodeIn,
										dsspr.CompNo,
										dsspr.CageCodeIn,
										dsspr.PokerTranRID,
										dsspr.PokerDate,
										dsspr.ReservedDT,
										dsspr.ReservedCount,
										dsspr.RecStage,
										dsspr.CrtTimestamp,
										dsspr.CrtBy,
										dsspr.UpdBy,
										dsspr.UptDT,
										dsspr.RecordState
									FROM @vDataSet_SetPokerReserve AS dsspr
									FOR XML RAW('Record'), ROOT('DataSet')	
								);			
					
				
								EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
														 @pMainCompNo = @pMainCompNo,             -- int
														 @pTestMode = 0,               -- int
														 @pNonceToken = '',            -- varchar(64)
														 @pErrCode = @pErrCode OUTPUT, -- int
														 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
							
						DELETE FROM @vDataSet_SetPokerReserve		

						-----如(PokerReserve) pending(8) + 1在場 > (PokerTran)max人數,Pending 排尾果個(max datetime), 由pending 轉做waiting
						;WITH cteReservePlayer AS(
							SELECT  ROW_NUMBER() OVER(ORDER BY pr.ReservedDT asc ) AS RowNum, 
									pr.RowID  AS PokerReserveRID,
									pt.RowID AS PokerTranRID,
									pr.ReservedCount			
							FROM dbo.PokerTran pt		
							INNER JOIN dbo.PokerReserve pr ON pr.PokerTranRID=pt.RowID AND pr.RecStatus = 'A' AND pr.RecStage='PENDING'
							WHERE pt.RowID=@sPokerTranRID			
						),ctePokerTranAgentPlayer  AS (
							 SELECT ptar.PokerTranRID,
								   COUNT(1) AS usercount
							FROM dbo.PokerTranAgentRoll AS ptar
								INNER JOIN dbo.PokerTran AS pt	ON pt.RowID = ptar.PokerTranRID
							WHERE ptar.PokerTranRID = @sPokerTranRID
								  AND ptar.RecStatus = 'A'
							GROUP BY ptar.PokerTranRID
						),ctePokerReserveActivePlayer AS (
							 SELECT pr.PokerTranRID,
									   COUNT(1) AS usercount
								FROM dbo.PokerReserve AS pr
									INNER JOIN dbo.PokerTran AS pt	ON pt.RowID = pr.PokerTranRID
								WHERE pr.PokerTranRID = @sPokerTranRID
									  AND pr.RecStatus = 'T' AND pr.RecStage='ACTIVE'
								GROUP BY pr.PokerTranRID					
						),ctePokerActivePlayerCount AS(
						SELECT ISNULL(cteptap.PokerTranRID,cteprap.PokerTranRID) AS PokerTranRID,(ISNULL(cteptap.usercount,0) +ISNULL(cteprap.usercount,0)) AS usercount
						FROM ctePokerTranAgentPlayer cteptap
						FULL JOIN ctePokerReserveActivePlayer cteprap ON cteprap.PokerTranRID = cteptap.PokerTranRID 					
						),cteUpdateReserveLst AS (
							SELECT cterp.RowNum,
								   (SELECT SUM(cterp2.ReservedCount) FROM cteReservePlayer cterp2 WHERE cterp2.RowNum<=cterp.RowNum)+ISNULL(ctepapc.usercount,0)  AS ReservedCount,
									cterp.PokerReserveRID,
									pt.MaxPlayer
							FROM cteReservePlayer cterp
							INNER JOIN dbo.PokerTran pt ON pt.RowID=cterp.PokerTranRID			
							LEFT JOIN ctePokerActivePlayerCount ctepapc ON 1=1		
						),					
						ctePokerReserve AS(
						
            				SELECT pr.RowID AS PokerReserveRID,
								   pr.GameType,
								   pr.PokerAgentRollRID,
								   pr.AgentCodeIn,
								   pr.CompNo,
								   pr.PokerTranRID,
								   pr.CageCodeIn,
								   pr.PokerDate,
								   pr.ReservedDT,
								   pr.ReservedCount,                    
								   'WAITING' AS RecStage,
								   pr.CrtTimestamp,
								   pr.CrtBy,
								   @sUpdBy  AS UpdBy,
								   @sNow AS UptDT,                                     
								   'U' AS RecordState	
							FROM dbo.PokerReserve pr				
							INNER JOIN cteUpdateReserveLst cterp ON cterp.PokerReserveRID=pr.RowID AND cterp.ReservedCount>cterp.MaxPlayer		
						)
						INSERT INTO @vDataSet_SetPokerReserve
						(			    
							PokerReserveRID,
							GameType,
							PokerAgentRollRID,
							AgentCodeIn,
							CompNo,
							CageCodeIn,
							PokerTranRID,
							PokerDate,
							ReservedDT,
							ReservedCount,
							RecStage,
							CrtTimestamp,
							CrtBy,
							UpdBy,
							UptDT,
							RecordState
						)			
						SELECT ctepr.PokerReserveRID,
							   ctepr.GameType,
							   ctepr.PokerAgentRollRID,
							   ctepr.AgentCodeIn,
							   ctepr.CompNo,                  
							   ctepr.CageCodeIn,
							   ctepr.PokerTranRID,
							   ctepr.PokerDate,
							   ctepr.ReservedDT,
							   ctepr.ReservedCount,                 
							   ctepr.RecStage,
							   ctepr.CrtTimestamp,
							   ctepr.CrtBy,
							   ctepr.UpdBy,
							   ctepr.UptDT,
							   ctepr.RecordState			
						FROM ctePokerReserve ctepr
					
			
			
			
						 SET @sPokerReserve =
								(SELECT dsspr.PokerReserveRID,
										dsspr.GameType,
										dsspr.PokerAgentRollRID,
										dsspr.AgentCodeIn,
										dsspr.CompNo,
										dsspr.CageCodeIn,
										dsspr.PokerTranRID,
										dsspr.PokerDate,
										dsspr.ReservedDT,
										dsspr.ReservedCount,
										dsspr.RecStage,
										dsspr.CrtTimestamp,
										dsspr.CrtBy,
										dsspr.UpdBy,
										dsspr.UptDT,
										dsspr.RecordState
									FROM @vDataSet_SetPokerReserve AS dsspr
									FOR XML RAW('Record'), ROOT('DataSet')	
								);			
					
				
								EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
														 @pMainCompNo = @pMainCompNo,             -- int
														 @pTestMode = 0,               -- int
														 @pNonceToken = '',            -- varchar(64)
														 @pErrCode = @pErrCode OUTPUT, -- int
														 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
											


					END
            		




					SET @sNewActiveAgent = 'Y';
					
				END	
				ELSE IF @sPokerAgentRollRowID > 0  AND @sPokerTranRID>0  BEGIN
				--加彩

					IF (SELECT COUNT(1) FROM dbo.PokerTranAgentRoll WHERE PokerAgentRollRID=@sPokerAgentRollRowID AND RecStatus='A') =0 BEGIN

						EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sPokerTranAgentRollRID OUTPUT;  

						INSERT INTO @vDataSet_SetPokerTranAgentRoll
						(
							RowID,
							PokerAgentRollRID,
							PokerTranRID,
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
						SELECT @sPokerTranAgentRollRID, 
							   @sPokerAgentRollRowID AS PokerAgentRollRID,
							   dspasr.PokerTranRID AS PokerTranRID,
							   dspasr.AgentCodeIn,
							   ISNULL(dspasr.SeatID,0) AS SeatID,
							   ISNULL(dspasr.SeatType,'') AS SeatType,
							   'A' AS RecStatus,
							   @sNow,
							   NULL,
							   dspasr.UpdBy,
							   @sNow,
							   'I'
							   FROM @vDataSet_PokerAddCapitalRequest dspasr 						   								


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


						SELECT @sUpdBy=dspacr.UpdBy FROM @vDataSet_PokerAddCapitalRequest dspacr WHERE dspacr.RowNum=@sLoopStart
				

						----Update PokerReserve
						BEGIN
							---加入枱 SET PokerReserve CONFIRM
							WITH 	ctePokerReserve AS(                         
							SELECT pr.RowID AS PokerReserveRID,
									   pr.GameType,
									   pr.PokerAgentRollRID,
									   pr.AgentCodeIn,
									   pr.CompNo,
									   pr.PokerTranRID,
									   pr.CageCodeIn,
									   pr.PokerDate,
									   pr.ReservedDT,
									   pr.ReservedCount,                   
									  'CONFIRM' AS RecStage,
									   pr.CrtTimestamp,
									   pr.CrtBy,
									   @sUpdBy AS UpdBy,
									   @sNow AS UptDT,                                     
									   'U' AS RecordState	 
								FROM dbo.PokerReserve pr
								WHERE pr.AgentCodeIn=@sAgentCodeIn AND pr.PokerTranRID=@sPokerTranRID AND( pr.RecStatus='A' OR (pr.RecStatus='T' AND pr.RecStage='ACTIVE'))
						   )
						   INSERT INTO @vDataSet_SetPokerReserve
							(			    
								PokerReserveRID,
								GameType,
								PokerAgentRollRID,
								AgentCodeIn,
								CompNo,
								CageCodeIn,
								PokerTranRID,
								PokerDate,
								ReservedDT,
								ReservedCount,
								RecStage,
								CrtTimestamp,
								CrtBy,
								UpdBy,
								UptDT,
								RecordState
							)			
							SELECT ctepr.PokerReserveRID,
								   ctepr.GameType,
								   ctepr.PokerAgentRollRID,
								   ctepr.AgentCodeIn,
								   ctepr.CompNo,                  
								   ctepr.CageCodeIn,
								   ctepr.PokerTranRID,
								   ctepr.PokerDate,
								   ctepr.ReservedDT,
								   ctepr.ReservedCount,                 
								   ctepr.RecStage,
								   ctepr.CrtTimestamp,
								   ctepr.CrtBy,
								   ctepr.UpdBy,
								   ctepr.UptDT,
								   ctepr.RecordState			
							FROM ctePokerReserve ctepr
					
		
			
							 SET @sPokerReserve =
									(SELECT dsspr.PokerReserveRID,
											dsspr.GameType,
											dsspr.PokerAgentRollRID,
											dsspr.AgentCodeIn,
											dsspr.CompNo,
											dsspr.CageCodeIn,
											dsspr.PokerTranRID,
											dsspr.PokerDate,
											dsspr.ReservedDT,
											dsspr.ReservedCount,
											dsspr.RecStage,
											dsspr.CrtTimestamp,
											dsspr.CrtBy,
											dsspr.UpdBy,
											dsspr.UptDT,
											dsspr.RecordState
										FROM @vDataSet_SetPokerReserve AS dsspr
										FOR XML RAW('Record'), ROOT('DataSet')	
									);			
					
				
									EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
															 @pMainCompNo = @pMainCompNo,             -- int
															 @pTestMode = 0,               -- int
															 @pNonceToken = '',            -- varchar(64)
															 @pErrCode = @pErrCode OUTPUT, -- int
															 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	

							DELETE FROM @vDataSet_SetPokerReserve		


							-----如(PokerReserve) pending(8) + 1在場 > (PokerTran)max人數,Pending 排尾果個(max datetime), 由pending 轉做waiting
							;WITH cteReservePlayer AS(
								SELECT  ROW_NUMBER() OVER(ORDER BY pr.ReservedDT asc ) AS RowNum, 
										pr.RowID  AS PokerReserveRID,
										pt.RowID AS PokerTranRID,
										pr.ReservedCount			
								FROM dbo.PokerTran pt		
								INNER JOIN dbo.PokerReserve pr ON pr.PokerTranRID=pt.RowID AND pr.RecStatus = 'A' AND pr.RecStage='PENDING'
								WHERE pt.RowID=@sPokerTranRID			
							),ctePokerTranAgentPlayer AS (
								SELECT ptar.PokerTranRID, COUNT(1) AS usercount FROM dbo.PokerTranAgentRoll ptar
								INNER JOIN dbo.PokerTran pt ON pt.RowID=ptar.PokerTranRID
								WHERE ptar.PokerTranRID=@sPokerTranRID AND ptar.RecStatus='A'
								GROUP BY ptar.PokerTranRID
							),cteUpdateReserveLst AS (
								SELECT cterp.RowNum,
									   (SELECT SUM(cterp2.ReservedCount) FROM cteReservePlayer cterp2 WHERE cterp2.RowNum<=cterp.RowNum)+ISNULL(cteptap.usercount,0)  AS ReservedCount,
										cterp.PokerReserveRID,
										pt.MaxPlayer
								FROM cteReservePlayer cterp
								INNER JOIN dbo.PokerTran pt ON pt.RowID=cterp.PokerTranRID			
								LEFT JOIN ctePokerTranAgentPlayer cteptap ON 1=1		
							),					
							ctePokerReserve AS(
						
            					SELECT pr.RowID,
									   pr.GameType,
									   pr.PokerAgentRollRID,
									   pr.AgentCodeIn,
									   pr.CompNo,
									   pr.PokerTranRID,
									   pr.CageCodeIn,
									   pr.PokerDate,
									   pr.ReservedDT,
									   pr.ReservedCount,                    
									   'WAITING' AS RecStage,
									   pr.CrtTimestamp,
									   pr.CrtBy,
									   @sUpdBy  AS UpdBy,
									   @sNow AS UptDT,                                     
									   'U' AS RecordState	
								FROM dbo.PokerReserve pr				
								INNER JOIN cteUpdateReserveLst cterp ON cterp.PokerReserveRID=pr.RowID AND cterp.ReservedCount>cterp.MaxPlayer		
							)
							INSERT INTO @vDataSet_SetPokerReserve
							(			    
								PokerReserveRID,
								GameType,
								PokerAgentRollRID,
								AgentCodeIn,
								CompNo,
								CageCodeIn,
								PokerTranRID,
								PokerDate,
								ReservedDT,
								ReservedCount,
								RecStage,
								CrtTimestamp,
								CrtBy,
								UpdBy,
								UptDT,
								RecordState
							)			
							SELECT ctepr.RowID AS PokerReserveRID,
								   ctepr.GameType,
								   ctepr.PokerAgentRollRID,
								   ctepr.AgentCodeIn,
								   ctepr.CompNo,                  
								   ctepr.CageCodeIn,
								   ctepr.PokerTranRID,
								   ctepr.PokerDate,
								   ctepr.ReservedDT,
								   ctepr.ReservedCount,                 
								   ctepr.RecStage,
								   ctepr.CrtTimestamp,
								   ctepr.CrtBy,
								   ctepr.UpdBy,
								   ctepr.UptDT,
								   ctepr.RecordState			
							FROM ctePokerReserve ctepr
						
						

					
			
							 SET @sPokerReserve =
									(SELECT dsspr.PokerReserveRID,
											dsspr.GameType,
											dsspr.PokerAgentRollRID,
											dsspr.AgentCodeIn,
											dsspr.CompNo,
											dsspr.CageCodeIn,
											dsspr.PokerTranRID,
											dsspr.PokerDate,
											dsspr.ReservedDT,
											dsspr.ReservedCount,
											dsspr.RecStage,
											dsspr.CrtTimestamp,
											dsspr.CrtBy,
											dsspr.UpdBy,
											dsspr.UptDT,
											dsspr.RecordState
										FROM @vDataSet_SetPokerReserve AS dsspr
										FOR XML RAW('Record'), ROOT('DataSet')	
									);			
					
				
									EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
															 @pMainCompNo = @pMainCompNo,             -- int
															 @pTestMode = 0,               -- int
															 @pNonceToken = '',            -- varchar(64)
															 @pErrCode = @pErrCode OUTPUT, -- int
															 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
										

						END
            		
							
					 UPDATE @vDataSet_PokerAddCapitalRequest SET PokerAgentRollRID=@sPokerAgentRollRowID WHERE RowNum=@sLoopStart

					END
					 
				
			--		IF  ISNULL(@sPokerTranAgentStage,'') <> 'ACTIVE' BEGIN			
             
						UPDATE par  SET 
							par.RecStatus = 'A',
							par.RecStage = 'ACTIVE',
							par.StartDT = par.StartDT,
							par.CompCommRate = CASE WHEN ISNULL(pa.ExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4)) END,
							par.AgentCommRate = CASE WHEN ISNULL(pa.ExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4)) END
						FROM dbo.PokerAgentRoll par
						LEFT JOIN dbo.PokerAgent AS pa ON pa.AgentCodeIn = par.AgentCodeIn
						LEFT JOIN dbo.SysTable                    AS compCR
							ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
						LEFT JOIN dbo.SysTable                    AS agentCR
							ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'	
						WHERE par.RowID = @sPokerAgentRollRowID
						
				--	END	                   

					SET @sNewActiveAgent = 'Y';
				END
			
		
			END




			INSERT INTO #tmpPokerTranCentre
			(
			    RowID,
			    PokerAgentRollRID,
			    AgentCodeIn,
			    CompNo,
			    CageCodeIn,
			    CageDate,
			    CageShift,
			    CrtBy,
			    CrtTimestamp,
			    PokerCentreRID,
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
				ReqNoCommAmt,
			    ChipAmt,
			    SourceType,
			    HasIVR,
			    UpdBy,
			    UpdDT,
			    RecordState
			)		
				SELECT 0,				
				dspta.PokerAgentRollRID AS PokerAgentRollRID,
				CASE WHEN dspta.CapitalType = 'FILL' THEN @sInsuranceAgentCodeIn ELSE dspta.AgentCodeIn END AgentCodeIn,
				par.CompNo,
				par.CageCodeIn,
				ISNULL(cs.wDate,@sNow) ,
				ISNULL(cs.wShift,1),
				dspta.UpdBy,
				@sNow,
				0,
				dspta.UUID,
				0,
				'',
				'A',
				dspta.CapitalType,
				'',
				CASE WHEN ISNULL(par.CurrCode,'')='' THEN 'HKD' ELSE par.CurrCode end AS CurrCode,  
				0,
				ISNULL(dspta.CapitalAmt,0) + ISNULL(dspta.CapitalMAmt,0) + ISNULL(dspta.CapitalCashAmt,0) + ISNULL(dspta.BuyPokerAmt,0),
				ISNULL(dspta.CapitalAmt,0),
				ISNULL(dspta.CapitalMAmt,0),
				ISNULL(dspta.CapitalCashAmt,0),
				ISNULL(dspta.BuyPokerAmt,0),
				(ISNULL(dspta.CapitalMAmt,0) * IIF(ISNULL(pa.ExcludePokerComm,'N') = 'Y' OR dspta.CapitalType = 'FILL', 1, 1 - @sIOUCommRate)) + ((ISNULL(dspta.CapitalAmt,0) + ISNULL(dspta.CapitalCashAmt,0)) * IIF(ISNULL(pa.ExcludePokerComm,'N') = 'Y' OR dspta.CapitalType = 'FILL', 1, 1 - @sCashCommRate)) + ISNULL(dspta.BuyPokerAmt, 0),
				'',
				CASE WHEN ISNULL(dspta.HasIVR,'N') = 'Y' THEN 'Y' ELSE 'N' END,
				dspta.UpdBy,
				@sNow,
				'I'
			FROM @vDataSet_PokerAddCapitalRequest dspta
			LEFT JOIN dbo.PokerAgent AS pa ON pa.AgentCodeIn = dspta.AgentCodeIn
			LEFT JOIN dbo.PokerAgentRoll par ON par.RowID=dspta.PokerAgentRollRID AND par.RecStatus='A' AND par.RecStage='ACTIVE'	
			LEFT JOIN RollsMary.dbo.eCompShift cs (NOLOCK) ON par.CompNo = cs.wCompNo 
					AND cs.wCageCodeIn = par.CageCodeIn AND cs.wComplete = 0
			WHERE RowNum = @sLoopStart AND (dspta.CapitalAmt <> 0 OR dspta.CapitalMAmt <> 0 OR dspta.CapitalCashAmt <> 0 OR ISNULL(dspta.BuyPokerAmt, 0) <> 0);

			--UPDATE @vDataSet_PokerAddCapitalRequest
   --             SET RowID = @sPokerTranCentreRowID
   --         WHERE RowNum = @sLoopStart;  

            SET @sLoopStart = @sLoopStart + 1;

        END;

		SET @sPokerTranCentreXML = (
			SELECT 
				 RowID,
				 PokerAgentRollRID,
				 AgentCodeIn,
				 CompNo,
				 CageCodeIn,
				 CrtBy,
				 CrtTimestamp,
				 PokerCentreRID,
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
				 ReqNoCommAmt,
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

        -- Return RowID affected
        SELECT
              	RowID = RowID
        FROM
              	@vDataSet_PokerAddCapitalRequest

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



END;









































GO
