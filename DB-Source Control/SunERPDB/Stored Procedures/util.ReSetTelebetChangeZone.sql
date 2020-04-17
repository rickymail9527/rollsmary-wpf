SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[ReSetTelebetChangeZone] (
/*
	版面：這個sp是用於有些changeZone失敗的情況，重新補返TelebetChangeZone的記錄

	DECLARE @sErrCode INT,
			@sErrMsg NVARCHAR(200),
			@sXML XML

	SET @sXML = CONVERT(XML,N'<DataSet>
						<Record RowID="0" CrtTimestamp="2019-04-01 11:16:59.755000" AdmissionID="3152503" FromZoneCD="COD" ToZoneCD="SOL6" TableCheckOutAmt = "375500.0" SwitchZoneCount ="0" RecordState="I"/>
						<Record RowID="34000000011454" CrtTimestamp="2019-04-30 04:38:51.1339300" AdmissionID="3152503" FromZoneCD="SOL6" ToZoneCD="COD" TableCheckOutAmt = "0.0000" SwitchZoneCount ="1" RecordState="U"/>
						</DataSet>')

	EXEC [util].[ReSetTelebetChangeZone] @sXML = @sXML,      -- bigint
										@pTestMode = 0,               -- int
										@pErrCode = @sErrCode OUTPUT, -- int
										@pErrMsg = @sErrMsg OUTPUT    -- nvarchar(200)

	SELECT @sErrCode, @sErrMsg

*/
	@pXML			XML ,   
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	DECLARE @sThisTableName VARCHAR(50) = 'TelebetChangeZone' ,
    	@sBeginTranCount		INT = 0,
		@sRecCount				INT = 0,
	    @sCurrIndex				INT = 1,
		@sRowID					BIGINT = 0,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sMainCompNo			INT= 95

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	CREATE TABLE #sDataSet_ReSetTelebetChangeZone (
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT, 
		CrtTimestamp DATETIME2(7), 
		AdmissionID BIGINT, 
		FromZoneCD VARCHAR(10), 
		ToZoneCD VARCHAR(10), 
		TableCheckOutAmt NUMERIC(18, 4),
		SwitchZoneCount INT,
		RecordState			VARCHAR(1)
    );

	CREATE TABLE #sDataSet_ReSetTelebetChangeZone_ResetData (
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		AdmissionID BIGINT NOT NULL,
		FromZoneCD VARCHAR(10) NOT NULL,
		ToZoneCD VARCHAR(10) NOT NULL,
		SwitchZoneCount INT NOT NULL,
		FundInCAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		FundInMAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		FundOutAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		WinlossAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		BetAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		RollingAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		CapitalAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		CapitalCAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		CapitalMAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		CapitalWCAmt NUMERIC(18, 4) NOT NULL DEFAULT 0,
		Tips NUMERIC(18, 4) NOT NULL DEFAULT 0,
		CheckSwithZoneCount INT NOT NULL DEFAULT 0
	)

	INSERT INTO #sDataSet_ReSetTelebetChangeZone(RowID, CrtTimestamp, AdmissionID, FromZoneCD, ToZoneCD, TableCheckOutAmt, SwitchZoneCount, RecordState)
	SELECT RowID = T.tmp.value('@RowID','BIGINT'), 
		   CrtTimestamp	 = T.tmp.value('@CrtTimestamp','DATETIME2(7)'), 
		   AdmissionID = T.tmp.value('@AdmissionID','BIGINT'), 
		   FromZoneCD = T.tmp.value('@FromZoneCD','VARCHAR(10)'), 
		   ToZoneCD = T.tmp.value('@ToZoneCD','VARCHAR(10)'), 
		   TableCheckOutAmt = T.tmp.value('@TableCheckOutAmt','NUMERIC(18, 4)'), 
		   SwitchZoneCount = T.tmp.value('@SwitchZoneCount','INT'),
		   RecordState = T.tmp.value('@RecordState','VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_ReSetTelebetChangeZone ds
				  LEFT JOIN dbo.TelebetChangeZone tcz ON tcz.RowID = ds.RowID
				  WHERE ds.RecordState IN ('U','D') AND
						tcz.RowID IS NULL)
		BEGIN
			SELECT 'Error:Record Not Exist' AS Error,ds.* 
			FROM #sDataSet_ReSetTelebetChangeZone ds
			LEFT JOIN dbo.TelebetChangeZone tcz ON tcz.RowID = ds.RowID
			WHERE ds.RecordState IN ('U','D') AND
				tcz.RowID IS NULL

			SET @pErrCode = 1002;
			SET @pErrMsg = N'Error:Record Not Exist';
			RAISERROR (@pErrMsg, 16, 1);
		END

		IF EXISTS(SELECT  1
                  FROM #sDataSet_ReSetTelebetChangeZone
				  WHERE RecordState = 'I')
        BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet_ReSetTelebetChangeZone
			SET RowID = 0 
			WHERE RecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet_ReSetTelebetChangeZone

			WHILE @sCurrIndex <= @sRecCount 
			BEGIN
				IF EXISTS (SELECT 1 
						   FROM #sDataSet_ReSetTelebetChangeZone
						   WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
				BEGIN
					EXEC spa.GetRowId @sMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_ReSetTelebetChangeZone
					SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
				END

				SET @sCurrIndex = @sCurrIndex + 1;
			END	

			INSERT INTO dbo.TelebetChangeZone (RowID, CrtTimestamp, AdmissionID, FromZoneCD, ToZoneCD, TableCheckOutAmt, SwitchZoneCount)
			SELECT ds.RowID, ds.CrtTimestamp, ds.AdmissionID, ds.FromZoneCD, ds.ToZoneCD, ds.TableCheckOutAmt, ds.SwitchZoneCount
			FROM #sDataSet_ReSetTelebetChangeZone ds
			WHERE ds.RecordState = 'I';
		END

		IF EXISTS(SELECT  1
                  FROM #sDataSet_ReSetTelebetChangeZone
				  WHERE RecordState = 'U')
		BEGIN
			UPDATE tcz
			SET tcz.CrtTimestamp = ds.CrtTimestamp,
				tcz.AdmissionID = ds.AdmissionID,
				tcz.FromZoneCD = ds.FromZoneCD,
				tcz.ToZoneCD = ds.ToZoneCD,
				tcz.TableCheckOutAmt = ds.TableCheckOutAmt,
				tcz.SwitchZoneCount = ds.SwitchZoneCount
			FROM dbo.TelebetChangeZone tcz
			INNER JOIN #sDataSet_ReSetTelebetChangeZone ds ON ds.RowID = tcz.RowID
			WHERE ds.RecordState = 'U'
		END

		IF EXISTS(SELECT  1
                  FROM #sDataSet_ReSetTelebetChangeZone
				  WHERE RecordState = 'D')
		BEGIN
			DELETE tcz
			FROM dbo.TelebetChangeZone tcz
			INNER JOIN #sDataSet_ReSetTelebetChangeZone ds ON ds.RowID = tcz.RowID
			WHERE ds.RecordState = 'D'
		END


		--根據TelebetGameHis去重新計算TelebetChangeZone的金額
		;WITH cteReSetAdmissionID AS(
			SELECT ds.AdmissionID
			FROM #sDataSet_ReSetTelebetChangeZone ds
			GROUP BY ds.AdmissionID
		)
		INSERT INTO #sDataSet_ReSetTelebetChangeZone_ResetData(AdmissionID,FromZoneCD,ToZoneCD,SwitchZoneCount,CheckSwithZoneCount)
		SELECT tcz.AdmissionID, tcz.FromZoneCD, tcz.ToZoneCD, tcz.SwitchZoneCount, ROW_NUMBER() OVER (PARTITION BY tcz.AdmissionID ORDER BY tcz.SwitchZoneCount)
		FROM dbo.TelebetChangeZone tcz
		INNER JOIN cteReSetAdmissionID crsa ON crsa.AdmissionID = tcz.AdmissionID
		WHERE crsa.AdmissionID = tcz.AdmissionID

		IF EXISTS(SELECT 1 
				  FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
				  GROUP BY rd.AdmissionID,rd.SwitchZoneCount
				  HAVING COUNT(1) > 1)
		BEGIN
			SELECT 'Error:Duplicate SwitchZoneCount' AS Error,rd.AdmissionID,rd.SwitchZoneCount 
			FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
			GROUP BY rd.AdmissionID,rd.SwitchZoneCount
			HAVING COUNT(1) > 1

			SET @pErrCode = 1003;
			SET @pErrMsg = N'Error:Duplicate SwitchZoneCount';
			RAISERROR (@pErrMsg, 16, 1);
		END
		
		IF EXISTS(SELECT 1 
				  FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
				  WHERE rd.CheckSwithZoneCount <> rd.SwitchZoneCount + 1)
		BEGIN
			SELECT 'Error:TelebetChangeZone SwithZoneCount Error' AS Error,rd.*
			FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
			WHERE rd.CheckSwithZoneCount <> rd.SwitchZoneCount + 1

			SET @pErrCode = 1004;
			SET @pErrMsg = N'Error:TelebetChangeZone SwithZoneCount Error';
			RAISERROR (@pErrMsg, 16, 1);
		END

		;WITH cteTelebetGameHistSum AS (
			SELECT tgh.AdmissionID, 
				tgh.SwitchZoneCount,
				FundInCAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.AmountC ELSE 0 END),
				FundInMAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'TFI') THEN ttd.Amount - ttd.AmountC ELSE 0 END),
				FundOutAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('MFO', 'TFO') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END),
				WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
				BetAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.BetAmt ELSE 0 END),
				RollingAmt = SUM(CASE WHEN tgh.TranTypeCd = 'BH' AND tgh.BetResult = 'L' THEN -1 * tgh.NNChipAmt ELSE 0 END),
				Tips = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('PT') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END)
			FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
			INNER JOIN dbo.TelebetGameHist tgh ON tgh.AdmissionID = rd.AdmissionID AND tgh.SwitchZoneCount = rd.SwitchZoneCount
			LEFT JOIN dbo.TelebetTranDtl ttd ON tgh.FundInRID = ttd.RowID
			WHERE tgh.RecStatus = 'A' AND
				  tgh.TranTypeCd IN ('MFI','MFO', 'TFI', 'TFO', 'BH', 'PT')
			GROUP BY tgh.AdmissionID, tgh.SwitchZoneCount
		)
		UPDATE rd
		SET rd.FundInCAmt = ISNULL(ctghs.FundInCAmt,0),
			rd.FundInMAmt = ISNULL(ctghs.FundInMAmt,0),
			rd.FundOutAmt = ISNULL(ctghs.FundOutAmt,0),
			rd.WinLossAmt = ISNULL(ctghs.WinLossAmt,0),
			rd.BetAmt = ISNULL(ctghs.BetAmt,0),
			rd.RollingAmt = ISNULL(ctghs.RollingAmt,0),
			rd.Tips = ISNULL(ctghs.Tips,0)
		FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
		INNER JOIN cteTelebetGameHistSum ctghs ON ctghs.AdmissionID = rd.AdmissionID AND ctghs.SwitchZoneCount = rd.SwitchZoneCount

		;WITH cteCapitalAmt AS(
			SELECT rd.AdmissionID,
			   rd.SwitchZoneCount,
			   SUM(rdorg.FundInCAmt + rdorg.FundInMAmt) AS CapitalAmt,
			   SUM(rdorg.FundInCAmt) AS CapitalCAmt,
			   SUM(rdorg.FundInMAmt) AS CapitalMAmt,
			   SUM(rdorg.WinlossAmt - rdorg.FundOutAmt) AS CapitalWCAmt
			FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
			INNER JOIN #sDataSet_ReSetTelebetChangeZone_ResetData rdorg ON rdorg.AdmissionID = rd.AdmissionID AND rdorg.SwitchZoneCount <= rd.SwitchZoneCount
			GROUP BY rd.AdmissionID,rd.SwitchZoneCount
		)
		UPDATE rd
		SET rd.CapitalAmt = cca.CapitalAmt,
			rd.CapitalCAmt = cca.CapitalCAmt,
			rd.CapitalMAmt = cca.CapitalMAmt,
			rd.CapitalWCAmt = cca.CapitalWCAmt
		FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd
		INNER JOIN cteCapitalAmt cca ON cca.AdmissionID = rd.AdmissionID AND cca.SwitchZoneCount = rd.SwitchZoneCount

		-------------------------------------------------------
		-- 如果 WinC 去到負數, 要調整致扣除本金(優先先扣上一場的WC,如果還不夠扣,需要根據C和M的比例去扣)
		-------------------------------------------------------
		UPDATE rd
		SET rd.CapitalAmt = rd.CapitalAmt + rd.CapitalWCAmt,
			rd.CapitalCAmt = rd.CapitalCAmt + (rd.CapitalWCAmt - ROUND((rd.CapitalMAmt / rd.CapitalAmt) * rd.CapitalWCAmt, 0)), --為了總數是正確的，這樣就不會有誤差
			rd.CapitalMAmt = rd.CapitalMAmt + ROUND((rd.CapitalMAmt / rd.CapitalAmt) * rd.CapitalWCAmt, 0),
			rd.CapitalWCAmt = 0
		FROM #sDataSet_ReSetTelebetChangeZone_ResetData rd 
		WHERE rd.CapitalWCAmt < 0;

		UPDATE tcz
		SET tcz.FundInCAmt = rd.FundInCAmt,
			tcz.FundInMAmt = rd.FundInMAmt,
			tcz.FundOutAmt = rd.FundOutAmt,
			tcz.WinLossAmt = rd.WinLossAmt,
			tcz.BetAmt = rd.BetAmt,
			tcz.RollingAmt = rd.RollingAmt,
			tcz.CapitalAmt = rd.CapitalAmt,
			tcz.CapitalCAmt = rd.CapitalCAmt,
			tcz.CapitalMAmt = rd.CapitalMAmt,
			tcz.CapitalWCAmt = rd.CapitalWCAmt,
			tcz.Tips = rd.Tips
		FROM dbo.TelebetChangeZone tcz
		INNER JOIN #sDataSet_ReSetTelebetChangeZone_ResetData rd ON rd.AdmissionID = tcz.AdmissionID AND rd.SwitchZoneCount = tcz.SwitchZoneCount

		SELECT 'TelebetChangeZone' AS ResetTableName,tcz.*
		FROM dbo.TelebetChangeZone tcz
		INNER JOIN #sDataSet_ReSetTelebetChangeZone_ResetData rd ON rd.AdmissionID = tcz.AdmissionID AND rd.SwitchZoneCount = tcz.SwitchZoneCount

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
  		EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sDataSet_ReSetTelebetChangeZone') IS NOT NULL
            DROP TABLE #sDataSet_ReSetTelebetChangeZone;
	IF OBJECT_ID('tempdb..#sDataSet_ReSetTelebetChangeZone_ResetData') IS NOT NULL
            DROP TABLE #sDataSet_ReSetTelebetChangeZone_ResetData;
END


GO
