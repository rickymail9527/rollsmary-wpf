SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessTelebetWalletTran]
(
	@pXML XML ,      
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64) ,
	@pReturnResultSet CHAR(1) = 'N',
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
/*
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetProcessTelebetWalletTran  @pXML = '<DataSet>
		  <Record RowID="0" CompNo="10" CageCodeIn="1000000001" CageDate="2018-01-01" CageShift="1" CrtTimestamp="2018-11-09 16:26:01"
		  AgentCodeIn="1000010180" ActionType="CASH_IN" StoreType="CAPITAL" CapitalType="CHIPB" CurrCode="CNY" Ratio="85.0000" 
		  Amount="100000" AmountC="100000" AmountS="0" AmountI="0" AmountCI="0" AmountMI="0" 
		  SysStatus="C" Remark="Test By Mark" UUID="12345678910_TTT" UUIDChipB="12345678910_TTT" UUIDMarker="" 
		  UpdBy="1000000000" AuthBy="1000000000" RecordState="I"/>
		</DataSet>',
                              @pMainCompNo = 10,             -- int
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
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	--for dbml	
	--DECLARE @sRtnTable AS TABLE(
	--	RowID BIGINT
	--)
	--SELECT * FROM @sRtnTable;
	--RETURN;
	 

	DECLARE 
		@sBeginTranCount	INT = 0,
		@sUUID VARCHAR(30) = RollsMary.dbo.fnGetGuid(@pMainCompNo,'TWI')--暫時先用TWI

	DECLARE @vDataSet_SetProcessTelebetWalletTran TABLE(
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
		RecordState VARCHAR(1),
		TelebetTranDtlRID BIGINT --這個只是聯盟E城好E投出碼確認用到
	);

	DECLARE @rtnRidTable AS TABLE(
		RowID  BIGINT
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO @vDataSet_SetProcessTelebetWalletTran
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
		UpdDT,
	    AuthBy,
		RecordState,
		TelebetTranDtlRID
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
		UpdDT = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
		AuthBy = T.tmp.value('@AuthBy', 'BIGINT'),
		RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)'),
		TelebetTranDtlRID = T.tmp.value('@TelebetTranDtlRID', 'BIGINT')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	BEGIN TRY	                
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		--------------------------------------------------------
		/* 
			Checking
			1. Check Has record to update.
			2. Check CompNo is not exist.
			3. Check CageCodeIn is not exist.
			4. Check AgentCodeIn is not exist.
			5. Check Currency code is not exist.
			6. Check Record is not exist.
			7. Check Record cannot be null
			8. Check Record can not be updated. (wUpdBy,wUpdDt,wRemark,wAuthBy can be updated)
			9. Check Ratio and Currcode is not mapping.
		*/
		--------------------------------------------------------
		-- 1. Check Has record to update.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran twt) = 0 
		BEGIN
			SET @pErrCode = 1001
			SET @pErrMsg = 'ERR_NOT_RECORD_TO_UPDATE'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 2. Check CompNo is not exist.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran twt
			INNER JOIN RollsMary.dbo.mCompany mc
				ON mc.wCompNo = twt.CompNo) = 0 
		BEGIN
			SET @pErrCode = 1002
			SET @pErrMsg = 'ERR_COMP_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 3. Check CageCodeIn is not exist.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran twt
			INNER JOIN RollsMary.dbo.mCage mc 
				ON mc.wCompNo = twt.CompNo AND mc.wCageCodeIn = twt.CageCodeIn) = 0
		BEGIN
			SET @pErrCode = 1003
			SET @pErrMsg = 'ERR_CAGE_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 4. Check AgentCodeIn is not exist.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran twt
			INNER JOIN RollsMary.dbo.mAgent ma 
				ON ma.wAgentCodeIn = twt.AgentCodeIn) = 0
		BEGIN
			SET @pErrCode = 1004
			SET @pErrMsg = 'ERR_AGENTCODEIN_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 5. Check Currency code is not exist.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran twt
			INNER JOIN RollsMary.dbo.mCurrency mc 
				ON mc.wCurrCode = twt.CurrCode) = 0
		BEGIN
			SET @pErrCode = 1005
			SET @pErrMsg = 'ERR_CURRCODE_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 6. Check Record is not exist.
		IF EXISTS (SELECT 1
			FROM @vDataSet_SetProcessTelebetWalletTran ptwt
			LEFT JOIN dbo.TelebetWalletTran  twt ON twt.RowID = ptwt.RowID
			WHERE ptwt.RecordState IN ('U','D') AND
					twt.RowID IS NULL)
		BEGIN
			SET @pErrCode = 1006
			SET @pErrMsg = 'ERR_RECORD_NOT_EXIST'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 7. Check Record cannot be null
		IF EXISTS (SELECT 1 
			FROM @vDataSet_SetProcessTelebetWalletTran ptwt
			WHERE ptwt.RecordState IN ('I','U') AND
					(ptwt.CompNo IS NULL OR
					ptwt.CageCodeIn IS NULL OR
					ptwt.CageDate IS NULL OR
					ptwt.CageShift IS NULL OR
					ptwt.CrtTimestamp IS NULL OR 
					ptwt.AgentCodeIn IS NULL OR 
					ptwt.TranType IS NULL OR 
					ptwt.ActionType IS NULL OR 
					ptwt.StoreType IS NULL OR 
					ptwt.CapitalType IS NULL OR
					ptwt.CurrCode IS NULL OR 
					ptwt.Ratio IS NULL OR
					ptwt.Amount IS NULL OR 
					ptwt.AmountC IS NULL OR 
					ptwt.AmountS IS NULL OR
					ptwt.AmountI IS NULL OR 
					ptwt.AmountCI IS NULL OR 
					ptwt.AmountMI IS NULL OR
					ptwt.SysStatus IS NULL OR
					ptwt.Remark IS NULL OR
					ptwt.UUID IS NULL OR 
					ptwt.UUIDChipB IS NULL OR 
					ptwt.UUIDMarker IS NULL OR
					ptwt.UpdBy IS NULL OR
					ptwt.AuthBy IS NULL OR 
					ptwt.UpdDT IS NULL					
					))
		BEGIN
			SET @pErrCode = 1007
			SET @pErrMsg = 'ERR_RECORD_CANNOT_BE_NULL'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 8. Check Record can not be updated. (UpdBy,UpdDT,Remark,AuthBy can be updated)
		IF EXISTS (SELECT 1 
			FROM @vDataSet_SetProcessTelebetWalletTran ptwt
			LEFT JOIN dbo.TelebetWalletTran  twt ON twt.RowID = ptwt.RowID
			WHERE ptwt.RecordState = 'U' AND
					twt.SysStatus = 'C' AND
					(ptwt.CompNo <> twt.CompNo OR
					ptwt.CageCodeIn <> twt.CageCodeIn OR
					ptwt.CageDate <> twt.CageDate OR
					ptwt.CageShift <> twt.CageShift OR
					ptwt.PitDate  <> twt.PitDate OR
					ptwt.CrtTimestamp <> twt.CrtTimestamp OR 
					ptwt.AgentCodeIn <> twt.AgentCodeIn OR 
					ptwt.TranType <> twt.TranType OR 
					ptwt.ActionType <> twt.ActionType OR 
					ptwt.StoreType <> twt.StoreType OR 
					ptwt.CapitalType <> twt.CapitalType OR
					ptwt.CurrCode <> twt.CurrCode OR 
					ptwt.Ratio <> twt.Ratio OR 
					ptwt.Amount <> twt.Amount OR 
					ptwt.AmountC <> twt.AmountC OR 
					ptwt.AmountS <> twt.AmountS OR
					ptwt.AmountI <> twt.AmountI OR 
					ptwt.AmountCI <> twt.AmountCI OR 
					ptwt.AmountMI <> twt.AmountMI OR
					ptwt.SysStatus <> twt.SysStatus OR
					ptwt.UUID <> twt.UUID OR 
					ptwt.UUIDChipB <> twt.UUIDChipB OR 
					ptwt.UUIDMarker <> twt.UUIDMarker
					))
		BEGIN
			SET @pErrCode = 1008
			SET @pErrMsg = 'ERR_RECORD_CANNOT_BE_UPDATED'
			RAISERROR(@pErrMsg,16,1)
		END

		-- 9. Check Ratio and Currcode is not mapping.
		IF (SELECT COUNT(1) 
			FROM @vDataSet_SetProcessTelebetWalletTran ptwt
			LEFT JOIN dbo.TelebetWalletTran otwt ON otwt.RowID = ptwt.RowID
			WHERE (ptwt.CurrCode = 'HKD' AND ptwt.TranType = 'CS' AND (CAST(ptwt.Ratio AS INT) NOT IN(0,50,80,83,86) OR (CAST(ISNULL(otwt.Ratio,0) AS INT) != 86 AND CAST(ptwt.Ratio AS INT) = 86)))
				OR (ptwt.CurrCode = 'HKD' AND ptwt.TranType = 'CR' AND CAST(ptwt.Ratio AS INT) NOT IN(0,50,80,83,86)) 
				OR (ptwt.CurrCode = 'CNY' AND ptwt.TranType = 'CS' AND (CAST(ptwt.Ratio AS INT) NOT IN(0,50,85,87,88) OR (CAST(ISNULL(otwt.Ratio,0) AS INT) != 88 AND CAST(ptwt.Ratio AS INT) = 88))) 
				OR (ptwt.CurrCode = 'CNY' AND ptwt.TranType = 'CR' AND CAST(ptwt.Ratio AS INT) NOT IN(0,50,85,87,88))
			) > 0
		BEGIN
			SET @pErrCode = 1009
			SET @pErrMsg = 'ERR_RATIO_CURRCODE_NOT_MAPPING'
			RAISERROR(@pErrMsg,16,1)
		END

		--Insert data的時候如果wGuid為空,要Gen一下新的
		IF EXISTS(SELECT 1 FROM @vDataSet_SetProcessTelebetWalletTran WHERE RecordState = 'I' AND ISNULL(UUID,'') = '')
		BEGIN
			UPDATE @vDataSet_SetProcessTelebetWalletTran
			SET UUID = @sUUID
			WHERE RecordState = 'I' AND 
				  ISNULL(UUID,'') = ''
		END

		--如果wIOUGuid不為空update eTelebetAgentWalletTran wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI,因為插入的時候不會有wIOUGuid的,所以不需要處理, 
		IF EXISTS(SELECT 1 FROM @vDataSet_SetProcessTelebetWalletTran WHERE RecordState = 'U' AND ISNULL(UUIDMarker,'') <> '')
		BEGIN
			;WITH cteAmount AS (
				SELECT 
					ptwt.RowID,
					MAX(ptwt.Amount) AS Amount,
					MAX(ptwt.Ratio) AS Ratio,
					SUM(CASE WHEN iou.wRollSource IN ('CAPITAL','CAPITAL_M','MTHINT_M','MASTER','CREDIT','HOLD_COMM') THEN iou.wAmount ELSE 0 END) AS AmountS, -- 'HOLD_STORE' 計入CASH
 					SUM(CASE WHEN iou.wRollSource IN ('IOU') THEN iou.wAmount ELSE 0 END) AS AmountI,
					SUM(CASE WHEN iou.wRollSource IN ('CIO') THEN iou.wAmount ELSE 0 END) AS AmountCI,
					SUM(CASE WHEN iou.wRollSource IN ('MTHINT') THEN iou.wAmount ELSE 0 END) AS AmountMI
				FROM @vDataSet_SetProcessTelebetWalletTran ptwt
				LEFT JOIN RollsMary.dbo.eIOUTran iou ON iou.wGuid = ptwt.UUIDMarker
				WHERE iou.wTranType IN ('SO', 'IO', 'CIO') AND
						ptwt.RecordState = 'U' AND
						ISNULL(ptwt.UUIDMarker,'') <> ''
				GROUP BY ptwt.RowID
			),cteAllAmount AS(
				SELECT ca.RowID, (ca.Amount - (ISNULL(ca.AmountS,0) + ISNULL(ca.AmountI,0) + ISNULL(ca.AmountCI,0) + ISNULL(ca.AmountMI,0))/(1 - ca.Ratio/100)) AS AmountC , 
						(ca.AmountS/(1 - ca.Ratio/100)) AS AmountS, (ca.AmountI/(1 - ca.Ratio/100)) AS AmountI, (ca.AmountCI/(1 - ca.Ratio/100)) AS AmountCI, (ca.AmountMI/(1 - ca.Ratio/100)) AS AmountMI
				FROM cteAmount ca
			)

			UPDATE twt
			SET twt.AmountC = ISNULL(aa.AmountC,0), twt.AmountS = ISNULL(aa.AmountS,0), 
				twt.AmountI = ISNULL(aa.AmountI,0), twt.AmountCI = ISNULL(aa.AmountCI,0), 
				twt.AmountMI = ISNULL(aa.AmountMI,0)
			FROM @vDataSet_SetProcessTelebetWalletTran twt
			INNER JOIN cteAllAmount aa ON aa.RowID = twt.RowID

		END

		--如果wChipGuid不為空update eTelebetAgentWalletTran wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI 20180404
		IF EXISTS(SELECT 1 FROM @vDataSet_SetProcessTelebetWalletTran WHERE RecordState = 'U' AND ISNULL(UUIDChipB,'') <> '' )

		BEGIN
			-- 參考[spa].[SetTelebetTranDtl] 

		   --因為卡錢,即存款 wAmount = wAmount_C 所以直接Update  2018-04-26
		 -- ;WITH cteTotalChip AS(
			--	SELECT SUM(ISNULL(c.wCashChip,0)) AS AmountC, tmp.RowID --因為卡錢,即存款 wAmount = wAmount_C 所以直接Update  2018-04-26
	  --			FROM @vDataSet_SetProcessTelebetWalletTran tmp
			--		INNER JOIN dbo.TelebetWalletTran twt ON tmp.RowID = twt.RowID
			--		INNER JOIN RollsMary.dbo.eChipTran AS c ON tmp.UUIDChipB = c.wGuid AND  c.wIsInternal = 'N'  AND c.wTranType = 'CS'
			--		WHERE tmp.CapitalType = 'CHIPB' AND ISNULL(tmp.UUIDChipB,'') <> '' 
			--		GROUP BY tmp.RowID
			--  )
			--UPDATE tmp 
			--SET AmountC = c.AmountC/ (1- tmp.Ratio/100)
			--FROM @vDataSet_SetProcessTelebetWalletTran tmp
			--INNER JOIN  cteTotalChip AS c ON tmp.RowID = c.RowID;
			
			--2019-04-11因為上面的計算方法跨區轉賬會有問題，所以直接wAmountC = wAmount 
			UPDATE tmp 
			SET AmountC = Amount
			FROM @vDataSet_SetProcessTelebetWalletTran tmp
			WHERE tmp.CapitalType = 'CHIPB' AND ISNULL(tmp.UUIDChipB,'') <> '' 
		END

		SELECT @pXML = (SELECT twt.RowID, twt.CompNo, twt.CageCodeIn, twt.CageDate, twt.CageShift,PitDate = (CASE WHEN twt.RecordState = 'I' THEN ps.PitDate ELSE twt.PitDate END), twt.CrtTimestamp,
								twt.AgentCodeIn, twt.TranType, twt.ActionType, twt.StoreType, twt.CapitalType, twt.CurrCode, twt.Ratio,
								twt.Amount, twt.AmountC, twt.AmountS, twt.AmountI, twt.AmountCI, twt.AmountMI, twt.SysStatus, twt.Remark,
								twt.UUID, twt.UUIDChipB, twt.UUIDMarker, twt.UpdBy, twt.AuthBy, twt.UpdDT, twt.RecordState
					FROM @vDataSet_SetProcessTelebetWalletTran twt 
						LEFT JOIN dbo.PitShift ps  --2019-02-01 SCM V3 (OP#23489, [SCM V3] 報表) -> 加多一個Column系TelebetWalletTran入面，想加一個叫場面日期PitDate（根據PitShift入場）
							ON ps.CompNo = twt.CompNo
									AND ps.CageCodeIn = twt.CageCodeIn
									AND ps.EndDT = '2099-12-31 00:00:00'
					FOR XML RAW('Record'), ROOT('DataSet'));

		--update TelebetWalletTran
		INSERT INTO @rtnRidTable(RowID)
		EXEC [spa].[SetTelebetWalletTran] @pXML = @pXML,
			@pMainCompNo = @pMainCompNo, 
			@pTestMode = @pTestMode,
			@pNonceToken = @pNonceToken,
			@pReturnResultSet = 'Y',
			@pErrCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT;

		IF(ISNULL(@pErrCode,0) <> 0 AND ISNULL(@pErrMsg,'') <> '')
		BEGIN
			RAISERROR(@pErrMsg,11,1)
		END

		--聯盟E城好E投出碼確認，新增了好E投錢包記錄之後要Insert data 到TelebetTranDtlFundInRef
		IF EXISTS(SELECT 1 
				  FROM @vDataSet_SetProcessTelebetWalletTran twt
				  WHERE twt.RecordState = 'I' AND
					    twt.TelebetTranDtlRID > 0)
		BEGIN
			SELECT @pXML = (SELECT 0 AS RowID, ttd.AdmissionID, twt.TelebetTranDtlRID, 'WALLET' AS ActionType, twt.UUID, 
								   twt.UpdBy, twt.UpdDT, twt.RecordState
							FROM @vDataSet_SetProcessTelebetWalletTran twt
							INNER JOIN dbo.TelebetTranDtl ttd ON ttd.RowID = twt.TelebetTranDtlRID
							WHERE twt.RecordState = 'I' AND
								  twt.TelebetTranDtlRID > 0 
							FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetTelebetTranDtlFundInRef @pXML = @pXML,                 -- xml
			                                    @pMainCompNo = @pMainCompNo,             -- int
			                                    @pTestMode = @pTestMode,               -- int
			                                    @pNonceToken =  @pNonceToken,            -- varchar(64)
			                                    @pReturnResultSet = 'N',       -- char(1)
			                                    @pErrCode = @pErrCode OUTPUT, -- int
			                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF(ISNULL(@pErrCode,0) <> 0 AND ISNULL(@pErrMsg,'') <> '')
			BEGIN
				RAISERROR(@pErrMsg,11,1)
			END
		END

		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@rtnRidTable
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
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW          			
                              
    END CATCH;
END


GO
