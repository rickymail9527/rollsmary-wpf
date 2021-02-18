SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftSummaryList]
(
	/******    Filters : accountType and categoryCode   *******/
	@pAgentCodeIn	VARCHAR(20) = '', 
	@pGiftTicketRID	BIGINT = NULL,
    @pUsrRid BIGINT = NULL,
    @pPageSize INT = NULL,
    @pPageNum INT = NULL,
    @pSortingJson NVARCHAR(MAX) = NULL
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE @pAgentCodeInJson NVARCHAR(MAX),
		    @pCurTime  DATETIME2(7),
            @pTotalCnt INT,
            @pSortRemainingQtyASC BIT;
            
	EXEC @pCurTime = [dbo].[fnUTC8Now]
    IF @pPageSize = NULL
    BEGIN
        SET @pPageSize = 30
        SET @pPageNum = 1
    END

    IF ISJSON(@pSortingJson) > 0
    BEGIN
        SELECT @pSortRemainingQtyASC = (
            CASE 
                WHEN [Column] = 'RemainingQty' AND [Order] = 'ASC' THEN 1
                WHEN [Column] = 'RemainingQty' AND [Order] = 'DESC' THEN 0
                ELSE @pSortRemainingQtyASC 
            END
        )
        FROM OPENJSON(@pSortingJson)
        WITH (
            [Column] VARCHAR(50),
            [Order] VARCHAR(10)
        )
    END

    SET @pTotalCnt = (
        SELECT COUNT(*)
        FROM dbo.GiftSummary gs
        OUTER APPLY(
            SELECT TOP 1 *
            FROM dbo.GiftFreezeLog
            WHERE AgentCodeIn = gs.AgentCodeIn
            AND Category = 'GIFT'
            ORDER BY CrtTimeStamp DESC
        ) freezeDetal
        WHERE gs.RecStatus = 'A'
        AND (@pAgentCodeIn = '' OR @pAgentCodeIn IS NULL OR gs.AgentCodeIn = @pAgentCodeIn)
        AND (@pGiftTicketRID IS NULL OR @pGiftTicketRID = 0 OR gs.GiftTicketRID = @pGiftTicketRID)
        AND (gs.RemainingQty > 0 OR gs.IsUnlimited = 1)
        AND gs.SummaryStatus = 'ACTIVE'
        AND (freezeDetal.CurrentFreezeType IS NULL OR (freezeDetal.CurrentFreezeType <> 'HOLD' AND freezeDetal.CurrentFreezeType <> 'FREEZE'))
    )

    ;WITH cteLineGrp AS (
        SELECT mclg.wLineGrp 
        FROM RollsMary.dbo.mCompanyLineGrp mclg
        WHERE mclg.wLineGrp <> ''
        AND mclg.wExpireYearMth = ''
    )
    SELECT
        -- Agent 
        AgentCodeIn = ISNULL(a.wAgentCodeIn, ''),
        AgentSex = ISNULL(a.wSex, ''), 
        AgentCName = ISNULL(a.wCName, ''), 
        AgentEName = ISNULL(a.wEName, ''), 
        AgentCodeDisplay = ISNULL(a.wAgentCode_Display, ''), 
        AgentAcctType = ISNULL(a.wAccountType, ''), 
        AgentAcctTypeDesc = ISNULL(lk.Title, ''), 
        AgentMthAcctType = CAST('' AS VARCHAR(30)),
        AgentMthAcctTypeDesc = CAST('' AS NVARCHAR(30)),
		AgentStatus = ISNULL(a.wStatus,''),
        -- Ticket
        gs.GiftTicketRID,
       GiftTicketName = ISNULL(CONCAT(translation.Name, '-', acctType2.Title), ''),
        gs.CategoryCode,
        CategoryCodeDesc = ISNULL(categoryDesc.Title, ''),
        GiftTicketCode = gt.Code, -- Temp

		-- Join by Usrid
        MatchGiftTicketUserRole = ISNULL(usrRole.HasRights, 0),

        -- Deatil
        gs.RowID,
        GiftSummaryNo = gs.GiftSummaryNo,
        IssuedAccountType = gs.IssuedAccountType,
        IssuedAccountTypeDesc = ISNULL(acctType.Title, ''),

        gs.AcquiredSource,
        AcquiredSourceDesc = ISNULL(acquiredSource.Title, ''),

        gs.IsUnlimited,
        Qty = CASE WHEN gs.IsUnlimited = 1 THEN 0 ELSE gs.Qty END,
        gs.OnHoldQty,
        gs.UsedQty,
        RemainingQty = CASE WHEN gs.IsUnlimited = 1 THEN 1 ELSE gs.RemainingQty END,

        IsAgentFreezed = IIF(freezeDetal.CurrentFreezeType = 'HOLD' OR freezeDetal.CurrentFreezeType = 'FREEZE', CONVERT(BIT, 1), CONVERT(BIT, 0)),

        TotalCnt = @pTotalCnt
    INTO #tmp_Dataset
    FROM dbo.GiftSummary gs
    INNER JOIN dbo.GiftTicket gt ON gt.RowID = gs.GiftTicketRID
    LEFT JOIN dbo.LookUpItem categoryDesc ON categoryDesc.RecType = 'GIFT_TICKET_CATEGORY_CODE' AND categoryDesc.RecCode =  gs.CategoryCode AND categoryDesc.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  gs.IssuedAccountType AND acctType.RecStatus = 'A'
	LEFT JOIN dbo.LookUpItem acctType2 ON acctType2.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType2.RecCode = gs.GiftTicketAcctType AND acctType2.RecStatus = 'A'
    LEFT JOIN dbo.LookUpItem acquiredSource ON acquiredSource.RecType = 'GIFT_ACQUIRING_SOURCE' AND acquiredSource.RecCode =  gs.AcquiredSource AND acquiredSource.RecStatus = 'A'
	LEFT JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn = gs.AgentCodeIn
	LEFT JOIN dbo.LookUpItem lk ON lk.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lk.RecCode = a.wAccountType AND lk.RecStatus = 'A'
   -- OUTER APPLY(
   --     SELECT TOP 1 
   --         a.RowID,
   --         a.wCompNo AS CompNo,
   --         a.wCageCodeIn AS CageCodeIn,
   --         a.wAgentCode AS AgentCode,
   --         a.wAgentCodeIn AS AgentCodeIn,
   --         a.wAgentCode_Src AS AgentCodeSrc,
   --         a.wAgentCode_Old AS AgentCodeOld,
   --         a.wAgentCode_Display AS AgentCodeDisplay,
   --         a.wCName AS CName,
   --         a.wEName AS EName,
   --         a.wNickName AS NickName,
   --         a.wSex AS Sex,
   --         a.wAccountType AS AccountType,
			--a.wStatus AS AgentStatus,
   --         lookup.Title AS AccountTypeDesc
   --     FROM [RollsMary].dbo.mAgent a
   --     LEFT JOIN dbo.LookUpItem lookup ON lookup.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lookup.RecCode = a.wAccountType AND lookup.RecStatus = 'A'
   --     LEFT JOIN cteLineGrp c
   --         ON c.wLineGrp = a.wLineGrp
   --     LEFT JOIN cteLineGrp cc
   --         ON cc.wLineGrp = a.wShareGrp
   --     WHERE a.wType = 'AGENT'
   --     AND a.wStatus IN ('A', 'I') 
   --     AND c.wLineGrp IS NULL
   --     AND cc.wLineGrp IS NULL
   --     AND a.wAgentLevel >= 3
        
   --     AND a.wAgentCodeIn = gs.AgentCodeIn
   -- ) a
   OUTER APPLY (
        SELECT TOP 1 HasRights = CONVERT(BIT, 1)
        FROM dbo.GiftTicketUserRole gtur
        WHERE gtur.GiftTicketRID = gs.GiftTicketRID
        AND gtur.RecStatus = 'A'
        AND gtur.UserRole = (
            SELECT TOP 1 usr.wRoleCd
            FROM RollsMary.dbo.mUsr usr
            WHERE usr.wStatus = 'ACTIVE'
            AND usr.RowID = @pUsrRid
        )
    ) usrRole
    OUTER APPLY(
        SELECT TOP 1 *
        FROM dbo.GiftFreezeLog
        WHERE AgentCodeIn = gs.AgentCodeIn
        AND Category = 'GIFT'
        ORDER BY CrtTimeStamp DESC
    ) freezeDetal
    OUTER APPLY (
        SELECT TOP 1 * 
        FROM dbo.GiftTicketTranslation gtt
        WHERE gtt.GiftTicketRID = gs.GiftTicketRID
        AND gtt.LanguageCode = 'zh-TW'
    ) translation
    WHERE gs.RecStatus = 'A'
    AND (@pAgentCodeIn = '' OR @pAgentCodeIn IS NULL OR gs.AgentCodeIn = @pAgentCodeIn)
    AND (@pGiftTicketRID IS NULL OR @pGiftTicketRID = 0 OR gs.GiftTicketRID = @pGiftTicketRID)
    AND (gs.RemainingQty > 0 OR gs.IsUnlimited = 1)
    AND gs.SummaryStatus = 'ACTIVE'
    AND (freezeDetal.CurrentFreezeType IS NULL OR (freezeDetal.CurrentFreezeType <> 'HOLD' AND freezeDetal.CurrentFreezeType <> 'FREEZE'))
    ORDER BY CASE WHEN @pSortRemainingQtyASC IS NULL THEN gs.UpdDT END DESC, 
            CASE WHEN @pSortRemainingQtyASC = 1 THEN IIF(gs.IsUnlimited = 1, 0, gs.RemainingQty) END,
            CASE WHEN @pSortRemainingQtyASC = 0 THEN IIF(gs.IsUnlimited = 1, 0, gs.RemainingQty) END DESC
    OFFSET ((@pPageNum - 1) * @pPageSize) ROWS FETCH NEXT @pPageSize ROWS ONLY
    OPTION (RECOMPILE)

    CREATE TABLE #sTmp_summary_AgentAccountType(
        wAgentCodeIn VARCHAR(15),
        wAgentAccountType VARCHAR(10),
        wSnapShotAccountType VARCHAR(10),
        wLastUpdateAccountType VARCHAR(10),
        wMthEndAccountType VARCHAR(10)
    )

    SET @pAgentCodeInJson = (SELECT DISTINCT AgentCodeIn FROM #tmp_Dataset FOR JSON PATH)

    IF @pAgentCodeInJson <> '[]' 
    BEGIN
        INSERT INTO #sTmp_summary_AgentAccountType 
        EXEC [spq].[GetMthEndAccountType] @pAgentCodeInJson
    END

    UPDATE tmp SET tmp.AgentMthAcctType = aType.wMthEndAccountType, AgentMthAcctTypeDesc = ISNULL(acctType.Title, '')
    FROM #tmp_Dataset tmp
    INNER JOIN #sTmp_summary_AgentAccountType aType ON tmp.AgentCodeIn = aType.wAgentCodeIn
    LEFT JOIN dbo.LookUpItem acctType ON acctType.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND acctType.RecCode =  aType.wMthEndAccountType AND acctType.RecStatus = 'A'

    SELECT
        *
    FROM #tmp_Dataset
    ORDER BY 
        CASE WHEN @pSortRemainingQtyASC = 1 THEN RemainingQty END,
        CASE WHEN @pSortRemainingQtyASC = 0 THEN RemainingQty END DESC

    DROP TABLE IF EXISTS #sTmp_summary_AgentAccountType
    DROP TABLE IF EXISTS #tmp_Dataset
END
GO
