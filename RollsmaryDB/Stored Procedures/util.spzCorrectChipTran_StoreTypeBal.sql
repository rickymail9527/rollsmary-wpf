SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [util].[spzCorrectChipTran_StoreTypeBal]
    (
      /*
		** No Use now 20160811 (marco), having problem before, add 左一條負, 無左條正 ??
		-- Preview
		exec [util].[spzCorrectChipTran_StoreTypeBal] 'Y'	
		-- Update
		exec [util].[spzCorrectChipTran_StoreTypeBal] 'N'		
	*/@pPreview VARCHAR(1) = 'Y'
    )
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sRecCount INT ,
            @sRID BIGINT ,
            @sStartRID BIGINT;
       -- DECLARE @sDate DATE ,
        --    @sShift CHAR(1);
        DECLARE @sNow DATETIME2= GETDATE();
       -- DECLARE @sYearMth VARCHAR(6);
	
        CREATE TABLE #sCompShift
            (
              wCompNo INT ,
			  wCageCodeIn VARCHAR(14),
              wDate DATE ,
              wShift CHAR(1) ,
              wYearMth VARCHAR(6) DEFAULT ( '' )
            ); 	
	
        INSERT  INTO #sCompShift
                ( wCompNo ,
				  wCageCodeIn,
                  wDate ,
                  wShift ,
                  wYearMth             
                )
                SELECT  s.wCompNo ,
						s.wCageCodeIn,
                        s.wDate ,
                        s.wShift ,
                        '' AS wYearMth
                FROM    dbo.eCompShift s WITH ( NOLOCK )
                INNER JOIN dbo.mCompany mc ON mc.wCompNo = s.wCompNo
				INNER JOIN dbo.mCage mc2 ON mc2.wCageCodeIn = s.wCageCodeIn
                WHERE   wComplete = 0
                        AND mc.wStatus = 'A'
                GROUP BY s.wCompNo ,
						s.wCageCodeIn,
                        s.wDate ,
                        s.wShift;

        UPDATE  s
        SET     s.wYearMth = ( sp.wYear + sp.wMonth )
        FROM    #sCompShift s
                INNER JOIN mSettlePeriod sp ON sp.wCompNo = s.wCompNo AND sp.wCageCodeIn = s.wCageCodeIn
                                               AND s.wDate BETWEEN sp.wStartDate AND sp.wEndDate;
        DELETE  FROM #sCompShift
        WHERE   wYearMth = '';
		
		
	--SELECT top 1 @sDate=wDate, @sShift=wShift From eCompShift Where wCompNo=10 And wComplete=0
	--Set @sYearMth = (Select top 1 wYear+wMonth from mSettlePeriod Where wCompNo=10 And @sDate between wStartDate And wEndDate)
	------------------------------------------------------------------------			
        SELECT  b.wAgentCodeIn ,
                b.wCompNo ,
                b.wCageCodeIn ,
                b.wCurrCode ,
                b.wChip_Store ,
                b.wChip_Win ,
                ( CASE WHEN b.wChip_Store + b.wChip_Win = 0 THEN b.wChip_Store * -1
                       WHEN b.wChip_Store < 0
                            AND ABS(b.wChip_Store) - ABS(b.wChip_Win) <= 0 THEN b.wChip_Store * -1
                       WHEN b.wChip_Store > 0
                            AND ABS(b.wChip_Store) - ABS(b.wChip_Win) >= 0 THEN b.wChip_Win 
				--When abs(wChip_Win)>abs(wChip_Store) THEN wChip_Store
                       ELSE 0
                  END ) AS wChip_StoreAdj ,
                ( CASE WHEN b.wChip_Store + b.wChip_Win = 0 THEN wChip_Win * -1
                       WHEN b.wChip_Store < 0
                            AND ABS(b.wChip_Store) - ABS(b.wChip_Win) <= 0 THEN wChip_Store
                       WHEN b.wChip_Store > 0
                            AND ABS(b.wChip_Store) - ABS(b.wChip_Win) >= 0 THEN wChip_Win * -1
                       ELSE 0
                  END ) AS wChip_WinAdj
        INTO    #sTmpAdj
        FROM    mAgentBal b
                INNER JOIN mAgent a ON a.wAgentCodeIn = b.wAgentCodeIn
        WHERE   ( ( b.wChip_Store < 0
                    AND b.wChip_Win >= 0
                  )
                  OR ( b.wChip_Store >= 0
                       AND b.wChip_Win < 0
                     )
                )
                AND b.wStoreCashChip >= 0
                AND ABS(b.wChip_Store + b.wChip_Win) >= 0
                AND a.wType != 'STOREC';

        SELECT  a.wAgentCodeIn ,
                j.wCompNo ,
                j.wCageCodeIn ,
                a.wAgentCode_Display ,
                a.wType ,
                c.wCName ,
                cg.wCName AS wCageName ,
                j.wCurrCode ,
                wChip_Store ,
                wChip_Win ,
                wChip_StoreAdj ,
                wChip_WinAdj ,
                a.wStoreNegative ,
                a.wStoreNegativeAmt ,
                s.wDate AS wDate ,
                s.wShift AS wShift ,
                @sNow AS wNow ,
                s.wYearMth AS wYearM
                --@sDate AS wDate ,
                --@sShift AS wShift ,
                --@sNow AS wNow ,
                --@sYearMth AS wYearMth
        FROM    #sTmpAdj j
                INNER JOIN mAgent a ON a.wAgentCodeIn = j.wAgentCodeIn
                INNER JOIN mCompany c ON c.wCompNo = j.wCompNo
                INNER JOIN mCage cg ON cg.wCompNo = j.wCompNo
                                       AND cg.wCageCodeIn = j.wCageCodeIn
                INNER JOIN #sCompShift s ON s.wCompNo = j.wCompNo AND s.wCageCodeIn = j.wCageCodeIn
        ORDER BY a.wSort1 ,
                a.wSort2 ,
                a.wSort3 ,
                a.wCompNo ,
                a.wCageCodeIn ,
                j.wCurrCode;
				
		
        IF ( @pPreview = 'N'
             AND ( SELECT   COUNT(*)
                   FROM     #sTmpAdj
                 ) > 0
           )
            BEGIN
		--select top 1000 wCustomerRid, wChipCode, wCurrCode, * from eChipTran where wType='B' and wTrantype='CS' order by wCurDateTime desc
				
		-------------------------------------------------------------------------------------
                BEGIN TRY
                    BEGIN TRAN;
					
					

			-- Adjust Win Store
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sTmpAdj;
                    EXEC [spa].[GetRowID_Mut] 95, 'eChipTran', @sRecCount, @sRID OUTPUT;
                    SET @sStartRID = @sRID - ( @sRecCount );					
			-----
                    INSERT  INTO eChipTran
                            ( RowID ,
                              wCompNo ,
                              wCageCodeIn ,
                              wDate ,
                              wCurDateTime ,
                              wShift ,
                              wOrgDate ,
                              wCounter ,
                              wTranType ,
                              wAgentCodeIn ,
                              wDepositor ,
                              wRefNo ,
                              wChipCode ,
                              wCashChip ,
                              wNNChip ,
                              wStoreType ,
                              wType ,
                              wSysRemark ,
                              wRemark ,
                              wStatus ,
                              wLastSettleDate ,
                              wTotSetAmt_Cash ,
                              wTotSetAmt_NN ,
                              wPeriodCodeIn ,
                              wPrtPage ,
                              wPrtRow ,
                              wLinkRefNo ,
                              wGuid ,
                              wUpdBy ,
                              wUpdDt ,
                              wGrpTotAmt_Cash ,
                              wIsInternal ,
                              wIsInterest ,
                              wInterestYearMth ,
                              wAuthBy ,
                              wIOURefNo ,
                              wGuidType ,
                              wCustomerRid ,
                              wSettleInstantTranNo ,
                              wCurrCode ,
                              wFxRate ,
                              wMonthlyRowID ,
                              wToken ,
                              wIsTransfer ,
                              wLocGrpTotAmt_Cash ,
                              wTotAmt_Store ,
                              wGrpTotAmt_Store ,
                              wLocTotAmt_Store ,
                              wTotAmt_Win ,
                              wGrpTotAmt_Win ,
                              wLocTotAmt_Win
			                )
                            SELECT  @sStartRID + ( ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) ) AS RowID ,
                                    a.wCompNo ,
                                    cg.wCageCodeIn ,
                                    s.wDate ,
                                    @sNow ,
                                    s.wShift ,
                                    @sNow ,
                                    -- @sDate ,
                                    --@sNow ,
                                    --@sShift ,
                                    --@sNow ,
                                    '1' ,
                                    'CS' ,
                                    a.wAgentCodeIn ,
                                    '' AS Depositor ,
                                    '' AS wRefNo ,
                                    a.wCurrCode AS wChipCode ,
                                    a.wChip_WinAdj ,
                                    0 ,
                                    'WIN' AS wStoreType ,
                                    'B' ,
                                    N'存卡類 (更正)' ,
                                    N'存卡類 (更正)' ,
                                    'O' ,
                                    NULL ,
                                    0 ,
                                    0 ,
                                    ISNULL(msp.wPeriodCodeIn, CAST(a.wCompNo AS VARCHAR(2)) + '_' + s.wYearMth + '_00') ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1000000000 ,
                                    @sNow ,
                                    0 ,
                                    'N' ,
                                    'N' ,
                                    NULL ,
                                    0 ,
                                    NULL ,
                                    NULL ,
                                    0 ,
                                    NULL ,
                                    a.wCurrCode ,
                                    cu.wFxRate ,
                                    NULL ,
                                    NULL ,
                                    'N' ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    #sTmpAdj a
                                    INNER JOIN #sCompShift s ON s.wCompNo = a.wCompNo AND s.wCageCodeIn = a.wCageCodeIn
                                    LEFT JOIN mCage cg ON cg.wCompNo = a.wCompNo
                                                          AND cg.wCageCodeIn = a.wCageCodeIn
                                    LEFT JOIN mCurrencyPeriod cu ON cu.wCurrCode = a.wCurrCode
                                                                    AND cu.wToCurrCode = 'HKD'
                                                                    AND cu.wType = 'DATE'
                                                                    AND cu.wDate = s.wDate
                                                                   -- AND cu.wDate = @sDate
                                    LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = cg.wCompNo
                                                                       AND msp.wCageCodeIn = cg.wCageCodeIn
                                                                       AND msp.wYear + msp.wMonth = s.wYearMth -- @sYearMth
                            ORDER BY a.wAgentCodeIn;

			-------------------------------------------------------------------------------------
			-- Adjust Chip Store
                    SELECT  @sRecCount = COUNT(*)
                    FROM    #sTmpAdj;
                    EXEC [spa].[GetRowID_Mut] 95, 'eChipTran', @sRecCount, @sRID OUTPUT;
                    SET @sStartRID = @sRID - ( @sRecCount );
			-------

                    INSERT  INTO eChipTran
                            ( RowID ,
                              wCompNo ,
                              wCageCodeIn ,
                              wDate ,
                              wCurDateTime ,
                              wShift ,
                              wOrgDate ,
                              wCounter ,
                              wTranType ,
                              wAgentCodeIn ,
                              wDepositor ,
                              wRefNo ,
                              wChipCode ,
                              wCashChip ,
                              wNNChip ,
                              wStoreType ,
                              wType ,
                              wSysRemark ,
                              wRemark ,
                              wStatus ,
                              wLastSettleDate ,
                              wTotSetAmt_Cash ,
                              wTotSetAmt_NN ,
                              wPeriodCodeIn ,
                              wPrtPage ,
                              wPrtRow ,
                              wLinkRefNo ,
                              wGuid ,
                              wUpdBy ,
                              wUpdDt ,
                              wGrpTotAmt_Cash ,
                              wIsInternal ,
                              wIsInterest ,
                              wInterestYearMth ,
                              wAuthBy ,
                              wIOURefNo ,
                              wGuidType ,
                              wCustomerRid ,
                              wSettleInstantTranNo ,
                              wCurrCode ,
                              wFxRate ,
                              wMonthlyRowID ,
                              wToken ,
                              wIsTransfer ,
                              wLocGrpTotAmt_Cash ,
                              wTotAmt_Store ,
                              wGrpTotAmt_Store ,
                              wLocTotAmt_Store ,
                              wTotAmt_Win ,
                              wGrpTotAmt_Win ,
                              wLocTotAmt_Win
			                )
                            SELECT  @sStartRID + ( ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) ) AS RowID ,
                                    a.wCompNo ,
                                    cg.wCageCodeIn ,
                                    -- @sDate ,
                                    s.wDate ,
                                    DATEADD(MILLISECOND, 1, @sNow) ,
                                    s.wShift ,
									--@sShift ,
                                    DATEADD(MILLISECOND, 1, @sNow) ,
                                    '1' ,
                                    'CS' ,
                                    a.wAgentCodeIn ,
                                    '' AS Depositor ,
                                    '' AS wRefNo ,
                                    a.wCurrCode AS wChipCode ,
                                    a.wChip_StoreAdj ,
                                    0 ,
                                    'STORE_C' AS wStoreType ,
                                    'B' ,
                                    N'存卡類 (更正)' ,
                                    N'存卡類 (更正)' ,
                                    'O' ,
                                    NULL ,
                                    0 ,
                                    0 ,
                                    ISNULL(msp.wPeriodCodeIn, CAST(a.wCompNo AS VARCHAR(2)) + '_' + s.wYearMth + '_00') ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    NULL ,
                                    1000000000 ,
                                    @sNow ,
                                    0 ,
                                    'N' ,
                                    'N' ,
                                    NULL ,
                                    0 ,
                                    NULL ,
                                    NULL ,
                                    0 ,
                                    NULL ,
                                    a.wCurrCode ,
                                    cu.wFxRate ,
                                    NULL ,
                                    NULL ,
                                    'N' ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0 ,
                                    0
                            FROM    #sTmpAdj a
                                    INNER JOIN #sCompShift s ON s.wCompNo = a.wCompNo AND s.wCageCodeIn = a.wCageCodeIn
                                    LEFT JOIN mCage cg ON cg.wCompNo = a.wCompNo
                                                          AND cg.wCageCodeIn = a.wCageCodeIn
                                    LEFT JOIN mCurrencyPeriod cu ON cu.wCurrCode = a.wCurrCode
                                                                    AND cu.wToCurrCode = 'HKD'
                                                                    AND cu.wType = 'DATE'
                                                                    AND cu.wDate = s.wDate
                                                                    --AND cu.wDate = @sDate
                                    LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = cg.wCompNo
                                                                       AND msp.wCageCodeIn = cg.wCageCodeIn
                                                                       AND msp.wYear + msp.wMonth = s.wYearMth -- @sYearMth
                            ORDER BY a.wAgentCodeIn;			

			--Select *, (wchip_Store+wChip_StoreAdj),(wchip_Win+wChip_WinAdj) from #sTmpAdj
			----where (wchip_Store+wChip_StoreAdj) + (wchip_Win+wChip_WinAdj) <> (wChip_Store+wChip_Win)
			--Order by wAgentCodeIn

			--
					
				
                    COMMIT;
	
                END TRY
		----------------
                BEGIN CATCH
                    DECLARE @error INT ,
                        @message NVARCHAR(4000) ,
                        @xstate INT;
                    SELECT  @error = ERROR_NUMBER() ,
                            @message = ERROR_MESSAGE() ,
                            @xstate = XACT_STATE();
			
                    IF @xstate = -1
                        BEGIN			
                            ROLLBACK;
                        END;
                END CATCH;

            END;
	
	------------------------------------
	--- check
        SELECT  a.wAgentCode_Display ,
                a.wType ,
                c.*
        FROM    eChipTran c
                INNER JOIN mAgent a ON a.wAgentCodeIn = c.wAgentCodeIn
                INNER JOIN #sCompShift s ON s.wCompNo = c.wCompNo AND s.wCageCodeIn = c.wCageCodeIn
        WHERE   c.wDate = s.wDate -- @sDate
                AND c.wShift = s.wShift  -- @sShift --And wCurDateTime=@sNow
                AND c.wSysRemark LIKE N'%(更正)%'
        ORDER BY c.wCurDateTime DESC;

	------------------------------------
        IF OBJECT_ID('tempdb..#sTmpAdj') IS NOT NULL
            DROP TABLE #sTmpAdj;
        IF OBJECT_ID('tempdb..#sCompShift') IS NOT NULL
            DROP TABLE #sCompShift;


	------------------------------------
	/*
		SELECT * FROM magentbal 
		WHERE (wChip_Store < 0 OR wChip_Win < 0)
		AND wstorecashchip = 0

		---有結存
		SELECT * FROM magentbal 
		WHERE (wChip_Store < 0 OR wChip_Win < 0)
		AND wstorecashchip > 0

		exec [util].[RecalAgentBal] 'Y'
	*/

    END;
GO
