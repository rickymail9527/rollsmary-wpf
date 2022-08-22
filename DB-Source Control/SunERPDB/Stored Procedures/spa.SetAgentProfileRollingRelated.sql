SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentProfileRollingRelated]
(
   /*
   	******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
     版面：個人化設定->業績連結設定

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [spa].[SetAgentProfileRollingRelated] 
	 N'<DataSet><Record RowID = "0" CrtTimestamp = "2018-12-09" AgentCodeIn = "1000010180" RelatedAgentCodeIn = "10000123001" RollTypeCode = "MI" RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03" RecordState="I" /></DataSet>'
	 ,10,0,'','Y', @pErrCode OUTPUT, @pErrMsg OUTPUT
     SELECT @pErrCode, @pErrMsg
	*/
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileRollingRelated', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sRuningIndex       INT = 1,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), RelatedAgentCodeIn VARCHAR(14), RollTypeCode VARCHAR(5), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
			RowID, CrtTimestamp, AgentCodeIn, RelatedAgentCodeIn, RollTypeCode, RecStatus, UpdBy, UpdDT,
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), RelatedAgentCodeIn	 = T.tmp.value('@RelatedAgentCodeIn', 'VARCHAR(14)'), RollTypeCode	 = T.tmp.value('@RollTypeCode', 'VARCHAR(5)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
			RecordState  = T.tmp.value('@RecordState',	'VARCHAR(1)')
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE   RecordState = 'I' )
                BEGIN

			     	SET @sRuningIndex = 1;
					SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet
					WHILE @sRuningIndex <= @sRecCount BEGIN
						IF EXISTS(SELECT 1 FROM @vDataSet_TemDataForSet WHERE wRowNum = @sRuningIndex AND RecordState = 'I')
						BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE @vDataSet_TemDataForSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
						END
						SET @sRuningIndex = @sRuningIndex + 1;
					END 

					--SELECT @sRecCount = COUNT(*) FROM @vDataSet_TemDataForSet WHERE RecordState = 'I'
					--EXEC spa.GetRowID_Mut @pMainCompNo, @sThisTableName, @sRecCount, @sRowID OUTPUT
					--SET @sRowID = @sRowID - @sRecCount

					--UPDATE @vDataSet_TemDataForSet SET RowID = wRowNum + @sRowID WHERE RecordState = 'I' ;

					INSERT  INTO [dbo].[AgentProfileRollingRelated]
					(RowID, CrtTimestamp, AgentCodeIn, RelatedAgentCodeIn, RollTypeCode, RecStatus, UpdBy, UpdDT)
					SELECT RowID, CrtTimestamp = @sNow, AgentCodeIn, RelatedAgentCodeIn, RollTypeCode, RecStatus, UpdBy, UpdDT = @sNow 
					FROM @vDataSet_TemDataForSet
					WHERE RecordState = 'I' 
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE oth_t SET AgentCodeIn = tmp.AgentCodeIn, RelatedAgentCodeIn = tmp.RelatedAgentCodeIn, RollTypeCode = tmp.RollTypeCode, RecStatus = tmp.RecStatus, UpdBy = tmp.UpdBy,
									 UpdDt = @sNow 
					FROM [dbo].[AgentProfileRollingRelated] oth_t INNER JOIN @vDataSet_TemDataForSet tmp ON oth_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

		      IF EXISTS ( SELECT  1
		                  FROM @vDataSet_TemDataForSet WHERE RecordState = 'D' )
		         BEGIN			
		   		  UPDATE [dbo].[AgentProfileRollingRelated] SET RecStatus = 'T', UpdBy = tmp.UpdBy,UpdDt = @sNow
				  FROM [dbo].[AgentProfileRollingRelated] ap
				  INNER JOIN  @vDataSet_TemDataForSet tmp ON ap.RowID = tmp.RowID AND tmp.RecordState = 'D'
	             
		      END
	
			-- Return RowID affected
			IF (@pReturnResultSet = 'Y')
		    BEGIN
				SELECT
	        		RowID
				FROM
	        		@vDataSet_TemDataForSet
	        END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
	        END
			
	    END TRY
	    BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	    END CATCH

END
GO
