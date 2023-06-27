SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetWalletTran] (
	@pXML				XML,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
	@pReturnResultSet	CHAR(1) = 'N',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

/*
Remark: 2019-06-18 OP#22095 好E投錢包轉碼比例， 即是清空錢并且客人全部交易完成的時候需要重新計算轉碼比例，做法是加一pair wActionType IN ('RESET_CASH_IN','RESET_WALLET')數據來平 wActionType = 'CASH_IN' AND wType = 'CAPITAL'

DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetTelebetWalletTran  @pXML = '<DataSet>
		  <Record RowID="0" CompNo="97" CageCodeIn="9700000001" CageDate="2019-06-18"  CageShift="1" 
		  PitDate="2019-06-18" CrtTimestamp="2019-06-18 18:33:00" AgentCodeIn="1000031314" 
		  TranType="CS" ActionType="CASH_IN" StoreType="CAPITAL" CapitalType="CHIPB" CurrCode="CNY" Ratio="50.0000" 
		  Amount="10000.0000" AmountC="10000.0000" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" 
		  SysStatus="C" Remark="Test By Mark" UUID="12345678911test_TTTT" UUIDChipB="12345678911test_TTT" UUIDMarker="" 
		  UpdBy="1000000000" AuthBy="1000000000" RecordState="I"/>
		</DataSet>',
                              @pMainCompNo = 97,             -- int
                              @pTestMode = 0,               -- int
                              @pNonceToken = '',            -- varchar(64)
                              @pReturnResultSet = 'Y',       -- char(1)
                              @pErrCode = @pErrCode OUTPUT, -- int
                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
select @pErrCode, @pErrMsg
*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE
        @sThisTableName			VARCHAR(50) = 'TelebetWalletTran', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@pOrgXML		    XML,
		@pNewXML            XML

		,@tempAgentCodeIn	VARCHAR(14)
		,@tempCurrCode		VARCHAR(3)
		,@tempRatio			NUMERIC(18,4)
		,@tempRowID			BIGINT;

	DECLARE @vDataSet_SetTelebetWalletTranOrg TABLE(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CageDate DATE,
		CageShift CHAR(1),
		PitDate DATE, --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場） 
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2), 
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		CapitalType VARCHAR(10),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18,4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		SysStatus VARCHAR(1),
		Remark NVARCHAR(1500),
		UUID VARCHAR(30),
		UUIDChipB VARCHAR(30),
		UUIDMarker VARCHAR(30),
		UpdBy BIGINT,
		AuthBy BIGINT,
		UpdDT DATETIME2(7)
	)

	DECLARE @vDataSet_SetTelebetWalletTran TABLE(
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CageDate DATE,
		CageShift CHAR(1),
		PitDate DATE, --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2), 
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		CapitalType VARCHAR(10),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18,4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		SysStatus VARCHAR(1),
		Remark NVARCHAR(1500),
		UUID VARCHAR(30),
		UUIDChipB VARCHAR(30),
		UUIDMarker VARCHAR(30),
		UpdBy BIGINT,
		AuthBy BIGINT,
		UpdDT DATETIME2(7), 
		RecordState VARCHAR(1)
    );

	DECLARE @vDataSet_ResetTemp TABLE(
		wRowNum	INT IDENTITY(1,1),
		AgentCodeIn VARCHAR(14), 
		CurrCode VARCHAR(3), 
		Ratio NUMERIC(18,4)
	);

	DECLARE @vDataSet_SetTelebetWalletTranReset TABLE(
		wRowNum	INT IDENTITY(1,1),
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CageDate DATE,
		CageShift CHAR(1),
		PitDate DATE,
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2),
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		CapitalType VARCHAR(10),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18, 4),
		Amount NUMERIC(18, 4),
		AmountC NUMERIC(18, 4),
		AmountS NUMERIC(18, 4),
		AmountI NUMERIC(18, 4),
		AmountCI NUMERIC(18, 4),
		AmountMI NUMERIC(18, 4),
		SysStatus VARCHAR(1),
		Remark NVARCHAR(1500),
		UUID VARCHAR(30),
		UUIDChipB VARCHAR(30),
		UUIDMarker VARCHAR(30),
		UpdBy BIGINT,
		AuthBy BIGINT,
		UpdDT DATETIME2(7),
		GrpTotAmount NUMERIC(18, 4),
		RecordState VARCHAR(1)
	)
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetTelebetWalletTran
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    CageDate,
	    CageShift,
		PitDate,
	    CrtTimestamp,
	    AgentCodeIn,
		TranType,
	    ActionType,
	    StoreType,
	    CapitalType,
	    CurrCode,
	    Ratio,
	    Amount,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI,
	    SysStatus,
	    Remark,
	    UUID,
	    UUIDChipB,
	    UUIDMarker,
	    UpdBy,
	    AuthBy,
		RecordState
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CompNo = T.tmp.value('@CompNo', 'INT'),
		CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		CageDate = T.tmp.value('@CageDate', 'DATE'),
		CageShift = T.tmp.value('@CageShift', 'CHAR(1)'),
		PitDate = T.tmp.value('@PitDate', 'DATE'),
		CrtTimestamp = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		TranType = T.tmp.value('@TranType', 'VARCHAR(2)'),
		ActionType = T.tmp.value('@ActionType', 'VARCHAR(20)'),
		StoreType = T.tmp.value('@StoreType', 'VARCHAR(20)'),
		CapitalType = T.tmp.value('@CapitalType', 'VARCHAR(10)'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		AmountC = T.tmp.value('@AmountC', 'NUMERIC(18,4)'),
		AmountS = T.tmp.value('@AmountS', 'NUMERIC(18,4)'),
		AmountI = T.tmp.value('@AmountI', 'NUMERIC(18,4)'),
		AmountCI = T.tmp.value('@AmountCI', 'NUMERIC(18,4)'),
		AmountMI = T.tmp.value('@AmountMI', 'NUMERIC(18,4)'),
		SysStatus = T.tmp.value('@SysStatus', 'VARCHAR(1)'),
		Remark = T.tmp.value('@Remark', 'NVARCHAR(1500)'),
		UUID = T.tmp.value('@UUID', 'VARCHAR(30)'),
		UUIDChipB = T.tmp.value('@UUIDChipB', 'VARCHAR(30)'),
		UUIDMarker = T.tmp.value('@UUIDMarker', 'VARCHAR(30)'),
		UpdBy = T.tmp.value('@UpdBy', 'BIGINT'),
		AuthBy = T.tmp.value('@AuthBy', 'BIGINT'),
		RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
    
	--SELECT '#1', * FROM @vDataSet_SetTelebetWalletTran

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF EXISTS ( SELECT  1
                    FROM @vDataSet_SetTelebetWalletTran
					WHERE Amount != (AmountC+AmountCI+AmountI+AmountMI+AmountS)
						AND SysStatus = 'C'
				)
		BEGIN
			SET @pErrCode = 999
			SET @pErrMsg = 'WALLET_RATIO_NOT_MATCH'
			RAISERROR(@pErrMsg, 16, 1);
		END

		INSERT INTO @vDataSet_SetTelebetWalletTranOrg
		(
		    RowID,
		    CompNo,
		    CageCodeIn,
		    CageDate,
		    CageShift,
			PitDate,
		    CrtTimestamp,
		    AgentCodeIn,
			TranType,
		    ActionType,
		    StoreType,
		    CapitalType,
		    CurrCode,
		    Ratio,
		    Amount,
		    AmountC,
		    AmountS,
		    AmountI,
		    AmountCI,
		    AmountMI,
		    SysStatus,
		    Remark,
		    UUID,
		    UUIDChipB,
		    UUIDMarker,
		    UpdBy,
		    AuthBy,
		    UpdDT
		)
		SELECT orgt.RowID,
               orgt.CompNo,
               orgt.CageCodeIn,
               orgt.CageDate,
               orgt.CageShift,
			   orgt.PitDate,
               orgt.CrtTimestamp,
               orgt.AgentCodeIn,
			   orgt.TranType,
               orgt.ActionType,
               orgt.StoreType,
               orgt.CapitalType,
               orgt.CurrCode,
               orgt.Ratio,
               orgt.Amount,
               orgt.AmountC,
               orgt.AmountS,
               orgt.AmountI,
               orgt.AmountCI,
               orgt.AmountMI,
               orgt.SysStatus,
               orgt.Remark,
               orgt.UUID,
               orgt.UUIDChipB,
               orgt.UUIDMarker,
               orgt.UpdBy,
               orgt.AuthBy,
               @sUpdDt
		FROM @vDataSet_SetTelebetWalletTran newt
		INNER JOIN dbo.TelebetWalletTran orgt ON orgt.RowID = newt.RowID
		WHERE newt.RecordState IN ('U','D')

		IF EXISTS ( SELECT  1
                    FROM    @vDataSet_SetTelebetWalletTran
					WHERE   RecordState = 'I' )
        BEGIN
			-- Set RowID by Sequence
			UPDATE @vDataSet_SetTelebetWalletTran
			SET RowID = 0 WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetWalletTran

			WHILE @sRuningIndex <= @sRecCount BEGIN
					IF EXISTS ( SELECT 1 FROM @vDataSet_SetTelebetWalletTran
								WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
					BEGIN
						EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
						UPDATE @vDataSet_SetTelebetWalletTran
						SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					END
				SET @sRuningIndex = @sRuningIndex + 1;
			END	
			
			INSERT INTO dbo.TelebetWalletTran (
				RowID
				, CompNo
				, CageCodeIn
				, CageDate
				, CageShift
				, PitDate
				, CrtTimestamp
				, AgentCodeIn
				, TranType
				, ActionType
				, StoreType
				, CapitalType
				, CurrCode
				, Ratio
				, Amount
				, AmountC
				, AmountS
				, AmountI
				, AmountCI
				, AmountMI
				, SysStatus
				, Remark
				, UUID
				, UUIDChipB
				, UUIDMarker
				, UpdBy
				, AuthBy
				, UpdDT
				,GrpTotAmount
				)
			SELECT 
				RowID, CompNo, CageCodeIn, CageDate, CageShift, PitDate,
				CrtTimestamp, AgentCodeIn, TranType, ActionType, StoreType, CapitalType,
				CurrCode, Ratio, Amount,
				AmountC, AmountS, AmountI, AmountCI, AmountMI,
				SysStatus, Remark, UUID, UUIDChipB, UUIDMarker,
				UpdBy, AuthBy, @sUpdDt , 0 as GrpTotAmount
			FROM @vDataSet_SetTelebetWalletTran
			WHERE RecordState = 'I';
						
        END;
			
        IF EXISTS ( SELECT  1
                FROM    @vDataSet_SetTelebetWalletTran
				WHERE RecordState = 'U' )
        BEGIN
			UPDATE tawt_t
			SET 
				tawt_t.CompNo = tmp.CompNo,
				tawt_t.CageCodeIn = tmp.CageCodeIn,
				tawt_t.CageDate = tmp.CageDate,
				tawt_t.CageShift = tmp.CageShift,
				tawt_t.PitDate = tmp.PitDate,
				tawt_t.CrtTimestamp = tmp.CrtTimestamp,
				tawt_t.AgentCodeIn = tmp.AgentCodeIn,
				tawt_t.TranType = tmp.TranType,
				tawt_t.ActionType = tmp.ActionType,
				tawt_t.StoreType = tmp.StoreType,
				tawt_t.CapitalType = tmp.CapitalType,
				tawt_t.CurrCode = tmp.CurrCode,
				tawt_t.Ratio = tmp.Ratio,
				tawt_t.Amount = tmp.Amount,
				tawt_t.AmountC = tmp.AmountC,
				tawt_t.AmountS = tmp.AmountS,
				tawt_t.AmountI = tmp.AmountI,
				tawt_t.AmountCI = tmp.AmountCI,
				tawt_t.AmountMI = tmp.AmountMI,
				tawt_t.SysStatus = tmp.SysStatus,
				tawt_t.Remark = tmp.Remark,
				tawt_t.UUID = tmp.UUID,
				tawt_t.UUIDChipB = tmp.UUIDChipB,
				tawt_t.UUIDMarker = tmp.UUIDMarker,
				tawt_t.UpdBy = tmp.UpdBy,
				tawt_t.AuthBy = tmp.AuthBy,
				tawt_t.UpdDT = @sUpdDt
			FROM [dbo].[TelebetWalletTran] tawt_t
			INNER JOIN @vDataSet_SetTelebetWalletTran tmp
				ON tawt_t.RowID = tmp.RowID
			WHERE tmp.RecordState = 'U';

        END;

        IF EXISTS ( SELECT  1
                    FROM @vDataSet_SetTelebetWalletTran
					WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
				UPDATE  tawt_t
                SET     SysStatus = 'X' ,
                        UpdDt = @sUpdDt
                FROM    [dbo].[TelebetWalletTran] tawt_t
                        INNER JOIN @vDataSet_SetTelebetWalletTran tmp ON tawt_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END;

		--SELECT '#2', * FROM @vDataSet_SetTelebetWalletTran vdsstwt

		SELECT @pOrgXML = (SELECT orgt.RowID,
                                  orgt.CompNo,
                                  orgt.CageCodeIn,
                                  orgt.AgentCodeIn,
								  orgt.TranType,
                                  orgt.ActionType,
                                  orgt.StoreType,
                                  orgt.CurrCode,
                                  orgt.Ratio,
                                  orgt.Amount,
                                  orgt.AmountC,
                                  orgt.AmountS,
                                  orgt.AmountI,
                                  orgt.AmountCI,
                                  orgt.AmountMI,
                                  orgt.SysStatus
						FROM @vDataSet_SetTelebetWalletTran newt
						INNER JOIN @vDataSet_SetTelebetWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'U' AND (newt.SysStatus = 'C' OR orgt.SysStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.SysStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));
			
		SELECT @pNewXML = (SELECT newt.RowID,
                                  newt.CompNo,
                                  newt.CageCodeIn,
                                  newt.AgentCodeIn,
								  newt.TranType,
                                  newt.ActionType,
                                  newt.StoreType,
                                  newt.CurrCode,
                                  newt.Ratio,
                                  newt.Amount,
                                  newt.AmountC,
                                  newt.AmountS,
                                  newt.AmountI,
                                  newt.AmountCI,
                                  newt.AmountMI,
                                  newt.SysStatus,
                                  newt.RecordState
						FROM @vDataSet_SetTelebetWalletTran newt
						LEFT JOIN @vDataSet_SetTelebetWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'I' AND newt.SysStatus = 'C') OR
							  (newt.RecordState = 'U' AND (newt.SysStatus = 'C' OR orgt.SysStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.SysStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));       

		EXEC spa.SetTelebetWalletBal @pOrgXML = @pOrgXML,
		    @pNewXML = @pNewXML,
		    @pMainCompNo = @pMainCompNo,
		    @pTestMode = @pTestMode,
		    @pNonceToken = @pNonceToken,
		    @pErrCode = @pErrCode OUTPUT,
		    @pErrMsg = @pErrMsg OUTPUT

		IF @pErrCode <> 0 
		BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END

		/*
		--OP#22095 好E投錢包轉碼比例， 即是清空錢并且客人全部交易完成的時候需要重新計算轉碼比例，做法是加一pair wActionType IN ('RESET_CASH_IN','RESET_WALLET')數據來平 wActionType = 'CASH_IN' AND wType = 'CAPITAL'
		IF ISNULL(@pErrCode,0) = 0 
		BEGIN
			;WITH cteTelebetWalletTran AS(
				SELECT newt.AgentCodeIn, newt.CurrCode, newt.Ratio
				FROM @vDataSet_SetTelebetWalletTran newt
				LEFT JOIN @vDataSet_SetTelebetWalletTranOrg orgt ON orgt.RowID = newt.RowID
				WHERE (newt.RecordState = 'I' AND newt.SysStatus = 'C') OR --因為暫時不會有一次提取多條記錄，所以暫時用這種寫法
					(newt.RecordState = 'U' AND (newt.SysStatus = 'C' OR orgt.SysStatus = 'C') AND orgt.RowID IS NOT NULL) OR
					(newt.RecordState = 'D' AND orgt.SysStatus = 'C' AND orgt.RowID IS NOT NULL) AND
					newt.ActionType = 'CASH_OUT'--目前暫時只是提點的時候才會導致錢包清空
			),cteTelebetWalletBal AS(--穫取錢包清空的記錄
				SELECT ctwt.AgentCodeIn, ctwt.CurrCode, ctwt.Ratio
				FROM cteTelebetWalletTran ctwt
				INNER JOIN dbo.TelebetWalletBal twb ON twb.AgentCodeIn = ctwt.AgentCodeIn AND twb.CurrCode = ctwt.CurrCode AND twb.Ratio = ctwt.Ratio
				GROUP BY ctwt.AgentCodeIn, ctwt.CurrCode, ctwt.Ratio
				HAVING SUM(twb.Amount) = 0 
			),cteTelebetOnPlace AS ( --還存在在場客人，不清空比例
				SELECT tt.AgentCodeIn, tt.Ratio, tt.CurrCode, COUNT(1) AS wOnPlaceCnt
				FROM dbo.TelebetTran tt
				INNER JOIN cteTelebetWalletBal ctwb ON ctwb.AgentCodeIn = tt.AgentCodeIn AND ctwb.CurrCode = tt.CurrCode AND ctwb.Ratio = tt.Ratio
				WHERE tt.SysStage <> '309'
				GROUP BY tt.AgentCodeIn, tt.Ratio, tt.CurrCode 
			),cteTelebetWalletEmpty AS( --錢包清空,並且客人全部交易完成
				SELECT ctwb.AgentCodeIn, ctwb.CurrCode, ctwb.Ratio
				FROM cteTelebetWalletBal ctwb
				LEFT JOIN cteTelebetOnPlace ctop ON ctop.AgentCodeIn = ctwb.AgentCodeIn AND ctop.CurrCode = ctwb.CurrCode AND ctop.Ratio = ctwb.Ratio
				WHERE ISNULL(ctop.wOnPlaceCnt,0) = 0
			)
			INSERT INTO @vDataSet_ResetTemp --已經清空的錢包
			(
			    AgentCodeIn,
			    CurrCode,
			    Ratio
			)
			SELECT ctwe.AgentCodeIn, ctwe.CurrCode, ctwe.Ratio
			FROM cteTelebetWalletEmpty ctwe


			DECLARE @sAgentCodeInTemp VARCHAR(14), 
					@sCurrCodeTemp VARCHAR(3), 
					@sRatioTemp NUMERIC(18,4)

			--pair去平數據
			DECLARE @sCapitalTypeTable TABLE(
				TranType VARCHAR(2),
				ActionType VARCHAR(20),
				StoreType VARCHAR(20)
			)

			INSERT INTO @sCapitalTypeTable(TranType,ActionType,StoreType)
			VALUES('CR', 'RESET_CASH_IN', 'CAPITAL'),
				  ('CS', 'RESET_WALLET','CAPITAL')

			SET @sRuningIndex = 1
			SET @sRecCount = 0
			SELECT @sRecCount = COUNT(*) FROM @vDataSet_ResetTemp

			WHILE @sRuningIndex <= @sRecCount BEGIN
				SELECT @sAgentCodeInTemp = dsrt.AgentCodeIn,
					   @sCurrCodeTemp = dsrt.CurrCode,
					   @sRatioTemp = dsrt.Ratio
				FROM @vDataSet_ResetTemp dsrt
				WHERE dsrt.wRowNum = @sRuningIndex
				
				;WITH cteCashInBal AS(
					SELECT twb.AgentCodeIn, twb.CurrCode, twb.Ratio,
						   SUM(twb.Amount) AS Amount, SUM(twb.AmountC) AS AmountC,
						   SUM(twb.AmountS) AS AmountS, SUM(twb.AmountI) AS AmountI,
						   SUM(twb.AmountCI) AS AmountCI, SUM(twb.AmountMI) AS AmountMI
					FROM dbo.TelebetWalletBal twb
					WHERE twb.AgentCodeIn = @sAgentCodeInTemp AND
					  twb.CurrCode = @sCurrCodeTemp AND
					  twb.Ratio = @sRatioTemp AND
					  twb.ActionType IN ('CASH_IN','RESET_CASH_IN') AND
					  twb.StoreType = 'CAPITAL'
					GROUP BY twb.AgentCodeIn, twb.CurrCode, twb.Ratio
				),cteAgentWalletTranReset AS(
					SELECT TOP 1 --只取一條是為了不重複
						newt.CompNo,
						newt.CageCodeIn,
						newt.CageDate,
						newt.CageShift,
						newt.PitDate,
						newt.CrtTimestamp,
						newt.AgentCodeIn,
						newt.CurrCode,
						newt.Ratio,
						ISNULL(ccib.Amount,0) AS Amount,
						ISNULL(ccib.AmountC,0) AS AmountC,
						ISNULL(ccib.AmountS,0) AS AmountS,
						ISNULL(ccib.AmountI,0) AS AmountI,
						ISNULL(ccib.AmountCI,0) AS AmountCI,
						ISNULL(ccib.AmountMI,0) AS AmountMI,
						newt.UpdBy,
						newt.UpdDt,
						newt.AuthBy
					FROM @vDataSet_SetTelebetWalletTran newt
					LEFT JOIN cteCashInBal ccib ON ccib.AgentCodeIn = newt.AgentCodeIn AND ccib.CurrCode = newt.CurrCode AND ccib.Ratio = newt.Ratio
					WHERE newt.AgentCodeIn = @sAgentCodeInTemp AND
						  newt.CurrCode = @sCurrCodeTemp AND
						  newt.Ratio = @sRatioTemp AND
						  newt.ActionType = 'CASH_OUT'
				)	
				INSERT INTO @vDataSet_SetTelebetWalletTranReset
				(
				    RowID,
				    CompNo,
				    CageCodeIn,
				    CageDate,
				    CageShift,
				    PitDate,
				    CrtTimestamp,
				    AgentCodeIn,
				    TranType,
				    ActionType,
				    StoreType,
				    CapitalType,
				    CurrCode,
				    Ratio,
				    Amount,
				    AmountC,
				    AmountS,
				    AmountI,
				    AmountCI,
				    AmountMI,
				    SysStatus,
				    Remark,
				    UUID,
				    UUIDChipB,
				    UUIDMarker,
				    UpdBy,
				    AuthBy,
				    UpdDT,
				    GrpTotAmount,
				    RecordState
				)
				SELECT 0 AS RowID,
					awtr.CompNo,
					awtr.CageCodeIn,
					awtr.CageDate,
					awtr.CageShift,
					awtr.PitDate,
					awtr.CrtTimestamp,
					awtr.AgentCodeIn,
					ctt.TranType,
					ctt.ActionType,
					ctt.StoreType,
					'' AS CapitalType,
					awtr.CurrCode,
					awtr.Ratio,
					awtr.Amount,
					awtr.AmountC,
					awtr.AmountS,
					awtr.AmountI,
					awtr.AmountCI,
					awtr.AmountMI,
					'C' AS SysStatus,
					'' AS Remark,
					'' AS UUID,
					'' AS UUIDChipB,
					'' AS UUIDMarker,
					awtr.UpdBy,
					awtr.AuthBy,
					awtr.UpdDt,
					0 AS GrpTotAmount,
					'I' AS RecordState
				FROM cteAgentWalletTranReset awtr
				INNER JOIN @sCapitalTypeTable ctt ON 1 = 1


				SET @sRuningIndex = @sRuningIndex + 1;
			END	

			IF EXISTS(SELECT 1 FROM @vDataSet_SetTelebetWalletTranReset ds)
			BEGIN
				SET @sRuningIndex = 1
				SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetWalletTranReset

				WHILE @sRuningIndex <= @sRecCount 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE @vDataSet_SetTelebetWalletTranReset
					SET RowID = @sRowID WHERE wRowNum = @sRuningIndex

					SET @sRuningIndex = @sRuningIndex + 1;
				END	

				INSERT INTO dbo.TelebetWalletTran
				(
				    RowID,
				    CompNo,
				    CageCodeIn,
				    CageDate,
				    CageShift,
				    PitDate,
				    CrtTimestamp,
				    AgentCodeIn,
				    TranType,
				    ActionType,
				    StoreType,
				    CapitalType,
				    CurrCode,
				    Ratio,
				    Amount,
				    AmountC,
				    AmountS,
				    AmountI,
				    AmountCI,
				    AmountMI,
				    SysStatus,
				    Remark,
				    UUID,
				    UUIDChipB,
				    UUIDMarker,
				    UpdBy,
				    AuthBy,
				    UpdDT,
				    GrpTotAmount
				)
				SELECT RowID,
				    CompNo,
				    CageCodeIn,
				    CageDate,
				    CageShift,
				    PitDate,
				    CrtTimestamp,
				    AgentCodeIn,
				    TranType,
				    ActionType,
				    StoreType,
				    CapitalType,
				    CurrCode,
				    Ratio,
				    Amount,
				    AmountC,
				    AmountS,
				    AmountI,
				    AmountCI,
				    AmountMI,
				    SysStatus,
				    Remark,
				    UUID,
				    UUIDChipB,
				    UUIDMarker,
				    UpdBy,
				    AuthBy,
				    ISNULL(UpdDt,@sUpdDt),
				    GrpTotAmount
				FROM @vDataSet_SetTelebetWalletTranReset
				WHERE   RecordState = 'I';

				--需要recal eTelebetAgentWalletBal
				SET @pOrgXML = NULL
				SELECT @pNewXML = (SELECT newt.RowID, newt.CompNo, newt.CageCodeIn, newt.AgentCodeIn, newt.TranType,
								newt.ActionType, newt.StoreType, newt.CurrCode, newt.Ratio, newt.Amount, newt.AmountC, 
								newt.AmountS, newt.AmountI, newt.AmountCI, newt.AmountMI, newt.SysStatus, newt.RecordState
					FROM @vDataSet_SetTelebetWalletTranReset newt
					WHERE RecordState = 'I'
					FOR XML RAW('Record'), ROOT('DataSet'));           

				EXEC spa.SetTelebetWalletBal @pOrgXML = @pOrgXML,
					@pNewXML = @pNewXML,
					@pMainCompNo = @pMainCompNo,
					@pTestMode = @pTestMode,
					@pNonceToken = @pNonceToken,
					@pErrCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT

				IF @pErrCode <> 0 
				BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
			END
		END
		*/

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetTelebetWalletTran
		END

		------------------------------------------------------------------------------------
		----Recal [SUNERP].dbo.TelebetWalletTran - GrpTotAmoun by RowID(OpenStatus)
		------------------------------------------------------------------------------------
		SET @sRuningIndex = 1 
		SELECT @sRecCount = COUNT(*) FROM @vDataSet_SetTelebetWalletTran

		WHILE @sRuningIndex <= @sRecCount 
		BEGIN
			SELECT 
   				@tempAgentCodeIn	= AgentCodeIn,
				@tempCurrCode		= CurrCode,
				@tempRatio			= Ratio,
				@tempRowID			= RowID
			FROM @vDataSet_SetTelebetWalletTran
			WHERE wRowNum = @sRuningIndex;

			EXEC [spa].[SetTelebetWalletTran_CalcRemainAmount_ByRowID] @tempAgentCodeIn
																		,@tempCurrCode
																		,@tempRatio
																		,@tempRowID
																		,@pErrCode = @pErrCode OUTPUT
																		,@pErrMsg = @pErrMsg OUTPUT;

			SET @sRuningIndex = @sRuningIndex + 1;
		END	

        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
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
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		   

END





GO
