SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RevertCombineDuplicateCustomerFromLog] ( @pUpdDt DATETIME2(7) )
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sContext_info VARBINARY(128);

        SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));

        SET CONTEXT_INFO @sContext_info;


--UPDATE  dbo.mCustomer
--SET     wToUpdateRID = NULL,
--        wStatus = 'A'
--WHERE   wToUpdateRID IS NOT NULL;

        CREATE TABLE #ToDoTableLst
            (
              wRowNo BIGINT NOT NULL
                            IDENTITY(1, 1),
              wTableName VARCHAR(50),
              wRefCol VARCHAR(50)
            );

        INSERT  #ToDoTableLst
                ( wTableName, wRefCol )
        VALUES  ( 'eBPlayTran', '' ),
                ( 'eBPlayTranDtlInOut', '' ),
                ( 'eCapitalTran', '' ),
                ( 'eChipTran', '' ),
                ( 'eCustWinLossTran', '' ),
                ( 'eForeignTran', '' ),
                ( 'eForeignTranDtlInOut', '' ),
                ( 'eIOUTran', '' ),
                ( 'eMonthlyInterest', '' ),
                ( 'eOperateTran', '' ),
                ( 'eSettleTran', '' ),
                ( 'eSettleTran_TryRun', '' ),
                ( 'eSettleTranInstant', '' ),
                ( 'eSpecialIOUTran', '' ),
                ( 'mForeignTourDtl', '' );

        DECLARE @sQueryTemplate NVARCHAR(MAX),
            @sLoopIdx INT,
            @sToDoTableName VARCHAR(50) = '',
            @sToDoRefCol VARCHAR(50) = '',
            @sUpdDt DATETIME2(7);

        SET @sUpdDt = @pUpdDt;
        SET @sLoopIdx = 1;

        WHILE ( @sLoopIdx <= ( SELECT   COUNT(*)
                               FROM     #ToDoTableLst
                             ) )
            BEGIN
                SELECT  @sToDoTableName = tdtl.wTableName,
                        @sToDoRefCol = tdtl.wRefCol
                FROM    #ToDoTableLst AS tdtl
                WHERE   tdtl.wRowNo = @sLoopIdx;

                IF ( @sToDoRefCol = '' )
                    BEGIN
                        SET @sToDoRefCol = 'wCustomerRID';
                    END;

	   --SET @sQueryTemplate = 'SELECT tbl.* FROM @tblname AS tbl INNER JOIN dbo.zCombineDuplicateCustomerLog AS zcdcl ON tbl.RowID = zcdcl.wTableRowID AND zcdcl.wTableName = ''@tblname''';

                SET @sQueryTemplate = 'UPDATE @tblname SET @custrid = zcdcl.wFmCustRID 
						  FROM @tblname AS tbl INNER JOIN dbo.zCombineDuplicateCustomerLog AS zcdcl 
						  ON tbl.RowID = zcdcl.wTableRowID AND zcdcl.wTableName = ''@tblname''
						  WHERE (zcdcl.wUpdDt = ''@upddt'')
						  AND @custrid <> zcdcl.wFmCustRID';

                SET @sQueryTemplate = REPLACE(@sQueryTemplate, '@tblname', @sToDoTableName);
                SET @sQueryTemplate = REPLACE(@sQueryTemplate, '@custrid', @sToDoRefCol);
                SET @sQueryTemplate = REPLACE(@sQueryTemplate, '@upddt', @sUpdDt);

                EXECUTE(@sQueryTemplate);

                SET @sLoopIdx = @sLoopIdx + 1;
            END;


        IF OBJECT_ID('tempdb..#ToDoTableLst') IS NOT NULL
            DROP TABLE #ToDoTableLst;
    END;



GO
