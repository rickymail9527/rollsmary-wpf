SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptGiftTran]
(
	/******    Filters : accountType and categoryCode   *******/
	@pFilterJson	NVARCHAR(MAX) = NULL,
    @pPageSize INT = NULL,
    @pPageNum INT = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    IF @pPageSize = NULL
    BEGIN
        SET @pPageSize = 50
        SET @pPageNum = 1
    END

    DECLARE @pAgentCodeInJson NVARCHAR(MAX),
            @pAgentCodeIn VARCHAR(14),
            @pIssuedFrom DATETIME2(7),
            @pIssuedTo DATETIME2(7),
            @pRedeemedFrom DATETIME2(7),
            @pRedeemedTo DATETIME2(7),
            @pCancelledFrom DATETIME2(7),
            @pCancelledTo DATETIME2(7),
            @pGiftStatus VARCHAR(20),
            @pGiftTicketRID BIGINT,
            @pGiftTranNo VARCHAR(8),
            @pFollowedBy BIGINT

    SELECT
        @pAgentCodeIn = AgentCodeIn,
        @pIssuedFrom = IssuedFrom,  
        @pIssuedTo = IssuedTo,  
        @pRedeemedFrom = RedeemedFrom,  
        @pRedeemedTo = RedeemedTo,  
        @pCancelledFrom = CancelledFrom,  
        @pCancelledTo = CancelledTo,  
        @pGiftStatus = GiftStatus,  
        @pGiftTicketRID = GiftTicketRID, 
        @pGiftTranNo = GiftTranNo,  
        @pFollowedBy = FollowedBy
    FROM OPENJSON(@pFilterJson)
    WITH (
        AgentCodeIn VARCHAR(14),
        IssuedFrom DATETIME2(7),
        IssuedTo DATETIME2(7),
        RedeemedFrom DATETIME2(7),
        RedeemedTo DATETIME2(7),
        CancelledFrom DATETIME2(7),
        CancelledTo DATETIME2(7),
        GiftStatus VARCHAR(20),
        GiftTicketRID BIGINT,
        GiftTranNo VARCHAR(8),
        FollowedBy BIGINT
    )

    SELECT 
        -- Agent, 戶口
        AgentCodeIn= a.AgentCodeIn,
        AgentSex = a.Sex, 
        AgentCName = a.CName,
        AgentEName = a.EName,
        AgentNickName = a.NickName,
        AgentCodeDisplay = a.AgentCodeDisplay,
        AgentCodeOld = a.AgentCodeOld, 
        AgentAcctType = a.AccountType, 
        AgentAcctTypeDesc = a.AccountTypeDesc, 
        AgentMthAcctType = CAST('' AS VARCHAR(30)),
        AgentMthAcctTypeDesc = CAST('' AS NVARCHAR(30)),

        -- Gift Ticket, 禮遇劵
        GiftTicketRID = gs.GiftTicketRID,
        GiftTicketName =  ISNULL(CONCAT(translation.Name,CASE WHEN ISNULL( acctType2.Title,'')='' THEN '' ELSE CONCAT('-', acctType2.Title) END) , ''),
        CategoryCode = gs.CategoryCode,
        CategoryCodeDesc = categoryDesc.Title,
        GiftTicketCode = gt.Code,

        -- Deatil
        RowID = gtran.RowID,
        GiftTranNo = gtran.GiftTranNo,

        -- 獲得時身份
        IssuedAccountType = gs.IssuedAccountType,
        IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),

        -- 獲得方式
        AcquiredSource = gs.AcquiredSource,
        AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),
        
        -- 使用時間
        CrtTimestamp = gtran.CrtTimestamp,

        -- 兌換時間
        RedeemedDT = redeemedHis.LogDT,
        RedeemedRemark = redeemedHis.Remark,

        
        CancelledDT = cancelledHis.LogDT,
        CancelledRemark = cancelledHis.Remark,

        -- 狀態
        GiftStatus = gtran.GiftStatus,

        -- 完成人
        CompletedBy = gtran.UpdBy,
        CompletedByCName = completedUsr.wCName,

        -- 跟進人
        FollowedBy = gtran.FollowedBy,
        FollowedByCName = followedUsr.wCName,
        FollowedRemark = gtran.FollowedRemark,
        -- 跟進時間
        FollowedDT = gtran.FollowedDT,
        
        DeletedRemark = DeletedHis.Remark,

        -- 客人兌換
        IsSfAppUser = IIF((SELECT TOP 1 1 FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'GIFT_SFAPP_USERID' AND [wValue] = CONVERT(varchar(20), gtran.CrtBy)) IS NOT NULL, CONVERT(BIT, 'true'), CONVERT(BIT, 'false'))

    INTO #tmp_Dataset
    FROM dbo.GiftTran gtran
    INNER JOIN dbo.GiftSummary gs ON gs.RowID = gtran.GiftSummaryRID
    INNER JOIN dbo.GiftTicket gt ON gt.RowID = gtran.GiftTicketRID
    LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode = gs.CategoryCode AND categoryDesc.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode = gs.IssuedAccountType AND acctType.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'	      	
    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode = gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
    LEFT JOIN RollsMary.dbo.mUsr completedUsr ON completedUsr.RowID = gtran.UpdBy  
    LEFT JOIN RollsMary.dbo.mUsr followedUsr ON followedUsr.RowID = gtran.FollowedBy  
    OUTER APPLY (
        SELECT TOP 1 *
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.RefRID = gtran.RowID
        AND his.GiftStatus = 'ISSUED'
    ) issuedHis
    OUTER APPLY (
        SELECT TOP 1 *
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.RefRID = gtran.RowID
        AND his.GiftStatus = 'REDEEMED'
    ) redeemedHis
    OUTER APPLY (
        SELECT TOP 1 *
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.RefRID = gtran.RowID
        AND (his.GiftStatus = 'CANCELLED' OR his.GiftStatus = 'CANCEL_REDEEMED')
    ) cancelledHis
    OUTER APPLY (
        SELECT TOP 1 *
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.RefRID = gtran.RowID
        AND his.GiftStatus = 'DELETED'
    ) DeletedHis
    OUTER APPLY (
        SELECT TOP 1 * 
        FROM dbo.GiftTicketTranslation gtt
        WHERE gtt.GiftTicketRID = gs.GiftTicketRID
        AND gtt.LanguageCode = 'zh-TW'
    ) translation
    OUTER APPLY(
        SELECT TOP 1 
            a.RowID,
            a.wCompNo AS CompNo,
            a.wCageCodeIn AS CageCodeIn,
            a.wAgentCode AS AgentCode,
            a.wAgentCodeIn AS AgentCodeIn,
            a.wAgentCode_Src AS AgentCodeSrc,
            a.wAgentCode_Old AS AgentCodeOld,
            a.wAgentCode_Display AS AgentCodeDisplay,
            a.wCName AS CName,
            a.wEName AS EName,
            a.wNickName AS NickName,
            a.wSex AS Sex,
            a.wAccountType AS AccountType,
            lookup.Title AS AccountTypeDesc
        FROM [RollsMary].dbo.mAgent a
        LEFT JOIN dbo.LookUpItem lookup ON lookup.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lookup.RecCode = a.wAccountType AND lookup.RecStatus = 'A'
        WHERE a.wType = 'AGENT'
        AND a.wAgentCodeIn = gs.AgentCodeIn
    ) a
    WHERE gs.RecStatus = 'A' 
    AND gtran.RecStatus = 'A'
    AND (@pAgentCodeIn IS NULL OR gtran.AgentCodeIn = @pAgentCodeIn)
    AND (@pIssuedFrom IS NULL OR gtran.CrtTimestamp >= @pIssuedFrom)
    AND (@pIssuedTo IS NULL OR gtran.CrtTimestamp  <= @pIssuedTo)
    AND (@pRedeemedFrom IS NULL OR redeemedHis.LogDT >= @pRedeemedFrom)
    AND (@pRedeemedTo IS NULL OR redeemedHis.LogDT <= @pRedeemedTo)
    AND (@pCancelledFrom IS NULL OR cancelledHis.LogDT >= @pCancelledFrom)
    AND (@pCancelledTo IS NULL OR cancelledHis.LogDT <= @pCancelledTo)
    AND (@pGiftStatus IS NULL OR gtran.GiftStatus = @pGiftStatus)
    AND (@pGiftTicketRID IS NULL OR gtran.GiftTicketRID = @pGiftTicketRID)
    AND (@pGiftTranNo IS NULL OR gtran.GiftTranNo = @pGiftTranNo)
    AND (@pFollowedBy IS NULL OR gtran.FollowedBy = @pFollowedBy)
    
    -- OFFSET ((@pPageNum - 1) * @pPageSize) ROWS FETCH NEXT @pPageSize ROWS ONLY

    CREATE TABLE #sTmp_Rpt_AgentAccountType(
        wAgentCodeIn VARCHAR(15),
        wAgentAccountType VARCHAR(10),
        wSnapShotAccountType VARCHAR(10),
        wLastUpdateAccountType VARCHAR(10),
        wMthEndAccountType VARCHAR(10)
    )

    SET @pAgentCodeInJson = (SELECT DISTINCT AgentCodeIn FROM #tmp_Dataset FOR JSON PATH)

    IF @pAgentCodeInJson <> '[]' AND @pAgentCodeInJson IS NOT NULL 
    BEGIN
        INSERT INTO #sTmp_Rpt_AgentAccountType 
        EXEC [spq].[GetMthEndAccountType] @pAgentCodeInJson
    END

    UPDATE tmp SET tmp.AgentMthAcctType = aType.wMthEndAccountType, AgentMthAcctTypeDesc = ISNULL(acctType.Title, '')
    FROM #tmp_Dataset tmp
    INNER JOIN #sTmp_Rpt_AgentAccountType aType ON tmp.AgentCodeIn = aType.wAgentCodeIn
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  aType.wMthEndAccountType AND acctType.RecStatus = 'A'
    
    SELECT * FROM #tmp_Dataset
    ORDER BY CrtTimestamp DESC

    DROP TABLE IF EXISTS #sTmp_Rpt_AgentAccountType
    DROP TABLE IF EXISTS #tmp_Dataset
END
GO
