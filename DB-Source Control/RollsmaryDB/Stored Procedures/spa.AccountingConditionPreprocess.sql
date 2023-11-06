SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[AccountingConditionPreprocess]
    @pQueryType VARCHAR(100),
    @pYearMth VARCHAR(6),
    @pResultTempTableName VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    --IF ISNULL(@pResultTempTableName, '') = ''
    --BEGIN
    --    SET @pResultTempTableName = '#AccountingConditionPreprocess' +
    --                                (
    --                                    SELECT REPLACE(CONVERT(VARCHAR(12), GETDATE(), 114), ':', '')
    --                                );
    --END;
    --ELSE
    --BEGIN
    --    SET @pResultTempTableName =  + @pResultTempTableName +
    --                                (
    --                                    SELECT REPLACE(CONVERT(VARCHAR(12), GETDATE(), 114), ':', '')
    --                                );
    --END;

    DECLARE @sSQLQueryPrefix AS VARCHAR(2000);
    DECLARE @sSQLQuery AS NVARCHAR(4000);
    DECLARE @sDropTableQuery AS VARCHAR(2000);
    DECLARE @sTestTableQuery AS VARCHAR(2000);

    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

    DECLARE @sRecCount INT = 0,
            @sCurrIndex INT = 1;

    SELECT @sRecCount = COUNT(*)
    FROM mAccountingCondition
    WHERE wQueryType = @pQueryType;

    SET @sSQLQuery = '';

    SELECT wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
           *
    INTO #sDataSet_AccountingConditionPreprocess
    FROM mAccountingCondition
    WHERE wQueryType = @pQueryType;

    --;WITH cteAC
    --AS (SELECT DISTINCT
    --        wResultParamName,
    --        wResultDataType
    --    FROM dbo.mAccountingCondition
    --    WHERE wQueryType = @pQueryType)
    --SELECT @sSQLQueryPrefix
    --    = COALESCE(@sSQLQueryPrefix + ', ', ', ') + CAST(cteAC.wResultParamName AS VARCHAR(100)) + ' '
    --      + cteAC.wResultDataType
    --FROM cteAC;

    --SET @sSQLQueryPrefix = 'CREATE TABLE ' + @pResultTempTableName + '(wQueryKey ' +
    --                       (
    --                           SELECT TOP 1
    --                               wQueryDataType
    --                           FROM dbo.mAccountingCondition
    --                           WHERE wQueryType = @pQueryType
    --                       ) + @sSQLQueryPrefix;

    WHILE @sCurrIndex <= @sRecCount
    BEGIN
        --IF @sCurrIndex = 1
        --BEGIN
        --    SET @sSQLQuery = @sSQLQuery + ' ' +
        --                     (
        --                         SELECT wQueryValue
        --                         FROM #sDataSet_AccountingConditionPreprocess
        --                         WHERE wRowNum = @sCurrIndex
        --                     ) + ' AS wQueryKey, ' +
        --                     (
        --                         SELECT wResultValue
        --                         FROM #sDataSet_AccountingConditionPreprocess
        --                         WHERE wRowNum = @sCurrIndex
        --                     ) + ' AS ' +
        --                     (
        --                         SELECT wResultParamName
        --                         FROM #sDataSet_AccountingConditionPreprocess
        --                         WHERE wRowNum = @sCurrIndex
        --                     ) + ' INTO ' + @pResultTempTableName;
        --END;
        --ELSE 
        IF @sCurrIndex = 1
        BEGIN
            SET @sSQLQuery = @sSQLQuery + '
						INSERT INTO ' + @pResultTempTableName + '(wQueryKey, ' +
                             (
                                 SELECT wResultParamName
                                 FROM #sDataSet_AccountingConditionPreprocess
                                 WHERE wRowNum = @sCurrIndex
                             ) + ') VALUES (' +
                             (
                                 SELECT wQueryValue
                                 FROM #sDataSet_AccountingConditionPreprocess
                                 WHERE wRowNum = @sCurrIndex
                             ) + ', ' +
                             (
                                 SELECT wResultValue
                                 FROM #sDataSet_AccountingConditionPreprocess
                                 WHERE wRowNum = @sCurrIndex
                             ) + ')';
        END;
        ELSE
        BEGIN
            SET @sSQLQuery = @sSQLQuery + '
						, (' +
                             (
                                 SELECT wQueryValue
                                 FROM #sDataSet_AccountingConditionPreprocess
                                 WHERE wRowNum = @sCurrIndex
                             ) + ', ' +
                             (
                                 SELECT wResultValue
                                 FROM #sDataSet_AccountingConditionPreprocess
                                 WHERE wRowNum = @sCurrIndex
                             ) + ')';
        END;


        SET @sCurrIndex = @sCurrIndex + 1;
    END;

    --SET @sSQLQueryPrefix = @sSQLQueryPrefix + ');';

    --SET @sSQLQuery = @sSQLQueryPrefix + @sSQLQuery + 'SELECT * FROM ' + @pResultTempTableName + ';'; --';';

    PRINT @sSQLQuery;

    EXECUTE (@sSQLQuery);

    SET @sTestTableQuery = 'SELECT * FROM ' + @pResultTempTableName + ';';

    --EXECUTE (@sTestTableQuery);

    SET @sDropTableQuery = 'IF OBJECT_ID(''tempdb..' + @pResultTempTableName + ''') IS NOT NULL
    DROP TABLE '           + @pResultTempTableName;

    --PRINT @sDropTableQuery

    --EXECUTE (@sDropTableQuery);

    IF OBJECT_ID('tempdb..#sDataSet_AccountingConditionPreprocess') IS NOT NULL
        DROP TABLE #sDataSet_AccountingConditionPreprocess;
END;
GO
