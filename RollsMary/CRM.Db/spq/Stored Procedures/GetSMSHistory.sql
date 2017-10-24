CREATE PROCEDURE [spq].[GetSMSHistory]
    @pReferRowID BIGINT ,
    @pSMSType VARCHAR(50)
AS
    BEGIN
        SET NOCOUNT ON;
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  

        SELECT  sm.RowID ,
                sm.wRefRowID ,
                sm.wLang ,
                sm.wMessage ,
                s.wType ,
                s.wSendType ,
                sd.wTel ,
                sd.wSendDateTime ,
                sd.wStatus
        FROM    [RollsMary].[dbo].[eSMS] AS s
                INNER JOIN [RollsMary].[dbo].[eSMSMessage] AS sm ON s.RowID = sm.wRefRowID
                LEFT JOIN [RollsMary].[dbo].[eSMSDtl] AS sd ON sm.wRefRowID = sd.wRefRowID
                                                              AND sm.wLang = sd.wLang
        WHERE   s.wReferRid = @pReferRowID
                AND s.wType LIKE @pSMSType + '%'
                AND s.wType NOT LIKE '%REMINDER';                   
    END;