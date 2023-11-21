SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[GenerateSetSPWithNullCheck]
/*
 自動Gen Set的SP Parmam從XML改爲Json, 因爲現時Serve已經Update了SQL2017, 可以用Json了.
 2019-06-20 Fix Update的Error,加上@pMainCompNo
 2019-07-24 15:09:23  加 @pBaseJson

 	EXEC [util].[GenerateSetSP] @pSchema='spa',@pTableName='AgentProfileCommSet', @pCreate='Y'
	
	--Gen Call example
	exec  [util].[GenerateCallSetTableParamExample]  'AgentProfileCommSet'
*/

	@pSchema VARCHAR(20),
    @pTableName VARCHAR(50) ,
    @pCreate CHAR(1) -- 'Y'/'N' -> 'Y':Create Directly
AS /*

*/
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;   

        DECLARE @sSQLString NVARCHAR(MAX) ,
            @sTableAlias VARCHAR(10) ,
            @sTempTableName VARCHAR(100) ,
            @sFieldsString VARCHAR(MAX) ,
            @sFieldsAliasString VARCHAR(MAX) ,
            @sFieldsTypeString VARCHAR(MAX) ,
			@sFieldsTypeJsonString VARCHAR(MAX) ,
            @sFieldsUpdateString VARCHAR(MAX);

        WITH    CTE
                  AS ( SELECT   @pTableName AS oldVal ,
                                1 AS TotalLen ,
                                SUBSTRING(@pTableName, 1, 1) AS newVal ,
                                ASCII(SUBSTRING(@pTableName, 1, 1)) AS AsciVal
                       UNION ALL
                       SELECT   oldVal ,
                                TotalLen + 1 AS TotalLen ,
                                SUBSTRING(@pTableName, TotalLen + 1, 1) AS newVal ,
                                ASCII(SUBSTRING(@pTableName, TotalLen + 1, 1)) AS AsciVal
                       FROM     CTE
                       WHERE    CTE.TotalLen <= LEN(@pTableName)
                     )
            SELECT  @sTableAlias = ISNULL(@sTableAlias, '') + LOWER(newVal)
            FROM    CTE
                    INNER JOIN master..spt_values AS m ON CTE.AsciVal = m.number
                                                          AND CTE.AsciVal BETWEEN 65 AND 90;

        SET @sTableAlias = @sTableAlias + '_t';

        SET @sTempTableName = '#sDataSet_Set' + @pTableName;

        SET @sFieldsString = [dbo].[fnGetAllFieldNameInTable](@pTableName, '',
                                                              'N', 'N', 'N', 'N',
                                                              '');

        SET @sFieldsAliasString = [dbo].[fnGetAllFieldNameInTable](@pTableName,
                                                              @sTableAlias, 'N',
                                                              'N', '', '', '');

        SET @sFieldsTypeString = [dbo].[fnGetAllFieldNameInTable](@pTableName,
                                                              '', 'N', 'Y', 'N',
                                                              'N', '');

		SET @sFieldsTypeJsonString = [dbo].[fnGetAllFieldNameInTable](@pTableName,
                                                              '', 'Y', 'N', 'N',
                                                              'N', '');

        SET @sFieldsUpdateString = REPLACE(REPLACE(REPLACE(REPLACE([dbo].[fnGetAllFieldNameInTableWithNullCheck](@pTableName,
                            '', 'N', 'N', 'N',
                            'Y', 'tmp', @sTableAlias),
                'RowID = ISNULL(tmp.RowID, ' + @sTableAlias + '.RowID), ', ''),
        'CrtTimestamp = ISNULL(tmp.CrtTimestamp, ' + @sTableAlias + '.CrtTimestamp)',
        'UpdDT = @sNow'),
        ', ' + CHAR(13)+CHAR(10)+ 'UpdDT = ISNULL(tmp.UpdDT, ' + @sTableAlias + '.UpdDT)', ''),
        ', ' + CHAR(13)+CHAR(10)+ 'CrtBy = ISNULL(tmp.CrtBy, ' + @sTableAlias + '.CrtBy)', '');

        SET @sSQLString = '
