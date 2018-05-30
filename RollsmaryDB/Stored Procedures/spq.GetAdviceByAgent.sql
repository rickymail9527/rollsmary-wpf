SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 需求 Bar Chart
		EXEC [spq].[GetAdviceByAgent] '1000031235',''
	*/
CREATE PROCEDURE [spq].[GetAdviceByAgent]
    @pAgentCodeIn VARCHAR(14) ,
	@pConditionXML XML
AS 
    BEGIN
        SET NOCOUNT ON;	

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

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');  
        SET @cYear = ISNULL(@cYear, YEAR(GETDATE()));        

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
		
        SELECT  'ADVICE_PER_MONTH' AS wGroupType ,
                CAST(MONTH(a.wDate) AS VARCHAR(2)) AS wGroupName ,
                COUNT(*) AS wGroupAgentCnt
        FROM    CRM.dbo.eAdvice a
		LEFT JOIN RollsMary.dbo.mAgent ag ON a.wAgentCodeIn = ag.wAgentCodeIn
        LEFT JOIN CRM.dbo.eTaskSheetSummary tss ON tss.wRelatedRid = a.RowID
                                                    AND tss.wRelatedType = 'eAdvice'
        LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = tss.wLatestFollowUpBy
		LEFT JOIN RollsMary.dbo.mAgentFollow af ON af.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
		LEFT JOIN RollsMary.dbo.mUsr u_a ON u_a.RowID = afd.wUsrRid
        WHERE   YEAR(a.wDate) = @cYear
                AND a.wAgentCodeIn = @pAgentCodeIn
				AND	(@cAdviceStatus IS NULL OR (a.wAdviceStatus = @cAdviceStatus))
                AND	(@cAgentCName IS NULL OR ((ag.wCName = @cAgentCName AND @cAgentCNameCon = 'EQUAL') 
					OR (ag.wCName LIKE '%' + @cAgentCName + '%' AND @cAgentCNameCon = 'LIKE')))
				AND	(@cLatestFollowUpByCName IS NULL OR ((u.wCName = @cLatestFollowUpByCName AND @cLatestFollowUpByCNameCon = 'EQUAL') 
					OR (u.wCName LIKE '%' + @cLatestFollowUpByCName + '%' AND @cLatestFollowUpByCNameCon = 'LIKE')))
				AND	(@cLatestFollowUpByDept IS NULL OR (u.wDept = @cLatestFollowUpByDept))
				AND	(@cContent IS NULL OR ((a.wContent = @cContent AND @cContentCon = 'EQUAL') 
									OR (a.wContent LIKE '%' + @cContent + '%' AND @cContentCon = 'LIKE')))
				AND a.wType = '01'
				AND (@cAssistant IS NULL OR ((u_a.wCName = @cAssistant AND @cAssistantCon = 'EQUAL') 
					OR (u_a.wCName LIKE '%' + @cAssistant + '%' AND @cAssistantCon = 'LIKE')))
				AND a.wStatus = 'A'
                AND af.wStatus = 'A'
                AND afd.wStatus = 'A'
                AND afd.wIsMainInCharge = 'Y'
        GROUP BY MONTH(a.wDate);
    END;




GO
