SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spzTransferAgentTransaction_Full] (
     /*
		版面/Function: Check agent current outstanding transaction

		-- 此sp只轉換: 存卡, 轉碼 (上下數)
		-- 自動Create 對應 mCustomer
	*/
	/*	
		Select * from mAgent Where wType='Agent' And wAgentCode_Old In (N'XX92378', N'XXXS666666')
		-- Preview			
		exec util.spzTransferAgentTransaction_Full 'xxxx', 'xxxxx', N'存卡,轉碼', 'N', 0, ''
		-- Process
	*/ 
	@pOldAgentCodeIn AS VARCHAR(14) ,
	@pNewAgentCodeIn AS VARCHAR(14) ,
    @pUpdateType AS NVARCHAR(100) ,		-- 存卡,轉碼
    @pIsUpdate AS VARCHAR(1) = 'N' ,
    @pRtnCode INT OUTPUT ,
    @pErrMessage NVARCHAR(2000) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON; 
    SET XACT_ABORT ON;  
	------------------------------------------------

    CREATE TABLE #sAgentRec (
         wAgentCode NVARCHAR(20) ,
         wAgentCName NVARCHAR(30) ,
         wAgentCodeIn VARCHAR(14) ,
         wType NVARCHAR(15) ,
         wCurrCode VARCHAR(3) ,
         wAmount NUMERIC(18, 6) DEFAULT 0 ,
         wCanMove VARCHAR(1)
    );
    CREATE TABLE #sUpdateTypeList ( wType NVARCHAR(15) );
	
	------------------------------------------------
    INSERT INTO #sUpdateTypeList
		SELECT item
		FROM dbo.fnSplit(@pUpdateType, ',');
	
	------------------------------------------------
	-- Check Miss Match Parameter	
    SELECT item AS wType
        INTO #CheckUpdateTypeList
        FROM dbo.fnSplit(N'存卡,轉碼', ',');
	---
	IF ( SELECT COUNT(*)
            FROM #sUpdateTypeList
            WHERE wType NOT IN ( SELECT wType
                                    FROM #CheckUpdateTypeList )
       ) > 0
    BEGIN
        SET @pRtnCode = 1;
        SET @pErrMessage = 'Invalid @pUpdateType: ' + 
				ISNULL(STUFF(( SELECT ', ' + wType FROM #sUpdateTypeList WHERE wType NOT IN ( SELECT wType FROM #CheckUpdateTypeList ) FOR XML PATH('')), 1, 2, ''), '');
        RAISERROR (@pErrMessage, 11, 1);
        GOTO spReturn;
    END;
	
	IF (@pOldAgentCodeIn ='' OR @pNewAgentCodeIn ='')
	BEGIN
		SET @pRtnCode = 1;
        SET @pErrMessage = 'pOldAgentCodeIn And pNewAgentCodeIn must be input';
        RAISERROR (@pErrMessage, 11, 1);
        GOTO spReturn;
	END
    
	------------------------------------------------
    DECLARE @sOldAgentCount INT, @sNewAgentCount INT
	DECLARE @sOldAgentCodeIn VARCHAR(14), @sNewAgentCodeIn VARCHAR(14)
	---
	SET @sOldAgentCodeIn = @pOldAgentCodeIn
	SET @sNewAgentCodeIn = @pNewAgentCodeIn
	SET @sOldAgentCount = ISNULL((SELECT COUNT(*) FROM dbo.mAgent WHERE wType = 'AGENT' AND wAgentCodeIn = @pOldAgentCodeIn), 0)
	SET @sNewAgentCount = ISNULL((SELECT COUNT(*) FROM dbo.mAgent WHERE wType = 'AGENT' AND wAgentCodeIn = @pNewAgentCodeIn), 0)
	---
    IF ( @sOldAgentCount = 0
            OR @sNewAgentCount = 0
        )
    BEGIN
        SET @pRtnCode = 2;
        SET @pErrMessage = 'Old/New AgentCode Not found (' + @sOldAgentCodeIn + ',' + @sNewAgentCodeIn + ')';        
		RAISERROR (@pErrMessage, 11, 1);
        GOTO spReturn;
    END;

	------------------------------------------------
	DECLARE @sOldAgentCode_Old NVARCHAR(20), @sOldAgentCode_Display NVARCHAR(30), @sOldAgentCName NVARCHAR(30) 
	DECLARE @sNewAgentCode_Old NVARCHAR(20), @sNewAgentCode_Display NVARCHAR(30), @sNewAgentCName NVARCHAR(30)
	SELECT @sOldAgentCode_Old = a.wAgentCode_Old, @sOldAgentCode_Display= a.wAgentCode_Display
		FROM mAgent a
		WHERE a.wType='Agent' AND wAgentCodeIn IN (@sOldAgentCodeIn)
	SELECT @sNewAgentCode_Old = a.wAgentCode_Old, @sNewAgentCode_Display= a.wAgentCode_Display
		FROM mAgent a
		WHERE wType='Agent' AND wAgentCodeIn IN (@sNewAgentCodeIn)

	--- Show Agent List
	SELECT a.wStatus, a.wCreateDate, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wAgentCode_Display, a.wGroupNo, a.wAgentNo, a.wAgentLevel, a.wAllLevelAgentCodeIn 
		FROM mAgent a
		WHERE wType='Agent' AND wAgentCodeIn IN (@sOldAgentCodeIn, @sNewAgentCodeIn)
	
	------------------------------------------------
	--- Show Record Count List
	SELECT 'Old', @sOldAgentCode_Old AS wAgentCode_Old, N'存卡' AS wType, 'eChipTran' AS wTable, COUNT(*) AS wRecordCount FROM eChipTran WHERE wType='B' AND wAgentCodeIn = @sOldAgentCodeIn UNION ALL
	SELECT 'Old', @sOldAgentCode_Old, N'轉碼', 'eRollTran', COUNT(*) AS wRecordCount FROM eRollTran WHERE  wAgentCodeIn = @sOldAgentCodeIn UNION ALL
	SELECT 'Old', @sOldAgentCode_Old, N'轉碼', 'eRollTranDtl', COUNT(*) AS wRecordCount FROM eRollTranDtl WHERE  wAgentCodeIn = @sOldAgentCodeIn UNION ALL
	SELECT 'New', @sNewAgentCode_Old, N'存卡', 'eChipTran', COUNT(*) AS wRecordCount FROM eChipTran WHERE wType='B' AND wAgentCodeIn = @sNewAgentCodeIn UNION ALL
	SELECT 'New', @sNewAgentCode_Old, N'轉碼', 'eRollTran', COUNT(*) AS wRecordCount FROM eRollTran WHERE  wAgentCodeIn = @sNewAgentCodeIn UNION ALL
	SELECT 'New', @sNewAgentCode_Old, N'轉碼', 'eRollTranDtl', COUNT(*) AS wRecordCount FROM eRollTranDtl WHERE  wAgentCodeIn = @sNewAgentCodeIn

	
/*
	------------------------------------------------	
    DECLARE @sBeginTranCount INT;
    IF ( @pIsUpdate = 'Y'
         AND @sIsNormalFlow = 'Y'
       )
    BEGIN
		-- skip RecalAgentIOU
        DECLARE @sContext_info VARBINARY(128);
        SET @sContext_info = CAST('skipRecalAgentIOU' AS VARBINARY(128));
        SET CONTEXT_INFO @sContext_info;	

		-- Keep the Last Trancount
        SET @sBeginTranCount = @@trancount;
		---------------------------------
        BEGIN TRY
            BEGIN TRAN;	
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = 'IOU'
                   ) > 0
                BEGIN
                    WITH    cteAllIOUTran
                              AS ( SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID
                                    FROM dbo.eIOUTran AS eit
                                 ),
                            cteAllIOUPenalty
                              AS ( SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn
                                    FROM dbo.eIOUPenalty AS eip
                                 )
                        UPDATE u
                            SET u.wAgentCodeIn = @sNewAgentCodeIn, u.wAgentCodeInRoll = ( CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn
                                                                                               ELSE wAgentCodeInRoll
                                                                                          END )
                            FROM cteAllIOUTran u
                            WHERE u.wAgentCodeIn = @sOldAgentCodeIn
                                AND ( u.wRefNo IN ( SELECT wRefNo
                                                        FROM cteAllIOUTran
                                                        WHERE wTranType IN ( 'IO', 'SO', 'CIO' )
                                                            AND wStatus = 'O'
                                                            AND wAgentCodeIn = @sOldAgentCodeIn )
                                      OR u.RowID IN ( SELECT i.wIOURid
                                                        FROM cteAllIOUPenalty i
                                                        WHERE i.wMType = 'IOU'
                                                            AND ( i.wYearMth ) <= @pYearMth
                                                            AND i.wItemType = ''
                                                            AND i.wActionType = ''
                                                            AND i.wStatus = 'O'
                                                            AND i.wDisable_Permanent != 1
                                                            AND i.wDisable_Current != 1
                                                            AND i.wAgentCodeIn = @sOldAgentCodeIn )
                                    );
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'營運U'
                   ) > 0
                BEGIN
                    WITH    cteAllSpecialIOUTran
                              AS ( SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType
                                    FROM dbo.eSpecialIOUTran AS esit
                                 ),
                            cteAllIOUPenalty
                              AS ( SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn
                                    FROM dbo.eIOUPenalty AS eip
                                 )
                        UPDATE u
                            SET u.wAgentCodeIn = @sNewAgentCodeIn, u.wAgentCodeInRoll = ( CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn
                                                                                               ELSE wAgentCodeInRoll
                                                                                          END )
                            FROM cteAllSpecialIOUTran u
                            WHERE u.wAgentCodeIn = @sOldAgentCodeIn
                                AND wType = 'Y'
                                AND ( u.wRefNo IN ( SELECT wRefNo
                                                        FROM cteAllSpecialIOUTran
                                                        WHERE wType = 'Y'
                                                            AND wTranType IN ( 'IO', 'SO', 'CIO', 'TSO' )
                                                            AND wStatus = 'O'
                                                            AND wAgentCodeIn = @sOldAgentCodeIn )
                                      OR u.RowID IN ( SELECT i.wIOURid
                                                        FROM cteAllIOUPenalty i
                                                        WHERE i.wMType = 'Y'
                                                            AND ( i.wYearMth ) <= @pYearMth
                                                            AND i.wItemType = ''
                                                            AND i.wActionType = ''
                                                            AND i.wStatus = 'O'
                                                            AND i.wDisable_Permanent != 1
                                                            AND i.wDisable_Current != 1
                                                            AND i.wAgentCodeIn = @sOldAgentCodeIn )
                                    );
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'海外U'
                   ) > 0
                BEGIN
                    WITH    cteAllSpecialIOUTran
                              AS ( SELECT wAgentCodeIn, wAgentCodeInRoll, wRefNo, wTranType, wStatus, RowID, wType
                                    FROM dbo.eSpecialIOUTran AS esit
                                 ),
                            cteAllIOUPenalty
                              AS ( SELECT wIOURid, wMType, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current, wAgentCodeIn
                                    FROM dbo.eIOUPenalty AS eip
                                 )
                        UPDATE u
                            SET u.wAgentCodeIn = @sNewAgentCodeIn, u.wAgentCodeInRoll = ( CASE WHEN wAgentCodeInRoll = @sOldAgentCodeIn THEN @sNewAgentCodeIn
                                                                                               ELSE wAgentCodeInRoll
                                                                                          END )
                            FROM cteAllSpecialIOUTran u
                            WHERE u.wAgentCodeIn = @sOldAgentCodeIn
                                AND wType = 'F'
                                AND ( u.wRefNo IN ( SELECT wRefNo
                                                        FROM cteAllSpecialIOUTran
                                                        WHERE wType = 'F'
                                                            AND wTranType IN ( 'IO', 'SO', 'CIO', 'TSO' )
                                                            AND wStatus = 'O'
                                                            AND wAgentCodeIn = @sOldAgentCodeIn )
                                      OR u.RowID IN ( SELECT i.wIOURid
                                                        FROM cteAllIOUPenalty i
                                                        WHERE i.wMType = 'F'
                                                            AND ( i.wYearMth ) <= @pYearMth
                                                            AND i.wItemType = ''
                                                            AND i.wActionType = ''
                                                            AND i.wStatus = 'O'
                                                            AND i.wDisable_Permanent != 1
                                                            AND i.wDisable_Current != 1
                                                            AND i.wAgentCodeIn = @sOldAgentCodeIn )
                                    );
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'月息單'
                   ) > 0
                BEGIN
                    WITH    cteAllCapitalTran
                              AS ( SELECT wAgentCodeIn, wType, wRefNo, wTranType, wStatus
                                    FROM dbo.eCapitalTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wType, wRefNo, wTranType, wStatus FROM arch.vwCapitalTran AS vct
                                 )
                        UPDATE c
                            SET c.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllCapitalTran c
                            WHERE c.wAgentCodeIn = @sOldAgentCodeIn
                                AND wType = 'M'
                                AND c.wRefNo IN ( SELECT wRefNo
                                                    FROM cteAllCapitalTran
                                                    WHERE wType = 'M'
                                                        AND wTranType = 'CS'
                                                        AND wStatus = 'O'
                                                        AND wAgentCodeIn = @sOldAgentCodeIn )
				--- update Old Agent mAgentBal-wMthInterestAmt
				;
                    WITH    cteAllCapitalTran
                              AS ( SELECT wAgentCodeIn, wCompNo, wAmount, wTotSetAmt, wType, wTranType, wStatus
                                    FROM dbo.eCapitalTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wCompNo, wAmount, wTotSetAmt, wType, wTranType, wStatus FROM arch.vwCapitalTran AS vct
                                 ),
                            TmpBal
                              AS ( SELECT wAgentCodeIn, wCompNo, ISNULL(SUM(wAmount - wTotSetAmt), 0) AS wMthInterest
                                    FROM cteAllCapitalTran
                                    WHERE wType = 'M'
                                        AND wTranType = 'CS'
                                        AND wStatus = 'O'
                                        AND wAgentCodeIn = @sOldAgentCodeIn
                                    GROUP BY wAgentCodeIn, wCompNo
                                 )
                        UPDATE b
                            SET b.wMthInterestAmt = ISNULL(t.wMthInterest, 0)
                            FROM dbo.mAgentBal b
                                LEFT JOIN TmpBal t ON t.wAgentCodeIn = b.wAgentCodeIn
                                                      AND t.wCompNo = b.wCompNo
                            WHERE b.wAgentCodeIn = @sOldAgentCodeIn
				--- update New Agent mAgentBal-wMthInterestAmt
				;
                    WITH    cteAllCapitalTran
                              AS ( SELECT wAgentCodeIn, wCompNo, wAmount, wTotSetAmt, wType, wTranType, wStatus
                                    FROM dbo.eCapitalTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wCompNo, wAmount, wTotSetAmt, wType, wTranType, wStatus FROM arch.vwCapitalTran AS vct
                                 ),
                            TmpBal
                              AS ( SELECT wAgentCodeIn, wCompNo, ISNULL(SUM(wAmount - wTotSetAmt), 0) AS wMthInterest
                                    FROM cteAllCapitalTran
                                    WHERE wType = 'M'
                                        AND wTranType = 'CS'
                                        AND wStatus = 'O'
                                        AND wAgentCodeIn = @sNewAgentCodeIn
                                    GROUP BY wAgentCodeIn, wCompNo
                                 )
                        UPDATE b
                            SET b.wMthInterestAmt = ISNULL(t.wMthInterest, 0)
                            FROM dbo.mAgentBal b
                                LEFT JOIN TmpBal t ON t.wAgentCodeIn = b.wAgentCodeIn
                                                      AND t.wCompNo = b.wCompNo
                            WHERE b.wAgentCodeIn = @sNewAgentCodeIn;
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'存單'
                   ) > 0
                BEGIN
                    WITH    cteAllChipTran
                              AS ( SELECT wAgentCodeIn, wRefNo, wType, wTranType, wStatus
                                    FROM dbo.eChipTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wRefNo, wType, wTranType, wStatus FROM arch.vwChipTran AS vct
                                 )
                        UPDATE c
                            SET c.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllChipTran c
                            WHERE c.wAgentCodeIn = @sOldAgentCodeIn
                                AND wType = 'I'
                                AND c.wRefNo IN ( SELECT wRefNo
                                                    FROM cteAllChipTran
                                                    WHERE wType = 'I'
                                                        AND wTranType = 'CS'
                                                        AND wStatus = 'O'
                                                        AND wAgentCodeIn = @sOldAgentCodeIn );
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'轉碼'
                   ) > 0
                BEGIN
                    WITH    cteAllRollTran
                              AS ( SELECT wAgentCodeIn, wTranNo
                                    FROM dbo.eRollTran AS ert
				    --UNION ALL
				    --SELECT wAgentCodeIn, wTranNo FROM arch.vwRollTran AS vrt
                                 ),
                            cteAllRollTranDtl
                              AS ( SELECT wTranNo, wYear, wMonth
                                    FROM dbo.eRollTranDtl AS ertd
				    --UNION ALL
				    --SELECT wTranNo, wYear, wMonth FROM arch.vwRollTranDtl AS vrtd
                                 )
                        UPDATE r
                            SET r.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllRollTran r
                            WHERE r.wAgentCodeIn = @sOldAgentCodeIn
                                AND r.wTranNo IN ( SELECT rt.wTranNo
                                                    FROM cteAllRollTranDtl rd
                                                        INNER JOIN cteAllRollTran rt ON rt.wTranNo = rd.wTranNo
                                                    WHERE rd.wYear + rd.wMonth = @pYearMth
                                                        AND rt.wAgentCodeIn = @sOldAgentCodeIn
                                                    GROUP BY rt.wTranNo )
				---
				;
                    WITH    cteAllRollTranDtl
                              AS ( SELECT wAgentCodeIn, wYear, wMonth
                                    FROM dbo.eRollTranDtl AS ertd
				    --UNION ALL
				    --SELECT wAgentCodeIn, wYear, wMonth FROM arch.vwRollTranDtl AS vrtd
                                 )
                        UPDATE rd
                            SET rd.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllRollTranDtl rd
                            WHERE rd.wYear + rd.wMonth = @pYearMth
                                AND rd.wAgentCodeIn = @sOldAgentCodeIn;
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'消費'
                   ) > 0
                BEGIN
                    WITH    cteAllExpTran
                              AS ( SELECT wAgentCodeIn, wPeriodCodeIn, wExpGroup
                                    FROM dbo.eExpTran AS eet
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wExpGroup FROM arch.vwExpTran AS vet
                                 )
                        UPDATE e
                            SET e.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllExpTran e
                                LEFT JOIN dbo.mSettlePeriod sp ON e.wPeriodCodeIn = sp.wPeriodCodeIn
                            WHERE e.wAgentCodeIn = @sOldAgentCodeIn 
						--AND dbo.fnGetPeriodCodeInYearMth(e.wPeriodCodeIn, 'N', 'N') = @pYearMth 
                                AND sp.wYear + sp.wMonth = @pYearMth
                                AND e.wExpGroup != 'UO';
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'凍M卡'
                   ) > 0
                BEGIN	
				-- Header
                    WITH    cteAllCapitalTran
                              AS ( SELECT wAgentCodeIn, wType
                                    FROM dbo.eCapitalTran AS ect
				    --UNION ALL
				    --SELECT wAgentCodeIn, wType FROM arch.vwCapitalTran AS vct
                                 )
                        UPDATE e
                            SET e.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllCapitalTran e
                            WHERE e.wAgentCodeIn = @sOldAgentCodeIn
                                AND e.wType = 'F'
				-- Detail
				;
                    WITH    cteAllCapitalTranFreezeDtl
                              AS ( SELECT wAgentCodeIn
                                    FROM dbo.eCapitalTranFreezeDtl AS ectfd
				    --UNION ALL
				    --SELECT wAgentCodeIn FROM arch.vwCapitalTranFreezeDtl AS vctfd
                                 )
                        UPDATE e
                            SET e.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllCapitalTranFreezeDtl e
                            WHERE e.wAgentCodeIn = @sOldAgentCodeIn;
                        WITH    cteAllCapitalTranFreezeDtl
                                  AS ( SELECT wIOUAgentCodeIn, wIOUType, wIOURid
                                        FROM dbo.eCapitalTranFreezeDtl AS ectfd
				    --UNION ALL
				    --SELECT wIOUAgentCodeIn, wIOUType, wIOURid FROM arch.vwCapitalTranFreezeDtl AS vctfd
                                     ),
                                cteAllIOUTran
                                  AS ( SELECT RowID, wAgentCodeIn
                                        FROM dbo.eIOUTran AS eit
				    --UNION ALL
				    --SELECT RowID, wAgentCodeIn FROM arch.vwIOUTran AS vit
                                     )
                        UPDATE e
                            SET e.wIOUAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllCapitalTranFreezeDtl e
                            WHERE e.wIOUAgentCodeIn = @sOldAgentCodeIn
                                AND wIOUType = 'IOU'
                                AND e.wIOURid IN ( SELECT RowID
                                                    FROM cteAllIOUTran
                                                    WHERE wAgentCodeIn = @sNewAgentCodeIn );
                        WITH    cteAllIOUPenaltyAgentDtlTran
                                  AS ( SELECT wAgentCodeIn
                                        FROM dbo.eIOUPenaltyAgentDtlTran AS eipadt
				    --UNION ALL
				    --SELECT wAgentCodeIn FROM arch.vwIOUPenaltyAgentDtlTran AS vipadt
                                     )
                        UPDATE t
                            SET t.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllIOUPenaltyAgentDtlTran t
                            WHERE t.wAgentCodeIn = @sOldAgentCodeIn;
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'前食津'
                   ) > 0
                BEGIN	
                    WITH    cteAllBFTran
                              AS ( SELECT wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod
                                    FROM dbo.eBFTran AS ebt
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wActionType, wItemGrp, wStatus, wExpirePeriod FROM arch.vwBFTran AS vbt
                                 )
                        UPDATE i
                            SET i.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllBFTran i
                                INNER JOIN dbo.mSettlePeriod m ON m.wPeriodCodeIn = i.wPeriodCodeIn
                            WHERE ( m.wYear + m.wMonth ) <= @pYearMth
                                AND i.wActionType = ''
                                AND i.wItemGrp = 'DRINK'
                                AND i.wStatus = 'O'
                                AND i.wExpirePeriod >= @pYearMth
                                AND i.wAgentCodeIn = @sOldAgentCodeIn;
                END;
			--------------
                IF ( SELECT COUNT(*)
                        FROM #sUpdateTypeList
                        WHERE wType = N'M息'
                   ) > 0
                BEGIN
                    WITH    cteAllIOUPenalty
                              AS ( SELECT wAgentCodeIn, wPeriodCodeIn, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current
                                    FROM dbo.eIOUPenalty AS eip
				    --UNION ALL
				    --SELECT wAgentCodeIn, wPeriodCodeIn, wYearMth, wItemType, wActionType, wStatus, wDisable_Permanent, wDisable_Current FROM arch.vwIOUPenalty AS vip
                                 )
                        UPDATE i
                            SET i.wAgentCodeIn = @sNewAgentCodeIn
                            FROM cteAllIOUPenalty i
                                INNER JOIN dbo.mSettlePeriod m ON m.wPeriodCodeIn = i.wPeriodCodeIn
                            WHERE ( i.wYearMth ) <= @pYearMth
                                AND i.wItemType = ''
                                AND i.wActionType = ''
                                AND i.wStatus = 'O'
                                AND i.wDisable_Permanent != 1
                                AND i.wDisable_Current != 1
                                AND i.wAgentCodeIn = @sOldAgentCodeIn;
                END;

			-- RecalAgentIOU
                EXEC util.RecalAgentIOU @sOldAgentCodeIn;
                EXEC util.RecalAgentIOU @sNewAgentCodeIn;
			-------------------------------------------
			-- Add Log when update
                DECLARE @sContentNew NVARCHAR(1000) ,
                    @sUpdDt DATETIME2(7) ,
                    @sLogRtnCode NVARCHAR(1000) ,
                    @sLogErrMsg NVARCHAR(1000);
                SET @sContentNew = 'pOldAgentCode:' + fns.ToString(@pOldAgentCode) + ',' + 'pOldAgentCodeIn:' + fns.ToString(@sOldAgentCodeIn) + ','
                    + 'pNewAgentCode:' + fns.ToString(@pNewAgentCode) + ',' + 'pNewAgentCodeIn:' + fns.ToString(@sNewAgentCodeIn) + ',' + 'pUpperAgentCode:'
                    + fns.ToString(@pUpperAgentCode) + ',' + 'pUpdateType:' + fns.ToString(@pUpdateType) + ','
                    + --'pTransferMarker: ' + fns.ToString(@pTransferMarker) + ',' +
									--'pTransferStore_I:' + fns.ToString (@pTransferStore_I)  + ',' +								
									--'pTransferRolling:' + fns.ToString(@pTransferRolling) + ',' +
									--'pTransferExpense:' + fns.ToString(@pTransferExpense) + ','  +
                    'pYearMth:' + fns.ToString(@pYearMth) + ',' + 'pIsUpdate:' + fns.ToString(@pIsUpdate);
                SET @sUpdDt = GETDATE();
			--
                EXEC spa.WriteTableLog 10, N'1000000001', @sOldAgentCodeIn, @sOldAgentRid, N'spzTransferAgentTransaction', NULL, @sContentNew, 'u', 1000000000,
                    @sUpdDt, @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT;
			-------------------------------------------
                SET @pRtnCode = 0;
                SET @pErrMessage = '';			
                COMMIT;	
            END TRY
            BEGIN CATCH
                DECLARE @error INT ,
                    @message NVARCHAR(4000) ,
                    @xstate INT;
                SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
-- select 6, @error, @message    

                IF @xstate = -1
                BEGIN
                    IF @sBeginTranCount = 0
                        ROLLBACK;
                    ELSE
                    BEGIN
                        RAISERROR (@message, 11, 1);
                        GOTO spReturn;
                    END;
                END;

                IF @xstate = 1
                    AND @sBeginTranCount = 0
                BEGIN
                    ROLLBACK;
                END;

                SET @pRtnCode = 1;
                SET @pErrMessage = @message;
                GOTO spReturn;
            END CATCH;
        END;

        SELECT *
            FROM #sAgentRec
            ORDER BY wAgentCode, wCanMove DESC, wType;
*/

spReturn:
        IF OBJECT_ID('tempdb..#sAgentRec') IS NOT NULL
            DROP TABLE #sAgentRec;
        IF OBJECT_ID('tempdb..#sUpdateTypeList') IS NOT NULL
            DROP TABLE #sUpdateTypeList;
        IF OBJECT_ID('tempdb..#CheckUpdateTypeList') IS NOT NULL
            DROP TABLE #CheckUpdateTypeList;
END;


GO
