SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftTranList]
(
	/******    Filters : accountType and categoryCode   *******/
	@pUsrId 	BIGINT = NULL,
	@pFilterJson	NVARCHAR(MAX) = NULL,
    @pPageSize INT = NULL,
    @pPageNum INT = NULL,
    @pSortingJson NVARCHAR(MAX) = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    IF @pPageSize = NULL
    BEGIN
        SET @pPageSize = 30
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
            @pFollowedBy BIGINT,
            @pTotalCnt BIGINT,
            @pCrtTimestampASC BIT,
            @pRedeemedDTASC BIT,
            @pCancelledDTASC BIT,
            @pSFAppUser VARCHAR(100);

    SET @pSFAppUser = (SELECT TOP 1 [wValue] FROM RollsMary.dbo.mSysTable sT WHERE wItemCode = 'GIFT_SFAPP_USERID')

    -- DECLARE @pCurTime  DATETIME2(7)
	-- EXEC @pCurTime = [dbo].[fnUTC8Now]
    IF ISJSON(@pSortingJson) > 0
    BEGIN
        SELECT @pCrtTimestampASC = (
            CASE 
                WHEN [Column] = 'CrtTimestamp' AND [Order] = 'ASC' THEN 1
                WHEN [Column] = 'CrtTimestamp' AND [Order] = 'DESC' THEN 0
                ELSE @pCrtTimestampASC 
            END
        ),
        @pRedeemedDTASC = (
            CASE 
                WHEN [Column] = 'RedeemedDT' AND [Order] = 'ASC' THEN 1
                WHEN [Column] = 'RedeemedDT' AND [Order] = 'DESC' THEN 0
                ELSE @pRedeemedDTASC 
            END
        ),
        @pCancelledDTASC = (
            CASE 
                WHEN [Column] = 'CancelledDT' AND [Order] = 'ASC' THEN 1
                WHEN [Column] = 'CancelledDT' AND [Order] = 'DESC' THEN 0
                ELSE @pCancelledDTASC 
            END
        )
        FROM OPENJSON(@pSortingJson)
        WITH (
            [Column] VARCHAR(50),
            [Order] VARCHAR(10)
        )
    END

    IF ISJSON(@pFilterJson) > 0
    BEGIN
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
    END

    SELECT @pTotalCnt = COUNT(gtran.RowID)
    FROM dbo.GiftTran gtran
    INNER JOIN dbo.GiftSummary gs ON gs.RowID = gtran.GiftSummaryRID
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
    
    ;WITH cteLineGrp AS (
        SELECT mclg.wLineGrp 
        FROM RollsMary.dbo.mCompanyLineGrp mclg
        WHERE mclg.wLineGrp <> ''
        AND mclg.wExpireYearMth = ''
    )
    SELECT 
        -- Agent 
        gs.AgentCodeIn,
        AgentSex = ISNULL(a.wSex, ''), 
        AgentCName = ISNULL(a.wCName, ''),
        AgentEName = ISNULL(a.wEName, ''),
        AgentNickName = ISNULL(a.wNickName, ''),
        AgentCodeDisplay = ISNULL(a.wAgentCode_Display, ''),
        AgentCodeOld = ISNULL(a.wAgentCode_Old, ''), 
        AgentAcctType = ISNULL(a.wAccountType, ''), 
        AgentAcctTypeDesc = ISNULL(lk.Title, ''), 
        AgentMthAcctType = CAST('' AS VARCHAR(30)),
        AgentMthAcctTypeDesc = CAST('' AS NVARCHAR(30)),
		AgentStatus = ISNULL(a.wStatus,''),
        -- Ticket
        gs.GiftTicketRID,
        --GiftTicketName = ISNULL(translation.Name, ''),
		GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
        gs.CategoryCode,
        CategoryCodeDesc = categoryDesc.Title,
        GiftTicketCode = gt.Code,
        -- Join by Usrid
        MatchGiftTicketUserRole = ISNULL(usrRole.HasRights, 0),

        -- Deatil
        gtran.RowID,
        GiftTranNo = gtran.GiftTranNo,
        IssuedAccountType = gs.IssuedAccountType,
        IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),
        gs.AcquiredSource,
        AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),
        gtran.CrtTimestamp,

        RedeemedDT = redeemedHis.LogDT,
        gtran.FollowedDT,
        CancelledDT = cancelledHis.LogDT,
        gtran.GiftStatus,

        CompletedBy = gtran.UpdBy,
        CompletedByCName = completedUsr.wCName,
        gtran.FollowedBy,
        FollowedByCName = followedUsr.wCName,
        gtran.FollowedRemark,
        RedeemedRemark = redeemedHis.Remark,
        CancelledRemark = cancelledHis.Remark,
        DeletedRemark = deletedHis.Remark,

        IsSfAppUser = CONVERT(BIT, IIF((@pSFAppUser = CONVERT(varchar(30), gtran.CrtBy)), 1, 0)),

        TotalCnt = @pTotalCnt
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
	LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn = gs.AgentCodeIn
	LEFT JOIN dbo.LookUpItem lk ON lk.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lk.RecCode = a.wAccountType AND lk.RecStatus = 'A'
    LEFT JOIN (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY his.RefRID ORDER BY his.RowID DESC) AS RowNum
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.GiftStatus = 'ISSUED'
    ) issuedHis ON issuedHis.RefRID = gtran.RowID AND issuedHis.RowNum = 1 
    LEFT JOIN (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY his.RefRID ORDER BY his.RowID DESC) AS RowNum
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.GiftStatus = 'REDEEMED'
    ) redeemedHis ON redeemedHis.RefRID = gtran.RowID AND redeemedHis.RowNum = 1 
    LEFT JOIN (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY his.RefRID ORDER BY his.RowID DESC) AS RowNum
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND (his.GiftStatus = 'CANCELLED' OR his.GiftStatus = 'CANCEL_REDEEMED')
    ) cancelledHis ON cancelledHis.RefRID = gtran.RowID AND cancelledHis.RowNum = 1 
    LEFT JOIN (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY his.RefRID ORDER BY his.RowID DESC) AS RowNum
        FROM dbo.GiftTranHistory his
        WHERE his.RecStatus = 'A'
        AND his.GiftStatus = 'DELETED'
    ) deletedHis ON deletedHis.RefRID = gtran.RowID AND deletedHis.RowNum = 1 
    OUTER APPLY (
        SELECT TOP 1 * 
        FROM dbo.GiftTicketTranslation gtt
        WHERE gtt.GiftTicketRID = gs.GiftTicketRID
        AND gtt.LanguageCode = 'zh-TW'
    ) translation
    --OUTER APPLY(
    --    SELECT TOP 1 
    --        a.RowID,
    --        a.wCompNo AS CompNo,
    --        a.wCageCodeIn AS CageCodeIn,
    --        a.wAgentCode AS AgentCode,
    --        a.wAgentCodeIn AS AgentCodeIn,
    --        a.wAgentCode_Src AS AgentCodeSrc,
    --        a.wAgentCode_Old AS AgentCodeOld,
    --        a.wAgentCode_Display AS AgentCodeDisplay,
    --        a.wCName AS CName,
    --        a.wEName AS EName,
    --        a.wNickName AS NickName,
    --        a.wSex AS Sex,
    --        a.wAccountType AS AccountType,
    --        lookup.Title AS AccountTypeDesc
    --    FROM [RollsMary].dbo.mAgent a
    --    LEFT JOIN dbo.LookUpItem lookup ON lookup.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lookup.RecCode = a.wAccountType AND lookup.RecStatus = 'A'
    --    LEFT JOIN cteLineGrp c
    --        ON c.wLineGrp = a.wLineGrp
    --    LEFT JOIN cteLineGrp cc
    --        ON cc.wLineGrp = a.wShareGrp
    --    WHERE a.wType = 'AGENT'
    --    AND a.wStatus IN ('A', 'I')
    --    AND c.wLineGrp IS NULL
    --    AND cc.wLineGrp IS NULL
    --    AND a.wAgentLevel >= 3
        
    --    AND a.wAgentCodeIn = gs.AgentCodeIn
    --) a
    OUTER APPLY (
        SELECT TOP 1 HasRights = CONVERT(BIT, 1)
        FROM dbo.GiftTicketUserRole gtur
        WHERE gtur.GiftTicketRID = gtran.GiftTicketRID
        AND gtur.RecStatus = 'A'
        AND gtur.UserRole = (
            SELECT TOP 1 usr.wRoleCd
            FROM RollsMary.dbo.mUsr usr
            WHERE usr.wStatus = 'ACTIVE'
            AND usr.RowID = @pUsrId
        )
    ) usrRole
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
    ORDER BY
        CASE WHEN @pCrtTimestampASC = 1 THEN gtran.CrtTimestamp END,
        CASE WHEN @pCrtTimestampASC = 0 THEN gtran.CrtTimestamp END DESC,
        CASE WHEN @pRedeemedDTASC = 1 THEN ISNULL(redeemedHis.LogDT, '1900-01-01') END,
        CASE WHEN @pRedeemedDTASC = 0 THEN ISNULL(redeemedHis.LogDT, '1900-01-01') END DESC,
        CASE WHEN @pCancelledDTASC = 1 THEN ISNULL(cancelledHis.LogDT, '1900-01-01') END,
        CASE WHEN @pCancelledDTASC = 0 THEN ISNULL(cancelledHis.LogDT, '1900-01-01') END DESC,
        CASE WHEN (@pCrtTimestampASC IS NULL AND @pRedeemedDTASC IS NULL AND @pCancelledDTASC IS NULL) THEN gtran.UpdDT END DESC
    OFFSET ((@pPageNum - 1) * @pPageSize) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE)
    
    CREATE TABLE #sTmpAgentAccountType_GiftTran(
        wAgentCodeIn VARCHAR(15),
        wAgentAccountType VARCHAR(10),
        wSnapShotAccountType VARCHAR(10),
        wLastUpdateAccountType VARCHAR(10),
        wMthEndAccountType VARCHAR(10)
    )

    SET @pAgentCodeInJson = (SELECT DISTINCT AgentCodeIn FROM #tmp_Dataset FOR JSON PATH)

    IF @pAgentCodeInJson <> '[]' AND @pAgentCodeInJson IS NOT NULL 
    BEGIN
        INSERT INTO #sTmpAgentAccountType_GiftTran 
        EXEC [spq].[GetMthEndAccountType] @pAgentCodeInJson
    END

    UPDATE tmp SET tmp.AgentMthAcctType = aType.wMthEndAccountType, AgentMthAcctTypeDesc = ISNULL(acctType.Title, '')
    FROM #tmp_Dataset tmp
    INNER JOIN #sTmpAgentAccountType_GiftTran aType ON tmp.AgentCodeIn = aType.wAgentCodeIn
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  aType.wMthEndAccountType AND acctType.RecStatus = 'A'
    
    SELECT 
        * 
    FROM #tmp_Dataset
    ORDER BY
        CASE WHEN @pCrtTimestampASC = 1 THEN CrtTimestamp END,
        CASE WHEN @pCrtTimestampASC = 0 THEN CrtTimestamp END DESC,
        CASE WHEN @pRedeemedDTASC = 1 THEN RedeemedDT END,
        CASE WHEN @pRedeemedDTASC = 0 THEN RedeemedDT END DESC,
        CASE WHEN @pCancelledDTASC = 1 THEN CancelledDT END,
        CASE WHEN @pCancelledDTASC = 0 THEN CancelledDT END DESC
    OPTION (RECOMPILE)

    DROP TABLE IF EXISTS #sTmpAgentAccountType_GiftTran
    DROP TABLE IF EXISTS #tmp_Dataset
END
GO