CREATE PROCEDURE [' + @pSchema + '].[Set' + @pTableName
            + ']
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pIsReturnRID CHAR(1) = ''N'',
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

        DECLARE @sThisTableName VARCHAR(50) = ''' + @pTableName + ''' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		INT = 1,
			@sRowID				BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '''';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '''',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now()  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_' + @pTableName + '
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_' + @pTableName + ' ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_' + @pTableName + ' ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    ' + @sTempTableName + '
        FROM    
			OPENJSON(@pJson)		
		WITH (
         ' + @sFieldsTypeJsonString + ', RecordState VARCHAR(1));        
        BEGIN TRY	                
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM ' + @sTempTableName + '
						WHERE RecordState = ''D'' )
            BEGIN			
                --;THROW 70002, ''Deleted operation is not allowed'', 1;
                UPDATE  ' + @sTableAlias + '
                SET     RecStatus = ''T'' ,
                        UpdDT = @sNow
                FROM    [dbo].[' + @pTableName + '] ' + @sTableAlias + '
                        INNER JOIN ' + @sTempTableName + ' tmp ON ' + @sTableAlias + '.RowID = tmp.RowID
                WHERE   tmp.RecordState = ''D'';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    ' + @sTempTableName + '
						WHERE RecordState = ''U'' )
            BEGIN
                UPDATE ' + @sTableAlias + ' SET '
                + @sFieldsUpdateString + ' FROM [dbo].[' + @pTableName + '] '
                + @sTableAlias + ' INNER JOIN ' + @sTempTableName + ' tmp ON '
                + @sTableAlias + '.RowID = tmp.RowID					
                WHERE tmp.RecordState = ''U'';
            END;

            IF EXISTS ( SELECT  1
                        FROM    ' + @sTempTableName + '
						WHERE   RecordState = ''I'' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE ' + @sTempTableName + '
                SET RowID = 0 WHERE RecordState = ''I'';

                SELECT @sRecCount = COUNT(*) FROM ' + @sTempTableName + '

                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM ' + @sTempTableName + '
                                    WHERE RecordState = ''I'' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE ' + @sTempTableName + '
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT  INTO [dbo].[' + @pTableName + ']
                        ( ' + @sFieldsString + ')
                        SELECT ' + REPLACE(REPLACE(@sFieldsString,
                                            'CrtTimestamp',
                                            '@sNow'), 'UpdDT',
                                            '@sNow') + ' FROM ' + @sTempTableName + '
                        WHERE   RecordState = ''I'';
            END;    

           IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    IF @sTestMode = 1
						ROLLBACK;
					ELSE
						COMMIT;
                END;

			-- Return RowID List
			IF @pIsReturnRID = ''Y''
			BEGIN
				SELECT  RowID
				FROM ' + @sTempTableName + ';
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

			IF @pErrMsg = '''' BEGIN
				SET @pErrMsg = CONCAT(''('', @sErrorNum, '') '', @sCatchErrorMessage);
			END

            -- DROP TABLE IF EXISTS ' + @sTempTableName + ' 
            -- DROP TABLE IF EXISTS #sBaseDataSet_' + @pTableName + ' 

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					 EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, ''DB'', ''ERROR'', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        DROP TABLE IF EXISTS ' + @sTempTableName + ' 
        DROP TABLE IF EXISTS #sBaseDataSet_' + @pTableName + ' 
    END;';

		SET @sSQLString = REPLACE(@sSQLString, ', UpdDT = tmp.UpdDT', '')

        IF @pCreate = 'Y'
            BEGIN	    	
                EXEC sp_executesql @sSQLString;
            END;

        PRINT CAST(@sSQLString AS NTEXT);
    END;










GO
