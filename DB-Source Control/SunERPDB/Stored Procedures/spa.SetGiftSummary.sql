SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetGiftSummary]
    (
	  @pBaseJson NVARCHAR(MAX),--TestMode, NonceToken & LastUpdDT
      @pJson NVARCHAR(MAX) ,    
	  @pMainCompNo INT,  	  
	  @pIsReturnRID CHAR(1) = 'N',
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        SET XACT_ABORT ON;
        SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'GiftSummary' ,
                @sBeginTranCount	INT = 0 ,          
                @sRecCount			INT = 0,
                @sCurrIndex		    INT = 1,
                @sRowID				BIGINT = 0,
                @sNow				DATETIME2 = dbo.fnUTC8Now(),
                @sSetJson NVARCHAR(MAX);
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now();  -- For Checking Update is valid

		SELECT * 
		INTO #sBaseDataSet_GiftSummary
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftSummary ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftSummary ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftSummary
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, 
         AgentCodeIn VARCHAR(14), 
         GiftTicketRID BIGINT, 
         GiftTicketAcctType VARCHAR(20), 
         GiftSummaryNo VARCHAR(50), 
         CategoryCode VARCHAR(50), 
         TicketIssueType NVARCHAR(50), 
         IssuedAccountType VARCHAR(10), 
         IsUnlimited BIT, 
         Qty INT, 
         OnHoldQty INT, 
         UsedQty INT, 
         CancelledQty INT, 
         DeletedQty INT, 
         RemainingQty INT,
         AcquiredSource VARCHAR(20), 
         EffectiveDT DATETIME2(7), 
         ExpiryDT DATETIME2(7), 
         RecStatus CHAR(1), 
         CrtTimestamp DATETIME2(7), 
         CrtBy BIGINT, 
         UpdDT DATETIME2(7), 
         UpdBy BIGINT, 
         RecordState VARCHAR(1),
         
         OldQty INT,
         OldIsUnlimited BIT,
         Remark NVARCHAR(200),
		 SummaryStatus VARCHAR(20));        
        BEGIN TRY	  

            DECLARE @sCheckRealAgent INT;			
            ;WITH cteLineGrp AS (
                SELECT mclg.wLineGrp 
                FROM RollsMary.dbo.mCompanyLineGrp mclg
                WHERE mclg.wLineGrp <> ''
                AND mclg.wExpireYearMth = ''
            )
            SELECT TOP 1 @sCheckRealAgent = 1
            FROM #sDataSet_SetGiftSummary tmp 
            OUTER APPLY (
                SELECT TOP 1 HasAcctType = 1 
                FROM dbo.GiftTicketAcctTypeRule gtatr
                WHERE tmp.GiftTicketRID = gtatr.GiftTicketRID
                AND gtatr.AccountType = (
                    SELECT TOP 1 a.wAccountType FROM RollsMary.dbo.mAgent a
                    LEFT JOIN dbo.LookUpItem lookup ON lookup.RecType = 'AGENT_ACCOUNT_TYPE_LST_ALL' AND lookup.RecCode = a.wAccountType AND lookup.RecStatus = 'A'
                    LEFT JOIN cteLineGrp c
                        ON c.wLineGrp = a.wLineGrp
                    LEFT JOIN cteLineGrp cc
                        ON cc.wLineGrp = a.wShareGrp
                    WHERE a.wType = 'AGENT'
                    AND a.wStatus = 'A'
                    AND c.wLineGrp IS NULL
                    AND cc.wLineGrp IS NULL
                    AND a.wAgentLevel >= 3 
                    AND a.wAgentCodeIn = tmp.AgentCodeIn
                )
                AND gtatr.RecStatus = 'A'
            ) qual 
            WHERE tmp.RecordState = 'I'
            AND ISNULL(qual.HasAcctType, 0) = 0

            -- SQL is not correct
            IF @sCheckRealAgent IS NOT NULL 
				AND EXISTS (SELECT 1 FROM #sDataSet_SetGiftSummary tmp WHERE tmp.AcquiredSource = 'MANUAL')
            BEGIN
                SET @pErrCode = 1006
                SET @pErrMsg = N'所屬身分層級 不合資格'
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftSummary tmp 
                INNER JOIN dbo.GiftSummary gs ON gs.RowID = tmp.RowID
                WHERE tmp.RecordState = 'U'
                AND gs.RecStatus = 'T')
            BEGIN
                SET @pErrCode = 1003
                SET @pErrMsg = N'不允許更新已失效既記錄'
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftSummary tmp WHERE (tmp.EffectiveDT IS NULL OR DATEPART(year, tmp.EffectiveDT) = 1) AND (tmp.ExpiryDT IS NULL OR DATEPART(year, tmp.ExpiryDT) = 1) AND RecordState = 'I')
            BEGIN
                SET @pErrCode = 1000
                SET @pErrMsg = N'請輸入 生效時間 / 使用截止時間'
                RAISERROR (@pErrMsg, 11, 1);
            END

             IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftSummary tmp WHERE tmp.IsUnlimited = 0 AND (tmp.Qty IS NULL OR tmp.Qty <= 0) AND RecordState = 'I')
            BEGIN
                SET @pErrCode = 1005
                SET @pErrMsg = N'請輸入 最大使用值'
                RAISERROR (@pErrMsg, 11, 1);
            END

            -- Case IsUnlimited = true To IsUnlimited = false
            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftSummary tmp 
            INNER JOIN dbo.GiftSummary gs ON gs.RowID = tmp.RowID
            WHERE tmp.IsUnlimited = 0 
            AND gs.IsUnlimited = 1
            AND ISNULL(tmp.Qty, 0) < Abs(gs.RemainingQty) -- Get Absolute Value
            AND tmp.RecordState = 'U')
            BEGIN
                SET @pErrCode = 1004
                SET @pErrMsg = N'請輸入更大的數量 覆蓋以往兌換的總數 (' + (SELECT TOP 1 CONVERT(varchar(20), Abs(gs.RemainingQty)) FROM #sDataSet_SetGiftSummary tmp 
                                                                        INNER JOIN dbo.GiftSummary gs ON gs.RowID = tmp.RowID
                                                                        WHERE tmp.IsUnlimited = 0 
                                                                        AND gs.IsUnlimited = 1
                                                                        AND ISNULL(tmp.Qty, 0) < Abs(gs.RemainingQty)
                                                                        AND tmp.RecordState = 'U') + ')'
                RAISERROR (@pErrMsg, 11, 1);
            END

            UPDATE tmp SET
                tmp.SummaryStatus = (
                    CASE WHEN tmp.EffectiveDT IS NULL THEN 'ACTIVE' ELSE IIF(tmp.EffectiveDT <= @sNow, 'ACTIVE', 'PENDING_ACTIVE') END
                )
            FROM #sDataSet_SetGiftSummary tmp
            WHERE tmp.RecordState = 'I' 

            ;WITH cteLineGrp AS (
                SELECT mclg.wLineGrp 
                FROM RollsMary.dbo.mCompanyLineGrp mclg
                WHERE mclg.wLineGrp <> ''
                AND mclg.wExpireYearMth = ''
            )
            UPDATE tmp SET tmp.OnHoldQty = 0, tmp.UsedQty = 0, tmp.CancelledQty = 0, tmp.DeletedQty = 0, tmp.IssuedAccountType = a.wAccountType
            FROM #sDataSet_SetGiftSummary tmp
            INNER JOIN [RollsMary].dbo.mAgent a ON a.wAgentCodeIn = tmp.AgentCodeIn 
            LEFT JOIN cteLineGrp c ON c.wLineGrp = a.wLineGrp
            LEFT JOIN cteLineGrp cc ON cc.wLineGrp = a.wShareGrp
            WHERE a.wType = 'AGENT'
            AND a.wStatus = 'A'
            AND c.wLineGrp IS NULL
            AND cc.wLineGrp IS NULL
            AND a.wAgentLevel >= 3
            AND tmp.RecordState = 'I' 
            AND tmp.IssuedAccountType IS NULL

            UPDATE tmp SET tmp.CategoryCode = gt.CategoryCode, tmp.TicketIssueType = gt.IssueType
            FROM #sDataSet_SetGiftSummary tmp
            INNER JOIN dbo.GiftTicket gt ON gt.RowID = tmp.GiftTicketRID
            WHERE tmp.RecordState = 'I'
            
            UPDATE tmp SET tmp.Qty = (
                CASE WHEN tmp.IsUnlimited = 1 THEN 0 ELSE tmp.Qty END
            ), tmp.OldQty = gs.Qty,
            tmp.OldIsUnlimited = gs.IsUnlimited
            FROM #sDataSet_SetGiftSummary tmp
            LEFT JOIN dbo.GiftSummary gs ON gs.RowID = tmp.RowID
            WHERE tmp.RecordState IN ('I', 'U')


            IF EXISTS (SELECT TOP 1 * FROM #sDataSet_SetGiftSummary WHERE CategoryCode IS NULL AND RecordState = 'I')
            BEGIN
                SET @pErrCode = 1001
                SET @pErrMsg = N'請輸入 禮遇卷 ' + (SELECT TOP  1 CONVERT(varchar(20), GiftTicketRID) FROM #sDataSet_SetGiftSummary WHERE CategoryCode IS NULL)
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF EXISTS (SELECT TOP 1 * FROM #sDataSet_SetGiftSummary WHERE IssuedAccountType IS NULL AND RecordState = 'I')
            BEGIN
                SET @pErrCode = 1002
                SET @pErrMsg = N'請輸入 戶口號碼 ' + (SELECT TOP  1 AgentCodeIn FROM #sDataSet_SetGiftSummary WHERE IssuedAccountType IS NULL)
                RAISERROR (@pErrMsg, 11, 1);
            END


            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
        		
            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftSummary
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gs_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftSummary] gs_t
                        INNER JOIN #sDataSet_SetGiftSummary tmp ON gs_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftSummary
						WHERE RecordState = 'U' )
            BEGIN
                UPDATE gs_t SET 
                    IsUnlimited = ISNULL(tmp.IsUnlimited, gs_t.IsUnlimited), 
                    Qty = ISNULL(tmp.Qty, gs_t.Qty), 
                    OnHoldQty = ISNULL(tmp.OnHoldQty, gs_t.OnHoldQty), 
                    UsedQty = ISNULL(tmp.UsedQty, gs_t.UsedQty), 
                    CancelledQty = ISNULL(tmp.CancelledQty, gs_t.CancelledQty), 
                    DeletedQty = ISNULL(tmp.DeletedQty, gs_t.DeletedQty), 
                    EffectiveDT = ISNULL(tmp.EffectiveDT, gs_t.EffectiveDT), 
                    ExpiryDT = ISNULL(tmp.ExpiryDT, gs_t.ExpiryDT), 
                    SummaryStatus = ISNULL(tmp.SummaryStatus, gs_t.SummaryStatus), 
					RecStatus = ISNULL(tmp.RecStatus, gs_t.RecStatus), 
                    UpdDT = @sNow, 
                    UpdBy = ISNULL(tmp.UpdBy, gs_t.UpdBy) 
                FROM [dbo].[GiftSummary] gs_t INNER JOIN #sDataSet_SetGiftSummary tmp ON gs_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftSummary
						WHERE   RecordState = 'I' )
            BEGIN
				DECLARE @sStartRID BIGINT;
                -- Set RowID by Sequence
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftSummary WHERE RecordState = 'I'
				--update RowNum of 'I' record
				UPDATE tmp 
				SET RowNum = t.NewRowNum
				FROM #sDataSet_SetGiftSummary tmp
				INNER JOIN (
					SELECT RowNum, ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) AS NewRowNum
					FROM #sDataSet_SetGiftSummary
					WHERE RecordState = 'I'
				) t ON t.RowNum = tmp.RowNum

				EXEC spa.GetRowID_MutV3
					  @pCompNo = @pMainCompNo,   -- int
					  @pTableName = @sThisTableName, -- varchar(50)
					  @pRecNum = @sRecCount,	    -- bigint
					  @pReturnRID = @sRowID OUTPUT; -- bigint

				SET @sStartRID = @sRowID - (@sRecCount);
                -- Set GiftSummaryNo by Sequence
				UPDATE #sDataSet_SetGiftSummary SET RowID = @sStartRID + RowNum WHERE RecordState = 'I'

				EXEC spa.GetRowID_MutV3
					  @pCompNo = NULL,   -- int -- Noneed to pass mainCompNo
					  @pTableName = 'GiftSummaryNo', -- varchar(50)
					  @pRecNum = @sRecCount,	    -- bigint
					  @pReturnRID = @sRowID OUTPUT; -- bigint

				SET @sStartRID = @sRowID - (@sRecCount);

				UPDATE #sDataSet_SetGiftSummary
                SET GiftSummaryNo = 'A' + FORMAT(@sStartRID + RowNum, '00000000')
				
                INSERT  INTO [dbo].[GiftSummary]
                        ( RowID, AgentCodeIn, GiftTicketRID, GiftTicketAcctType, GiftSummaryNo, CategoryCode, TicketIssueType, IssuedAccountType, IsUnlimited, Qty, OnHoldQty, UsedQty, CancelledQty, DeletedQty, AcquiredSource, EffectiveDT, ExpiryDT, RecStatus, SummaryStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy)
                        SELECT RowID, AgentCodeIn, GiftTicketRID, GiftTicketAcctType, GiftSummaryNo, CategoryCode, TicketIssueType, IssuedAccountType, IsUnlimited, Qty, OnHoldQty, UsedQty, CancelledQty, DeletedQty, AcquiredSource, EffectiveDT, ExpiryDT, RecStatus, SummaryStatus, @sNow, CrtBy, @sNow, UpdBy FROM #sDataSet_SetGiftSummary
                        WHERE   RecordState = 'I';
            END;    

            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftSummary WHERE RecordState IN ('I', 'U') AND Qty IS NOT NULL ) 
            BEGIN
                SET @sSetJson = (
                    SELECT * 
                    FROM (
                        SELECT 
                            GiftSummaryRID = tmp.RowID,
                            Qty = (
                                CASE 
                                    WHEN ISNULL(tmp.IsUnlimited, tmp.OldIsUnlimited) = 0 THEN tmp.Qty - ISNULL(tmp.OldQty, 0)
                                    ELSE tmp.Qty 
                                END),
                            ActionType = (
                                CASE WHEN (tmp.Qty - ISNULL(tmp.OldQty, 0)) < 0 THEN 'REMOVE' ELSE 'ADD' END
                            ),
                            AcquiredSource = tmp.AcquiredSource,
                            RecStatus = 'A',
                            UpdBy = tmp.UpdBy,
                            IsUnlimited = ISNULL(tmp.IsUnlimited, tmp.OldIsUnlimited),
                            Remark = tmp.Remark,
                            RecordState = 'I'
                        FROM #sDataSet_SetGiftSummary tmp
                        WHERE tmp.RecordState IN ('I', 'U') 
                        AND tmp.Qty IS NOT NULL
                    ) rs
                    FOR JSON PATH
                )

                IF @sSetJson IS NOT NULL
                BEGIN
                    EXEC spa.SetGiftSummaryTran @pBaseJson, @sSetJson, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT 
                    IF @pErrCode > 0
                    BEGIN 
                        ;THROW @pErrCode, @pErrMsg, 1;
                    END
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
			IF @pIsReturnRID = 'Y'
			BEGIN
				SELECT  RowID
				FROM #sDataSet_SetGiftSummary;
			END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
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

			IF @pErrMsg = '' BEGIN
				SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
			END

            IF @sErrorNum = 547
            BEGIN
                SET @pErrMsg = N'兌換數量不足'
            END

            IF @sErrorNum = 2601
            BEGIN
                SET @pErrMsg = N'重複記錄, 請更新舊記錄'
            END
            

            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;

                    -- Write Log	
					EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
				
                END;
            ELSE
                THROW;             			
                              
        END CATCH;

        DROP TABLE IF EXISTS #sDataSet_SetGiftSummary 
        DROP TABLE IF EXISTS #sBaseDataSet_GiftSummary 
    END;
GO
