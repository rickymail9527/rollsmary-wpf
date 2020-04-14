SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTelebetTranCheckOut]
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

        DECLARE @sThisTableName VARCHAR(50) = 'TelebetTranCheckOut' ,
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

	CREATE TABLE #sDataSet_SetelebetTranCheckOut (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), CrtTimestamp DATETIME2(7), AdmissionID BIGINT, SeqNo INT, Capital NUMERIC(18, 4), CapitalC NUMERIC(18, 4), CapitalS NUMERIC(18, 4), CapitalI NUMERIC(18, 4), CapitalCI NUMERIC(18, 4), CapitalMI NUMERIC(18, 4), Rolling NUMERIC(18, 4), TableCheckOutAmt NUMERIC(18, 4), WinLoss NUMERIC(18, 4), FundInAmt NUMERIC(18, 4), WithdrawalCapital NUMERIC(18, 4), WithdrawalWin NUMERIC(18, 4), Tips NUMERIC(18, 4),
		RecordState			VARCHAR(1)
    );
    
	INSERT INTO #sDataSet_SetelebetTranCheckOut
	(
		RowID, CompNo, CageCodeIn, CrtTimestamp, AdmissionID, SeqNo, Capital, CapitalC, CapitalS, CapitalI, CapitalCI, CapitalMI, Rolling, TableCheckOutAmt, WinLoss, FundInAmt, WithdrawalCapital, WithdrawalWin, Tips, RecordState
	)
	 SELECT
		RowID	 = T.tmp.value('@RowID', 'BIGINT'), 
		CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), SeqNo	 = T.tmp.value('@SeqNo', 'INT'), Capital	 = T.tmp.value('@Capital', 'NUMERIC(18, 4)'), CapitalC	 = T.tmp.value('@CapitalC', 'NUMERIC(18, 4)'), CapitalS	 = T.tmp.value('@CapitalS', 'NUMERIC(18, 4)'), CapitalI	 = T.tmp.value('@CapitalI', 'NUMERIC(18, 4)'), CapitalCI	 = T.tmp.value('@CapitalCI', 'NUMERIC(18, 4)'), CapitalMI	 = T.tmp.value('@CapitalMI', 'NUMERIC(18, 4)'), Rolling	 = T.tmp.value('@Rolling', 'NUMERIC(18, 4)'), TableCheckOutAmt	 = T.tmp.value('@TableCheckOutAmt', 'NUMERIC(18, 4)'), WinLoss	 = T.tmp.value('@WinLoss', 'NUMERIC(18, 4)'), FundInAmt	 = T.tmp.value('@FundInAmt', 'NUMERIC(18, 4)'), WithdrawalCapital	 = T.tmp.value('@WithdrawalCapital', 'NUMERIC(18, 4)'), WithdrawalWin	 = T.tmp.value('@WithdrawalWin', 'NUMERIC(18, 4)'), 
		Tips	 = T.tmp.value('@Tips', 'NUMERIC(18, 4)'),
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)


        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranCheckOut
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetelebetTranCheckOut
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetelebetTranCheckOut

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetelebetTranCheckOut
									 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetelebetTranCheckOut
								SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[TelebetTranCheckOut]
                            ( RowID, CompNo, CageCodeIn, CrtTimestamp, AdmissionID, SeqNo, Capital, CapitalC, CapitalS, CapitalI, CapitalCI, CapitalMI, Rolling, TableCheckOutAmt, WinLoss, FundInAmt, WithdrawalCapital, WithdrawalWin, Tips)
                            SELECT RowID, CompNo, CageCodeIn, CrtTimestamp, AdmissionID, SeqNo, Capital, CapitalC, CapitalS, CapitalI, CapitalCI, CapitalMI, Rolling, TableCheckOutAmt, WinLoss, FundInAmt, WithdrawalCapital, WithdrawalWin, Tips FROM #sDataSet_SetelebetTranCheckOut
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranCheckOut
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						ttco_t 
					SET CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, CrtTimestamp = tmp.CrtTimestamp, AdmissionID = tmp.AdmissionID, SeqNo = tmp.SeqNo, Capital = tmp.Capital, CapitalC = tmp.CapitalC, CapitalS = tmp.CapitalS, CapitalI = tmp.CapitalI, CapitalCI = tmp.CapitalCI, CapitalMI = tmp.CapitalMI, Rolling = tmp.Rolling, TableCheckOutAmt = tmp.TableCheckOutAmt, WinLoss = tmp.WinLoss, FundInAmt = tmp.FundInAmt, WithdrawalCapital = tmp.WithdrawalCapital, WithdrawalWin = tmp.WithdrawalWin, Tips = tmp.Tips 
					FROM 
						[dbo].[TelebetTranCheckOut] ttco_t 
					INNER JOIN 
						#sDataSet_SetelebetTranCheckOut tmp ON ttco_t.RowID = tmp.RowID					
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetelebetTranCheckOut
						WHERE RecordState = 'D' )
                BEGIN
					PRINT 'DELETE Prcs';
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					/* -- Optional, depends on have RecStatus or not
					UPDATE  ttco_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[TelebetTranCheckOut] ttco_t
                            INNER JOIN #sDataSet_SetelebetTranCheckOut tmp ON ttco_t.RowID = tmp.RowID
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
				FROM #sDataSet_SetelebetTranCheckOut;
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

        IF OBJECT_ID('tempdb..#sDataSet_SetelebetTranCheckOut') IS NOT NULL
            DROP TABLE #sDataSet_SetelebetTranCheckOut;
    END;
GO
