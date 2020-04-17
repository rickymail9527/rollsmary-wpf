SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetTelebetTranDailySettlement] (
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

    DECLARE @sThisTableName VARCHAR(50) = 'TelebetTranDailySettlement' ,
        @sBeginTranCount	INT = 0 ,
        @sRecCount			INT = 0,
	    @sCurrIndex		INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now();
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

	CREATE TABLE #sDataSet_SetelebetTranDailySettlement (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        AdmissionID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), CrtTimestamp DATETIME2(7), PitDate DATE, PitYear VARCHAR(4), PitMonth VARCHAR(2), Rolling NUMERIC(18, 4), RollingC NUMERIC(18, 4), RollingS NUMERIC(18, 4), RollingI NUMERIC(18, 4), RollingCI NUMERIC(18, 4), RollingMI NUMERIC(18, 4),
		RecordState			VARCHAR(1)
    );
    
	INSERT INTO #sDataSet_SetelebetTranDailySettlement
	(
		AdmissionID, CompNo, CageCodeIn, CrtTimestamp, PitDate, PitYear, PitMonth, Rolling, RollingC, RollingS, RollingI, RollingCI, RollingMI, RecordState
	)
	 SELECT
		AdmissionID	 = T.tmp.value('@AdmissionID', 'BIGINT'), 
		CompNo	 = T.tmp.value('@CompNo', 'INT'), 
		CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), 
		CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), 
		PitDate	 = T.tmp.value('@PitDate', 'DATE'), 
		PitYear	 = T.tmp.value('@PitYear', 'VARCHAR(4)'), 
		PitMonth	 = T.tmp.value('@PitMonth', 'VARCHAR(2)'), 
		Rolling	 = T.tmp.value('@Rolling', 'NUMERIC(18, 4)'), 
		RollingC	 = T.tmp.value('@RollingC', 'NUMERIC(18, 4)'), 
		RollingS	 = T.tmp.value('@RollingS', 'NUMERIC(18, 4)'), 
		RollingI	 = T.tmp.value('@RollingI', 'NUMERIC(18, 4)'), 
		RollingCI	 = T.tmp.value('@RollingCI', 'NUMERIC(18, 4)'), 
		RollingMI	 = T.tmp.value('@RollingMI', 'NUMERIC(18, 4)'), 
		RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)
	-- SELECT * FROM #sDataSet_SetelebetTranDailySettlement;
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranDailySettlement
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					--UPDATE #sDataSet_SetelebetTranDailySettlement
					--SET RowID = 0 WHERE RecordState = 'I';

					--SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetelebetTranDailySettlement

					--WHILE @sCurrIndex <= @sRecCount BEGIN
					--	 IF EXISTS ( SELECT 1 FROM #sDataSet_SetelebetTranDailySettlement
					--				 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
					--		BEGIN
					--			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					--			UPDATE #sDataSet_SetelebetTranDailySettlement
					--			SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
					--		END
					--	SET @sCurrIndex = @sCurrIndex + 1;
					--END

                    INSERT  INTO [dbo].[TelebetTranDailySettlement]
                            ( AdmissionID, CompNo, CageCodeIn, CrtTimestamp, PitDate, PitYear, PitMonth, Rolling, RollingC, RollingS, RollingI, RollingCI, RollingMI)
					SELECT 
						AdmissionID, CompNo, CageCodeIn, CrtTimestamp, PitDate, PitYear, PitMonth, Rolling, RollingC, RollingS, RollingI, RollingCI, RollingMI 
					FROM 
						#sDataSet_SetelebetTranDailySettlement
					WHERE
						RecordState = 'I';
                END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetelebetTranDailySettlement
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						ttds_t 
					SET 
						AdmissionID = tmp.AdmissionID, CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, CrtTimestamp = tmp.CrtTimestamp, PitDate = tmp.PitDate, PitYear = tmp.PitYear, PitMonth = tmp.PitMonth, Rolling = tmp.Rolling, RollingC = tmp.RollingC, RollingS = tmp.RollingS, RollingI = tmp.RollingI, RollingCI = tmp.RollingCI, RollingMI = tmp.RollingMI 
					FROM 
						[dbo].[TelebetTranDailySettlement] ttds_t 
					INNER JOIN 
						#sDataSet_SetelebetTranDailySettlement tmp ON ttds_t.AdmissionID = tmp.AdmissionID AND ttds_t.CageCodeIn = tmp.CageCodeIn AND ttds_t.PitDate = tmp.PitDate					
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetelebetTranDailySettlement
						WHERE RecordState = 'D' )
                BEGIN
					PRINT 'DELETE Prcs';
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					/* -- Optional, depends on have RecStatus or not
					UPDATE  ttds_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[TelebetTranDailySettlement] ttds_t
                            INNER JOIN #sDataSet_SetelebetTranDailySettlement tmp ON ttds_t.RowID = tmp.RowID
                    WHERE   tmp.RecordState = 'D';
					*/
                END;          

           IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    IF @pTestMode = 1
						ROLLBACK;
					ELSE BEGIN
						COMMIT;
					END;
                END;

			-- Return RowID List
			IF @pReturnResultSet = 'Y'
			BEGIN
				SELECT *
				FROM #sDataSet_SetelebetTranDailySettlement;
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

        IF OBJECT_ID('tempdb..#sDataSet_SetelebetTranDailySettlement') IS NOT NULL
            DROP TABLE #sDataSet_SetelebetTranDailySettlement;
    END;
GO
