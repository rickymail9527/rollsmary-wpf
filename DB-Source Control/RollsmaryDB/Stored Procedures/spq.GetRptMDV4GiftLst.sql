SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4GiftLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 10
           g.wDate,
           g.wCurrCode,
           ISNULL(g.wAmount, 0) AS wAmount,
           md.wCName AS wReqDeptCdCName,
           g.wRecipient,
           ml1.wTitle AS wType,
           ml2.wTitle AS wSubType,
           g.wIsReceived,
           g.wRemark
    FROM CRM.dbo.eGift AS g
    LEFT JOIN dbo.mDepartment AS md
        ON md.wCode = g.wReqDeptCd
           AND md.wUserLineGrp = ''
    LEFT JOIN CRM.dbo.mLookUp AS ml1
        ON g.wType = ml1.wCode
           AND ml1.wType = 'GIFT_TYPE'
           AND ml1.wStatus = 'A'
           AND ml1.wLangCd = 'zh-tw'
    LEFT JOIN CRM.dbo.mLookUp AS ml2
        ON g.wType = ml2.wParentCode
           AND g.wSubType = ml2.wCode
           AND ml2.wType = 'GIFT_SUB_TYPE'
           AND ml2.wStatus = 'A'
           AND ml2.wLangCd = 'zh-tw'
    WHERE g.wStatus = 'A'
          AND g.wReqAgentCodeIn = @pAgentCodeIn
    ORDER BY g.wDate DESC;
END;

GO
