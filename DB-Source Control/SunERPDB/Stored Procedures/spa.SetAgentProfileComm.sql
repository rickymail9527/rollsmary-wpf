SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentProfileComm]
(
   /*
     版面：個人化設定->[本戶/下線]佣金率&可得積分設定 

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [spa].[SetAgentProfileComm] 
	 N'<DataSet><Record CompNo = "10" CageCodeIn = "10000001" AgentCodeIn = "1000010180" ProfileTranType = "SELF" RollTypeGroup = "CASH" CommCondition = "CASH_CON" AdjComm = "20" SharePoint = "60" NoSharePoint = "100" RecStatus = "A" UpdBy="1000000000" UpdDT="2018-12-03" /></DataSet>'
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentProfileComm', -- For RowID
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
			RowID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), CrtTimestamp DATETIME2(7), AgentCodeIn VARCHAR(14), ProfileTranType VARCHAR(10), RollTypeGroup VARCHAR(10), CommCondition VARCHAR(10), AdjComm NUMERIC(18,4), SharePoint NUMERIC(18,4), NoSharePoint NUMERIC(18,4), RecStatus CHAR(1), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)

        
		INSERT INTO @vDataSet_TemDataForSet(
			RowID, CompNo, CageCodeIn, CrtTimestamp, AgentCodeIn, ProfileTranType, RollTypeGroup, CommCondition, AdjComm, SharePoint, NoSharePoint, RecStatus, UpdBy, UpdDT,
			RecordState 
		)
	    SELECT RowID	 = 0, CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), CrtTimestamp	 = NULL, AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), ProfileTranType	 = T.tmp.value('@ProfileTranType', 'VARCHAR(10)'), RollTypeGroup	 = T.tmp.value('@RollTypeGroup', 'VARCHAR(10)'), CommCondition	 = T.tmp.value('@CommCondition', 'VARCHAR(10)'), AdjComm	 = T.tmp.value('@AdjComm', 'NUMERIC(18,4)'), SharePoint	 = T.tmp.value('@SharePoint', 'NUMERIC(18,4)'), NoSharePoint	 = T.tmp.value('@NoSharePoint', 'NUMERIC(18,4)'), RecStatus	 = T.tmp.value('@RecStatus', 'CHAR(1)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
			RecordState  = ''
	    FROM @pXML.nodes('/DataSet/Record') T (tmp)
		        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            UPDATE @vDataSet_TemDataForSet SET RecordState = CASE WHEN o.RowID IS NULL THEN 'I' ELSE 'U' END,RowID = ISNULL(o.RowID,0) FROM @vDataSet_TemDataForSet n 
			LEFT JOIN [dbo].[AgentProfileComm] o ON n.CompNo = o.CompNo AND n.AgentCodeIn = o.AgentCodeIn AND  n.ProfileTranType = o.ProfileTranType AND n.RollTypeGroup = o.RollTypeGroup 
			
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

					INSERT  INTO [dbo].[AgentProfileComm]
					(RowID, CompNo, CageCodeIn, CrtTimestamp, AgentCodeIn, ProfileTranType, RollTypeGroup, CommCondition, AdjComm, SharePoint, NoSharePoint, RecStatus, UpdBy, UpdDT)
					SELECT RowID, CompNo, CageCodeIn, @sNow, AgentCodeIn, ProfileTranType, RollTypeGroup, CommCondition, AdjComm, SharePoint, NoSharePoint, RecStatus, UpdBy, @sNow 
					FROM @vDataSet_TemDataForSet
					WHERE RecordState = 'I' 
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE oth_t SET CageCodeIn = tmp.CageCodeIn, CommCondition = tmp.CommCondition, AdjComm = tmp.AdjComm, SharePoint = tmp.SharePoint, NoSharePoint = tmp.NoSharePoint, RecStatus = tmp.RecStatus, UpdBy = tmp.UpdBy,
									 UpdDt = @sNow 
					FROM [dbo].[AgentProfileComm] oth_t INNER JOIN @vDataSet_TemDataForSet tmp ON oth_t.CompNo = tmp.CompNo AND oth_t.AgentCodeIn = tmp.AgentCodeIn AND  oth_t.ProfileTranType = tmp.ProfileTranType AND oth_t.RollTypeGroup = tmp.RollTypeGroup 					
                    WHERE tmp.RecordState = 'U';
                END;

		    --IF EXISTS ( SELECT  1
		    --              FROM @vDataSet_TemDataForSet WHERE RecordState = 'D' )
		    --     BEGIN	
		    --      UPDATE [dbo].[AgentProfileComm] SET RecStatus = 'T', UpdBy = tmp.UpdBy,UpdDt = @sNow
				  --FROM [dbo].[AgentProfileComm] ap
				  --INNER JOIN  @vDataSet_TemDataForSet tmp ON ap.RowID = tmp.RowID AND tmp.RecordState = 'D'
		    --  END
	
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
