SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[test_SetTelebetWalletTran] (
	@pXML				XML,
    @pMainCompNo		INT,
	@pTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken		VARCHAR(64), 
	@pReturnResultSet	CHAR(1) = 'N',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

/*
DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
EXEC spa.SetTelebetWalletTran  @pXML = '<DataSet>
		  <Record RowID="0" CompNo="10" CageCodeIn="1000000001" CageDate="2018-01-01" CageShift="1" PitDate="2018-11-09" CrtTimestamp="2018-11-09 16:26:01"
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
	SELECT @pXML AS test_SetTelebetWalletTran;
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
		@pNewXML            XML;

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
				RowID, CompNo, CageCodeIn, CageDate, CageShift, PitDate,
				CrtTimestamp, AgentCodeIn, TranType, ActionType, StoreType, CapitalType,
				CurrCode, Ratio, Amount,
				AmountC, AmountS, AmountI, AmountCI, AmountMI,
				SysStatus, Remark, UUID, UUIDChipB, UUIDMarker,
				UpdBy, AuthBy, UpdDT
				)
			SELECT 
				RowID, CompNo, CageCodeIn, CageDate, CageShift, PitDate,
				CrtTimestamp, AgentCodeIn, TranType, ActionType, StoreType, CapitalType,
				CurrCode, Ratio, Amount,
				AmountC, AmountS, AmountI, AmountCI, AmountMI,
				SysStatus, Remark, UUID, UUIDChipB, UUIDMarker,
				UpdBy, AuthBy, @sUpdDt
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

		-- Return RowID affected
		IF (@pReturnResultSet = 'Y')
		BEGIN
			SELECT
        		RowID = RowID
			FROM
        		@vDataSet_SetTelebetWalletTran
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
