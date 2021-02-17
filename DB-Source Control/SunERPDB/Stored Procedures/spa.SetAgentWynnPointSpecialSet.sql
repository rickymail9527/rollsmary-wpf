SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetAgentWynnPointSpecialSet]
(
	/*
	 版面： 戶口特批的通用設定

	 DECLARE   @pErrCode INT = 0 ,
               @pErrMsg NVARCHAR(200);
	 exec  [spa].[SetAgentWynnPointSpecialSet] 
	           N'<DataSet><Record RowID="0" CompNo="10" CageCodeIn="100000001" CrtTimestamp="2019-02-18 15:01:55" CrtBy="100000001" AgentCodeIn="1000010180" RecStatus="ACTIVE" 
			                      EffectYearMth="201902" ExpiredYearMth="" Remark="test" UpdBy="1000000000" UpdDT="2018-12-03" RecordState="I" /></DataSet>'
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

		 DECLARE  @sThisTableName	VARCHAR(50) = 'AgentWynnPointSpecialSet', -- For RowID
            @sBeginTranCount	INT = 0 ,
            @sDocHandle			INT,
            @sRecCount			INT = 0,
			@sRowID				BIGINT = 0,
			@sRuningIndex       INT = 1,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
    
		DECLARE @vDataSet_TemDataForSet TABLE(
			wRowNum  BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID BIGINT, CompNo INT, CageCodeIn VARCHAR(14), CrtTimestamp DATETIME2(7), CrtBy BIGINT, AgentCodeIn VARCHAR(14), RecStatus VARCHAR(10), EffectYearMth VARCHAR(6), ExpiredYearMth VARCHAR(6), Remark NVARCHAR(500), UpdBy BIGINT, UpdDT DATETIME2(7), 
			RecordState VARCHAR(1)
		)
        
		INSERT INTO @vDataSet_TemDataForSet(
			RowID, CompNo, CageCodeIn, CrtTimestamp, CrtBy, AgentCodeIn, RecStatus, EffectYearMth, ExpiredYearMth, Remark, UpdBy, UpdDT,
			RecordState 
		)
	    SELECT RowID	 = T.tmp.value('@RowID', 'BIGINT'), CompNo	 = T.tmp.value('@CompNo', 'INT'), CageCodeIn	 = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'), CrtTimestamp	 = T.tmp.value('@CrtTimestamp', 'DATETIME2(7)'), CrtBy	 = T.tmp.value('@CrtBy', 'BIGINT'), AgentCodeIn	 = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'), RecStatus	 = T.tmp.value('@RecStatus', 'VARCHAR(10)'), EffectYearMth	 = T.tmp.value('@EffectYearMth', 'VARCHAR(6)'), ExpiredYearMth	 = T.tmp.value('@ExpiredYearMth', 'VARCHAR(6)'), Remark	 = T.tmp.value('@Remark', 'NVARCHAR(500)'), UpdBy	 = T.tmp.value('@UpdBy', 'BIGINT'), UpdDT	 = T.tmp.value('@UpdDT', 'DATETIME2(7)'),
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

					INSERT  INTO [dbo].[AgentWynnPointSpecialSet]
					(RowID, CompNo, CageCodeIn, CrtTimestamp, CrtBy, AgentCodeIn, RecStatus, EffectYearMth, ExpiredYearMth, Remark, UpdBy, UpdDT)
					SELECT  RowID, CompNo, CageCodeIn, CrtTimestamp, CrtBy, AgentCodeIn, RecStatus, EffectYearMth, ExpiredYearMth, Remark, UpdBy, @sNow AS UpdDT
					FROM @vDataSet_TemDataForSet
					WHERE RecordState = 'I' 
                END;
			
            IF EXISTS ( SELECT  1
                        FROM    @vDataSet_TemDataForSet
						WHERE RecordState = 'U' )
                BEGIN
                    UPDATE oth_t SET CompNo = tmp.CompNo, CageCodeIn = tmp.CageCodeIn, AgentCodeIn = tmp.AgentCodeIn, RecStatus = tmp.RecStatus, ExpiredYearMth = tmp.ExpiredYearMth, Remark = tmp.Remark, UpdBy = tmp.UpdBy,
									 UpdDt = @sNow 
					FROM [dbo].[AgentWynnPointSpecialSet] oth_t INNER JOIN @vDataSet_TemDataForSet tmp ON oth_t.RowID = tmp.RowID					
                    WHERE tmp.RecordState = 'U';
                END;

		--      IF EXISTS ( SELECT  1
		--                  FROM @vDataSet_TemDataForSet
					--WHERE RecordState = 'D' )
		--        BEGIN			
		--   		UPDATE [dbo].[AgentWynnPointSpecialSet] SET RecStatus = 'T', UpdBy = tmp.UpdBy,UpdDt = @sNow
		--		    FROM [dbo].[AgentWynnPointSpecialSet] ap
		--		    INNER JOIN  @vDataSet_TemDataForSet tmp ON ap.RowID = tmp.RowID AND tmp.RecordState = 'D'
	             
		--      END
	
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
