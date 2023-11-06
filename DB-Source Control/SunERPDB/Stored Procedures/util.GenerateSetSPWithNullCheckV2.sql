SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[GenerateSetSPWithNullCheckV2]
/*
	*** for .net core only, GO or C# use [util].[GenerateSetSPWithNullCheck] ***

*/
	@pSchema    VARCHAR(20),
    @pTableName VARCHAR(50),
    @pCreate    CHAR(1) -- 'Y'/'N' -> 'Y':Create Directly
AS
BEGIN
    SET NOCOUNT ON
    IF @@TRANCOUNT = 0 BEGIN
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT

        DECLARE 
            @sSQLString            nvarchar(max),
            @sTableAlias           varchar(10),
            @sTempTableName        varchar(100),
			@sResultTableName      varchar(100),
            @sFieldsString         varchar(max),
			@sFieldsTypeJsonString varchar(max),
            @sFieldsUpdateString   varchar(max)

        ; WITH CTE AS
        (
            SELECT
                @pTableName AS oldVal,
                1 AS TotalLen,
                SUBSTRING(@pTableName, 1, 1) AS newVal,
                ASCII(SUBSTRING(@pTableName, 1, 1)) AS AsciVal
            UNION ALL
            SELECT
                oldVal,
                TotalLen + 1 AS TotalLen,
                SUBSTRING(@pTableName, TotalLen + 1, 1) AS newVal,
                ASCII(SUBSTRING(@pTableName, TotalLen + 1, 1)) AS AsciVal
            FROM     CTE
            WHERE    CTE.TotalLen <= LEN(@pTableName)
        )
        SELECT @sTableAlias = ISNULL(@sTableAlias, '') + LOWER(newVal)
        FROM CTE
        INNER JOIN master..spt_values AS m ON CTE.AsciVal = m.number AND CTE.AsciVal BETWEEN 65 AND 90

        SET @sTableAlias = @sTableAlias + '_t'

        SET @sTempTableName = '#sDataSet_Set' + @pTableName
		
		SET @sResultTableName = '#sResultTable_Set' + @pTableName

        SET @sFieldsString = [dbo].[fnGetAllFieldNameInTableV2](@pTableName, '', 'N', 'N', 'N', 'N', 'N', '')

		SET @sFieldsTypeJsonString = [dbo].[fnGetAllFieldNameInTableV2](@pTableName, '', 'Y', 'Y', 'Y', 'N', 'N', '')

        SET @sFieldsUpdateString = REPLACE(REPLACE(REPLACE([dbo].[fnGetAllFieldNameInTableWithNullCheck](@pTableName, '', 'N', 'N', 'N', 'Y', 'tmp', @sTableAlias),
                                    'CrtTimestamp = ISNULL(tmp.CrtTimestamp, ' + @sTableAlias + '.CrtTimestamp)', 'UpdDT = @sNow'),
									', ' + 'UpdDT = ISNULL(tmp.UpdDT, ' + @sTableAlias + '.UpdDT)', ''),
									', ' + 'CrtBy = ISNULL(tmp.CrtBy, ' + @sTableAlias + '.CrtBy)', '')



        SET @sSQLString = '
CREATE PROCEDURE [' + @pSchema + '].[Set' + @pTableName + ']
    (
        @pBaseJson        nvarchar(max),
        @pJson            nvarchar(max),
        @pResultJson      nvarchar(max) OUTPUT,
        @pErrCode         int = 0 OUTPUT,
        @pErrMsg          nvarchar(200) OUTPUT
    )
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	-- For Generate sp output
	--DECLARE @sRtn TABLE (
	--	RowID BIGINT
    --)
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sTableName      varchar(50) = ''' + @pTableName +''',
        @sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''''

    SELECT *
    INTO   #BaseJsonDataTable
    FROM
        dbo.fnGetBaseJson(@pBaseJson)

    SELECT *
    INTO ' + @sTempTableName + '
    FROM
		OPENJSON(@pJson)
    WITH (
        ' + @sFieldsTypeJsonString + ', RecordState varchar(1)
    )

    CREATE TABLE ' + @sResultTableName + '(
        RowID bigint
    )

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END
		'
			
		SET @sSQLString += '
        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, ''N''), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, '''') FROM #BaseJsonDataTable b
        END

        IF EXISTS (SELECT 1 FROM ' + @sTempTableName + ' WHERE RecordState = ''I'') BEGIN
            INSERT INTO [dbo].[' + @pTableName + '](' + @sFieldsString + ')
            OUTPUT INSERTED.RowID
            INTO ' + @sResultTableName + ' 
            SELECT ' + REPLACE(REPLACE(@sFieldsString,
                               '[CrtTimestamp]','@sNow'),
                               '[UpdDT]', '@sNow') + 
                               ' FROM ' + @sTempTableName + ' WHERE RecordState = ''I''
        END

        IF EXISTS (SELECT 1 FROM ' + @sTempTableName + ' WHERE RecordState = ''U'') BEGIN
            UPDATE ' + @sTableAlias + ' SET ' + @sFieldsUpdateString + '
            OUTPUT tmp.RowID
            INTO ' + @sResultTableName + ' 
            FROM [dbo].[' + @pTableName + '] ' + @sTableAlias + ' INNER JOIN ' + @sTempTableName + ' tmp ON ' + @sTableAlias + '.RowID = tmp.RowID
            WHERE tmp.RecordState = ''U''
        END

        IF EXISTS (SELECT 1 FROM ' + @sTempTableName + ' WHERE RecordState = ''D'') BEGIN
            UPDATE ' + @sTableAlias + ' SET RecStatus = ''T'', UpdDT = @sNow, UpdBy = ISNULL(tmp.UpdBy, ' + @sTableAlias + '.UpdBy)'



		SET @sSQLString += '
            OUTPUT tmp.RowID
            INTO ' + @sResultTableName + ' 
            FROM [dbo].[' + @pTableName + '] ' + @sTableAlias + ' INNER JOIN ' + @sTempTableName + ' tmp ON ' + @sTableAlias + '.RowID = tmp.RowID
            WHERE tmp.RecordState = ''D''
        END
		'

		SET @sSQLString += '
        SET @pResultJson = (SELECT RowID FROM ' + @sResultTableName + ' FOR JSON PATH)
        IF @sIsReturnResult = ''Y'' BEGIN
            SELECT RowID FROM ' + @sResultTableName + ' 
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
        DECLARE 
            @sErrorNum int,
            @sCatchErrorMessage nvarchar(4000),
            @xstate int,
            @sProcedureName varchar(100),
            @sRtnCodeLog int,
            @sErrMessageLog nvarchar(4000)
        
        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)
	
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END
            
        IF @pErrMsg = '''' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			--ErrorMsg Handling
			SET @pErrMsg = CONCAT(''('', @sErrorNum, '') '', @sCatchErrorMessage)
			IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			EXEC util.SetErrMsg 			
					@pErrCode = @pErrCode,			-- int
					@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

            -- Write Log
            EXEC [util].[WriteErrorLog] @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
        END
        ELSE
            THROW

    END CATCH
    
    DROP TABLE IF EXISTS ' + @sResultTableName + '
    DROP TABLE IF EXISTS #BaseJsonDataTable
    DROP TABLE IF EXISTS ' + @sTempTableName + '
END
'
	    SET @sSQLString = REPLACE(@sSQLString, ', UpdDT = tmp.UpdDT', '')
        IF @pCreate = 'Y' BEGIN
            BEGIN	    	
                EXEC sp_executesql @sSQLString
            END
        END
        PRINT @sSQLString
    END
END
GO
