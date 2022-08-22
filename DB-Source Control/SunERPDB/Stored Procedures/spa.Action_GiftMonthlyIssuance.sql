SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[Action_GiftMonthlyIssuance]
(
	@ExpiryDate DATE = NULL,
    @pBaseJson NVARCHAR(MAX) = NULL, --TestMode, NonceToken & LastUpdDT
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
    INTO #sBaseDataSet_GiftMonthlyIssuance
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT,
            NonceToken VARCHAR(64),
            LastUpdDT DATETIME2(7)
        );

    IF EXISTS (SELECT 1 FROM #sBaseDataSet_GiftMonthlyIssuance ds)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(ds.TestMode, 0),
               @sNonceToken = ISNULL(ds.NonceToken, ''),
               @sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
        FROM #sBaseDataSet_GiftMonthlyIssuance ds;
    END;
    ---------- END Base Param------------------------------------

    BEGIN TRY
        DECLARE @Count INT = 0,
				@EndOfLastMonth DATE = IIF(@ExpiryDate IS NOT NULL, @ExpiryDate, CAST(@sNow AS DATE));

		DECLARE @EndDateTimeOfLastMonth DATETIME2(7) = [dbo].[fnDateTimeToMonthlyEndDateTime](EOMONTH(DATEADD(MONTH, -1, @EndOfLastMonth))),
				@EndDateTimeOfThisMonth DATETIME2(7) = [dbo].[fnDateTimeToMonthlyEndDateTime](@EndOfLastMonth),

				--cannot be modified as it is the factor of yearly condition checking
				@EndDateTimeOfLastYear DATETIME2(7) = IIF(MONTH(@EndOfLastMonth) = 1, [dbo].[fnDateTimeToYearlyEndDateTime](DATEFROMPARTS(YEAR(@EndOfLastMonth) - 1, 12, 31)), NULL),
				@EndDateTimeOfThisYear DATETIME2(7) = [dbo].[fnDateTimeToYearlyEndDateTime](@EndOfLastMonth),                
				@GiftBotUsrID BIGINT = 0,
                @GiftBotCompNo INT = 0;
		
		--log
		--SELECT MONTH(@EndOfLastMonth), @EndOfLastMonth, @sNow, @EndDateTimeOfLastMonth, @EndDateTimeOfThisMonth, @EndDateTimeOfLastYear, @EndDateTimeOfThisYear, 111
		--RETURN -99
		SELECT @GiftBotUsrID = wValue, @GiftBotCompNo = wCompNo FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'GIFT_BOT_USERID'
        

		CREATE TABLE #tmpGiftMonthlyAcctType (
			AgentCodeIn VARCHAR(14),
			AgentAccountType VARCHAR(10),
			SnapShotAccountType VARCHAR(10),
			LastUpdateAccountType VARCHAR(10),
			MthEndAccountType VARCHAR(10)
		);

		CREATE TABLE #tmpGiftMonthlyAcctTypeSummary (
			AgentCodeIn VARCHAR(14),
			MthEndAccountType VARCHAR(10),
			AcctTypeGroup CHAR(1),
			AcctTypeRank INT,
			ReserveRule VARCHAR(50),
			OriginalMthEndAccountType VARCHAR(10),
			IsOriginal BIT
		);

		CREATE TABLE #tmpGiftMonthlyIssuance_Old
        (
            RowID BIGINT NOT NULL,
            AgentCodeIn BIGINT NOT NULL,
            UpdBy BIGINT NOT NULL,
			SummaryStatus VARCHAR(50) NOT NULL
        );

		CREATE TABLE #tmpGiftMonthlyIssuance_New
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
		
		INSERT INTO #tmpGiftMonthlyAcctType
		(
		    AgentCodeIn,
		    AgentAccountType,
		    SnapShotAccountType,
		    LastUpdateAccountType,
		    MthEndAccountType
		)
		EXEC spq.GetMthEndAccountType @pAgentCodeInJson = NULL,
									@sCurDateTime = @EndOfLastMonth;-- nvarchar(max)

		--delete already done record
		DELETE tmp FROM #tmpGiftMonthlyAcctType tmp
		INNER JOIN dbo.GiftAgentAccountType gaat ON gaat.AgentCodeIn = tmp.AgentCodeIn 
		WHERE gaat.LatestMonthlyUpdDT > @EndDateTimeOfLastMonth OR LEN(tmp.MthEndAccountType) <> 3
		
		IF NOT EXISTS (
			SELECT 1 FROM #tmpGiftMonthlyAcctType
		)
		BEGIN
			RETURN 0;
		END
		--log
		--SELECT * FROM #tmpGiftMonthlyAcctType
		INSERT INTO #tmpGiftMonthlyAcctTypeSummary
		(
		    AgentCodeIn,
		    MthEndAccountType,
		    AcctTypeGroup,
		    AcctTypeRank,
		    ReserveRule,
			OriginalMthEndAccountType,
			IsOriginal 
		)
		SELECT tmp.AgentCodeIn,
				tmp.MthEndAccountType,
				SUBSTRING(tmp.MthEndAccountType, 1, 1),
				SUBSTRING(tmp.MthEndAccountType, 2, 2),
				ReserveRule = 'THIS',
				tmp.MthEndAccountType,
				1
		FROM #tmpGiftMonthlyAcctType tmp

		--no need to issue lower account type's periodical giftTicket
		/*
		--get all exist acct type from lookupitem
		SELECT tmp.AcctTypeGroup AS AcctTypeGroup, 
			MAX(tmp.AcctTypeRank) AS AcctTypeRank, 
			ROW_NUMBER() OVER (ORDER BY MAX(tmp.AcctTypeRank) DESC) AS RowNum
		INTO #tmpAcctType
		FROM 
		(
			SELECT RecCode AS AcctType,
				SUBSTRING(RecCode, 1, 1) AS AcctTypeGroup,
				SUBSTRING(RecCode, 2, 2) AS AcctTypeRank
			FROM dbo.LookUpItem
			WHERE RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL'
			AND LEN(RecCode) = 3 
		) tmp
		GROUP BY tmp.AcctTypeGroup
		--insert all agentcodein gift acctType with reserveRule so that they can receive 'this_upper' gift from lower acctType
		
		SELECT @sCurrIndex = 1, @sRecCount = COUNT(*) FROM #tmpAcctType;

		DECLARE @CurrentRank INT, 
				@CurrentGroup CHAR(1),
				@CurrentAcctType VARCHAR(10);
				
        WHILE @sCurrIndex <= @sRecCount
        BEGIN
            SELECT @CurrentRank = AcctTypeRank, @CurrentGroup = AcctTypeGroup
            FROM #tmpAcctType
            WHERE RowNum = @sCurrIndex
			

			WHILE @CurrentRank > 0
            BEGIN
				
				SET @CurrentAcctType = CONCAT(@CurrentGroup, '0', @CurrentRank)
                INSERT INTO #tmpGiftMonthlyAcctTypeSummary
				(
					AgentCodeIn,
					MthEndAccountType,
					AcctTypeGroup,
					AcctTypeRank,
					ReserveRule,
					OriginalMthEndAccountType,
					IsOriginal
				)
				SELECT tmp.AgentCodeIn,
						@CurrentAcctType,
						@CurrentGroup,
						@CurrentRank,
						ReserveRule = 'THIS_UPPER',
						tmp.OriginalMthEndAccountType,
						0
				FROM #tmpGiftMonthlyAcctTypeSummary tmp
				WHERE tmp.IsOriginal = 1
					AND (
						tmp.AcctTypeGroup = @CurrentGroup AND tmp.AcctTypeRank >= @CurrentRank OR
						@CurrentGroup = 'N' AND @CurrentRank = 1
					)

				SET @CurrentRank = @CurrentRank - 1
            END;
            SET @sCurrIndex = @sCurrIndex + 1;
        END;
		*/
		--log
		--SELECT * FROM #tmpAcctType
		--SELECT * FROM #tmpGiftMonthlyAcctTypeSummary
		--Reserve GiftAgentAccountType record
		DECLARE @ReserveGiftAgentAccountTypeJSON VARCHAR(MAX),
				@ReserveDT DATETIME2 = dbo.fnUTC8Now();
				
		SET @ReserveGiftAgentAccountTypeJSON  = 
		(
			SELECT
				AgentCodeIn = tmp.AgentCodeIn,
				ReserveDT = @ReserveDT,
				UpdBy = @GiftBotUsrID,
				RecordState = 'U'
			FROM #tmpGiftMonthlyAcctType tmp
			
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
		
		-- update reserve time to prevent insert
		--UPDATE dbo.GiftAgentAccountType SET ReserveDT = dbo.fnUTC8Now()
		--terminal all month gift summary and if month = 12, yearly gift summary
		INSERT INTO #tmpGiftMonthlyIssuance_Old
		(
			RowID,
			AgentCodeIn,
			UpdBy,
			SummaryStatus
		)
		SELECT gs.RowID,
			tmp.AgentCodeIn,
			@GiftBotUsrID,
			IIF(tmp.MthEndAccountType = gs.GiftTicketAcctType, 'MONTHLY_GIFT_REFRESH_CANCEL', 'MONTHLY_GIFT_CANCEL')
		FROM #tmpGiftMonthlyAcctType tmp
		INNER JOIN dbo.GiftSummary gs ON tmp.AgentCodeIn = gs.AgentCodeIn
		INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.GiftTicketRID = gs.GiftTicketRID AND gtatr.AccountType = gs.GiftTicketAcctType
		WHERE gs.SummaryStatus IN ('ACTIVE', 'PENDING_ACTIVE') AND gtatr.IssueType = 'PERIODICAL' 
		AND (
			(gtatr.IssueRule = 'MONTHLY' AND gs.ExpiryDT <= @EndDateTimeOfLastMonth) 
			OR (@EndDateTimeOfLastYear IS NOT NULL AND gtatr.IssueRule = 'YEARLY' AND gs.ExpiryDT <= @EndDateTimeOfThisYear )
			OR (gtatr.IssueRule = 'YEARLY' AND gs.GiftTicketAcctType <> 'N01' AND gs.GiftTicketAcctType <> tmp.MthEndAccountType)
		)
		
		--insert new gift summary
		INSERT INTO #tmpGiftMonthlyIssuance_New
		(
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
			SummaryStatus
		)
		SELECT  AgentCodeIn = tmp.AgentCodeIn,
				GiftTicketRID = gt.RowID,
				GiftTicketAcctType = gtatr.AccountType,
				CategoryCode = gt.CategoryCode,
				TicketIssueType = gt.IssueType,
				IssuedAccountType = tmp.OriginalMthEndAccountType,
				IsUnlimited = gtatr.IsUnlimited,
				Qty = gtatr.Qty,
				OnHoldQty = 0,
				UsedQty = 0,
				AcquiredSource = 'SYSTEM',
				EffectiveDT = @EndDateTimeOfLastMonth,
				ExpiryDT = IIF(gtatr.IssueType = 'PERIODICAL', IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfThisMonth, @EndDateTimeOfThisYear), NULL),
				RecStatus = 'A',
				CrtTimestamp = @sNow, 
				CrtBy = @GiftBotUsrID,
				UpdDT = @sNow, 
				UpdBy = @GiftBotUsrID,
				CancelledQty = 0,
				DeletedQty = 0,
				SummaryStatus = IIF(@ExpiryDate IS NOT NULL, 'PENDING_ACTIVE' ,'ACTIVE')
		FROM #tmpGiftMonthlyAcctTypeSummary tmp
		INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.AccountType = tmp.MthEndAccountType AND gtatr.IssueType = 'PERIODICAL' AND gtatr.RecStatus = 'A' --AND gtatr.ReserveRule = tmp.ReserveRule 
		INNER JOIN dbo.GiftTicket gt ON gtatr.GiftTicketRID = gt.RowID AND gt.RecStatus = 'A'
		WHERE gt.RecStatus = 'A'
		AND (
			gtatr.IssueRule = 'MONTHLY' OR
			@EndDateTimeOfLastYear IS NOT NULL AND gtatr.IssueRule = 'YEARLY'
		)
		--for line change, reissue yearly gift when mthEndAccountType changed
		IF @EndDateTimeOfLastYear IS NULL
		BEGIN
			INSERT INTO #tmpGiftMonthlyIssuance_New
			(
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
				SummaryStatus
			)
			SELECT  AgentCodeIn = tmp.AgentCodeIn,
				GiftTicketRID = gt.RowID,
				GiftTicketAcctType = gtatr.AccountType,
				CategoryCode = gt.CategoryCode,
				TicketIssueType = gt.IssueType,
				IssuedAccountType = tmp.OriginalMthEndAccountType,
				IsUnlimited = gtatr.IsUnlimited,
				Qty = gtatr.Qty,
				OnHoldQty = 0,
				UsedQty = 0,
				AcquiredSource = 'SYSTEM',
				EffectiveDT = @EndDateTimeOfLastMonth,
				ExpiryDT = IIF(gtatr.IssueType = 'PERIODICAL', IIF(gtatr.IssueRule = 'MONTHLY', @EndDateTimeOfThisMonth, @EndDateTimeOfThisYear), NULL),
				RecStatus = 'A',
				CrtTimestamp = @sNow, 
				CrtBy = @GiftBotUsrID,
				UpdDT = @sNow, 
				UpdBy = @GiftBotUsrID,
				CancelledQty = 0,
				DeletedQty = 0,
				SummaryStatus = IIF(@ExpiryDate IS NOT NULL, 'PENDING_ACTIVE' ,'ACTIVE')
			FROM #tmpGiftMonthlyAcctTypeSummary tmp
			INNER JOIN dbo.GiftTicketAcctTypeRule gtatr ON gtatr.AccountType = tmp.MthEndAccountType AND gtatr.IssueType = 'PERIODICAL' AND gtatr.RecStatus = 'A' --AND gtatr.ReserveRule = tmp.ReserveRule
			INNER JOIN dbo.GiftTicket gt ON gtatr.GiftTicketRID = gt.RowID AND gt.RecStatus = 'A'
			INNER JOIN dbo.GiftAgentAccountType gaat ON gaat.AgentCodeIn = tmp.AgentCodeIn AND gaat.LatestMonthlyAccountType <> tmp.MthEndAccountType
			LEFT JOIN dbo.GiftSummary gs ON gs.RowID IN (
				SELECT gs.RowID FROM dbo.GiftSummary gs 
				WHERE gs.AgentCodeIn = tmp.AgentCodeIn 
				AND gs.GiftTicketAcctType = tmp.MthEndAccountType AND gs.SummaryStatus IN ('PENDING_ACTIVE' ,'ACTIVE') 
				AND gs.GiftTicketRID = gtatr.GiftTicketRID
			)
			WHERE gt.RecStatus = 'A'
			AND gtatr.IssueRule = 'YEARLY' 
			AND gs.RowID IS NULL
		END
        --update GiftAgentAccountType record
		DECLARE @sStartBatch INT = 1,
				@sBatchCount INT = 100,
				@SetGiftAgentAccountTypeJSON VARCHAR(MAX);
				
		CREATE TABLE #tmpSetGiftAgentAccountTypeResult (
			AgentCodeIn VARCHAR(14) NOT NULL
		)
		--batch update all record
		WHILE (1=1)
		BEGIN
			IF NOT EXISTS ( 
				SELECT 1 FROM #tmpGiftMonthlyAcctType 
				ORDER BY AgentCodeIn 
				OFFSET (@sStartBatch - 1) * @sBatchCount ROWS
				FETCH NEXT @sBatchCount ROWS ONLY
			)
			BEGIN
				BREAK
			END

			SET @SetGiftAgentAccountTypeJSON  = 
			(
				SELECT tmp.* 
				FROM dbo.GiftAgentAccountType gaat
				INNER JOIN (
					SELECT
						AgentCodeIn = tmp.AgentCodeIn,
						LatestMonthlyAccountType = tmp.MthEndAccountType,
						LatestMonthlyUpdDT = @EndDateTimeOfThisMonth,
						UpdBy = @GiftBotUsrID,
						RecStatus = 'A',
						RecordState = 'U'
					FROM #tmpGiftMonthlyAcctType tmp
					ORDER BY AgentCodeIn 
					OFFSET (@sStartBatch - 1) * @sBatchCount ROWS
					FETCH NEXT @sBatchCount ROWS ONLY
				) tmp
				ON tmp.AgentCodeIn = gaat.AgentCodeIn AND gaat.ReserveDT = @ReserveDT

				FOR JSON PATH
			)

			--log
			--SELECT @sStartBatch AS BATCH 

			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END;
		
			TRUNCATE TABLE #tmpSetGiftAgentAccountTypeResult

			INSERT INTO #tmpSetGiftAgentAccountTypeResult
			(
			    AgentCodeIn
			)
			EXEC spa.SetGiftAgentAccountType @pBaseJson = @pBaseJson,
									@pJson = @SetGiftAgentAccountTypeJSON,
									@pMainCompNo = @GiftBotCompNo,
									@pIsReturnRID = 'Y',
									@pErrCode = @pErrCode,
									@pErrMsg = @pErrMsg
			IF @pErrCode > 0
			BEGIN
				;THROW @pErrCode, @pErrMsg, 1;
			END
			--log
			--SELECT @ReserveDT, * FROM #tmpGiftMonthlyIssuance_Old
			--SELECT @ReserveDT, * FROM #tmpGiftMonthlyIssuance_New
			--set GiftSummary record
			DECLARE @SetGiftSummaryJSON VARCHAR(MAX);
			SET @SetGiftSummaryJSON = 
			(
				SELECT u.* FROM
					(SELECT
						RowID = NULL,
						tmp.AgentCodeIn,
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
					FROM #tmpGiftMonthlyIssuance_New tmp
					INNER JOIN #tmpSetGiftAgentAccountTypeResult tgaat
					ON tmp.AgentCodeIn = tgaat.AgentCodeIn
			
					UNION
			
					SELECT
						RowID = tmp.RowID,
						AgentCodeIn = tmp.AgentCodeIn,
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
					FROM #tmpGiftMonthlyIssuance_Old tmp
					INNER JOIN #tmpSetGiftAgentAccountTypeResult tgaat
					ON tmp.AgentCodeIn = tgaat.AgentCodeIn
				) u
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

			SET @sStartBatch = @sStartBatch + 1
		END
		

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

        DROP TABLE IF EXISTS #sBaseDataSet_GiftMonthlyIssuance;
		DROP TABLE IF EXISTS #tmpGiftMonthlyAcctType;
		DROP TABLE IF EXISTS #tmpGiftMonthlyAcctTypeSummary;
		DROP TABLE IF EXISTS #tmpGiftMonthlyIssuance_Old;
		DROP TABLE IF EXISTS #tmpGiftMonthlyIssuance_New;
		DROP TABLE IF EXISTS #tmpAcctType;
    END CATCH;

    DROP TABLE IF EXISTS #sBaseDataSet_GiftMonthlyIssuance;
	DROP TABLE IF EXISTS #tmpGiftMonthlyAcctType;
	DROP TABLE IF EXISTS #tmpGiftMonthlyAcctTypeSummary;
	DROP TABLE IF EXISTS #tmpGiftMonthlyIssuance_Old;
	DROP TABLE IF EXISTS #tmpGiftMonthlyIssuance_New;
	DROP TABLE IF EXISTS #tmpAcctType;
END;
GO
