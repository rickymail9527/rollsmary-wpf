SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [util].[GenUpdateAgentLevelDateTo20191231] (
    -- OP#35299:將 尊華會內所有層級, 不包括降落去尊華的身份(尊悅-新星 / 尊盈-太陽),期限於11月30日後降級的會員,期限延一個月至12月31日級別日期，調整至2019-12-31
    -- exec util.GenUpdateAgentLevelDateTo20191231 1
    @pTestMode INT = 1   --0 commit  1 test
)
AS 
BEGIN
	;WITH cteAllAgent AS (
	    SELECT ma.wAgentCodeIn,ma.wAccountType
		FROM dbo.mAgent ma
		WHERE ma.wType = 'AGENT' --AND ma.wAgentLevel >= 3
			AND ma.wStatus IN ('A', 'I')
			AND ma.wLineGrp NOT IN (SELECT wLineGrp FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine())
			AND ma.wAgentCodeIn NOT IN('5000013343','9500026158')
			AND ma.wAccountType IN ('A02','A03','A04','G02','G03','G04','G05','G06','S01','S02')
	),cteAccountTypeTran AS (
	  SELECT wAgentCodeIn,MAX(wUpdDt) AS wUpdDt
	  FROM [dbo].[eAgentAccountTypeTranV2] 
	  GROUP BY wAgentCodeIn
	),cteAllUpdateAgent AS (
	  SELECT ma.wAgentCodeIn,ma.wAccountType,att2.wMemberDate,att2.wLevelDate, att2.RowID,att2.wAgentLabelElite
	  FROM cteAllAgent ma 
	  INNER JOIN cteAccountTypeTran att ON ma.wAgentCodeIn = att.wAgentCodeIn
	  INNER JOIN [dbo].[eAgentAccountTypeTranV2] att2 ON att.wAgentCodeIn = att2.wAgentCodeIn AND att.wUpdDt = att2.wUpdDt
	  WHERE att2.wLevelDate < '2019-12-01'
	)
	SELECT RowID,wAgentCodeIn,wAccountType, wMemberDate, wLevelDate ,wAgentLabelElite,wRowNum = ROW_NUMBER() OVER ( ORDER BY wAgentCodeIn ) 
	INTO #sUpdateAgentTemp 
	FROM cteAllUpdateAgent

	DECLARE
	@sThisTableName			VARCHAR(50) = 'eAgentAccountTypeTranV2', -- For RowID
	@sRuningIndex			INT = 1,
	@sBeginTranCount		INT = 0,
	@sRecCount				INT,
	@sBatchNo				INT,
	@sNow                   DATETIME2 = dbo.fnUTC8Now(),
	@sAgentCodeIn           VARCHAR(14),
	@sAgentLabel            NVARCHAR(200),
	@sRowID					BIGINT = 0;

	DECLARE @sAgentLabel_ResultData TABLE
		(
			wAgentCodeIn VARCHAR(14)
			,wLabel VARCHAR(30)
			,wSeq INT
			,wColorA VARCHAR(20)
			,wColorB VARCHAR(20)
			,wTitle NVARCHAR(100)
			,wTextColor VARCHAR(20)
		)

   BEGIN TRAN
    EXEC dbo.spaNextSeq @pCompNo = 10, @pTableCode = N'eAgentAccountTypeTranV2', @pSeqNo = @sBatchNo OUTPUT;

    SELECT @sRecCount = COUNT(*) FROM #sUpdateAgentTemp
	WHILE @sRuningIndex <= @sRecCount BEGIN
		EXEC spa.GetRowId 10, 'eAgentAccountTypeTranV2', @sRowID OUTPUT
		UPDATE #sUpdateAgentTemp SET RowID = @sRowID WHERE wRowNum = @sRuningIndex

		SELECT @sAgentCodeIn = wAgentCodeIn FROM #sUpdateAgentTemp WHERE wRowNum = @sRuningIndex
		INSERT INTO @sAgentLabel_ResultData
		EXEC [spq].[GetAgentTypeLabelElite] @sAgentCodeIn
		UPDATE #sUpdateAgentTemp SET wAgentLabelElite = RTRIM(@sAgentLabel) WHERE wRowNum = @sRuningIndex
		DELETE FROM @sAgentLabel_ResultData;

		SET @sRuningIndex = @sRuningIndex + 1;
    END

	INSERT INTO [dbo].[eAgentAccountTypeTranV2]
					(
					    [RowID],
					    [wBatchNo],
					    [wDate],
					    [wAgentCodeIn],
					    [wAccountTypeFm],
					    [wAccountTypeTo],
					    [wStatus],
					    [wUpdBy],
					    [wUpdDt],
					    [wValidDate],
					    [wNewStarCount],
						[wPrePopStarCount],
                        [wPopStarCount],
						[wPreStarCount],
					    [wStarCount],
					    [wKingCount],
					    [wRollingAmt],
					    [wIsManual],
						[wRemark] ,  
						[wMemberDate],
						[wLevelDate],
						[wAgentLabelElite]
					)	
    SELECT RowID, wBatchNo = @sBatchNo,wDate = @sNow, wAgentCodeIn, wAccountTypeFm = wAccountType, wAccountTypeTo = wAccountType, wStatus = 'E', 
			wUpdBy = 1000000000, wUpdDt = @sNow, wValidDate = @sNow, wNewStarCount = 0, wPrePopStarCount = 0,wPopStarCount = 0,wPreStarCount = 0, wStarCount = 0, wKingCount = 0, 
			wRollingAmt= 0, wIsManual= 'Y',wRemark = N'延期一個月至12月31日' ,wMemberDate = DATEADD(SECOND,-1,DATEADD(MONTH,1,DATEADD(SECOND,1,wMemberDate))), wLevelDate = '2019-12-31 23:59:59',
			wAgentLabelElite
	FROM #sUpdateAgentTemp

	UPDATE dbo.mAgent SET wUpdDt = @sNow WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sUpdateAgentTemp)

	SELECT wAgentCodeIn,wAccountType,wMemberDate AS wMemberDateOld,DATEADD(SECOND,-1,DATEADD(MONTH,1,DATEADD(SECOND,1,wMemberDate))) AS wMemberDateNew,
	       wLevelDate AS wLevelDateOld, CONVERT(DATETIME2,'2019-12-31 23:59:59') AS wLevelDateNew
	FROM #sUpdateAgentTemp

	SELECT * FROM [dbo].[eAgentAccountTypeTranV2] WHERE wupddt > DATEADD(SECOND,-1,@sNow)

	IF @pTestMode = 0
		COMMIT;
	ELSE 
		ROLLBACK;

    IF OBJECT_ID('tempdb..#sUpdateAgentTemp') IS NOT NULL
		DROP TABLE #sUpdateAgentTemp
END
GO
