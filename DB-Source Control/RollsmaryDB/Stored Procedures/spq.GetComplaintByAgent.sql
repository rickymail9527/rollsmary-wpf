SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 投訴 Bar Chart
		EXEC [spq].[GetComplaintByAgent] '1000031235',''
	*/
CREATE PROCEDURE [spq].[GetComplaintByAgent]
      @pAgentCodeIn VARCHAR(14) ,
	  @pConditionXML	AS XML
AS 
    BEGIN
        SET NOCOUNT ON;	

		/*DBML
		DECLARE @rtn TABLE (
			wGroupType				VARCHAR(30),
			wGroupName				VARCHAR(10),
			wGroupAgentCnt			INT
		)
		SELECT * FROM @rtn r RETURN
		--*/

		DECLARE
		   @cYear					INT,
		   @cComplaintStatus		VARCHAR(30),
		   @cComplainantName		NVARCHAR(50),
		   @cContent				NVARCHAR(2000),
		   @cLatestFollowUpByCName	NVARCHAR(30),
		   @cLatestFollowUpByDept	VARCHAR(30),
		   @cAssistant				NVARCHAR(30)

		DECLARE
		   @cYearCon					VARCHAR(20),
		   @cComplaintStatusCon			VARCHAR(20),
		   @cComplainantNameCon			VARCHAR(20),
		   @cContentCon					VARCHAR(20),
		   @cLatestFollowUpByCNameCon	VARCHAR(20),
		   @cLatestFollowUpByDeptCon	VARCHAR(20),
		   @cAssistantCon				VARCHAR(20)

		/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

		SELECT @cYear = CAST(sc.wValue AS INT) , @cYearCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wYear';
		SELECT @cComplaintStatus = CAST(sc.wValue AS VARCHAR(30)), @cComplaintStatusCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wComplaintStatus';
		SELECT @cComplainantName = CAST(sc.wValue AS NVARCHAR(50)), @cComplainantNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wComplainantName';
		SELECT @cLatestFollowUpByCName = CAST(sc.wValue AS NVARCHAR(30)), @cLatestFollowUpByCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLatestFollowUpByCName';
		SELECT @cLatestFollowUpByDept = CAST(sc.wValue AS NVARCHAR(50)), @cLatestFollowUpByDeptCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLatestFollowUpByDept';
		SELECT @cAssistant = CAST(sc.wValue AS NVARCHAR(30)), @cAssistantCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wAssistant';
		SELECT @cContent = CAST(sc.wValue AS NVARCHAR(200)) , @cContentCon = sc.wCondition FROM  #sCon AS sc WHERE   sc.wFieldName = 'wContent';

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');  
        --SET @cYear = ISNULL(@cYear, YEAR(GETDATE()));        -- R#42215 新查數易 (OP#15612, [新查數易] 預設顯示狀態為跟進中&待處理的投訴) 20180108

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
		
        SELECT  'COMPLAINT_PER_MONTH' AS wGroupType ,
                CAST(MONTH(c.wTranDt) AS VARCHAR(2)) AS wGroupName ,
                COUNT(*) AS wGroupAgentCnt
        FROM     CRM.dbo.eComplaint c
		LEFT JOIN CRM.dbo.eTaskSheetSummary tss ON tss.wRelatedRid = c.RowID
                                                AND tss.wRelatedType = 'eComplaint'
        LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = tss.wLatestFollowUpBy
		LEFT JOIN RollsMary.dbo.mAgentFollow af ON af.wAgentCodeIn = c.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
		LEFT JOIN RollsMary.dbo.mUsr u_a ON u_a.RowID = afd.wUsrRid
        WHERE  (@cYear IS NULL OR  YEAR(c.wTranDt) = @cYear)   		-- R#42215 新查數易 (OP#15612, [新查數易] 預設顯示狀態為跟進中&待處理的投訴) 20180108
                AND ( @pAgentCodeIn = ''
                      OR c.wAgentCodeIn = @pAgentCodeIn
                    )
				AND	(@cComplainantName IS NULL OR ((c.wComplainantName = @cComplainantName AND @cComplainantNameCon = 'EQUAL') 
					OR (c.wComplainantName LIKE '%' + @cComplainantName + '%' AND @cComplainantNameCon = 'LIKE')))
				AND	(@cLatestFollowUpByCName IS NULL OR ((u.wCName = @cLatestFollowUpByCName AND @cLatestFollowUpByCNameCon = 'EQUAL') 
					OR (u.wCName LIKE '%' + @cLatestFollowUpByCName + '%' AND @cLatestFollowUpByCNameCon = 'LIKE')))
				AND	(@cContent IS NULL OR ((c.wContent = @cContent AND @cContentCon = 'EQUAL') 
					OR (c.wContent LIKE '%' + @cContent + '%' AND @cContentCon = 'LIKE')))
				AND	(@cLatestFollowUpByDept IS NULL OR (u.wDept = @cLatestFollowUpByDept))
				AND	(@cComplaintStatus IS NULL OR (@cComplaintStatus <> 'PROGRESS|UNTREATED' AND  c.wComplaintStatus = @cComplaintStatus)
					OR (@cComplaintStatus = 'PROGRESS|UNTREATED' AND (c.wComplaintStatus = 'PROGRESS' OR c.wComplaintStatus = 'UNTREATED'))) -- R#42215 新查數易 (OP#15612, [新查數易] 預設顯示狀態為跟進中&待處理的投訴) 20180108
				AND (@cAssistant IS NULL OR ((u_a.wCName = @cAssistant AND @cAssistantCon = 'EQUAL') 
					OR (u_a.wCName LIKE '%' + @cAssistant + '%' AND @cAssistantCon = 'LIKE')))
				AND c.wStatus = 'A'
                AND af.wStatus = 'A'
                AND afd.wStatus = 'A'
                AND afd.wIsMainInCharge = 'Y'
        GROUP BY MONTH(c.wTranDt)
		OPTION  ( RECOMPILE );
    END;





GO
