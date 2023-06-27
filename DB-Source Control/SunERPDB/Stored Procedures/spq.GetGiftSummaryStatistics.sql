SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftSummaryStatistics]
(
    @pUsrId 	BIGINT = NULL,
    @pPageSize INT = NULL,
    @pPageNum INT = NULL,
	@pAgentCodeIn VARCHAR(20) = NULL,
    @pSortingJson NVARCHAR(MAX) = NULL
)
AS
--DECLARE

--    @pUsrId 	BIGINT = NULL,
--    @pPageSize INT = 99999,
--    @pPageNum INT = 1,
--	@pAgentCodeIn VARCHAR(20) = NULL,
--    @pSortingJson NVARCHAR(MAX) = NULL

BEGIN
	SET NOCOUNT ON;
    DECLARE @pAgentCodeInJson NVARCHAR(MAX),
		    @pCurTime  DATETIME2(7),
			@pSortDefaultASC BIT,
            @pSortUnusedASC BIT,
            @pSortIssuedASC BIT,
            @pSortRedeemedASC BIT,
            @pSortInactivedASC BIT,
            @pSortPendingActiveASC BIT,
            @pSortCancelledASC BIT,
            @pSortDeletedASC BIT,
            @pTotalCnt INT;
	EXEC @pCurTime = [dbo].[fnUTC8Now]
    
    IF @pAgentCodeIn = ''
        SET @pAgentCodeIn = NULL
    
    SET @pTotalCnt = (
        SELECT COUNT(*)
        FROM (
            SELECT 
                gs.AgentCodeIn
            FROM dbo.GiftSummary gs
			INNER JOIN Rollsmary.dbo.mAgent ma ON gs.AgentCodeIn = ma.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
            WHERE gs.RecStatus = 'A'
            AND (@pAgentCodeIn IS NULL OR gs.AgentCodeIn = @pAgentCodeIn)
            GROUP BY gs.AgentCodeIn
        ) rs
    )

    IF ISJSON(@pSortingJson) > 0
    BEGIN
        SELECT
            @pSortUnusedASC = (
                CASE 
                    WHEN [Column] = 'Unused' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Unused' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortUnusedASC 
                END
            ),
            @pSortIssuedASC = (
                CASE 
                    WHEN [Column] = 'Issued' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Issued' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortIssuedASC 
                END
            ),
            @pSortRedeemedASC = (
                CASE 
                    WHEN [Column] = 'Redeemed' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Redeemed' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortRedeemedASC 
                END
            ),
            @pSortInactivedASC = (
                CASE 
                    WHEN [Column] = 'Inactived' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Inactived' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortInactivedASC 
                END
            ),
            @pSortPendingActiveASC = (
                CASE 
                    WHEN [Column] = 'PendingActive' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'PendingActive' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortPendingActiveASC 
                END
            ),
            @pSortCancelledASC = (
                CASE 
                    WHEN [Column] = 'Cancelled' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Cancelled' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortCancelledASC 
                END
            ),
            @pSortDeletedASC = (
                CASE 
                    WHEN [Column] = 'Deleted' AND [Order] = 'ASC' THEN 1
                    WHEN [Column] = 'Deleted' AND [Order] = 'DESC' THEN 0
                    ELSE @pSortDeletedASC 
                END
            )
        FROM OPENJSON(@pSortingJson)
        WITH (
            [Column] VARCHAR(50),
            [Order] VARCHAR(10)
        )
    END
	ELSE
	BEGIN
		SET @pSortDefaultASC = 1
	END
 
    ;WITH cteLineGrp AS (
        SELECT mclg.wLineGrp 
        FROM RollsMary.dbo.mCompanyLineGrp mclg
        WHERE mclg.wLineGrp <> ''
        AND mclg.wExpireYearMth = ''
    )
    SELECT
        -- Agent 
        rs.AgentCodeIn,
        AgentCodeDisplay = ISNULL(a.AgentCodeDisplay, ''), 
        AgentAcctType = ISNULL(a.AccountType, ''), 
        AgentAcctTypeDesc = ISNULL(a.AccountTypeDesc, ''), 
        AgentMthAcctType = CAST('' AS VARCHAR(30)),
        AgentMthAcctTypeDesc = CAST('' AS NVARCHAR(30)),
        AgentCName = a.CName,
        AgentEName = a.EName,
        AgentNickName = ISNULL(a.NickName, ''),

        -- Deatil
        GiftState = giftState.Title,
        ServiceState = serviceState.Title,

        rs.OnHoldQty, 
        rs.UsedQty, 
        rs.CancelledQty, 
        rs.DeletedQty, 
        rs.InactiveQty,
        rs.PendingActiveQty, 
        RemainingQty = IIF(giftState.RecCode = '', rs.RemainingQty, 0),
        TotalCnt = ISNULL(@pTotalCnt, 0)
    INTO #tmp_Dataset
    FROM (
        SELECT 
            base.AgentCodeIn,
            base.OnHoldQty,
            base.UsedQty,
            CancelledQty = base.CancelledQty + ISNULL(extCancel.Cnt, 0) + ISNULL(extCancel2.Cnt, 0),
            base.DeletedQty,
            base.InactiveQty,
            base.PendingActiveQty,
            base.RemainingQty,
            base.IsUnlimited
        FROM (
            SELECT 
                gs.AgentCodeIn, 
                OnHoldQty = SUM(gs.OnHoldQty), 
                UsedQty = SUM(gs.UsedQty), 
                CancelledQty = SUM(gs.CancelledQty),
                DeletedQty = SUM(gs.DeletedQty), 
                InactiveQty = SUM(
                    CASE
                        WHEN gs.SummaryStatus = 'EXPIRED'
                            THEN 1 -- gs.RemainingQty
                            ELSE 0
                    END
                ), 
                PendingActiveQty = SUM(
                    CASE
                        WHEN gs.SummaryStatus = 'PENDING_ACTIVE'
                            THEN 1 -- gs.RemainingQty
                            ELSE 0
                    END
                ), 
                RemainingQty =  SUM(
                    CASE 
                        WHEN IsUnlimited = 1 AND gs.SummaryStatus = 'ACTIVE' THEN 1  
                        WHEN IsUnlimited = 0 AND gs.SummaryStatus = 'ACTIVE' THEN gs.RemainingQty
                        ELSE 0 
                    END
                ),
                IsUnlimited = MAX(CAST(gs.IsUnlimited AS tinyint))
            FROM dbo.GiftSummary gs
			INNER JOIN Rollsmary.dbo.mAgent ma ON gs.AgentCodeIn = ma.wAgentCodeIn AND ma.wStatus IN ('A', 'I')
            WHERE gs.RecStatus = 'A'
            AND (@pAgentCodeIn IS NULL OR gs.AgentCodeIn = @pAgentCodeIn)
            GROUP BY gs.AgentCodeIn
        ) base
        LEFT JOIN (
            SELECT 
                gs.AgentCodeIn,
                Cnt = SUM(IIF(gs.IsUnlimited = 1, 1, gs.RemainingQty))
            FROM dbo.GiftSummary gs 
            WHERE gs.SummaryStatus IN ('EXPIRED', 'UPGRADE_CANNCEL', 'DOWNGRADE_CANCEL', 'HOLD_SHARES_CANCEL', 'WITHDRAW_SHARES_CANCEL', 'MONTHLY_GIFT_CANCEL', 'LINE_CHANGE_CANCEL')
            AND gs.RecStatus = 'A'
            GROUP BY gs.AgentCodeIn
        ) extCancel ON extCancel.AgentCodeIn = base.AgentCodeIn
        LEFT JOIN (
            SELECT 
                gs.AgentCodeIn, 
                Cnt = SUM(IIF(gs.IsUnlimited = 1, 1, gs.RemainingQty))
            FROM dbo.GiftSummary gs 
            INNER JOIN (
                SELECT *, ROW_NUMBER() OVER (PARTITION BY gfls.AgentCodeIn ORDER BY gfls.RowID DESC) AS RowNum
                FROM dbo.GiftFreezeLog gfls
                WHERE gfls.Category = 'GIFT'
            ) freezeLog ON freezeLog.AgentCodeIn = gs.AgentCodeIn AND freezeLog.RowNum = 1
            WHERE gs.SummaryStatus = 'ACTIVE'
            AND (freezeLog.CurrentFreezeType = 'HOLD' OR freezeLog.CurrentFreezeType = 'FREEZE') 
            GROUP BY gs.AgentCodeIn
        ) extCancel2 ON extCancel2.AgentCodeIn = base.AgentCodeIn
    ) rs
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
        LEFT JOIN cteLineGrp c
            ON c.wLineGrp = a.wLineGrp
        LEFT JOIN cteLineGrp cc
            ON cc.wLineGrp = a.wShareGrp
        WHERE a.wType = 'AGENT'
        AND a.wStatus IN ('A', 'I')
        --AND c.wLineGrp IS NULL
        --AND cc.wLineGrp IS NULL
        --AND a.wAgentLevel >= 3
        
        -- WHERE a.wType = 'AGENT' AND a.wStatus IN ('A', 'I') AND a.wIsShareGrp = '' AND a.wAgentLevel >= 3
        AND a.wAgentCodeIn = rs.AgentCodeIn
    ) a
    OUTER APPLY (
        SELECT TOP 1 * FROM (
            SELECT TOP 1 CurrentFreezeType, Seq = 1
            FROM dbo.GiftFreezeLog
            WHERE AgentCodeIn = rs.AgentCodeIn
            AND Category = 'GIFT'
            ORDER BY CrtTimeStamp DESC
            UNION
            SELECT CurrentFreezeType = '', Seq = 2
        ) s 
        LEFT JOIN dbo.LookUpItem li ON li.RecCode = s.CurrentFreezeType AND li.RecType  = 'GIFT_FREEZE_STATUS'
        ORDER BY s.Seq
    ) giftState
    OUTER APPLY (
        SELECT TOP 1 * FROM (
            SELECT TOP 1 CurrentFreezeType, Seq = 1
            FROM dbo.GiftFreezeLog
            WHERE AgentCodeIn = rs.AgentCodeIn
            AND Category = 'SERVICE'
            ORDER BY CrtTimeStamp DESC
            UNION
            SELECT CurrentFreezeType = '', Seq = 2
        ) s 
        LEFT JOIN dbo.LookUpItem li ON li.RecCode = s.CurrentFreezeType AND li.RecType  = 'GIFT_FREEZE_STATUS'
        ORDER BY s.Seq
    ) serviceState
    OPTION (RECOMPILE)

    CREATE TABLE #sTmp_static_AgentAccountType(
        wAgentCodeIn VARCHAR(15),
        wAgentAccountType VARCHAR(10),
        wSnapShotAccountType VARCHAR(10),
        wLastUpdateAccountType VARCHAR(10),
        wMthEndAccountType VARCHAR(10)
    )

    SET @pAgentCodeInJson = (SELECT DISTINCT AgentCodeIn FROM #tmp_Dataset ds FOR JSON PATH)

    IF @pAgentCodeInJson <> '[]' 
    BEGIN
        INSERT INTO #sTmp_static_AgentAccountType 
        EXEC [spq].[GetMthEndAccountType] @pAgentCodeInJson
    END

    UPDATE tmp SET tmp.AgentMthAcctType = aType.wMthEndAccountType, AgentMthAcctTypeDesc = ISNULL(acctType.Title, '')
    FROM #tmp_Dataset tmp
    INNER JOIN #sTmp_static_AgentAccountType aType ON tmp.AgentCodeIn = aType.wAgentCodeIn
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  aType.wMthEndAccountType AND acctType.RecStatus = 'A'

    SELECT tmp.*
    FROM #tmp_Dataset tmp
	ORDER BY 
        CASE WHEN @pSortUnusedASC = 1 THEN tmp.RemainingQty END,
        CASE WHEN @pSortUnusedASC = 0 THEN tmp.RemainingQty END DESC,
        CASE WHEN @pSortIssuedASC = 1 THEN tmp.OnHoldQty END,
        CASE WHEN @pSortIssuedASC = 0 THEN tmp.OnHoldQty END DESC,
        CASE WHEN @pSortRedeemedASC = 1 THEN tmp.UsedQty END,
        CASE WHEN @pSortRedeemedASC = 0 THEN tmp.UsedQty END DESC,
        CASE WHEN @pSortInactivedASC = 1 THEN tmp.InactiveQty END,
        CASE WHEN @pSortInactivedASC = 0 THEN tmp.InactiveQty END DESC,
        CASE WHEN @pSortPendingActiveASC = 1 THEN tmp.PendingActiveQty END,
        CASE WHEN @pSortPendingActiveASC = 0 THEN tmp.PendingActiveQty END DESC,
        CASE WHEN @pSortCancelledASC = 1 THEN tmp.CancelledQty END,
        CASE WHEN @pSortCancelledASC = 0 THEN tmp.CancelledQty END DESC,
        CASE WHEN @pSortDeletedASC = 1 THEN tmp.DeletedQty END,
        CASE WHEN @pSortDeletedASC = 0 THEN tmp.DeletedQty END DESC,
		CASE WHEN @pSortDefaultASC = 1 THEN tmp.AgentCodeDisplay END 
    OFFSET ((@pPageNum - 1) * @pPageSize) ROWS FETCH NEXT @pPageSize ROWS ONLY

    DROP TABLE IF EXISTS #sTmp_static_AgentAccountType
    DROP TABLE IF EXISTS #tmp_Dataset
    DROP TABLE IF EXISTS #sTmpAgentLabel
END
GO
