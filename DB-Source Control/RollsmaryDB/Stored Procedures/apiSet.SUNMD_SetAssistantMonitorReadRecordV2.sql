SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUNMD_SetAssistantMonitorReadRecordV2]
    @pADAccount VARCHAR(40),
    @pReadAll   CHAR(1), -- 讀完所有訊息
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
        
        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pADAccount = NULLIF(@pADAccount, '');
        SET @pReadAll = IIF(@pReadAll = 'Y', 'Y', 'N');

        DECLARE @vAssistantMonitorReadLog_DataSet TABLE (
            RowID       BIGINT, -- CRM.dbo.eAdvice.RowID、CRM.dbo.eComplaint.RowID
            wType       VARCHAR(30), -- COMPLAINT（eComplaint）, REQUEST（eAdvice）
            wLogRid     BIGINT  -- CRM.dbo.eAdviceActionLog.RowID、CRM.dbo.eComplaintActionLog.RowID     
        );

        -- SELECT COUNT(1) FROM @vAssistantMonitorReadLog_DataSet;

        IF NULLIF(@pErrMsg, '') IS NULL AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF NULLIF(@pErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.mUsr WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI) -- 區分大小寫
            SET @pErrMsg = N'adAccount doesn''t exist.'

        IF NULLIF(@pErrMsg, '') IS NULL AND @pReadAll = 'Y'
        BEGIN
            DECLARE @vResult TABLE ( wValue XML );
            DECLARE @vXML XML;

            INSERT INTO @vResult
            EXECUTE apiGet.SUNMD_GetComplaintRequestListV2 @pADAccount      = @pADAccount,
                                                            @pIncludeReaded  = 'N', -- 不包括已讀
                                                            @pErrCode        = @pErrCode OUTPUT,
                                                            @pErrMsg         = @pErrMsg OUTPUT;
                
            SET @vXML = (SELECT TOP(1) wValue FROM @vResult);
            
            IF NULLIF(@pErrMsg, '') IS NULL AND @vXML IS NOT NULL
            BEGIN
                INSERT INTO @vAssistantMonitorReadLog_DataSet (
                    RowID,
                    wType,
                    wLogRid
                )
                SELECT DISTINCT RowID   = T.tmp.value('@RowID',     'BIGINT'),
                                wType   = T.tmp.value('@wType',     'VARCHAR(30)'),
                                wLogRid = T.tmp.value('@wLogRid',   'BIGINT')
                FROM @vXML.nodes('ResultLst/Result/ComplaintRequestLst/ComplaintRequest') T(tmp);
            END
        END

        IF NULLIF(@pErrMsg, '') IS NULL AND @pReadAll != 'Y' AND @pXML IS NOT NULL
        BEGIN
            INSERT INTO @vAssistantMonitorReadLog_DataSet (
                RowID,
                wType,
                wLogRid
            )
            SELECT DISTINCT RowID   = T.tmp.value('@RowID',     'BIGINT'),
                            wType   = T.tmp.value('@wType',     'VARCHAR(30)'),
                            wLogRid = T.tmp.value('@wLogRid',   'BIGINT')
            FROM @pXML.nodes('DataSet/Record') T(tmp);
        END

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            DECLARE @vReadLogXML XML;

            SET @vReadLogXML = ( 
                SELECT  wADAccount      = @pADAccount,
                        wTable          = CASE wType WHEN 'COMPLAINT'   THEN 'eComplaint'
                                                     WHEN 'REQUEST'     THEN 'eAdvice'
                                                     WHEN 'ADVICE'          THEN 'eAdvice'
                                                     WHEN 'APPROVAL' THEN 'CreditApplication'
                                                     ELSE '' END,
                        wTableRid       = RowID,
                        wLatestLogRid   = wLogRid
                FROM @vAssistantMonitorReadLog_DataSet 
                WHERE RowID IS NOT NULL 
                    AND wType IS NOT NULL 
                    AND wLogRid IS NOT NULL
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC CRM.spa.SetUserReadLog @pXML       = @vReadLogXML,
                                        @pErrCode   = @pErrCode OUTPUT,
                                        @pErrMsg    = @pErrMsg OUTPUT;
        END

		-- Recal
		DECLARE @vUserXML   XML, @vFigureXML XML , @sNow DATETIME2 = GETDATE()
		SET @vUserXML = ( SELECT wADAccount = @pADAccount FOR XML RAW('Record'), ROOT('DataSet') );
		SET @vFigureXML = ( SELECT wType AS wFunction FROM @vAssistantMonitorReadLog_DataSet FOR XML RAW('Record'), ROOT('DataSet') )

		EXEC spa.SUNMD_SetAssistantMonitorSummary @pUserXML = @vUserXML,                   -- xml
		                                          @pFigureXML = @vFigureXML,                 -- xml
		                                          @pTimeStamp = @sNow -- datetime2(7)
						

    END
GO
