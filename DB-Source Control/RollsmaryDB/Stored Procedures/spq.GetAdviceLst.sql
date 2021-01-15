SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 需求/意見 Grid
		EXEC [spq].[GetAdviceLst] '01','1000031235','',100,1
	*/
CREATE PROCEDURE [spq].[GetAdviceLst]
    @pType VARCHAR(30) , -- '01' ==> 需求; '02' ==> 意見
    @pAgentCodeIn VARCHAR(14) ,
	@pConditionXML XML,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1
AS 
    BEGIN
        SET NOCOUNT ON;	        

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

		/*
		DECLARE @rtn TABLE (
			RowID				BIGINT,
			wDate				DATETIME2,
			wAdviceStatus		VARCHAR(30),                      
            wAgentCName			NVARCHAR(50),
			wContent			NVARCHAR(2000),
            wFollowUpByCName	NVARCHAR(30),
            wFollowUpByDept		VARCHAR(30),
			wAssistant			NVARCHAR(30),
			wRecordCount		INT
		)
		SELECT * FROM @rtn r RETURN
		--*/

        DECLARE @sDateFrom DATETIME2;
        DECLARE @sDateTo DATETIME2;
        
		DECLARE
		   @cYear					INT,
		   @cAdviceStatus			VARCHAR(30),
		   @cAgentCName				NVARCHAR(50),
		   @cContent				NVARCHAR(2000),
		   @cLatestFollowUpByCName	NVARCHAR(30),
		   @cLatestFollowUpByDept	VARCHAR(30),
		   @cAssistant				NVARCHAR(30)

		DECLARE
		   @cYearCon					VARCHAR(20),
		   @cAdviceStatusCon			VARCHAR(20),
		   @cAgentCNameCon				VARCHAR(20),
		   @cContentCon					VARCHAR(20),
		   @cLatestFollowUpByCNameCon	VARCHAR(20),
		   @cLatestFollowUpByDeptCon	VARCHAR(20),
		   @cAssistantCon				VARCHAR(20)

		/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

		SELECT @cYear = CAST(sc.wValue AS INT) , @cYearCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wYear';
		SELECT @cAdviceStatus = CAST(sc.wValue AS VARCHAR(30)), @cAdviceStatusCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wAdviceStatus';
		SELECT @cAgentCName = CAST(sc.wValue AS NVARCHAR(50)), @cAgentCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wAgentCName';
		SELECT @cLatestFollowUpByCName = CAST(sc.wValue AS NVARCHAR(30)), @cLatestFollowUpByCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLatestFollowUpByCName';
		SELECT @cLatestFollowUpByDept = CAST(sc.wValue AS NVARCHAR(50)), @cLatestFollowUpByDeptCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLatestFollowUpByDept';
		SELECT @cAssistant = CAST(sc.wValue AS NVARCHAR(30)), @cAssistantCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wAssistant';

        SET @pType = ISNULL(@pType, '');
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @sDateFrom = CAST(CAST(ISNULL(@cYear, YEAR(GETDATE())) AS CHAR(4)) + '-01-01' AS DATETIME2);
        SET @sDateTo = CAST(CAST(ISNULL(@cYear, YEAR(GETDATE())) AS CHAR(4)) + '-12-31' AS DATETIME2);
		
        WITH    cteData
                  AS ( SELECT   a.RowID ,
                                a.wDate ,
                                ag.wCName AS wAgentCName ,
                                a.wAdviceStatus ,
								a.wContent ,
                                ISNULL(u.wCName,'') AS wFollowUpByCName ,
                                ISNULL(u.wDept,'') AS wFollowUpByDept,
								ISNULL(u_a.wCName,'') AS wAssistant
                       FROM     CRM.dbo.eAdvice a
                                LEFT JOIN RollsMary.dbo.mAgent ag ON a.wAgentCodeIn = ag.wAgentCodeIn
                                LEFT JOIN CRM.dbo.eTaskSheetSummary tss ON tss.wRelatedRid = a.RowID
                                                                           AND tss.wRelatedType = 'eAdvice'
								LEFT JOIN RollsMary.dbo.mAgentFollow af ON af.wAgentCodeIn = a.wAgentCodeIn
								LEFT JOIN RollsMary.dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
								LEFT JOIN RollsMary.dbo.mUsr u_a ON u_a.RowID = afd.wUsrRid
                                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = tss.wLatestFollowUpBy
                       WHERE    ( a.wType = @pType )
                                AND ( @pAgentCodeIn = '' OR a.wAgentCodeIn = @pAgentCodeIn)
                                AND	(@cAdviceStatus IS NULL OR (a.wAdviceStatus = @cAdviceStatus))
                                AND a.wDate BETWEEN @sDateFrom AND @sDateTo
                                AND	(@cAgentCName IS NULL OR ((ag.wCName = @cAgentCName AND @cAgentCNameCon = 'EQUAL') 
									OR (ag.wCName LIKE '%' + @cAgentCName + '%' AND @cAgentCNameCon = 'LIKE')))
								AND	(@cLatestFollowUpByCName IS NULL OR ((u.wCName = @cLatestFollowUpByCName AND @cLatestFollowUpByCNameCon = 'EQUAL') 
									OR (u.wCName LIKE '%' + @cLatestFollowUpByCName + '%' AND @cLatestFollowUpByCNameCon = 'LIKE')))
								AND	(@cLatestFollowUpByDept IS NULL OR (u.wDept = @cLatestFollowUpByDept))
								AND	(@cContent IS NULL OR ((a.wContent = @cContent AND @cContentCon = 'EQUAL') 
									OR (a.wContent LIKE '%' + @cContent + '%' AND @cContentCon = 'LIKE')))
								AND (@cAssistant IS NULL OR ((u_a.wCName = @cAssistant AND @cAssistantCon = 'EQUAL') 
									OR (u_a.wCName LIKE '%' + @cAssistant + '%' AND @cAssistantCon = 'LIKE')))
								AND a.wStatus = 'A'
								AND af.wStatus = 'A'
								AND afd.wStatus = 'A'
								AND afd.wIsMainInCharge = 'Y'
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wDate DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );

    END;




GO
