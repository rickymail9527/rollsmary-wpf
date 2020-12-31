SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTelebetTranDailySnapshot]
    (
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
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
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'TelebetTranDailySnapshot' ,
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

	CREATE TABLE #sDataSet_SetelebetTranDailySnapshot (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        AdmissionID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), HasSeat CHAR(1), CrtTimestamp DATETIME2(7), PitDate DATE, PitYear VARCHAR(4), PitMonth VARCHAR(2), SeqNo INT, CapitalTotal NUMERIC, CapitalIn NUMERIC, WithdrawalCapital NUMERIC, WithdrawalWin NUMERIC, RollingTotal NUMERIC, Rolling NUMERIC, WinLossTotal NUMERIC, WinLoss NUMERIC, TableCheckOutAmt NUMERIC, BetTotal NUMERIC, Bet NUMERIC,
		RecordState			VARCHAR(1)
    );
    
	INSERT INTO #sDataSet_SetelebetTranDailySnapshot
	(
		AdmissionID, CompNo, CageCodeIn, HasSeat, CrtTimestamp, PitDate, PitYear, PitMonth, SeqNo, CapitalTotal, CapitalIn, WithdrawalCapital, WithdrawalWin, RollingTotal, Rolling, WinLossTotal, WinLoss, TableCheckOutAmt, BetTotal, Bet, RecordState
	)
	 SELECT
		AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), HasSeat	 = T.tmp.value('@HasSeat', 'CHAR(1)'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), PitDate	 = T.tmp.value('@PitDate', 'DATE'), PitYear	 = T.tmp.value('@PitYear', 'VARCHAR(4)'), PitMonth	 = T.tmp.value('@PitMonth', 'VARCHAR(2)'), SeqNo	 = T.tmp.value('@SeqNo', 'INT'), CapitalTotal	 = T.tmp.value('@CapitalTotal', 'NUMERIC'), CapitalIn	 = T.tmp.value('@CapitalIn', 'NUMERIC'), WithdrawalCapital	 = T.tmp.value('@WithdrawalCapital', 'NUMERIC'), WithdrawalWin	 = T.tmp.value('@WithdrawalWin', 'NUMERIC'), RollingTotal	 = T.tmp.value('@RollingTotal', 'NUMERIC'), Rolling	 = T.tmp.value('@Rolling', 'NUMERIC'), WinLossTotal	 = T.tmp.value('@WinLossTotal', 'NUMERIC'), WinLoss	 = T.tmp.value('@WinLoss', 'NUMERIC'), TableCheckOutAmt	 = T.tmp.value('@TableCheckOutAmt', 'NUMERIC'), BetTotal	 = T.tmp.value('@BetTotal', 'NUMERIC'), Bet	 = T.tmp.value('@Bet', 'NUMERIC'), RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)


        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranDailySnapshot
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetelebetTranDailySnapshot
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetelebetTranDailySnapshot

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetelebetTranDailySnapshot
									 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetelebetTranDailySnapshot
								SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[TelebetTranDailySnapshot]
                            ( AdmissionID, CompNo, CageCodeIn, HasSeat, CrtTimestamp, PitDate, PitYear, PitMonth, SeqNo, CapitalTotal, CapitalIn, WithdrawalCapital, WithdrawalWin, RollingTotal, Rolling, WinLossTotal, WinLoss, TableCheckOutAmt, BetTotal, Bet)
                            SELECT AdmissionID, CompNo, CageCodeIn, HasSeat, CrtTimestamp, PitDate, PitYear, PitMonth, SeqNo, CapitalTotal, CapitalIn, WithdrawalCapital, WithdrawalWin, RollingTotal, Rolling, WinLossTotal, WinLoss, TableCheckOutAmt, BetTotal, Bet FROM #sDataSet_SetelebetTranDailySnapshot
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranDailySnapshot
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						ttds_t 
					SET AdmissionID = tmp.AdmissionID, CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, HasSeat = tmp.HasSeat, CrtTimestamp = tmp.CrtTimestamp, PitDate = tmp.PitDate, PitYear = tmp.PitYear, PitMonth = tmp.PitMonth, SeqNo = tmp.SeqNo, CapitalTotal = tmp.CapitalTotal, CapitalIn = tmp.CapitalIn, WithdrawalCapital = tmp.WithdrawalCapital, WithdrawalWin = tmp.WithdrawalWin, RollingTotal = tmp.RollingTotal, Rolling = tmp.Rolling, WinLossTotal = tmp.WinLossTotal, WinLoss = tmp.WinLoss, TableCheckOutAmt = tmp.TableCheckOutAmt, BetTotal = tmp.BetTotal, Bet = tmp.Bet 
					FROM 
						[dbo].[TelebetTranDailySnapshot] ttds_t 
					INNER JOIN 
						#sDataSet_SetelebetTranDailySnapshot tmp ON ttds_t.RowID = tmp.RowID					
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetelebetTranDailySnapshot
						WHERE RecordState = 'D' )
                BEGIN
					PRINT 'DELETE Prcs';
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					/* -- Optional, depends on have RecStatus or not
					UPDATE  ttds_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[TelebetTranDailySnapshot] ttds_t
                            INNER JOIN #sDataSet_SetelebetTranDailySnapshot tmp ON ttds_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
					*/
                END;          

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetelebetTranDailySnapshot;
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

        IF OBJECT_ID('tempdb..#sDataSet_SetelebetTranDailySnapshot') IS NOT NULL
            DROP TABLE #sDataSet_SetelebetTranDailySnapshot;
    END;
GO
