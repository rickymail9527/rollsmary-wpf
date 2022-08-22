SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetQueProcsPurchaseReminderSMSCRM]
	/*
		EXEC spa.SetQueProcsPurchaseReminderSMSCRM  --每日10: 00 am 發出
	*/
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
		IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT; 
        DECLARE @vXML XML ,
            @sDefaultMainCompNo INT ,
            @vUserId BIGINT ,
            @sDateTime DATETIME2(7);
    
        SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01');
	        
        SELECT TOP 1
                @vUserId = RowID
        FROM    mUsr
        WHERE   wUsrId = 'SYSTEM'; 

        SET @sDateTime = DATEADD(DAY, 60, SYSDATETIME());
            
        WITH tmp AS(
                    SELECT wPurchaseRid,SUM(wQty) AS wQty FROM CRM.dbo.eStockInventory GROUP BY wPurchaseRid HAVING SUM(wQty)>0
             ) ,
             cteSMSList
                  AS ( SELECT   p.RowID ,
                                ( CASE WHEN wWrittenLang = 'ENG' THEN 'en-US'
                                       WHEN wWrittenLang = 'CHN' THEN 'zh-CN'
                                       WHEN wWrittenLang = 'HKG' THEN 'zh-TW'
                                       WHEN wWrittenLang = 'JPN' THEN 'en-US'
                                       WHEN wWrittenLang = 'KOR' THEN 'ko-KO'
                                       WHEN wWrittenLang = 'TH' THEN 'en-US'
                                       ELSE 'zh-CN'
                                  END ) AS wLangCd
                       FROM     CRM.dbo.ePurchase p
                                INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn=p.wAgentCodeIn
                                INNER JOIN tmp t ON t.wPurchaseRid = p.RowID
                       WHERE    p.wPurchaseStatus='COMPLETE'
                                AND p.wMaturityDate = (CAST(FORMAT(@sDateTime, 'yyyy-MM-dd') + ' 00:00:00' AS DATETIME2))
                                AND NOT EXISTS ( SELECT 1
                                                 FROM   CRM.dbo.mAgentSMSPreference m
                                                 WHERE  m.wAgentCodeIn = p.wAgentCodeIn
                                                        AND m.wSmsType = 'SMS_CRM_PURCHASE_REMINDER'
                                                        AND m.wIsIgnore = 'Y' )
                     )
            SELECT  @vXML = ( SELECT    @sDefaultMainCompNo AS wCompNo ,
                                        'PURCHASEREMINDERSMSCRM' AS wProcsType ,
                                        'CRM.spq.GetSMSPurchase_Reminder' AS wSpName ,
                                        ( '@pRowID=' + CAST(RowID AS VARCHAR) + ', ' +'@pSendType='+ CAST(1 AS VARCHAR) + ', '+ '@pGuid=''''' +', '+ '@pLangCd='+ ''''+CAST(wLangCd AS VARCHAR)+'''') AS wSpParam ,
                                        @vUserId AS wUpdBy
                              FROM      cteSMSList
                            FOR
                              XML RAW('Record') ,
                                  ROOT('DataSet')
                            );


	--select @vXML
        EXEC [spa].[SetQueProcs] '', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;
        IF @pErrCode <> 0
            RAISERROR (@pErrMsg, 16, 1);

    END;



GO
