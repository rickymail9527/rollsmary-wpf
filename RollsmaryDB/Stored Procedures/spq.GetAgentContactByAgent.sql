SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: CRM Dashboard -> 客戶接觸/禮遇 Pie Chart
		EXEC [spq].[GetAgentContactByAgent] '1000031235',''
	*/
CREATE PROCEDURE [spq].[GetAgentContactByAgent]
    @pAgentCodeIn VARCHAR(14) ,
    @pConditionXML	AS XML
AS
    BEGIN
        SET NOCOUNT ON;	

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

		/*DBML
		DECLARE @rtn TABLE (
			wGroupType				VARCHAR(30),
			wGroupName				VARCHAR(10),
			wGroupAgentCnt			INT
		)
		SELECT * FROM @rtn r RETURN
		--*/

		DECLARE
		   @cContactDate			DATETIME2,
		   @cContactDateTo			DATETIME2,
		   @cContactMethod			VARCHAR(10),
		   @cContactPersonCName		NVARCHAR(30),
		   @cContactContent			NVARCHAR(2000)

		DECLARE
		   @cContactDateCon			VARCHAR(20),
		   @cContactMethodCon		VARCHAR(20),
		   @cContactPersonCNameCon	VARCHAR(20),
		   @cContactContentCon		VARCHAR(20)

		/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;

		SELECT @cContactDate = CAST(sc.wValue AS DATETIME2),@cContactDateTo = CAST(sc.wValue_TO AS DATETIME2) , @cContactDateCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wContactDate';
		SELECT @cContactMethod = CAST(sc.wValue AS VARCHAR(10)), @cContactMethodCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wContactMethod';
		SELECT @cContactPersonCName = CAST(sc.wValue AS NVARCHAR(1000)), @cContactPersonCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wContactPersonCName';
		SELECT @cContactContent = CAST(sc.wValue AS NVARCHAR(200)), @cContactContentCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wContactContent';
		
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@cContactDate)
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchAgentContact VARCHAR(1);

		SET @sTable = 'eAgentContact';
		SET @sDateTime = @cContactDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchAgentContact OUTPUT;	--varchar(1)
		
		;WITH cteAgentContact AS (
		  SELECT wContactMethod, wContactPersonRid, wAgentCodeIn, wStatus, wContactDateTime, wContactContent FROM dbo.eAgentContact AS eac
		  UNION ALL
		  SELECT wContactMethod, wContactPersonRid, wAgentCodeIn, wStatus, wContactDateTime, wContactContent FROM arch.vwAgentContact AS vac WHERE @sUseArchAgentContact = 'Y'
		),
		cteData
		AS (
			SELECT  'AGENT_CONTACT' AS wGroupType ,
					ac.wContactMethod AS wGroupName ,
					COUNT(*) AS wGroupAgentCnt
			FROM    cteAgentContact ac
			LEFT JOIN dbo.mUsr u ON u.RowID = ac.wContactPersonRid
			WHERE    ( @pAgentCodeIn = '' OR ac.wAgentCodeIn = @pAgentCodeIn)
						   AND		ac.wStatus = 'A'
						   AND		((@cContactDate IS NULL OR (ac.wContactDateTime > @cContactDate)))
						   AND		((@cContactDate IS NULL OR (ac.wContactDateTime <= @cContactDateTo)))
						   AND		(@cContactMethod IS NULL OR (ac.wContactMethod = @cContactMethod))
						   AND		(@cContactPersonCName IS NULL OR ((u.wCName = @cContactPersonCName AND @cContactPersonCNameCon = 'EQUAL') 
									OR (u.wCName LIKE '%' + @cContactPersonCName + '%' AND @cContactPersonCNameCon = 'LIKE')))
						   AND		(@cContactContent IS NULL OR ((ac.wContactContent = @cContactContent AND @cContactContentCon = 'EQUAL') 
									OR (ac.wContactContent LIKE '%' + @cContactContent + '%' AND @cContactContentCon = 'LIKE')))
			GROUP BY ac.wContactMethod
		)
		Select * from cteData
    END;




GO
