SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/**** REPORT > 滿意度及問卷調查表 ****/
CREATE PROCEDURE [spq].[GetRptAccQueFormDataByDate]
	(
	/*
		版面:	滿意度及問卷調查表
		Remark:		
		exec [spq].[GetRptAccQueFormDataByDate] null,null,1,''
	*/
	  @pFmDate DATETIME2,
	  @pToDate DATETIME2,
	  @pVersion INT = 1,
	  @pCompNoXML	XML,
	  @pLineGrp NVARCHAR(10)='',		--20170516 R#30577 加上wLineGrp處理
	  @pQ1Ans VARCHAR(100),
      @pQ2Ans VARCHAR(100),
      @pQ3Ans VARCHAR(100),
      @pQ4Ans VARCHAR(100),
      @pQ5Ans VARCHAR(100)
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
			[wVersion] INT,
			[wAgentCode_Display] NVARCHAR(30),
			[wCName] NVARCHAR(30),
			[wCompCName] NVARCHAR(30),
			[wCreateDate] DATETIME2(7),
			[wQ1_Friend] VARCHAR(1),
			[wQ1_Dvertisement] VARCHAR(1),
			[wQ1_TravelGuideline] VARCHAR(1),
			[wQ1_Other] VARCHAR(1),
			[wQ1_OtherStr] NVARCHAR(200),
			[wQ2_Unsatisfied] VARCHAR(1),
			[wQ2_Normal] VARCHAR(1),
			[wQ2_Satisfied] VARCHAR(1),
			[wQ2_Excellent] VARCHAR(1),
			[wQ3_Unsatisfied] VARCHAR(1),
			[wQ3_Normal] VARCHAR(1),
			[wQ3_Satisfied] VARCHAR(1),
			[wQ3_Excellent] VARCHAR(1),
			[wQ4_RoomRes] VARCHAR(1),
			[wQ4_AirticketBook] VARCHAR(1),
			[wQ4_FerryBook] VARCHAR(1),
			[wQ4_HelicopterBook] VARCHAR(1),
			[wQ4_ConcertBook] VARCHAR(1),
			[wQ4_MealRes] VARCHAR(1),
			[wQ4_Other] VARCHAR(1),
			[wQ4_OtherStr] NVARCHAR(200),
			[wQ5_Unsatisfied] VARCHAR(1),
			[wQ5_Normal] VARCHAR(1),
			[wQ5_Satisfied] VARCHAR(1),
			[wQ5_Excellent] VARCHAR(1),
			[wHandledByName] NVARCHAR(45),
			[wApprovedByName] NVARCHAR(45)
		
		)

		SELECT * FROM @sReturn ;RETURN;
	--*/

		SET @sLoopIndex = 1;

		WITH cteAllQuestionnaireResult AS (
		  SELECT eqr.wAgentCodeIn,
			    eqr.wCompNo,
			    eqr.wVersion,
			    eqr.wUpdDt
		  FROM dbo.eQuestionnaireResult AS eqr
		  --UNION ALL
		  --SELECT vqr.wAgentCodeIn,
			 --   vqr.wCompNo,
			 --   vqr.wVersion,
			 --   vqr.wUpdDt
		  --FROM arch.vwQuestionnaireResult AS vqr
	     )
		SELECT
			RowNum = ROW_NUMBER() OVER ( ORDER BY eqr.wAgentCodeIn ),
			eqr.wAgentCodeIn
		INTO
			#WorkingSet
		FROM
			cteAllQuestionnaireResult AS eqr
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
			  [wVersion] INT,
			  [wAgentCode_Display] NVARCHAR(30),
			  [wCName] NVARCHAR(30),
			  [wCompCName] NVARCHAR(30),
			  [wCreateDate] DATETIME2(7),
			  [wQ1_Friend] VARCHAR(1),
			  [wQ1_Dvertisement] VARCHAR(1),
			  [wQ1_TravelGuideline] VARCHAR(1),
			  [wQ1_Other] VARCHAR(1),
			  [wQ1_OtherStr] NVARCHAR(200),
			  [wQ2_Unsatisfied] VARCHAR(1),
			  [wQ2_Normal] VARCHAR(1),
			  [wQ2_Satisfied] VARCHAR(1),
			  [wQ2_Excellent] VARCHAR(1),
			  [wQ3_Unsatisfied] VARCHAR(1),
			  [wQ3_Normal] VARCHAR(1),
			  [wQ3_Satisfied] VARCHAR(1),
			  [wQ3_Excellent] VARCHAR(1),
			  [wQ4_RoomRes] VARCHAR(1),
			  [wQ4_AirticketBook] VARCHAR(1),
			  [wQ4_FerryBook] VARCHAR(1),
			  [wQ4_HelicopterBook] VARCHAR(1),
			  [wQ4_ConcertBook] VARCHAR(1),
			  [wQ4_MealRes] VARCHAR(1),
			  [wQ4_Other] VARCHAR(1),
			  [wQ4_OtherStr] NVARCHAR(200),
			  [wQ5_Unsatisfied] VARCHAR(1),
			  [wQ5_Normal] VARCHAR(1),
			  [wQ5_Satisfied] VARCHAR(1),
			  [wQ5_Excellent] VARCHAR(1),
			  [wHandledByName] NVARCHAR(45),
			  [wApprovedByName] NVARCHAR(45)
			);


		WHILE @sLoopIndex <= @sCnt
			BEGIN
				SELECT
					@sAgentCodeIn = ws.wAgentCodeIn
				FROM
					#WorkingSet AS ws
				WHERE
					ws.RowNum = @sLoopIndex;

				INSERT	INTO #Result
						EXEC spq.GetRptAccQueFormData @sAgentCodeIn, @sVersion, @pQ1Ans, @pQ2Ans , @pQ3Ans , @pQ4Ans ,@pQ5Ans;

				SET @sLoopIndex = @sLoopIndex + 1;
			END;

		SELECT
			wVersion,
			wAgentCode_Display,
			wCName,
			wCompCName,
			wCreateDate,
			wQ1_Friend,
			wQ1_Dvertisement,
			wQ1_TravelGuideline,
			wQ1_Other,
			wQ1_OtherStr,
			wQ2_Unsatisfied,
			wQ2_Normal,
			wQ2_Satisfied,
			wQ2_Excellent,
			wQ3_Unsatisfied,
			wQ3_Normal,
			wQ3_Satisfied,
			wQ3_Excellent,
			wQ4_RoomRes,
			wQ4_AirticketBook,
			wQ4_FerryBook,
			wQ4_HelicopterBook,
			wQ4_ConcertBook,
			wQ4_MealRes,
			wQ4_Other,
			wQ4_OtherStr,
			wQ5_Unsatisfied,
			wQ5_Normal,
			wQ5_Satisfied,
			wQ5_Excellent,
			wHandledByName,
			wApprovedByName
		FROM
			#Result;

		IF OBJECT_ID('tempdb..#WorkingSet') IS NOT NULL
			DROP TABLE #WorkingSet;
		IF OBJECT_ID('tempdb..#Result') IS NOT NULL
			DROP TABLE #Result;

		EXEC sp_xml_removedocument @sDocHandle
	END;




GO
