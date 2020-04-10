SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSRelatedBorrowerIOU]
(@pCustCName AS NVARCHAR(30))
AS
BEGIN
    SET NOCOUNT ON;

    -- 9. 客人名exclude以下情況:    2字 - [*總], [*哥], [*姐]    3/4字 - [*先生], [*小姐], [*老闆]
    IF (
           LEN(@pCustCName) <= 2
           AND
           (
               @pCustCName LIKE N'%總'
               OR @pCustCName LIKE N'%哥'
               OR @pCustCName LIKE N'%姐'
           )
       )
       OR
       (
           LEN(@pCustCName) <= 4
           AND
           (
               @pCustCName LIKE N'%先生'
               OR @pCustCName LIKE N'%小姐'
               OR @pCustCName LIKE N'%老闆'
           )
       )
    BEGIN
        SET @pCustCName = '';
    END;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    WITH cteAllIOU AS
    (
        SELECT mai.wAgentCodeIn,
               eit.wRefNo,
               mc.wCustCName,
               eit.wTranType,
               mai.wOutstandingHKD,
               CASE
                   WHEN mai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                   ELSE DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
               END AS wDayPassed
        FROM RollsMary.dbo.mAgentIOU       AS mai
        INNER JOIN RollsMary.dbo.eIOUTran  AS eit
            ON eit.wRefNo = mai.wRefNo
               AND eit.wTranType LIKE '%O%'
               AND mai.wMType = 'IOU'
        INNER JOIN RollsMary.dbo.mCustomer AS mc
            ON mc.RowID = eit.wCustomerRid
        UNION
        SELECT mai.wAgentCodeIn,
               eit.wRefNo,
               mc.wCustCName,
               eit.wTranType,
               mai.wOutstandingHKD,
               CASE
                   WHEN mai.wMType IN ( 'Y', 'F' ) THEN DATEDIFF(DAY, ISNULL(mai.wCheckOutDateTime, mai.wCurDateTime), @sNow) - ISNULL(mai.wCreditDay, 0) + 1
                   ELSE DATEDIFF(DAY, mai.wCurDateTime, @sNow) - ISNULL(mai.wCreditDay, 0) + 1
               END
        FROM RollsMary.dbo.mAgentIOU             AS mai
        INNER JOIN RollsMary.dbo.eSpecialIOUTran AS eit
            ON eit.wRefNo = mai.wRefNo
               AND eit.wTranType LIKE '%O%'
               AND mai.wMType <> 'IOU'
        INNER JOIN RollsMary.dbo.mCustomer       AS mc
            ON mc.RowID = eit.wCustomerRid
    )
    SELECT ma.wAgentCodeIn          AS AgentCodeIn,
           ma.wAgentCode_Display    AS AgentCode_Display,
           ma.wCName                AS AgentCName,
           ma.wNickName             AS AgentNickName,
           iou.wCustCName           AS CustCName,
           SUM(iou.wOutstandingHKD) AS OutstandingHKD,
           MAX(iou.wDayPassed)      AS DayPassed
    FROM cteAllIOU                  AS iou
    INNER JOIN RollsMary.dbo.mAgent AS ma
        ON ma.wAgentCodeIn = iou.wAgentCodeIn
    WHERE iou.wCustCName = @pCustCName
          AND ISNULL(@pCustCName, '') <> ''
    GROUP BY ma.wAgentCodeIn,
             ma.wAgentCode_Display,
             ma.wCName,
             ma.wNickName,
             iou.wCustCName
    ORDER BY OutstandingHKD DESC;
END;

GO
