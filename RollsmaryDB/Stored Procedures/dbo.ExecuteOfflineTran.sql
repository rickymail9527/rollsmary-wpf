SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[ExecuteOfflineTran]
    (
      @pDBName VARCHAR(50) ,
      @pSPName VARCHAR(100) ,
      @pParamStr NVARCHAR(MAX) ,
      @pShowStr CHAR(1) = 'N' ,
      @pTranRID BIGINT ,
      @pCompNo INT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT,
	 @pRollTranRID BIGINT = 0 OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;

     --result set
        --DECLARE @sReturnRowID TABLE ( RowID BIGINT );     
        --SELECT  *
        --FROM    @sReturnRowID;
        --    RETURN;
     --end result 

        SET @pDBName = ISNULL(@pDBName, 'RollsMary');

    -- Insert statements for procedure here
        DECLARE @sDBSql NVARCHAR(1000) = '' ,
            @sDBID VARCHAR(10) = CAST(DB_ID(@pDBName) AS VARCHAR(10)) ,
            @sSchema VARCHAR(10) ,
            @sParamStr NVARCHAR(MAX) = '' ,
            @sSqlStr NVARCHAR(MAX) ,
            @sSPName VARCHAR(50) ,
            @sBeginTranCount INT = 0 ,
            @sOfflineTranLogXML XML ,
            @sParmDefinition VARCHAR(500);

        SET @sBeginTranCount = @@trancount;

        DECLARE @sOfflineTranLog TABLE
            (
              RowID BIGINT ,
              wTranRID BIGINT ,
              wStatus CHAR(1) ,
              wStartDateTime DATETIME2 ,
              wEndDateTime DATETIME2 ,
              wRemark NVARCHAR(500) ,
              RecordState VARCHAR(1)
            );

        DECLARE @sParamTb TABLE
            (
              [wSchema] NVARCHAR(128) ,
              [SPName] NVARCHAR(128) ,
              [Parameter_Name] NVARCHAR(128) ,
              [ParamName] NVARCHAR(4000) ,
              [wType] NVARCHAR(128) ,
              [Length] SMALLINT ,
              [Prec] INT ,
              [Scale] INT ,
              [Param_order] INT ,
              [Collation] NVARCHAR(128) ,
              [IsOutput] VARCHAR(1)
            );

        BEGIN TRY
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            INSERT  INTO @sOfflineTranLog
                    ( RowID ,
                      wTranRID ,
                      wStatus ,
                      wStartDateTime ,
                      wEndDateTime ,
                      wRemark ,
                      RecordState
		          )
                    SELECT  0 ,
                            @pTranRID ,
                            'C' ,
                            SYSDATETIME() ,
                            NULL ,
                            'Success' ,
                            'I';

            SET @sDBSql = 'SELECT 
		   OBJECT_SCHEMA_NAME(OBJECT_ID,' + @sDBID + ') AS wSchema
		   ,OBJECT_NAME(OBJECT_ID,' + @sDBID + ') AS SPName
		   ,name AS Parameter_Name
		   ,REPLACE(name,''@'','''') AS ParamName
		   ,type_name(user_type_id) AS wType
		   ,max_length AS Length
		   ,case when type_name(system_type_id) = ''uniqueidentifier'' 
		   then precision  
		   else OdbcPrec(system_type_id, max_length, precision) end AS Prec
		   ,OdbcScale(system_type_id, scale) AS Scale
		   ,parameter_id AS Param_order
		   ,convert(sysname, 
		   case when system_type_id in (35, 99, 167, 175, 231, 239)  
		   then ServerProperty(''collation'') end) AS Collation
		   ,CASE WHEN is_output = 1 THEN ''Y'' ELSE ''N'' END AS IsOutput
		   FROM ' + @pDBName
                + '.sys.parameters WHERE OBJECT_NAME(OBJECT_ID,' + @sDBID
                + ') = ''' + @pSPName + '''
		   AND OBJECT_SCHEMA_NAME(OBJECT_ID,' + @sDBID + ') != ''test''';   

            INSERT  INTO @sParamTb
                    EXEC sp_executesql @sDBSql;

            SELECT  *
            FROM    @sParamTb;

				 ;
            WITH    cte_ParamValue
                      AS ( SELECT   [key] AS wParamName ,
                                    [value] AS wParamValue
                           FROM     OpenJson(REPLACE(REPLACE(REPLACE(@pParamStr,
                                                              '[{', '{'), '}]',
                                                             '}'), '"\u0000"',
                                                     'null'))
                         )
                SELECT  ROW_NUMBER() OVER ( ORDER BY sp.Param_order ) AS RowID ,
                        *
                INTO    #sSPwithValue
                FROM    @sParamTb sp
                        LEFT JOIN cte_ParamValue pv ON sp.ParamName = pv.wParamName COLLATE SQL_Latin1_General_CP1_CI_AS
                WHERE   SPName = @pSPName;

				 --Update Null ParamName
				 ;
            WITH    cte_ParamValue
                      AS ( SELECT   [key] AS wParamName ,
                                    [value] AS wParamValue
                           FROM     OpenJson(REPLACE(REPLACE(REPLACE(@pParamStr,
                                                              '[{', '{'), '}]',
                                                             '}'), '"\u0000"',
                                                     'null'))
                         ),
                    cte_ParamValue_join
                      AS ( SELECT   pv.*
                           FROM     cte_ParamValue pv
                                    LEFT JOIN #sSPwithValue spv ON pv.wParamName = spv.wParamName
                           WHERE    spv.RowID IS NULL
                         ),
                    cte_NewParamValue
                      AS ( SELECT   'p' + SUBSTRING(wParamName, 2,
                                                    LEN(wParamName) - 1) AS wParamName ,
                                    wParamValue
                           FROM     cte_ParamValue_join
                         )
                UPDATE  spv
                SET     spv.wParamName = npv.wParamName ,
                        spv.wParamValue = npv.wParamValue
                FROM    #sSPwithValue spv
                        LEFT JOIN cte_NewParamValue npv ON spv.ParamName = npv.wParamName COLLATE SQL_Latin1_General_CP1_CI_AS
                WHERE   spv.wParamName IS NULL; 

				 --SELECT * FROM @sParamTb
				 --SELECT * FROM #sSPwithValue
	
            SELECT  @sSchema = [wSchema] ,
                    @sParamStr = @sParamStr
                    + CASE WHEN @sParamStr <> '' THEN ','
                           ELSE ''
                      END + Parameter_Name + '='
                    + CASE WHEN wParamValue IS NOT NULL
                                AND wType IN ( 'nvarchar' )
                                AND Parameter_Name != '@pRollTranRID'
                           THEN 'N'
                           WHEN Parameter_Name != '@pRollTranRID' THEN ''
                           ELSE Parameter_Name + ' OUTPUT'
                      END
                    + CASE WHEN wParamValue IS NOT NULL
                                AND wType IN ( 'varchar', 'nvarchar', 'char',
                                               'datetime', 'datetime2', 'date' )
                                AND Parameter_Name != '@pRollTranRID'
                           THEN ''''
                           WHEN Parameter_Name != '@pRollTranRID' THEN ''
                      END
                    + CASE WHEN wParamValue IS NULL
                                AND Parameter_Name != '@pRollTranRID'
                           THEN 'NULL'
                           WHEN wType IN ( 'datetime' )
                                AND Parameter_Name != '@pRollTranRID'
                           THEN FORMAT(CONVERT(DATETIME2, wParamValue),
                                       'yyyy-MM-dd HH:mm:ss')
                           WHEN Parameter_Name != '@pRollTranRID'
                           THEN wParamValue
                      END
                    + CASE WHEN wParamValue IS NOT NULL
                                AND wType IN ( 'varchar', 'nvarchar', 'char',
                                               'datetime', 'datetime2', 'date' )
                                AND Parameter_Name != '@pRollTranRID'
                           THEN ''''
                           ELSE ''
                      END
            FROM    #sSPwithValue;

		  --Set Output Parameter
            SET @sParmDefinition = N'@pRollTranRID BIGINT OUTPUT';
		  --Set Output Parameter

		  --SELECT @sParamStr

            SET @sSqlStr = N'EXEC ' + @pDBName + '.' + @sSchema + '.'
                + @pSPName + N' ' + @sParamStr;

            IF @pShowStr = 'Y'
                BEGIN
                    SELECT  @sSqlStr;
                END;
	
            --EXEC sp_executesql @sSqlStr; 

            EXEC sp_executesql @sSqlStr, @sParmDefinition,
                @pRollTranRID = @pRollTranRID OUTPUT; 

		  --Handle Log
            UPDATE  @sOfflineTranLog
            SET     wEndDateTime = SYSDATETIME()
            WHERE   wTranRID = @pTranRID;

            SET @sOfflineTranLogXML = ( SELECT  RowID ,
                                                wTranRID ,
                                                wStatus ,
                                                wStartDateTime ,
                                                wEndDateTime ,
                                                wRemark ,
                                                RecordState
                                        FROM    @sOfflineTranLog
                                      FOR
                                        XML RAW('Record') ,
                                            ROOT('DataSet')
                                      );

            EXEC spa.SetOfflineTranLog @sOfflineTranLogXML, @pCompNo, 0,
                @pErrCode, @pErrMsg;

            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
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
                    IF @xstate != 0
                        ROLLBACK;

				--Handle Log
                    UPDATE  @sOfflineTranLog
                    SET     wStatus = 'O',
					   wEndDateTime = SYSDATETIME() ,
                            wRemark = 'Failed'
                    WHERE   wTranRID = @pTranRID;

                    SET @sOfflineTranLogXML = ( SELECT  RowID ,
                                                        wTranRID ,
                                                        wStatus ,
                                                        wStartDateTime ,
                                                        wEndDateTime ,
                                                        wRemark ,
                                                        RecordState
                                                FROM    @sOfflineTranLog
                                              FOR
                                                XML RAW('Record') ,
                                                    ROOT('DataSet')
                                              );

                    EXEC spa.SetOfflineTranLog @sOfflineTranLogXML, @pCompNo,
                        0, @pErrCode, @pErrMsg;
                END;
            ELSE
                THROW;
                      
        END CATCH;

        IF OBJECT_ID('tempdb..#sSPwithValue') IS NOT NULL
            DROP TABLE #sSPwithValue;
    END;
GO
