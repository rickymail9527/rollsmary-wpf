SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spa].[SetTelebetGameHist]
    (
	  /*
		2019-07-19 17:01 新SCM系統用33為default CompNo，因為沒CompNo:34
	  */
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64),
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		/*
		DECLARE @sResultSet TABLE (
			RowID  BIGINT
		)     
		SELECT * FROM @sResultSet; RETURN;
		*/
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'TelebetGameHist' ,
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();

        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

	CREATE TABLE #sDataSet_SetelebetGameHist (
		wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AdmissionID BIGINT,
		TranTypeCd VARCHAR(20),
		TranDateTime DATETIME2(7),
		PitDate DATE,
		PitYear VARCHAR(4),
		PitMonth VARCHAR(2),
		BetAmt NUMERIC,
		BetResult VARCHAR(5),
		WinlossAmt NUMERIC(18, 4),
		CashChipAmt NUMERIC(18, 4),
		NNChipAmt NUMERIC(18, 4),
		SwitchZoneCount INT,
		RecStatus VARCHAR(1),
		ImportRID BIGINT,
		FundInRID BIGINT,
		HasSeat CHAR(1),
		UpdBy BIGINT,
		UpdDT DATETIME2(7),
		ZoneCd VARCHAR(5),
		RecordState VARCHAR(1)
    );

	INSERT INTO #sDataSet_SetelebetGameHist
	(
		RowID,
		CompNo,
		CageCodeIn,
		AdmissionID,
		TranTypeCd,
		TranDateTime,
		BetAmt,
		BetResult,
		WinlossAmt,
		CashChipAmt,
		NNChipAmt,
		SwitchZoneCount,
		RecStatus,
		ImportRID,
		FundInRID,
		HasSeat,
		UpdBy,
		UpdDT,
		ZoneCd,
		RecordState
	)
	 SELECT
		RowID	 = T.tmp.value('@RowID', 'BIGINT'), CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), TranTypeCd	 = T.tmp.value('@TranTypeCd', 'VARCHAR(20)'), TranDateTime	 = T.tmp.value('@TranDateTime', 'DATETIME2(7)'), BetAmt	 = T.tmp.value('@BetAmt', 'NUMERIC(18, 4)'), BetResult	 = T.tmp.value('@BetResult', 'VARCHAR(5)'), WinlossAmt	 = T.tmp.value('@WinlossAmt', 'NUMERIC(18, 4)'), CashChipAmt	 = T.tmp.value('@CashChipAmt', 'NUMERIC(18, 4)'), NNChipAmt	 = T.tmp.value('@NNChipAmt', 'NUMERIC(18, 4)'), SwitchZoneCount = T.tmp.value('@SwitchZoneCount', 'INT'), RecStatus	 = T.tmp.value('@RecStatus', 'VARCHAR(1)'), ImportRID	 = T.tmp.value('@ImportRID', 'BIGINT'), FundInRID	 = T.tmp.value('@FundInRID', 'BIGINT'), HasSeat	 = T.tmp.value('@HasSeat', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'), 
		ZoneCd		= T.tmp.value('@ZoneCd', 'VARCHAR(5)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	ORDER BY T.tmp.value('@TranDateTime', 'DATETIME2(7)')

    BEGIN TRY
		-- 有情況係無 zone code 的, 就睇番佢上一次 fund in 的地方, 如果都仲係無, 就用固定 compNo 33
		UPDATE
			t
		SET
			t.ZoneCd = ISNULL(tcs.ZoneCD, 'SOL11')
		FROM
			#sDataSet_SetelebetGameHist t
		LEFT JOIN
			dbo.TelebetTranDtl ttd ON t.FundInRID = ttd.RowID
		LEFT JOIN
			dbo.TelebetCompSet tcs ON ttd.CompNo = tcs.CompNo
		WHERE
			t.ZoneCd = ''

		-- Import ID 係SCM系統的惟一碼, 如果已存在, 則用 Update
		UPDATE
			t
		SET
			t.RecordState = 'U',
			t.RowID = tgh.RowID
		FROM
			#sDataSet_SetelebetGameHist t
		INNER JOIN
			dbo.TelebetGameHist tgh ON t.ImportRID = tgh.ImportRID
		WHERE
			t.RecordState != 'D';

		-- 當斷線耐左, 會有重覆importID, 因為投左注又改左注
		--WITH cteDuplicated AS (
		--	SELECT
		--		t.ImportRID, MinRowNum = MIN(t.wRowNum)
		--	FROM
		--		#sDataSet_SetelebetGameHist t
		--	WHERE
		--		t.RecordState = 'I'
		--	GROUP BY
		--		t.ImportRID
		--	HAVING
		--		COUNT(1) > 1
		--)

		--UPDATE
		--	t
		--SET
		--	t.RecordState = 'U'
		--FROM
		--	#sDataSet_SetelebetGameHist t
		--INNER JOIN
		--	cteDuplicated c ON t.ImportRID = c.ImportRID AND t.wRowNum > c.MinRowNum
		--WHERE
		--	t.RecordState = 'I';

		-- UPDATE 場館, 日期資料
		UPDATE
			t
		SET
			t.CompNo = tcs.CompNo,
			t.CageCodeIn = tcs.CageCodeIn,
			t.PitDate = ps.PitDate, 
			t.PitYear = ps.PitYear,
			t.PitMonth = ps.PitMonth
		FROM 
			#sDataSet_SetelebetGameHist t
		INNER JOIN
			dbo.TelebetCompSet tcs ON t.ZoneCd = tcs.ZoneCD
		INNER JOIN
			dbo.PitShift ps ON tcs.CageCodeIn = ps.CageCodeIn AND t.TranDateTime BETWEEN ps.StartDT AND ps.EndDT;

		-- SELECT * FROM #sDataSet_SetelebetGameHist;

		-- Checking
		IF EXISTS(SELECT 1 FROM #sDataSet_SetelebetGameHist t WHERE t.CageCodeIn IS NULL) BEGIN
			SET @pErrCode = 1004;
			SET @pErrMsg = N'ERR_INVALID_ZONE_CODE';
			RAISERROR(@pErrMsg, 10, 1);
		END

		IF EXISTS(SELECT 1 FROM #sDataSet_SetelebetGameHist t WHERE t.PitDate IS NULL) BEGIN
			SET @pErrCode = 4007;
			SET @pErrMsg = N'ERR_PIT_DATE_NOT_FOUND';
			RAISERROR(@pErrMsg, 10, 1);
		END

        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetelebetGameHist
					WHERE   RecordState = 'I' )
            BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetelebetGameHist
				SET RowID = 0 WHERE RecordState = 'I';

				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetelebetGameHist

				WHILE @sCurrIndex <= @sRecCount BEGIN
						IF EXISTS ( SELECT 1 FROM #sDataSet_SetelebetGameHist
									WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
						BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetelebetGameHist
							SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
						END
					SET @sCurrIndex = @sCurrIndex + 1;
				END	

                INSERT INTO 
					[dbo].[TelebetGameHist] ( RowID, CompNo, CageCodeIn, AdmissionID, TranTypeCd, TranDateTime, PitDate, PitYear, PitMonth, BetAmt, BetResult, WinlossAmt, CashChipAmt, NNChipAmt, SwitchZoneCount, RecStatus, ImportRID, FundInRID, HasSeat, UpdBy, UpdDT)
                SELECT 
					DISTINCT
					t.RowID, t.CompNo, t.CageCodeIn, t.AdmissionID, t.TranTypeCd, t.TranDateTime, t.PitDate, t.PitYear, t.PitMonth, t.BetAmt, t.BetResult, t.WinlossAmt, t.CashChipAmt, t.NNChipAmt, SwitchZoneCount, 'A', t.ImportRID, t.FundInRID, t.HasSeat, t.UpdBy, @sNow 
				FROM 
					#sDataSet_SetelebetGameHist t
				WHERE 
					RecordState = 'I';


            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetGameHist
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						tgh_t 
					SET 
						CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, AdmissionID = tmp.AdmissionID, TranTypeCd = tmp.TranTypeCd, TranDateTime = tmp.TranDateTime, 
						PitDate = ps.PitDate, PitYear = ps.PitYear, PitMonth = ps.PitMonth,
						BetAmt = tmp.BetAmt, BetResult = tmp.BetResult, WinlossAmt = tmp.WinlossAmt, 
						CashChipAmt = tmp.CashChipAmt, NNChipAmt = tmp.NNChipAmt, 
						SwitchZoneCount = tmp.SwitchZoneCount, -- RecStatus = tmp.RecStatus, ImportRID = tmp.ImportRID, 
						FundInRID = tmp.FundInRID, HasSeat = tmp.HasSeat, UpdBy = tmp.UpdBy, UpdDT = @sNow
					FROM 
						[dbo].[TelebetGameHist] tgh_t 
					INNER JOIN 
						#sDataSet_SetelebetGameHist tmp ON tgh_t.RowID = tmp.RowID
					INNER JOIN
						dbo.TelebetCompSet tcs ON tmp.ZoneCd = tcs.ZoneCD
					INNER JOIN
						dbo.PitShift ps ON tcs.CageCodeIn = ps.CageCodeIn AND tmp.TranDateTime BETWEEN ps.StartDT AND ps.EndDT
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetelebetGameHist
						WHERE RecordState = 'D' )
                BEGIN
					DELETE 
						tgh_t
					FROM
                       [dbo].[TelebetGameHist] tgh_t
                    INNER JOIN 
						#sDataSet_SetelebetGameHist tmp ON tgh_t.ImportRID = tmp.ImportRID
                    WHERE
						tmp.RecordState = 'D';
                END; 

			-- Update TelebetGameHistBal
			IF EXISTS(SELECT 1 FROM #sDataSet_SetelebetGameHist t WHERE t.TranTypeCd IN ('MFI','MFO','BH','TFI','TFO','PT')) 
			BEGIN
				INSERT 
					dbo.TelebetGameHistBal (AdmissionID)
				SELECT 
					t.AdmissionID
				FROM 
					#sDataSet_SetelebetGameHist t
				LEFT JOIN 
					dbo.TelebetGameHistBal tghb  ON tghb.AdmissionID = t.AdmissionID 
				WHERE 
					tghb.AdmissionID IS NULL
				GROUP BY
					t.AdmissionID;

				WITH cteUpdateAdmission AS (
					SELECT
						t.AdmissionID
					FROM
						#sDataSet_SetelebetGameHist t
					WHERE
						t.TranTypeCd IN ('MFI','MFO','BH','TFI','TFO','PT')
					GROUP BY
						t.AdmissionID
				), cteGameHistSum AS (
					SELECT
						tghb.AdmissionID,
						CustCurTableBal = SUM(CASE WHEN tgh.TranTypeCd IN ('MFI', 'MFO','TFI','TFO','PT') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END) 
											+ SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
						RollingAmt = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('BH') AND tgh.BetResult = 'L' THEN tgh.NNChipAmt ELSE 0 END),
						BetAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.BetAmt ELSE 0 END),
						WinLossAmt = SUM(CASE WHEN tgh.TranTypeCd IN ('BH') THEN tgh.WinlossAmt ELSE 0 END),
						Tips = -1 * SUM(CASE WHEN tgh.TranTypeCd IN ('PT') THEN tgh.CashChipAmt + tgh.NNChipAmt ELSE 0 END)
					FROM
						dbo.TelebetGameHistBal tghb 
					INNER JOIN
						cteUpdateAdmission fil ON tghb.AdmissionID = fil.AdmissionID
					INNER JOIN 
						dbo.TelebetGameHist tgh ON tghb.AdmissionID = tgh.AdmissionID AND tgh.RecStatus = 'A'
					WHERE
						tgh.TranTypeCd IN ('MFI','MFO','BH','TFI','TFO','PT')
					GROUP BY
						tghb.AdmissionID
				)

				UPDATE
					tghb
				SET
					tghb.CustCurTableBal = s.CustCurTableBal,
					tghb.RollingAmt = s.RollingAmt,
					tghb.BetAmt = s.BetAmt,
					tghb.WinlossAmt = s.WinLossAmt,
					tghb.Tips = s.Tips
				FROM
					dbo.TelebetGameHistBal tghb 
				INNER JOIN
					cteGameHistSum s ON tghb.AdmissionID = s.AdmissionID;

			END;

			IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetelebetGameHist;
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
                SET @pErrCode = 999;
            END;

            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;             			

        END CATCH;

        IF OBJECT_ID('tempdb..#sDataSet_SetelebetGameHist') IS NOT NULL
            DROP TABLE #sDataSet_SetelebetGameHist;
    END;

GO
