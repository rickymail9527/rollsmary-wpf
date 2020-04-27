SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** REPORT > 滿意度及問卷調查表 ****/
CREATE PROCEDURE [spq].[GetRptAccQueFormDataByDateV2]
	(
	/*
		版面:	滿意度及問卷調查表
		Remark:		
		exec [spq].[GetRptAccQueFormDataByDate] null,null,1,''
	*/
	  @pFmDate DATETIME2,
	  @pToDate DATETIME2,
	  @pVersion INT = 2,
	  @pCompNoXML	XML,
	  @pLineGrp NVARCHAR(10)='',		--20170516 R#30577 加上wLineGrp處理
	  @pQ1Ans VARCHAR(100) = '',
      @pQ2Ans VARCHAR(100) = '',
      @pQ3Ans VARCHAR(100) = '',
      @pQ4Ans VARCHAR(100) = '',
      @pQ5Ans VARCHAR(100) = ''
	)
AS
	BEGIN
		--SET FMTONLY OFF;
		DECLARE	@sDocHandle INT;

		DECLARE @sCompList TABLE
		(
			wCompNo int PRIMARY KEY
		)

		DECLARE
			@sFmDate DATETIME2 = @pFmDate,
			@sToDate DATETIME2 = @pToDate,
			@sVersion INT = @pVersion,
			@sLoopIndex BIGINT,
			@sCnt BIGINT,
			@sAgentCodeIn VARCHAR(14);

			EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCompNoXML;
	    
		INSERT INTO
			@sCompList
		SELECT distinct
		*	
		FROM
		OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			wCompNo INT
	    );
		/*for demo	
		DECLARE @sReturn AS TABLE
		(
			wVersion VARCHAR(5),
			wAgentCode_Display nvarchar(20),
			wCName NVARCHAR(50),
			wCreateDate datetime2(7),
			wCompNo int,
			wCompCName nvarchar(30),

			wQ1_Friend VARCHAR(1),
			wQ1_Advertisement VARCHAR(1),
			wQ1_TravelGuideline VARCHAR(1),
			wQ1_Others VARCHAR(1),
			wQ1_OtherStr NVARCHAR(300),

			wQ2_Food VARCHAR(1),
			wQ2_Accommodation VARCHAR(1),
			wQ2_Transportation VARCHAR(1),
			wQ2_Shopping VARCHAR(1),
			wQ2_Entertainment VARCHAR(1),
			wQ2_Others VARCHAR(1),
			wQ2_OtherStr NVARCHAR(300),

			wQ3_HighlySatisfied VARCHAR(1),		
			wQ3_Satisfied VARCHAR(1),
			wQ3_Dissatisfied VARCHAR(1),
			wQ3_HighlyDissatisfied VARCHAR(1),
			wQ3_OtherStr NVARCHAR(300),

			wQ4_Dignity VARCHAR(1),
			wQ4_Diversity VARCHAR(1),
			wQ4_Innovation VARCHAR(1),
			wQ4_Others VARCHAR(1),
			wQ4_OtherStr NVARCHAR(300),

			wQ5_NoComment VARCHAR(1),

			wHandledByName NVARCHAR(200),
			wApprovedByName NVARCHAR(200),
			wQuestDate DATETIME2(7)		
		)

		SELECT * FROM @sReturn ;RETURN;
	--*/

		SET @sLoopIndex = 1;
		CREATE TABLE #WorkingSet (
			RowNum			INT,
			wAgentCodeIn	VARCHAR(14)
		)
		
		INSERT INTO #WorkingSet
				( RowNum, wAgentCodeIn )	
		SELECT
			ROW_NUMBER() OVER ( ORDER BY eqr.wAgentCodeIn ),
			eqr.wAgentCodeIn			
		FROM
			dbo.eQuestionnaireResult eqr
			INNER JOIN @sCompList AS scl ON scl.wCompNo = eqr.wCompNo
			LEFT JOIN dbo.mAgent AS ma ON eqr.wAgentCodeIn = ma.wAgentCodeIn	--20170516 R#30577 加上wLineGrp處理
		WHERE
			eqr.wVersion = @sVersion
			AND ( eqr.wUpdDt >= @sFmDate
				  OR @sFmDate IS NULL )
			AND ( eqr.wUpdDt <= @sToDate
				  OR @sToDate IS NULL )
			AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)	--20170516 R#30577 加上wLineGrp處理
		GROUP BY
			eqr.wAgentCodeIn;


		SELECT
			@sCnt = COUNT(*)
		FROM
			#WorkingSet;

		CREATE TABLE #Result
		(
			wVersion VARCHAR(5),		
			wAgentCode_Display nvarchar(20),
			wCName NVARCHAR(50),				
			wCompCName nvarchar(30),
			wCreateDate datetime2(7),

			wQ1_Friend VARCHAR(1),
			wQ1_Advertisement VARCHAR(1),
			wQ1_TravelGuideline VARCHAR(1),
			wQ1_Others VARCHAR(1),
			wQ1_OtherStr NVARCHAR(300),

			wQ2_Food VARCHAR(1),
			wQ2_Accommodation VARCHAR(1),
			wQ2_Transportation VARCHAR(1),
			wQ2_Shopping VARCHAR(1),
			wQ2_Entertainment VARCHAR(1),
			wQ2_Others VARCHAR(1),
			wQ2_OtherStr NVARCHAR(300),

			wQ3_HighlySatisfied VARCHAR(1),		
			wQ3_Satisfied VARCHAR(1),
			wQ3_Dissatisfied VARCHAR(1),
			wQ3_HighlyDissatisfied VARCHAR(1),
			wQ3_OtherStr NVARCHAR(300),

			wQ4_Dignity VARCHAR(1),
			wQ4_Diversity VARCHAR(1),
			wQ4_Innovation VARCHAR(1),
			wQ4_Others VARCHAR(1),
			wQ4_OtherStr NVARCHAR(300),

			wQ5_NoComment VARCHAR(1),
		

			wHandledByName NVARCHAR(200),
			wApprovedByName NVARCHAR(200),
			wQuestDate DATETIME2(7)
		);


		WHILE @sLoopIndex <= @sCnt
			BEGIN
				SELECT
					@sAgentCodeIn = ws.wAgentCodeIn
				FROM
					#WorkingSet AS ws
				WHERE
					ws.RowNum = @sLoopIndex;

				INSERT INTO #Result
				EXEC spq.GetRptAccQueFormDataV2 @sAgentCodeIn, @sVersion, @pQ1Ans, @pQ2Ans , @pQ3Ans , @pQ4Ans ,@pQ5Ans;

				SET @sLoopIndex = @sLoopIndex + 1;
			END;

		SELECT
			wVersion, wAgentCode_Display, wCName, wCompCName, wCreateDate, wQ1_Friend, wQ1_Advertisement,
			wQ1_TravelGuideline, wQ1_Others, wQ1_OtherStr, wQ2_Food, wQ2_Accommodation, wQ2_Transportation, wQ2_Shopping,
			wQ2_Entertainment, wQ2_Others, wQ2_OtherStr, wQ3_HighlySatisfied, wQ3_Satisfied, wQ3_Dissatisfied,
			wQ3_HighlyDissatisfied, wQ3_OtherStr, wQ4_Dignity, wQ4_Diversity, wQ4_Innovation, wQ4_Others, wQ4_OtherStr,
			wQ5_NoComment, wHandledByName, wApprovedByName, wQuestDate
		FROM
			#Result;

		IF OBJECT_ID('tempdb..#WorkingSet') IS NOT NULL
			DROP TABLE #WorkingSet;
		IF OBJECT_ID('tempdb..#Result') IS NOT NULL
			DROP TABLE #Result;

		EXEC sp_xml_removedocument @sDocHandle
	END;




GO
