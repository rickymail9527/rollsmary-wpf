SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [spa].[SetGiftTran]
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
        SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

        DECLARE @sThisTableName VARCHAR(50) = 'GiftTran' ,
            @sBeginTranCount	INT = 0 ,          
            @sRecCount			INT = 0,
	        @sCurrIndex		    INT = 1,
			@sRowID				BIGINT = 0,
            @sTranNo            BIGINT = 0,
			@sNow				DATETIME2 = dbo.fnUTC8Now();
        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
        
	    ----------Base Param------------------------------------
		DECLARE 
			@sTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = dbo.fnUTC8Now(),  -- For Checking Update is valid
			@sSetJson NVARCHAR(MAX),
            @sCurrentAgentCodeIn NVARCHAR(20);
		SELECT * 
		INTO #sBaseDataSet_GiftTran
		FROM 
			OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT, 
			NonceToken VARCHAR(64),			
			LastUpdDT datetime2(7) 
		);

		IF EXISTS(SELECT 1 FROM #sBaseDataSet_GiftTran ds)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(ds.TestMode, 0),
				@sNonceToken = ISNULL(ds.NonceToken, ''),
				@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
			FROM #sBaseDataSet_GiftTran ds
		END
		---------- END Base Param------------------------------------
    
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY CrtTimestamp ) ,
                *
        INTO    #sDataSet_SetGiftTran
        FROM    
			OPENJSON(@pJson)		
		WITH (
         RowID BIGINT, 
         GiftSummaryRID BIGINT,
         GiftTranNo VARCHAR(50),
         AgentCodeIn VARCHAR(14), 
         GiftTicketRID BIGINT, 
         GiftStatus VARCHAR(20), 
         FollowedBy BIGINT, 
         FollowedDT DATETIME2(7), 
         FollowedRemark NVARCHAR(MAX), 
         RecStatus CHAR(1), 
         CrtTimestamp DATETIME2(7), 
         CrtBy BIGINT, 
         UpdDT DATETIME2(7), 
         UpdBy BIGINT, 
         RecordState VARCHAR(1),
		 
         SkipUpdateQty BIT,
         OldGiftStatus VARCHAR(20),
		 Remark NVARCHAR(MAX),
		 LogDT DATETIME2(7)
		 );   

        BEGIN TRY

			-- FORCE UPDATE MISSING VALUE
            UPDATE tmp SET tmp.AgentCodeIn = gs.AgentCodeIn, tmp.GiftTicketRID =  gs.GiftTicketRID, tmp.GiftStatus = 'ISSUED'
            FROM #sDataSet_SetGiftTran tmp
            INNER JOIN dbo.GiftSummary gs ON gs.RowID = tmp.GiftSummaryRID
            WHERE gs.RecStatus = 'A'
            AND tmp.RecordState = 'I'
           
           -- TEMP, TO BE REMOVED LATER
            UPDATE tmp
            SET tmp.RecordState = 'D'
            FROM #sDataSet_SetGiftTran tmp
            WHERE tmp.RecordState IN ('U') AND tmp.GiftStatus = 'CANCEL_REDEEMED'


            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp 
                CROSS APPLY(
                    SELECT TOP 1 *
                    FROM dbo.GiftFreezeLog
                    WHERE AgentCodeIn = tmp.AgentCodeIn
                    AND Category = 'GIFT'
                    ORDER BY CrtTimeStamp DESC
                ) giftState
                WHERE tmp.RecordState = 'I' AND giftState.CurrentFreezeType IN ('HOLD', 'FREEZE'))
            BEGIN
                SET @pErrCode = 1006
                SET @pErrMsg = N'禮遇被凍結'
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF EXISTS(SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp WHERE tmp.UpdBy IS NULL)
            BEGIN
                SET @pErrCode = 1000
                SET @pErrMsg = N'INVALID UsrID'
                RAISERROR (@pErrMsg, 11, 1);
            END


            IF EXISTS(SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp INNER JOIN RollsMary.dbo.mSysTable mSys ON CONVERT(varchar(20), tmp.UpdBy) = mSys.wValue AND wItemCode = 'GIFT_SFAPP_USERID' WHERE tmp.RecordState IN ('U', 'D'))
            BEGIN
                SET @pErrCode = 1001
                SET @pErrMsg = N'沒有權限'
                RAISERROR (@pErrMsg, 11, 1);
            END


         


            -- BEFORE Insert (I)
            UPDATE tmp SET tmp.FollowedBy = 0, tmp.FollowedDT = NULL, tmp.FollowedRemark = ''
            FROM #sDataSet_SetGiftTran tmp
            INNER JOIN RollsMary.dbo.mSysTable mSys ON CONVERT(varchar(20), tmp.FollowedBy) = mSys.wValue AND wItemCode = 'GIFT_SFAPP_USERID'
            WHERE tmp.RecordState = 'I' 

            IF EXISTS(SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp WHERE tmp.AgentCodeIn IS NULL AND tmp.RecordState = 'I')
            BEGIN
                SET @pErrCode = 1002
                SET @pErrMsg = N'請選擇 禮遇'
                RAISERROR (@pErrMsg, 11, 1);
            END

            -- BEFORE Insert (I)

            ----- IMPORTANT -----
            -- UPDATE MATER DETAIL  
            UPDATE tmp
            SET tmp.OldGiftStatus = gt_t.GiftStatus, tmp.GiftSummaryRID = gt_t.GiftSummaryRID
            FROM #sDataSet_SetGiftTran tmp
            INNER JOIN [dbo].[GiftTran] gt_t ON gt_t.RowID = tmp.RowID	
            WHERE tmp.RecordState IN ('U', 'D')
            ----- IMPORTANT -----

            IF EXISTS (
                SELECT TOP 1 1
                FROM #sDataSet_SetGiftTran tmp 
                INNER JOIN [dbo].[GiftTran] gt_t ON gt_t.RowID = tmp.RowID	
                INNER JOIN dbo.GiftSummary gs ON gs.RowID = gt_t.GiftSummaryRID
                OUTER APPLY (
                    SELECT TOP 1 HasRights = CONVERT(BIT, 1)
                    FROM dbo.GiftTicketUserRole gtur
                    WHERE gtur.GiftTicketRID = gs.GiftTicketRID
                    AND gtur.RecStatus = 'A'
                    AND gtur.UserRole = (
                        SELECT TOP 1 usr.wRoleCd
                        FROM RollsMary.dbo.mUsr usr
                        WHERE usr.wStatus = 'ACTIVE'
                        AND usr.RowID = tmp.UpdBy
                    )
                ) usrRole 
                WHERE tmp.RecordState = 'U'
                AND tmp.GiftStatus = 'REDEEMED'
                AND tmp.OldGiftStatus = 'ISSUED'
                AND usrRole.HasRights IS NULL)
            BEGIN
                SET @pErrCode = 1007
                SET @pErrMsg = N'沒有權限'
                RAISERROR (@pErrMsg, 11, 1);
            END

            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp WHERE ISNULL(tmp.OldGiftStatus, 'NOTHING') <> tmp.GiftStatus OR tmp.RecordState IN ('D'))
            BEGIN

                SELECT 
                    rs.GiftSummaryRID, 
                    IssuedCnt = SUM(rs.IssuedCnt),
                    RedeemedCnt = SUM(rs.RedeemedCnt),
                    CancelledCnt = SUM(rs.CancelledCnt),
                    DeletedCnt = SUM(rs.DeletedCnt)
                INTO #sDataSet_SetSummaryQty
                FROM (

                    -- Update Inventoru When Gift Tran Insert
                    SELECT  tmp.GiftSummaryRID, 
                        IssuedCnt = SUM (
                            CASE WHEN tmp.GiftStatus = 'ISSUED' THEN 1 ELSE 0 END
                        ),
                        RedeemedCnt = 0,
                        CancelledCnt = 0,
                        DeletedCnt = 0
                    FROM #sDataSet_SetGiftTran tmp	
                    INNER JOIN dbo.GiftSummary gs WITH(UPDLOCK) ON tmp.GiftSummaryRID = gs.RowID
                    WHERE tmp.RecordState IN ('I')
                    AND ISNULL(tmp.OldGiftStatus, 'NOTHING') <> tmp.GiftStatus  -- IMPORTANT
                    GROUP BY tmp.GiftSummaryRID

                    UNION

                    -- Update Inventoru When Gift Tran Update
                    SELECT  tmp.GiftSummaryRID, 
                        IssuedCnt = SUM (
                            CASE WHEN tmp.GiftStatus = 'ISSUED' THEN 1 ELSE 0 END
                        ) - SUM (
                            CASE WHEN tmp.OldGiftStatus = 'ISSUED' THEN 1 ELSE 0 END
                        ),
                        RedeemedCnt = SUM(
                            CASE WHEN tmp.GiftStatus = 'REDEEMED' THEN 1 ELSE 0 END
                        ) - SUM (
                            CASE WHEN tmp.OldGiftStatus = 'REDEEMED' THEN 1 ELSE 0 END
                        ),
                        CancelledCnt = SUM(
                            CASE WHEN tmp.GiftStatus = 'CANCELLED' OR tmp.GiftStatus = 'CANCEL_REDEEMED' THEN 1 ELSE 0 END
                        ) - SUM (
                            CASE WHEN tmp.OldGiftStatus = 'CANCELLED' OR tmp.OldGiftStatus = 'CANCEL_REDEEMED' THEN 1 ELSE 0 END
                        ),
                        DeletedCnt = SUM(
                            CASE WHEN tmp.GiftStatus = 'DELETED' THEN 1 ELSE 0 END
                        ) - SUM (
                            CASE WHEN tmp.OldGiftStatus = 'DELETED' THEN 1 ELSE 0 END
                        )
                    FROM #sDataSet_SetGiftTran tmp	
                    INNER JOIN dbo.GiftTran gt ON gt.RowID = tmp.RowID
                    INNER JOIN dbo.GiftSummary gs WITH(UPDLOCK) ON gt.GiftSummaryRID = gs.RowID
                    WHERE tmp.RecordState IN ('U')
                    AND ISNULL(tmp.OldGiftStatus, 'NOTHING') <> tmp.GiftStatus  -- IMPORTANT
                    GROUP BY tmp.GiftSummaryRID

                    UNION ALL
                    
                    SELECT  tmp.GiftSummaryRID, 
                        IssuedCnt = -1 * SUM (
                            CASE WHEN tmp.OldGiftStatus = 'ISSUED' THEN 1 ELSE 0 END
                        ),
                        RedeemedCnt = -1 * SUM (
                            CASE WHEN tmp.OldGiftStatus = 'REDEEMED' THEN 1 ELSE 0 END
                        ),
                        CancelledCnt = -1 * SUM (
                            CASE WHEN tmp.OldGiftStatus = 'CANCELLED' OR tmp.OldGiftStatus = 'CANCEL_REDEEMED' THEN 1 ELSE 0 END
                        ),
                        DeletedCnt = -1 * SUM (
                            CASE WHEN tmp.OldGiftStatus = 'DELETED' THEN 1 ELSE 0 END
                        )
                    FROM #sDataSet_SetGiftTran tmp
                    INNER JOIN dbo.GiftTran gt ON gt.RowID = tmp.RowID
                    INNER JOIN dbo.GiftSummary gs WITH(UPDLOCK) ON gt.GiftSummaryRID = gs.RowID
                    WHERE tmp.RecordState IN ('D')
                    AND gt.RecStatus = 'A'
                    GROUP BY tmp.GiftSummaryRID
                ) rs
                GROUP bY rs.GiftSummaryRID

                SET @sSetJson = (
                    SELECT 
                        RowID = tmp.GiftSummaryRID,
                        OnHoldQty = gs.OnHoldQty + tmp.IssuedCnt,
                        UsedQty = gs.UsedQty + tmp.RedeemedCnt,
                        CancelledQty = gs.CancelledQty + tmp.CancelledCnt,
                        DeletedQty = gs.DeletedQty + tmp.DeletedCnt,
                        RecordState = 'U'
                    FROM #sDataSet_SetSummaryQty tmp 
                    INNER JOIN dbo.GiftSummary gs ON gs.RowID = tmp.GiftSummaryRID
                    FOR JSON PATH
                )
            END

             -- Duplicate Record when GiftStatus = ('ISSUED' OR 'REDEEMED') AND DELETION
            INSERT INTO #sDataSet_SetGiftTran (RowID, GiftStatus, OldGiftStatus, GiftSummaryRID, Remark, UpdBy, LogDT, RecordState)
            SELECT 
                RowID = tmp.RowID, 
                GiftStatus = 'CANCELLED',
                OldGiftStatus = tmp.OldGiftStatus,
                GiftSummaryRID = tmp.GiftSummaryRID,
                Remark = tmp.Remark,
                UpdBy = tmp.UpdBy,
                LogDT = tmp.LogDT,
                RecordState = 'U'
            FROM #sDataSet_SetGiftTran tmp
            WHERE tmp.RecordState = 'D'
            AND tmp.OldGiftStatus = 'ISSUED'
            
            INSERT INTO #sDataSet_SetGiftTran (RowID, GiftStatus, OldGiftStatus, GiftSummaryRID, Remark, UpdBy, LogDT, RecordState)
            SELECT 
                RowID = tmp.RowID, 
                GiftStatus = 'CANCEL_REDEEMED',
                OldGiftStatus = tmp.OldGiftStatus,
                GiftSummaryRID = tmp.GiftSummaryRID,
                Remark = tmp.Remark,
                UpdBy = tmp.UpdBy,
                LogDT = tmp.LogDT,
                RecordState = 'U'
            FROM #sDataSet_SetGiftTran tmp
            WHERE tmp.RecordState = 'D'
            AND tmp.OldGiftStatus = 'REDEEMED'


            IF EXISTS ( SELECT  1
                        FROM #sDataSet_SetGiftTran
						WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
                UPDATE  gt_t
                SET     RecStatus = 'T' ,
                        UpdDT = @sNow
                FROM    [dbo].[GiftTran] gt_t
                        INNER JOIN #sDataSet_SetGiftTran tmp ON gt_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END; 
			
            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTran
						WHERE RecordState = 'U' )
            BEGIN

            
                UPDATE gt_t SET 
                    AgentCodeIn = ISNULL(tmp.AgentCodeIn, gt_t.AgentCodeIn), 
                    GiftSummaryRID = ISNULL(tmp.GiftSummaryRID, gt_t.GiftSummaryRID), 
                    GiftTicketRID = ISNULL(tmp.GiftTicketRID, gt_t.GiftTicketRID), 
                    GiftStatus = ISNULL(tmp.GiftStatus, gt_t.GiftStatus), 
                    FollowedBy = ISNULL(tmp.FollowedBy, gt_t.FollowedBy), 
                    FollowedDT = (
                        CASE 
                            WHEN tmp.FollowedBy IS NOT NULL 
                            THEN
                                IIF(tmp.FollowedBy > 0, tmp.LogDT, NULL)
                            ELSE
                                gt_t.FollowedDT
                            END
                    ), 
                    FollowedRemark = (
                        CASE 
                            WHEN tmp.FollowedBy = 0
                            THEN
                                ''
                            WHEN tmp.FollowedBy > 0
                            THEN
                                ISNULL(tmp.FollowedRemark, '')
                            ELSE
                                gt_t.FollowedRemark
                            END
                    ), 
                    RecStatus = ISNULL(tmp.RecStatus, gt_t.RecStatus), 
                    UpdDT = @sNow, 
                    UpdBy = ISNULL(tmp.UpdBy, gt_t.UpdBy) 
                    FROM [dbo].[GiftTran] gt_t INNER JOIN #sDataSet_SetGiftTran tmp ON gt_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

            IF EXISTS ( SELECT  1
                        FROM    #sDataSet_SetGiftTran
						WHERE   RecordState = 'I' )
            BEGIN
                -- Set RowID by Sequence
                UPDATE #sDataSet_SetGiftTran
                SET RowID = 0 WHERE RecordState = 'I';

                SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetGiftTran
                WHILE @sCurrIndex <= @sRecCount BEGIN
                        IF EXISTS ( SELECT 1 FROM #sDataSet_SetGiftTran
                                    WHERE RecordState = 'I' AND RowNum = @sCurrIndex)
                        BEGIN
                            EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftTran
                            SET RowID = @sRowID WHERE RowNum = @sCurrIndex

                            EXEC spa.GetRowId NULL, 'GiftTranNo', @sRowID OUTPUT
                            UPDATE #sDataSet_SetGiftTran
                            SET GiftTranNo = FORMAT(@sRowID - 99000000010000 + 1, '00000000') WHERE RowNum = @sCurrIndex
                        END
                    SET @sCurrIndex = @sCurrIndex + 1;
                END	

                INSERT INTO [dbo].[GiftTran]
                ( RowID, GiftSummaryRID, GiftTranNo, AgentCodeIn, GiftTicketRID, GiftStatus, FollowedBy, FollowedDT, FollowedRemark, RecStatus, CrtTimestamp, CrtBy, UpdDT, UpdBy)
                SELECT RowID, GiftSummaryRID, GiftTranNo, AgentCodeIn, GiftTicketRID, GiftStatus, FollowedBy, FollowedDT, ISNULL(FollowedRemark, ''), RecStatus, @sNow, UpdBy, @sNow, UpdBy FROM #sDataSet_SetGiftTran
                WHERE   RecordState = 'I';
            END;    

            IF @sSetJson IS NOT NULL 
            BEGIN
                EXEC spa.SetGiftSummary  @pBaseJson, @sSetJson, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT 
                IF @pErrCode > 0
                BEGIN 
                    ;THROW @pErrCode, @pErrMsg, 1;
                END
            END

            IF EXISTS (SELECT TOP 1 1 FROM #sDataSet_SetGiftTran tmp WHERE ISNULL(tmp.OldGiftStatus, 'NOTHING') <> tmp.GiftStatus)
            BEGIN
                -- Only UPDATE History When Status Changed / Remark Updated
                SET @sSetJson = (
                    SELECT 
                        RefRID = tmp.RowID,
                        GiftStatus = tmp.GiftStatus,
                        Remark = ISNULL(tmp.Remark, ''),
                        LogDT = tmp.LogDT,
                        CrtBy = tmp.UpdBy,
                        UpdBy = tmp.UpdBy,
                        RecStatus = 'A',
                        RecordState = 'I',
                        OldGiftStatus = tmp.OldGiftStatus
                    FROM #sDataSet_SetGiftTran tmp
                    WHERE tmp.GiftStatus IS NOT NULL
                    AND ISNULL(tmp.OldGiftStatus, 'NOTHING') <> tmp.GiftStatus
                    AND tmp.RecordState IN ('I', 'U')
                    FOR JSON PATH
                )
                
                -- Update History
                EXECUTE [spa].[SetGiftTranHistory] @pBaseJson, @sSetJson, @pMainCompNo, 'N', @pErrCode OUTPUT, @pErrMsg OUTPUT
                IF @pErrCode > 0
                BEGIN 
                    ;THROW @pErrCode, @pErrMsg, 1;
                END	
            END

            IF @sBeginTranCount = 0 AND @@trancount > 0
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
				FROM #sDataSet_SetGiftTran;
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

            -- DROP TABLE IF EXISTS #sDataSet_SetGiftTran 
            -- DROP TABLE IF EXISTS #sBaseDataSet_GiftTran 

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

        DROP TABLE IF EXISTS #sBaseDataSet_GiftTran 
        DROP TABLE IF EXISTS #sDataSet_SetGiftTran 
        DROP TABLE IF EXISTS #sDataSet_SetSummaryQty 
    END;
GO
