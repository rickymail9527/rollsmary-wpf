SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetRollingCentreSpecialSet] (
      @pXML XML ,      
	  @pMainCompNo INT ,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  @pNonceToken VARCHAR(64) ,
	  @pReturnResultSet CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
) AS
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

    DECLARE @sThisTableName VARCHAR(50) = 'RollingCentreSpecialSet' ,
        @sBeginTranCount	INT = 0 ,
        @sRecCount			INT = 0,
	    @sCurrIndex		INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now();
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';

	CREATE TABLE #sDataSet_SetollingCentreSpecialSet (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), IncludeType VARCHAR(20), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7),
		RecordState			VARCHAR(1)
    );
    
	INSERT INTO #sDataSet_SetollingCentreSpecialSet
	(
		RowID, CrtTimestamp, AgentCodeIn, IncludeType, RecStatus, UpdBy, UpdDT, RecordState
	)
	 SELECT
		RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), IncludeType	 = T.tmp.value('@IncludeType', 'VARCHAR(20)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'), RecordState		= T.tmp.value('@RecordState',	'VARCHAR(1)')
    FROM @pXML.nodes('/DataSet/Record') T (tmp)


        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetollingCentreSpecialSet
						WHERE   RecordState = 'I' )
                BEGIN
					-- Set RowID by Sequence
					UPDATE #sDataSet_SetollingCentreSpecialSet
					SET RowID = 0 WHERE RecordState = 'I';

					SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetollingCentreSpecialSet

					WHILE @sCurrIndex <= @sRecCount BEGIN
						 IF EXISTS ( SELECT 1 FROM #sDataSet_SetollingCentreSpecialSet
									 WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
							BEGIN
								EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
								UPDATE #sDataSet_SetollingCentreSpecialSet
								SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
							END
						SET @sCurrIndex = @sCurrIndex + 1;
					END	

                    INSERT  INTO [dbo].[RollingCentreSpecialSet]
                            ( RowID, CrtTimestamp, AgentCodeIn, IncludeType, RecStatus, UpdBy, UpdDT)
                            SELECT RowID, CrtTimestamp, AgentCodeIn, IncludeType, RecStatus, UpdBy, UpdDT FROM #sDataSet_SetollingCentreSpecialSet
							WHERE   RecordState = 'I';
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetollingCentreSpecialSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE 
						rcss_t 
					SET CrtTimestamp = tmp.CrtTimestamp, AgentCodeIn = tmp.AgentCodeIn, IncludeType = tmp.IncludeType, RecStatus = tmp.RecStatus, UpdBy = tmp.UpdBy, UpdDT = tmp.UpdDT 
					FROM 
						[dbo].[RollingCentreSpecialSet] rcss_t 
					INNER JOIN 
						#sDataSet_SetollingCentreSpecialSet tmp ON rcss_t.RowID = tmp.RowID					
                    WHERE 
						tmp.RecordState = 'U';
                END;

            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetollingCentreSpecialSet
						WHERE RecordState = 'D' )
                BEGIN
					PRINT 'DELETE Prcs';
                    --;THROW 70002, 'Deleted operation is not allowed', 1;
					/* -- Optional, depends on have RecStatus or not
					UPDATE  rcss_t
                    SET     RecStatus = 'T' ,
                            UpdDT = @sNow
                    FROM    [dbo].[RollingCentreSpecialSet] rcss_t
                            INNER JOIN #sDataSet_SetollingCentreSpecialSet tmp ON rcss_t.RowID = tmp.RowID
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
				FROM #sDataSet_SetollingCentreSpecialSet;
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

        IF OBJECT_ID('tempdb..#sDataSet_SetollingCentreSpecialSet') IS NOT NULL
            DROP TABLE #sDataSet_SetollingCentreSpecialSet;
    END;
GO
