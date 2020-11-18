SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[Action_GiftAccountTypeUpgradeIssuance]
(
    @pBaseJson NVARCHAR(MAX), --TestMode, NonceToken & LastUpdDT
    @pAgentAccountTypeTranJson NVARCHAR(MAX),
    @pReturnResultSet CHAR(1) = 'N',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount INT = 0,
            @sRecCount INT = 0,
            @sCurrIndex INT = 1,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    ----------Base Param------------------------------------
    DECLARE @sTestMode INT = 0,                         -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
            @sNonceToken VARCHAR(64) = '',
            @sLastUpdDT DATETIME2(7) = dbo.fnUTC8Now(); -- For Checking Update is valid

    SELECT *
    INTO #sBaseDataSet_GiftAccountTypeUpgradeIssuance
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT,
            NonceToken VARCHAR(64),
            LastUpdDT DATETIME2(7)
        );

    IF EXISTS (SELECT 1 FROM #sBaseDataSet_GiftAccountTypeUpgradeIssuance ds)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(ds.TestMode, 0),
               @sNonceToken = ISNULL(ds.NonceToken, ''),
               @sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
        FROM #sBaseDataSet_GiftAccountTypeUpgradeIssuance ds;
    END;
    ---------- END Base Param------------------------------------

    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY UpdDT),
           *
    INTO #sDataSet_AgentAccountTypeTran
    FROM
        OPENJSON(@pAgentAccountTypeTranJson)
        WITH
        (
            RowID BIGINT '$.RowID',
            [Date] DATETIME2(7) '$.wDate',
            AgentCodeIn VARCHAR(14) '$.wAgentCodeIn',
            AccountTypeFm  [VARCHAR](10)  '$.wAccountTypeFm',
            AccountTypeTo  [VARCHAR](10)  '$.wAccountTypeTo',
            [Status] [VARCHAR](10) '$.wStatus',
            UpdBy BIGINT '$.wUpdBy',
            UpdDT DATETIME2(7) '$.wUpdDt'
        );

    BEGIN TRY
        DECLARE @Count INT = 0,
				@AccountTypeTranRID BIGINT= 0,
				@EndDateTimeOfYear DATETIME2(7) = [dbo].[fnDateTimeToYearlyEndDateTime](@sNow),
				@EndDateTimeOfMonth DATETIME2(7) = [dbo].[fnDateTimeToMonthlyEndDateTime](@sNow),
                @FmAcctTypeGroup CHAR(1) = '',
                @ToAcctTypeGroup CHAR(1) = '',
                @FmAcctTypeRank INT = 0,
                @ToAcctTypeRank INT = 0,
                @FmAcctType VARCHAR(14) = '',
                @ToAcctType VARCHAR(14) = '',
                @GiftBotUsrID BIGINT = 0,
                @GiftBotCompNo INT = 0,
                @AgentCodeIn VARCHAR(14),
				@LatestMonthlyAccountType VARCHAR(14);

		SELECT @GiftBotUsrID = wValue, @GiftBotCompNo = wCompNo FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'GIFT_BOT_USERID'
        SELECT @Count = COUNT(1)
        FROM #sDataSet_AgentAccountTypeTran;
        IF @Count <> 1
        BEGIN
            SET @pErrCode = 999;
            SET @pErrMsg = CONCAT('invalid agentAccountTypeTran length: ', @Count, ' rows');
            THROW @pErrCode, @pErrMsg, 1;
        END;

        SELECT @AccountTypeTranRID = tmpAcct.RowID,
			   @FmAcctTypeGroup = SUBSTRING(tmpAcct.AccountTypeFm, 1, 1),
               @FmAcctTypeRank = SUBSTRING(tmpAcct.AccountTypeFm, 2, 2),
               @ToAcctTypeGroup = SUBSTRING(tmpAcct.AccountTypeTo, 1, 1),
               @ToAcctTypeRank = SUBSTRING(tmpAcct.AccountTypeTo, 2, 2),
			   @FmAcctType = tmpAcct.AccountTypeFm,
			   @ToAcctType = tmpAcct.AccountTypeTo,
               @AgentCodeIn = tmpAcct.AgentCodeIn
        FROM #sDataSet_AgentAccountTypeTran tmpAcct;
        --check if acctType is valid
		IF NOT EXISTS (SELECT 1 FROM dbo.LookUpItem WHERE RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND RecCode = @ToAcctType)
		OR TRY_CAST(@ToAcctType AS INT) IS NOT NULL
		BEGIN
            SET @pErrCode = 998;
            SET @pErrMsg = CONCAT('invalid wAccountTypeTo: ', @ToAcctType);
            THROW @pErrCode, @pErrMsg, 1;
		END
		IF (NOT EXISTS (SELECT 1 FROM dbo.LookUpItem WHERE RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND RecCode = @FmAcctType)
		AND @FmAcctType <> '') OR TRY_CAST(@FmAcctType AS INT) IS NOT NULL
		BEGIN
            SET @FmAcctType = 'N01'
			SET @FmAcctTypeGroup = 'N'
			SET @FmAcctTypeRank = 1
		END

		CREATE TABLE #tmpGiftAccountTypeUpgradeIssuanceExist
        (
            RowID BIGINT NOT NULL,
            AgentCodeIn BIGINT NOT NULL,
            GiftTicketRID BIGINT NOT NULL,
            GiftTicketAcctType VARCHAR(20) NULL,
            CategoryCode VARCHAR(50) NOT NULL,
            TicketIssueType NVARCHAR(50) NOT NULL,
            IssuedAccountType VARCHAR(10) NOT NULL,
            SummaryStatus VARCHAR(100) NOT NULL
        );

        CREATE TABLE #tmpGiftAccountTypeUpgradeIssuanceInsert
        (
            AgentCodeIn BIGINT NOT NULL,
            GiftTicketRID BIGINT NOT NULL,
            GiftTicketAcctType VARCHAR(20) NULL,
            CategoryCode VARCHAR(50) NOT NULL,
            TicketIssueType NVARCHAR(50) NOT NULL,
            IssuedAccountType VARCHAR(10) NOT NULL,
            IsUnlimited BIT NOT NULL,
            Qty INT NOT NULL,
            OnHoldQty INT NOT NULL,
            UsedQty INT NOT NULL,
            AcquiredSource VARCHAR(20) NOT NULL,
            EffectiveDT DATETIME2(7) NULL,
            ExpiryDT DATETIME2(7) NULL,
            RecStatus CHAR(1) NOT NULL,
            CrtTimestamp DATETIME2(7) NOT NULL,
            CrtBy BIGINT NOT NULL,
            UpdDT DATETIME2(7) NOT NULL,
            UpdBy BIGINT NOT NULL,
            CancelledQty INT NOT NULL,
            DeletedQty INT NOT NULL,
			SummaryStatus VARCHAR(50) NOT NULL
        );

        CREATE TABLE #tmpGiftAccountTypeUpgradeIssuanceDelete
        (
            RowID BIGINT NOT NULL,
            UpdBy BIGINT NOT NULL,
			SummaryStatus VARCHAR(50) NOT NULL
        );

		IF @FmAcctType <> @ToAcctType OR (@FmAcctType = 'N01' AND @ToAcctType = 'N01')
		BEGIN
			
			--Reserve GiftAgentAccountType record
			DECLARE @ReserveGiftAgentAccountTypeJSON VARCHAR(MAX),
			 	    @GiftAcctTypeRank VARCHAR(14),
					@LatestAgentAccountTypeTranRID BIGINT,
					@ReserveDT DATETIME2 = dbo.fnUTC8Now();

			SET @ReserveGiftAgentAccountTypeJSON  = 
			(
				SELECT
					AgentCodeIn = tmp.AgentCodeIn,
					ReserveDT = @ReserveDT,
					UpdBy = @GiftBotUsrID,
					RecordState = 'U'
				FROM #sDataSet_AgentAccountTypeTran tmp
			
				FOR JSON PATH
			)

			EXEC spa.SetGiftAgentAccountType @pBaseJson = @pBaseJson,
									@pJson = @ReserveGiftAgentAccountTypeJSON,
									@pMainCompNo = @GiftBotCompNo,
									@pIsReturnRID = @pReturnResultSet,
									@pErrCode = @pErrCode,
									@pErrMsg = @pErrMsg
			IF @pErrCode > 0
			BEGIN
				;THROW @pErrCode, @pErrMsg, 1;
			END
			
			--UPDATE dbo.GiftAgentAccountType SET ReserveDT = dbo.fnUTC8Now() WHERE AgentCodeIn = @AgentCodeIn
		END
		
		SELECT @GiftAcctTypeRank = gaat.LatestMonthlyAccountType,
				@LatestAgentAccountTypeTranRID = gaat.LatestAgentAccountTypeTranRID
		FROM dbo.GiftAgentAccountType gaat
		WHERE gaat.AgentCodeIn = @AgentCodeIn
		--skip issuance if record rowid is smaller than latest one
		IF @LatestAgentAccountTypeTranRID >= @AccountTypeTranRID
		BEGIN
			SET @pErrMsg = 'skipped as record is not most updated'
			RETURN -1
		END
		--check if gift issuance will be performed
        IF @FmAcctType <> @ToAcctType
        BEGIN
			DECLARE @pSummaryCancelType NVARCHAR(100);
			--get exist tickets (ONE_OFF, PERIODICAL)
			INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceExist
			SELECT  RowID = gs.RowID,
					AgentCodeIn = @AgentCodeIn,
					GiftTicketRID = gs.GiftTicketRID,
					GiftTicketAcctType = gs.GiftTicketAcctType,
					CategoryCode = gs.CategoryCode,
					TicketIssueType = gs.TicketIssueType,
					IssuedAccountType = gs.IssuedAccountType,
					SummaryStatus = gs.SummaryStatus 
			FROM dbo.GiftSummary gs
			WHERE gs.AgentCodeIn = @AgentCodeIn AND gs.AcquiredSource = 'SYSTEM'

			--upgrade/downgrade
            IF (@FmAcctTypeGroup = @ToAcctTypeGroup
               OR @FmAcctTypeGroup = 'N' OR @ToAcctTypeGroup = 'N')
               --OR @ToAcctTypeGroup = 'N' 
            BEGIN

				DECLARE @OriginalRank INT = @FmAcctTypeRank,
					@LatestRank INT = @ToAcctTypeRank,
					@CurrAcctType VARCHAR(10) = '';
				IF @FmAcctTypeGroup = 'N'
				BEGIN
					SET @OriginalRank = 0
				END
				IF @GiftAcctTypeRank IS NULL OR @GiftAcctTypeRank = ''
				BEGIN
					SET @CurrAcctType = 'N01' --hard code N01 as initial rank
					--select new acctType gift tickets (ONE_OFF, PERIODICAL)
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceInsert
					SELECT  AgentCodeIn = @AgentCodeIn,
							GiftTicketRID = gt.RowID,
							GiftTicketAcctType = gtatr.AccountType,
							CategoryCode = gt.CategoryCode,
							TicketIssueType = gt.IssueType,
							IssuedAccountType = @ToAcctType,
							IsUnlimited = gtatr.IsUnlimited,
							Qty = gtatr.Qty,
							OnHoldQty = 0,
							UsedQty = 0,
							AcquiredSource = 'SYSTEM',
							EffectiveDT = @sNow,
							ExpiryDT = NULL,
							RecStatus = 'A',
							CrtTimestamp = @sNow, 
							CrtBy = @GiftBotUsrID,
							UpdDT = @sNow, 
							UpdBy = @GiftBotUsrID,
							CancelledQty = 0,
							DeletedQty = 0,
							SummaryStatus = 'ACTIVE'
					FROM dbo.GiftTicket gt
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.RecStatus = 'A'
					WHERE gt.RecStatus = 'A' AND gtatr.AccountType = @CurrAcctType AND gtatr.IssueType = 'ONE_OFF'
					AND (
						gtatr.ReserveRule = 'THIS_UPPER'
					)
				END
				-- for upgrade
				WHILE @OriginalRank < @LatestRank
				BEGIN
					SET @OriginalRank = @OriginalRank + 1

					SET @CurrAcctType = CONCAT(@ToAcctTypeGroup, '0', @OriginalRank) --TODO hardcoded AcctType Format

					--SELECT @OriginalRank, @LatestRank, @CurrAcctType, 'AAA'
					--select new acctType gift tickets (ONE_OFF, PERIODICAL)
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceInsert
					SELECT  AgentCodeIn = @AgentCodeIn,
							GiftTicketRID = gt.RowID,
							GiftTicketAcctType = gtatr.AccountType,
							CategoryCode = gt.CategoryCode,
							TicketIssueType = gt.IssueType,
							IssuedAccountType = @ToAcctType,
							IsUnlimited = gtatr.IsUnlimited,
							Qty = gtatr.Qty,
							OnHoldQty = 0,
							UsedQty = 0,
							AcquiredSource = 'SYSTEM',
							EffectiveDT = @sNow,
							ExpiryDT = IIF(gtatr.IssueType = 'PERIODICAL', IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfMonth, @EndDateTimeOfYear), NULL),
							RecStatus = 'A',
							CrtTimestamp = @sNow, 
							CrtBy = @GiftBotUsrID,
							UpdDT = @sNow, 
							UpdBy = @GiftBotUsrID,
							CancelledQty = 0,
							DeletedQty = 0,
							SummaryStatus = 'ACTIVE'
					FROM dbo.GiftTicket gt
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.RecStatus = 'A'
					LEFT JOIN (
						SELECT GiftTicketRID, TicketIssueType, GiftTicketAcctType 
						FROM #tmpGiftAccountTypeUpgradeIssuanceExist 
						GROUP BY GiftTicketRID, TicketIssueType, GiftTicketAcctType 
					) tmp ON tmp.GiftTicketRID = gt.RowID AND gtatr.IssueType = 'ONE_OFF' AND gtatr.IssueRule = 'ONCE_PER_ACCT' AND gtatr.AccountType = tmp.GiftTicketAcctType
					WHERE gt.RecStatus = 'A' AND gtatr.AccountType = @CurrAcctType
					AND (
						(gtatr.IssueType = 'ONE_OFF' AND gtatr.ReserveRule = 'THIS_UPPER')
						OR (@CurrAcctType = @ToAcctType)
					)
					AND tmp.GiftTicketRID IS NULL
					
					IF @OriginalRank = @LatestRank
					BEGIN
						SET @pSummaryCancelType = 'UPGRADE_CANCEL'
						IF @FmAcctType = 'N01' AND @ToAcctTypeGroup = 'S' 
						BEGIN
							SET @pSummaryCancelType = 'HOLD_SHARES_CANCEL' 
						END

						--delete gift summary
						INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
						SELECT tmp.RowID,
							@GiftBotUsrID,
							@pSummaryCancelType
						FROM #tmpGiftAccountTypeUpgradeIssuanceExist tmp
						INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
						WHERE tmp.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE') AND tmp.GiftTicketAcctType <> @ToAcctType
						AND 
						(
							gtatr.IssueType = 'PERIODICAL' AND gtatr.ReserveRule = 'THIS'
							OR
							gtatr.IssueType = 'PERIODICAL' AND 
							SUBSTRING(tmp.GiftTicketAcctType,1,1) <> @ToAcctTypeGroup AND 
							tmp.GiftTicketAcctType <> 'N01'
							
						)
					END
				END
				-- for downgrade
				SET @OriginalRank = @FmAcctTypeRank
				SET @LatestRank = @ToAcctTypeRank
				IF @ToAcctTypeGroup = 'N'
				BEGIN
					SET @LatestRank = 0
				END

				WHILE @OriginalRank > @LatestRank
				BEGIN
					SET @pSummaryCancelType = 'DOWNGRADE_CANCEL'
					IF @FmAcctTypeGroup = 'S' AND @ToAcctType = 'N01'
					BEGIN
						SET @pSummaryCancelType = 'WITHDRAW_SHARES_CANCEL' 
					END
				
					SET @CurrAcctType = CONCAT(@FmAcctTypeGroup, '0', @OriginalRank) --TODO hardcoded AcctType Format
					--SELECT @OriginalRank, @LatestRank, @CurrAcctType, @ToAcctType,'BBB'
					--delete gift summary
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
					SELECT tmp.RowID,
						@GiftBotUsrID,
						@pSummaryCancelType
					FROM #tmpGiftAccountTypeUpgradeIssuanceExist tmp
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
					WHERE tmp.SummaryStatus  IN ('ACTIVE', 'PENDING_ACTIVE')
					AND (
						tmp.GiftTicketAcctType = @CurrAcctType
						-- terminal periodical gift from another group
						OR (
							SUBSTRING(tmp.GiftTicketAcctType,1,1) <> @ToAcctTypeGroup AND 
							tmp.GiftTicketAcctType <> 'N01' 
							AND @OriginalRank -1 = @LatestRank
						)
					)
					AND (
						(gtatr.IssueType = 'ONE_OFF' AND gtatr.ReserveRule <> 'THIS')
						OR (gtatr.IssueType = 'PERIODICAL' AND gtatr.AccountType <> @ToAcctType)
					)

					IF @OriginalRank -1 = @LatestRank
					BEGIN
						--insert new periodical gift summary
						INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceInsert
						SELECT  AgentCodeIn = @AgentCodeIn,
								GiftTicketRID = gt.RowID,
								GiftTicketAcctType = gtatr.AccountType,
								CategoryCode = gt.CategoryCode,
								TicketIssueType = gt.IssueType,
								IssuedAccountType = @ToAcctType,
								IsUnlimited = gtatr.IsUnlimited,
								Qty = gtatr.Qty,
								OnHoldQty = 0,
								UsedQty = 0,
								AcquiredSource = 'SYSTEM',
								EffectiveDT = @sNow,
								ExpiryDT = IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfMonth, @EndDateTimeOfYear),
								RecStatus = 'A',
								CrtTimestamp = @sNow,
								CrtBy = @GiftBotUsrID,
								UpdDT = @sNow,
								UpdBy = @GiftBotUsrID,
								CancelledQty = 0,
								DeletedQty = 0,
								SummaryStatus = 'ACTIVE'
						FROM dbo.GiftTicket gt
						INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.RecStatus = 'A' 
						LEFT JOIN (
							SELECT GiftTicketRID, TicketIssueType, GiftTicketAcctType
							FROM #tmpGiftAccountTypeUpgradeIssuanceExist 
							WHERE SummaryStatus  IN ('ACTIVE', 'PENDING_ACTIVE')
							GROUP BY GiftTicketRID, TicketIssueType, GiftTicketAcctType 
						) tmp ON tmp.GiftTicketRID = gt.RowID AND gtatr.IssueType = 'PERIODICAL' AND gtatr.AccountType = tmp.GiftTicketAcctType
						WHERE gt.RecStatus = 'A' AND gtatr.AccountType = @ToAcctType AND gtatr.IssueType = 'PERIODICAL' 
						AND (
							tmp.GiftTicketRID IS NULL
						)
					END

					
					SET @OriginalRank = @OriginalRank - 1
				END

            END;
			--adjust acct type
            ELSE IF @FmAcctTypeGroup <> @ToAcctTypeGroup
            BEGIN
				IF @FmAcctTypeGroup = 'S' OR @ToAcctTypeGroup = 'S'
				BEGIN
					IF @FmAcctTypeGroup = 'S'
					BEGIN
						SET @pSummaryCancelType = 'WITHDRAW_SHARES_CANCEL' 
					END
					ELSE IF @ToAcctTypeGroup = 'S'
					BEGIN
						SET @pSummaryCancelType = 'HOLD_SHARES_CANCEL' 
					END
					--for hold/withdraw share
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
					SELECT tmp.RowID,
						@GiftBotUsrID,
						@pSummaryCancelType
					FROM #tmpGiftAccountTypeUpgradeIssuanceExist tmp
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
					WHERE tmp.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE') AND SUBSTRING(tmp.GiftTicketAcctType,1,1) = @FmAcctTypeGroup --terminal all gift from another type group
					AND (
						(gtatr.IssueType = 'ONE_OFF' AND gtatr.ReserveRule <> 'THIS') OR
						(gtatr.IssueType = 'PERIODICAL')
					)
					--insert
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceInsert
					SELECT  AgentCodeIn = @AgentCodeIn,
							GiftTicketRID = gt.RowID,
							GiftTicketAcctType = gtatr.AccountType,
							CategoryCode = gt.CategoryCode,
							TicketIssueType = gt.IssueType,
							IssuedAccountType = @ToAcctType,
							IsUnlimited = gtatr.IsUnlimited,
							Qty = gtatr.Qty,
							OnHoldQty = 0,
							UsedQty = 0,
							AcquiredSource = 'SYSTEM',
							EffectiveDT = @sNow,
							ExpiryDT = IIF(gtatr.IssueType = 'PERIODICAL', IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfMonth, @EndDateTimeOfYear), NULL),
							RecStatus = 'A',
							CrtTimestamp = @sNow, 
							CrtBy = @GiftBotUsrID,
							UpdDT = @sNow, 
							UpdBy = @GiftBotUsrID,
							CancelledQty = 0,
							DeletedQty = 0,
							SummaryStatus = 'ACTIVE'
					FROM dbo.GiftTicket gt
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.RecStatus = 'A'
					LEFT JOIN (
						SELECT GiftTicketRID, TicketIssueType, GiftTicketAcctType 
						FROM #tmpGiftAccountTypeUpgradeIssuanceExist 
						GROUP BY GiftTicketRID, TicketIssueType, GiftTicketAcctType 
					) tmp ON tmp.GiftTicketRID = gt.RowID AND gtatr.IssueType = 'ONE_OFF' AND gtatr.IssueRule = 'ONCE_PER_ACCT' AND gtatr.AccountType = tmp.GiftTicketAcctType
					WHERE gt.RecStatus = 'A' 
					AND (
						(gtatr.AccountType = @ToAcctType AND gtatr.IssueType = 'PERIODICAL')
						OR					
					    (
							@pSummaryCancelType = 'HOLD_SHARES_CANCEL' AND
							SUBSTRING(gtatr.AccountType, 1, 1) = @ToAcctTypeGroup AND CAST(SUBSTRING(gtatr.AccountType, 2, 2)  AS INT) <= @ToAcctTypeRank
						)
					)
					AND tmp.GiftTicketRID IS NULL
				END
                ELSE
                BEGIN
					SET @pSummaryCancelType = 'LINE_CHANGE_CANCEL' 
                
					--delete gift summary
					INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
					SELECT tmp.RowID,
						@GiftBotUsrID,
						@pSummaryCancelType
					FROM #tmpGiftAccountTypeUpgradeIssuanceExist tmp
					INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
					WHERE tmp.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE') AND SUBSTRING(tmp.GiftTicketAcctType,1,1) = @FmAcctTypeGroup --terminal all gift from another type group
					AND (
						(gtatr.IssueType = 'ONE_OFF' AND gtatr.ReserveRule <> 'THIS')
					)
                END
            END;

			
			--terminal all non-keeping gift summary except the gift summary's IssuedAccountType is same as ToAcctType
			INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
			(
				RowID,
				UpdBy,
				SummaryStatus
			)
			SELECT tmp.RowID,
				@GiftBotUsrID,
				@pSummaryCancelType
			FROM #tmpGiftAccountTypeUpgradeIssuanceExist tmp
			INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
			WHERE tmp.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE') AND gtatr.ReserveRule = 'THIS' AND gtatr.IssueType = 'ONE_OFF' AND tmp.GiftTicketAcctType <> @ToAcctType

			--terminal manual gift summary if necessary
			INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceDelete
			(
				RowID,
				UpdBy,
				SummaryStatus
			)
			SELECT tmp.RowID,
				@GiftBotUsrID,
				@pSummaryCancelType
			FROM
			(
				SELECT  RowID = gs.RowID,
						AgentCodeIn = @AgentCodeIn,
						GiftTicketRID = gs.GiftTicketRID,
						GiftTicketAcctType = gs.GiftTicketAcctType,
						CategoryCode = gs.CategoryCode,
						TicketIssueType = gs.TicketIssueType,
						IssuedAccountType = gs.IssuedAccountType,
						RecStatus = gs.RecStatus 
				FROM dbo.GiftSummary gs
				WHERE gs.AgentCodeIn = @AgentCodeIn AND gs.AcquiredSource = 'MANUAL' AND gs.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE')
			) tmp
			INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = tmp.GiftTicketRID AND gtatr.AccountType = tmp.GiftTicketAcctType
			WHERE 
			(
				(tmp.GiftTicketAcctType <> 'N01' AND SUBSTRING(tmp.GiftTicketAcctType, 1, 1) <> @ToAcctTypeGroup) --line change
				OR SUBSTRING(tmp.GiftTicketAcctType, 1, 1) = @ToAcctTypeGroup AND CAST(SUBSTRING(tmp.GiftTicketAcctType, 2, 2)  AS INT) > @ToAcctTypeRank --downgrade
				OR SUBSTRING(tmp.GiftTicketAcctType, 1, 1) = @ToAcctTypeGroup AND CAST(SUBSTRING(tmp.GiftTicketAcctType, 2, 2)  AS INT) < @ToAcctTypeRank AND gtatr.ReserveRule = 'THIS' --upgrade
			)
        END
		ELSE IF @FmAcctType = 'N01' AND @ToAcctType = 'N01' --TODO  N01
		BEGIN
			
			--select new acctType gift tickets (ONE_OFF, PERIODICAL)
			INSERT INTO #tmpGiftAccountTypeUpgradeIssuanceInsert
			SELECT  AgentCodeIn = @AgentCodeIn,
					GiftTicketRID = gt.RowID,
					GiftTicketAcctType = gtatr.AccountType,
					CategoryCode = gt.CategoryCode,
					TicketIssueType = gt.IssueType,
					IssuedAccountType = @ToAcctType,
					IsUnlimited = gtatr.IsUnlimited,
					Qty = gtatr.Qty,
					OnHoldQty = 0,
					UsedQty = 0,
					AcquiredSource = 'SYSTEM',
					EffectiveDT = @sNow,
					ExpiryDT = IIF(gtatr.IssueType = 'PERIODICAL', IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfMonth, @EndDateTimeOfYear), NULL),
					RecStatus = 'A',
					CrtTimestamp = @sNow, 
					CrtBy = @GiftBotUsrID,
					UpdDT = @sNow, 
					UpdBy = @GiftBotUsrID,
					CancelledQty = 0,
					DeletedQty = 0,
					SummaryStatus = 'ACTIVE'
			FROM dbo.GiftTicket gt
			INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gt.RowID AND gtatr.RecStatus = 'A'
			WHERE gt.RecStatus = 'A' AND gtatr.AccountType = @ToAcctType
		END
        --update GiftAgentAccountType record
		DECLARE @SetGiftAgentAccountTypeJSON VARCHAR(MAX);
		SET @LatestMonthlyAccountType = @ToAcctType
		
		SET @SetGiftAgentAccountTypeJSON  = 
		(
			SELECT
				AgentCodeIn = tmp.AgentCodeIn,
				LatestAgentAccountTypeTranRID = tmp.RowID,
				LatestAgentAccountTypeTranUpdDT = tmp.UpdDT,
				LatestMonthlyAccountType = @LatestMonthlyAccountType,
				LatestMonthlyUpdDT = IIF(@LatestMonthlyAccountType IS NULL, NULL, @sNow),
				UpdBy = @GiftBotUsrID,
				RecStatus = 'A',
				RecordState = 'U'
			FROM #sDataSet_AgentAccountTypeTran tmp
			INNER JOIN dbo.GiftAgentAccountType gaat
			ON tmp.AgentCodeIn = gaat.AgentCodeIn AND gaat.ReserveDT = @ReserveDT
			
			FOR JSON PATH
		)

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		--SELECT @SetGiftAgentAccountTypeJSON
		EXEC spa.SetGiftAgentAccountType @pBaseJson = @pBaseJson,
								@pJson = @SetGiftAgentAccountTypeJSON,
								@pMainCompNo = @GiftBotCompNo,
								@pIsReturnRID = 'N',
								@pErrCode = @pErrCode,
								@pErrMsg = @pErrMsg
		IF @pErrCode > 0
		BEGIN
			;THROW @pErrCode, @pErrMsg, 1;
		END
		
		--set GiftSummary record
		DECLARE @SetGiftSummaryJSON VARCHAR(MAX);
		SET @SetGiftSummaryJSON = 
		(
				SELECT u.* FROM
			(SELECT
				RowID = NULL,
				AgentCodeIn,
				GiftTicketRID,
				GiftTicketAcctType,
				CategoryCode,
				TicketIssueType,
				IssuedAccountType,
				IsUnlimited,
				Qty,
				OnHoldQty,
				UsedQty,
				AcquiredSource,
				EffectiveDT,
				ExpiryDT,
				RecStatus,
				CrtTimestamp,
				CrtBy,
				UpdDT,
				UpdBy,
				CancelledQty,
				DeletedQty,
				tmp.SummaryStatus,
				RecordState = 'I'
			FROM #tmpGiftAccountTypeUpgradeIssuanceInsert tmp
			
			UNION
			
			SELECT
				RowID = tmp.RowID,
				AgentCodeIn = @AgentCodeIn,
				GiftTicketRID = NULL,
				GiftTicketAcctType = NULL,
				CategoryCode = NULL,
				TicketIssueType = NULL,
				IssuedAccountType = NULL,
				IsUnlimited = NULL,
				Qty = NULL,
				OnHoldQty = NULL,
				UsedQty = NULL,
				AcquiredSource = NULL,
				EffectiveDT = NULL,
				ExpiryDT = NULL,
				RecStatus = NULL,
				CrtTimestamp = NULL,
				CrtBy = NULL,
				UpdDT = NULL,
				UpdBy = NULL,
				CancelledQty = NULL,
				DeletedQty = NULL,
				tmp.SummaryStatus,
				RecordState = 'U'
			FROM #tmpGiftAccountTypeUpgradeIssuanceDelete tmp
			) u
			INNER JOIN dbo.GiftAgentAccountType gaat
			ON u.AgentCodeIn = gaat.AgentCodeIn AND gaat.ReserveDT = @ReserveDT
			FOR JSON PATH
		)
		--SELECT @SetGiftSummaryJSON
		IF @SetGiftSummaryJSON IS NOT NULL
		BEGIN
			EXEC spa.SetGiftSummary @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                        @pJson = @SetGiftSummaryJSON,                 -- nvarchar(max)
			                        @pMainCompNo = @GiftBotCompNo,             -- int
			                        @pIsReturnRID = @pReturnResultSet,
									@pErrCode = @pErrCode,
									@pErrMsg = @pErrMsg
			IF @pErrCode > 0
			BEGIN
				;THROW @pErrCode, @pErrMsg, 1;
			END	
		END

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    -- Return RowID List
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;

        IF @pErrMsg = ''
        BEGIN
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
        END;

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log	
            EXEC spa.WriteErrorLog @GiftBotCompNo,
                                   @GiftBotCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;

        END;
        ELSE
            THROW;

        DROP TABLE IF EXISTS #sBaseDataSet_GiftAccountTypeUpgradeIssuance;
        DROP TABLE IF EXISTS #sDataSet_AgentAccountTypeTran;
        DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceExist;
        DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceInsert;
        DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceDelete;
    END CATCH;

    DROP TABLE IF EXISTS #sBaseDataSet_GiftAccountTypeUpgradeIssuance;
    DROP TABLE IF EXISTS #sDataSet_AgentAccountTypeTran;
    DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceExist;
    DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceInsert;
    DROP TABLE IF EXISTS #tmpGiftAccountTypeUpgradeIssuanceDelete;
END;
GO
