SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPAPI_GetOpsCustBlackList_BetTran]
/*
	版面: WebAPI.OpAPI 投注記錄
	exec [apiGet].[OPAPI_GetOpsCustBlackList_BetTran] '<DataSet><Record wAgentCodeIn="1000049452" wCustomerRID="10000000010758" IsFromParam="Y"/><Record wAgentCodeIn="1000049757" wCustomerRID="10000000010450" IsFromParam="N"/>	</DataSet>'

*/
	@pCustListXML XML
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sCustList TABLE (
	    wAgentCodeIn	VARCHAR(14),
		wCustomerRID		BIGINT,
		IsFromParam	   VARCHAR(1) --Y/N  Y直接來自API Param:  AgentCodeIn(or AgentCode) &  CustName,  N :相似客人查出來的.  因為Report目前有別名時,只查別名,所以 N目前是沒有List的
	);

	
    CREATE TABLE #sCompPortionList (
         wOperateTranRID BIGINT ,
         wOperateCompPortionRemark NVARCHAR(200)
        );

    CREATE TABLE #sResult (
         wRowId INT IDENTITY(1, 1)
                    PRIMARY KEY ,
		 wRefNo    VARCHAR(20),
         wAgentCodeIn VARCHAR(14) ,
         wAgentCName NVARCHAR(30) ,
         wRemark NVARCHAR(30) ,
         wBetRemark NVARCHAR(30) ,
         wCurDateTime DATETIME2 ,
         wSettleCurrCode VARCHAR(3) ,
         wCapital NUMERIC(18, 4) ,
         wWinLoss NUMERIC(18, 4) ,
         wRolling NUMERIC(18, 4) ,
         wMutiplyPercentage NUMERIC(18, 4) ,
         wOperateCompPortionRemark NVARCHAR(200)
        );

	/*for demo
	 DECLARE @sResult AS TABLE (
         wRowId INT IDENTITY(1, 1)
                    PRIMARY KEY ,
		 wRefNo    VARCHAR(20),
         wAgentCodeIn VARCHAR(14) ,
         wAgentCName NVARCHAR(30) ,
         wRemark NVARCHAR(30) ,
         wBetRemark NVARCHAR(30) ,
         wCurDateTime DATETIME2 ,
         wSettleCurrCode VARCHAR(3) ,
         wCapital NUMERIC(18, 4) ,
         wWinLoss NUMERIC(18, 4) ,
         wRolling NUMERIC(18, 4) ,
         wMutiplyPercentage NUMERIC(18, 4) ,
         wOperateCompPortionRemark NVARCHAR(200)
        );
	SELECT * FROM @sResult ;RETURN;
	 */

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCustListXML

	INSERT INTO @sCustList(wAgentCodeIn, wCustomerRID,IsFromParam)
	SELECT
	    wAgentCodeIn, wCustomerRID,IsFromParam
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wAgentCodeIn VARCHAR(14), wCustomerRID BIGINT,IsFromParam VARCHAR(1)
	);

	-----------------------------------------------------------------------------
-- Get wOperateTranRID
    SELECT op.RowID AS wOperateTranRID, op.wCompCommRate
        INTO #sOperateTran
        FROM dbo.eOperateTran op  INNER JOIN
			 @sCustList c ON op.wAgentCodeIn = c.wAgentCodeIn AND op.wCustomerRID = c.wCustomerRID 
		 WHERE c.IsFromParam = 'Y'

-- Get Last Seq And Section No
    SELECT rs.wOperateTranRID, rs.wOperateTranDtlRID, rs.wSeqNo, rs.wSectionNo, rs.wOrgCapital
        INTO #sOperateLastSeqSection_List
        FROM ( SELECT opl.wOperateTranRID, opl.wOperateTranDtlRID, opl.wSeqNo, opl.wSectionNo, opl.wOrgCapital,
                    ROW_NUMBER() OVER ( PARTITION BY opl.wOperateTranRID ORDER BY opl.wSeqNo DESC, opl.wSectionNo DESC ) RN
                FROM ( SELECT op.wOperateTranRID, opd.RowID AS wOperateTranDtlRID, opd.wSeqNo, ops.wSectionNo, ops.wOrgCapital
                        FROM #sOperateTran op
                            INNER JOIN eOperateTranDtl opd ON op.wOperateTranRID = opd.wOperateTranRID
                                                              AND opd.wStatusOperate != 9
                            INNER JOIN eOperateTranDtlSection ops ON opd.RowID = ops.wOperateTranDtlRID
                     ) opl
             ) rs
        WHERE RN = 1;

