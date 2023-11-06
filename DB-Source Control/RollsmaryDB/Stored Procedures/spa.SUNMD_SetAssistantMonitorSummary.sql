SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SUNMD_SetAssistantMonitorSummary]
    @pUserXML       XML,
    @pFigureXML     XML,
    @pTimeStamp     DATETIME2(7)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sBeginTranCount		INT				= 0,
				@sURL					NVARCHAR(1000),
                @sApiName				NVARCHAR(100),
                @sMainCompNo			INT = 10;

        SET @pTimeStamp = ISNULL(@pTimeStamp, GETDATE());

        SET @sApiName = 'CRM_Api_SunPeopleAssistantMonitorSummary';
        SET @sURL = (SELECT TOP(1) wValue FROM dbo.mSysTable WHERE wItemCode = 'ASSISTANTMONITORSUMMARY_SUNPEOPLE_URL_V2');

        -- 2019-05-09: OP#28719
        --------------------------------------------------------------------------------------
        IF NULLIF(@sURL, '') IS NOT NULL
        BEGIN
            DECLARE @vResultXML XML;

            CREATE TABLE #vAssistantMonitorSummarResult (
                wADAccount  VARCHAR(40), 
                wFunction   NVARCHAR(100), 
                wCount      INT NOT NULL,
                PRIMARY KEY(wADAccount, wFunction)
            );            

			SET @sBeginTranCount = @@trancount;

			BEGIN TRY
				-- Try to make the transaction scope as small as possible to reduce locking

				IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

				EXEC spq.SUNMD_GetAssistantMonitorSummaryV2 @pUserXML, @pFigureXML, @vResultXML OUTPUT;

				INSERT INTO #vAssistantMonitorSummarResult (
					wADAccount,
					wFunction,
					wCount
				)
				SELECT  wADAccount  = T.tmp.value('@wADAccount',    'VARCHAR(40)'),
						wFunction   = T.tmp.value('@wFunction',     'NVARCHAR(100)'),
						wCount      = T.tmp.value('@wCount',        'INT')
				FROM @vResultXML.nodes('DataSet/Record') T(tmp)

				BEGIN -- Insert Into dbo.eAssistantMonitorSummary
					BEGIN -- Update existing records
						UPDATE eams
						SET eams.wCount = sd.wCount,
							eams.wUpdDT = @pTimeStamp
						FROM dbo.eAssistantMonitorSummary         AS eams
						INNER JOIN #vAssistantMonitorSummarResult AS sd
							ON sd.wADAccount = eams.wADAccount
							   AND sd.wFunction = eams.wFunction;
					END

					BEGIN -- Insert new record
						INSERT INTO dbo.eAssistantMonitorSummary
						(
							wADAccount,
							wFunction,
							wCount
						)
						SELECT sd.wADAccount,
							   sd.wFunction,
							   sd.wCount
						FROM #vAssistantMonitorSummarResult AS sd
						WHERE NOT EXISTS
						(
							SELECT 1
							FROM dbo.eAssistantMonitorSummary AS eams
							WHERE eams.wADAccount = sd.wADAccount
								  AND eams.wFunction = sd.wFunction
						);
					END					
				END

				IF EXISTS (SELECT 1 FROM #vAssistantMonitorSummarResult)
				BEGIN
					DECLARE @sPostData NVARCHAR(MAX);
                
					DECLARE @sAPILogRtnCode INT,
							@sAPILogErrMsg NVARCHAR(200);

					SET @sPostData = CONCAT(
						'{', 
							'"token":"4f022cc8c8b0cb221f4082b7cb2d750a",',
							'"timestamp":"', FORMAT(DATEADD(HOUR, DATEDIFF(HOUR, GETDATE(), GETUTCDATE()), @pTimeStamp), 'yyyy-MM-dd HH:mm:ss.fffffff'), '",', -- utc
							'"affectedUsers":', CONCAT('[', STUFF((SELECT CONCAT(',', '{', '"adAccount":"', wADAccount , '","function":"', wFunction, '","value":', CONVERT(VARCHAR, wCount), '}') FROM #vAssistantMonitorSummarResult FOR XML PATH('')), 1, 1, N''), ']'), 
						'}'
					);

					EXEC spa.WriteApiLog @pCompNo = @sMainCompNo, @pApiName = @sApiName, @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
				END

				IF @sBeginTranCount = 0
				   AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

			END TRY
			BEGIN CATCH
				DECLARE @sErrorNum          INT,
						@sCatchErrorMessage NVARCHAR(4000),
						@xstate             INT,
						@sProcedureName     VARCHAR(100),
						@sRtnCodeLog        INT,
						@sErrMessageLog     NVARCHAR(4000),
						@sErrMsg			NVARCHAR(200);

				SELECT @sErrorNum          = ERROR_NUMBER(),
					   @sCatchErrorMessage = ERROR_MESSAGE(),
					   @xstate             = XACT_STATE(),
					   @sProcedureName     = OBJECT_NAME(@@PROCID);

				SET @sErrMsg = CONCAT(@sErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

				IF @sBeginTranCount = 0
				   AND
				   (
					   @xstate = 1
					   OR @xstate = -1
				   )
				BEGIN
					-- transaction created within this sp
					ROLLBACK;
				END;

				-- Write Log
				EXEC spa.WriteErrorLog 99,
									   99,
									   @sProcedureName,
									   @sErrMsg,
									   @sRtnCodeLog OUTPUT,
									   @sErrMessageLog OUTPUT;
			END CATCH;
			
        END

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
        --------------------------------------------------------------------------------------

        -- 2019-05-09：SQL沒有問題，只是OP#28719改為直接推送結果
        --------------------------------------------------------------------------------------
        /*
        CREATE TABLE #vUser (
            RowNum  INT IDENTITY(1, 1),
            wADAccount VARCHAR(40) NOT NULL, 
            PRIMARY KEY(wADAccount)
        );

        CREATE TABLE #vFigure (
            wFunction VARCHAR(100) NOT NULL
        );

        IF @pUserXML IS NOT NULL
        BEGIN
            INSERT INTO #vUser(wADAccount)
            SELECT DISTINCT tmp.wADAccount FROM (
                SELECT wADAccount = T.tmp.value('@wADAccount',  'VARCHAR(40)')
                FROM @pUserXML.nodes('/DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wADAccount, '') IS NOT NULL;
        END

        IF @pFigureXML IS NOT NULL
        BEGIN
            INSERT INTO #vFigure
            SELECT DISTINCT wFunction FROM (
                SELECT wFunction = T.tmp.value('@wFunction', 'NVARCHAR(100)')
                FROM @pFigureXML.nodes('/DataSet/Record') T(tmp)
            ) tmp WHERE NULLIF(tmp.wFunction, '') IS NOT NULL;
        END

        -- 獲取每一個ADAccount的情況
        -- 2019-04-11: 改為只需要通知哪個ADAccount有變動
        -------------------------------------------------------------------------------
        --CREATE TABLE #vResult (
        --    wFunctions  NVARCHAR(100) NOT NULL, 
        --    wCount      INT NOT NULL 
        --);

        --CREATE TABLE #vSummaryResult(
        --    wADAccount  NVARCHAR(40),
        --    wCount      INT
        --);

        --DECLARE @sRuningIndex INT,
        --        @sRecCount     INT,
        --        @sADAccount    VARCHAR(40),
        --        @sFunctions    VARCHAR(100),
        --        @sFigureXML    XML;
                        
        --DECLARE @pErrCode INT,
        --        @pErrMsg NVARCHAR(200);

        --SET @sFunctions = 'complaint/request';
        --SET @sFigureXML = CONCAT('<DataSet>', '<Record wFunctions="', @sFunctions ,'"/>', '</DataSet>');

        --SET @sRuningIndex = 1;
        --SET @sRecCount = (SELECT COUNT(1) FROM #vUser);
                
        --WHILE @sRuningIndex <= @sRecCount
        --BEGIN
        --    SET @sADAccount = (SELECT TOP(1) wADAccount FROM #vUser WHERE RowNum = @sRuningIndex);
                  
        --    -- 須清空臨時表
        --    DELETE FROM #vResult;
        --    INSERT INTO #vResult 
        --    EXEC apiGet.SUNMD_GetAssistantMonitorSummary @pADAccount = @sADAccount,       -- varchar(40)
        --                                                 @pFigureXML = @sFigureXML,       -- xml
        --                                                 @pErrCode   = @pErrCode OUTPUT,  -- int
        --                                                 @pErrMsg    = @pErrMsg  OUTPUT   -- nvarchar(200)

        --    IF EXISTS (SELECT 1 FROM #vResult)
        --    BEGIN
        --        INSERT INTO #vSummaryResult
        --        SELECT  wADAccount = @sADAccount,
        --                wCount = (SELECT SUM(wCount) FROM #vResult);
        --    END

        --    SET @sRuningIndex = @sRuningIndex + 1;
        --END
        -------------------------------------------------------------------------------

        -- 2019-04-11: 改為只需要通知哪個ADAccount有變動
        -------------------------------------------------------------------------------
        CREATE TABLE #vSummaryResult(
            wADAccount  NVARCHAR(40),
            wFunction   VARCHAR(50)
        );

        INSERT INTO #vSummaryResult
        SELECT tm.wADAccount, f.wFunction
        FROM #vUser tm
        CROSS JOIN #vFigure f
        WHERE NULLIF(tm.wADAccount, '') IS NOT NULL
            AND NULLIF(f.wFunction, '') IS NOT NULL;
        -------------------------------------------------------------------------------

        IF EXISTS (SELECT 1 FROM #vSummaryResult)
        BEGIN
            DECLARE @sPostData NVARCHAR(MAX);
                
            DECLARE @sAPILogRtnCode INT,
                    @sAPILogErrMsg NVARCHAR(200);

            SET @sPostData = CONCAT(
                '{', 
                    '"token":"4f022cc8c8b0cb221f4082b7cb2d750a",',
                    '"timestamp":"', FORMAT(DATEADD(HOUR, DATEDIFF(HOUR, GETDATE(), GETUTCDATE()), @pTimeStamp), 'yyyy-MM-dd HH:mm:ss.fffffff'), '",', -- utc
                    '"affectedUsers":', CONCAT('[', STUFF((SELECT CONCAT(',', '{', '"adAccount":"', wADAccount , '","function":"', wFunction, '"}') FROM #vSummaryResult FOR XML PATH('')), 1, 1, N''), ']'), 
                '}'
            );

            IF NULLIF(@sURL, '') IS NOT NULL
                EXEC spa.WriteApiLog @pCompNo = @sMainCompNo, @pApiName = @sApiName, @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
        END

        IF OBJECT_ID('tempdb..#vUser') IS NOT NULL
                DROP TABLE #vUser;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

        IF OBJECT_ID('tempdb..#vFigure') IS NOT NULL
            DROP TABLE #vFigure;

        IF OBJECT_ID('tempdb..#vSummaryResult') IS NOT NULL
            DROP TABLE #vSummaryResult;
        */
    END
GO