-- Create Portion Rate List
    DECLARE @cuOperateTranRID BIGINT ,
        @cuCompRId BIGINT ,
        @cuCompName NVARCHAR(100) ,
        @cuRatio NUMERIC(18, 4) ,
        @cuCommRate NUMERIC(18, 4);
    DECLARE @pCompPortionStr NVARCHAR(300) ,
        @pPrevOperateTranRID BIGINT ,
        @pPrevRatio NUMERIC(18, 4) ,
        @pCompCount INT ,
        @pRecCount INT;

    SET @pCompCount = 0;
    SET @pRecCount = 0;
    SET @pPrevOperateTranRID = NULL;

    DECLARE cuCompPortion CURSOR LOCAL STATIC READ_ONLY
    FOR
    SELECT tc.wOperateTranRID, tc.wOperateCompRID, c.wCName, wRatio, sot.wCompCommRate
        FROM #sOperateLastSeqSection_List ops
            INNER JOIN eOperateTranComp tc ON ops.wOperateTranRID = tc.wOperateTranRID
                                              AND ops.wOperateTranDtlRID = tc.wOperateTranDtlRID
                                              AND ops.wSectionNo = tc.wSectionNo
            INNER JOIN mOperateComp c ON c.RowID = tc.wOperateCompRID
            LEFT JOIN #sOperateTran AS sot ON sot.wOperateTranRID = ops.wOperateTranRID
        GROUP BY tc.wOperateTranRID, tc.wOperateCompRID, c.wCName, tc.wRatio, sot.wCompCommRate
    UNION ALL
    SELECT 999999, '', '', 999999, 2.4
        ORDER BY tc.wOperateTranRID, tc.wRatio, c.wCName;

    OPEN cuCompPortion;
    FETCH NEXT FROM cuCompPortion
	INTO @cuOperateTranRID, @cuCompRId, @cuCompName, @cuRatio, @cuCommRate;
    WHILE ( @@FETCH_STATUS = 0 )
    BEGIN
        IF ( @pPrevOperateTranRID != @cuOperateTranRID )
        BEGIN
            SET @pCompPortionStr = @pCompPortionStr + ( CASE WHEN @pCompCount > 1 THEN N'各' + CAST(CONVERT(INT, @pPrevRatio) AS VARCHAR(10)) + '%'
                                                             WHEN @pCompCount = 1 THEN ' ' + CAST(CONVERT(INT, @pPrevRatio) AS VARCHAR(10)) + '%'
                                                        END );
	   ---
            INSERT INTO #sCompPortionList ( wOperateTranRID, wOperateCompPortionRemark )
                    SELECT @pPrevOperateTranRID, @pCompPortionStr + '/' + CAST(CAST(@cuCommRate * 10 AS NUMERIC) AS VARCHAR(10));;
            SET @pRecCount = 0;
        END;
    --------------------
        IF ( @pRecCount = 0 )
        BEGIN -- Start Record
            SET @pPrevOperateTranRID = @cuOperateTranRID;
            SET @pCompPortionStr = @cuCompName;
            SET @pPrevRatio = @cuRatio;
            SET @pCompCount = 1;
        END;
        ELSE
        BEGIN -- Process
            IF ( @pPrevRatio != @cuRatio )
            BEGIN
                SET @pCompPortionStr = @pCompPortionStr + ( CASE WHEN @pCompCount > 1 THEN N'各' + CAST(CONVERT(INT, @pPrevRatio) AS VARCHAR(10)) + '%'
                                                                 WHEN @pCompCount = 1 THEN ' ' + CAST(CONVERT(INT, @pPrevRatio) AS VARCHAR(10)) + '%'
                                                            END ) + ( CASE WHEN @cuCompRId = 999999 THEN ''
                                                                           ELSE ', ' + @cuCompName
                                                                      END );
                SET @pPrevRatio = @cuRatio;
                SET @pCompCount = 1;
            END;
            ELSE
            BEGIN
                SET @pCompPortionStr = @pCompPortionStr + ', ' + @cuCompName;
                SET @pCompCount += 1;
            END;
        END;
        SET @pRecCount += 1;
        FETCH NEXT FROM cuCompPortion
    INTO @cuOperateTranRID, @cuCompRId, @cuCompName, @cuRatio, @cuCommRate;
    END;
    CLOSE cuCompPortion;
    DEALLOCATE cuCompPortion

--- Process
;
    WITH    cteRolling_WinLoss
              AS ( SELECT op.wOperateTranRID, opd.wSettleCurrCode, wRolling = SUM(opd.wRolling), wWinLoss = SUM(opd.wWinLoss)
                    FROM #sOperateTran op
                        INNER JOIN dbo.eOperateTranDtl opd ON op.wOperateTranRID = opd.wOperateTranRID
                    WHERE opd.wStatusOperate != '9'
                    GROUP BY op.wOperateTranRID, opd.wSettleCurrCode
                 )
        INSERT INTO #sResult ( wAgentCodeIn, wAgentCName,wRefNo, wRemark, wBetRemark, wCurDateTime, wSettleCurrCode, wCapital, wWinLoss, wRolling, wMutiplyPercentage,
                               wOperateCompPortionRemark )
                SELECT '' AS wAgentCodeIn, '' AS wAgentCName,opt.wRefNo, '' AS wRemark, '' AS wBetRemark, opt.wCurDateTime, rw.wSettleCurrCode, rc.wOrgCapital, rw.wWinLoss,
                        rw.wRolling, opt.wMutiplyPercentage, cpl.wOperateCompPortionRemark
                    FROM #sOperateTran op
                        INNER JOIN dbo.eOperateTran opt ON op.wOperateTranRID = opt.RowID
                        LEFT JOIN cteRolling_WinLoss rw ON op.wOperateTranRID = rw.wOperateTranRID
                        LEFT JOIN #sOperateLastSeqSection_List rc ON op.wOperateTranRID = rc.wOperateTranRID
                        LEFT JOIN #sCompPortionList cpl ON op.wOperateTranRID = cpl.wOperateTranRID
                    ORDER BY opt.wEndDate DESC;

-- Return Result
    SELECT *
        FROM #sResult
        ORDER BY wRowId;

    exitsp:
    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sOperateTran') IS NOT NULL
        DROP TABLE #sOperateTran;

    IF OBJECT_ID('tempdb..#sCompPortionList') IS NOT NULL
        DROP TABLE #sCompPortionList;

    IF OBJECT_ID('tempdb..#sOperateLastSeqSection_List') IS NOT NULL
        DROP TABLE #sOperateLastSeqSection_List;

    IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
        DROP TABLE #sResult;

END



GO
