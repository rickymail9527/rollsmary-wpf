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
	  SELECT ma.wAgentCodeIn,ma.wAccountType,att2.wMemberDate,att2.wLevelDate 
	  FROM cteAllAgent ma 
	  INNER JOIN cteAccountTypeTran att ON ma.wAgentCodeIn = att.wAgentCodeIn
	  INNER JOIN [dbo].[eAgentAccountTypeTranV2] att2 ON att.wAgentCodeIn = att2.wAgentCodeIn AND att.wUpdDt = att2.wUpdDt
	  WHERE att2.wLevelDate < '2019-12-01'
	)
	SELECT wAgentCodeIn,wAccountType, wMemberDate, wLevelDate 
	INTO #sUpdateAgentTemp 
	FROM cteAllUpdateAgent


	SELECT wAgentCodeIn,wAccountType,wMemberDate AS wMemberDateOld,DATEADD(SECOND,-1,DATEADD(MONTH,1,DATEADD(SECOND,1,wMemberDate))) AS wMemberDateNew,
	       wLevelDate AS wLevelDateOld, CONVERT(DATETIME2,'2019-12-31 23:59:59') AS wLevelDateNew
	FROM #sUpdateAgentTemp

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
	        @sProcessBaseJson NVARCHAR(MAX),
			@sProcessJson NVARCHAR(MAX),  
			@pErrCode INT = 0,
            @pErrMsg NVARCHAR(200);

   BEGIN TRAN
	SELECT @sProcessBaseJson = ( SELECT 0 AS TestMode, '' AS NonceToken ,@sNow AS LastUpdDT FOR JSON PATH);
	SELECT @sProcessJson =  (
            SELECT RowID = 0, wDate = @sNow, wAgentCodeIn, wAccountTypeFm = wAccountType, wAccountTypeTo = wAccountType, wStatus = 'E', 
			wUpdBy = 1000000000, wUpdDt = @sNow, wNewStarCount = 0, wPrePopStarCount = 0,wPopStarCount = 0,wPreStarCount = 0, wStarCount = 0, wKingCount = 0, 
			wRollingAmt= 0, wIsManual= 'Y',wMemberDate = DATEADD(SECOND,-1,DATEADD(MONTH,1,DATEADD(SECOND,1,wMemberDate))), wLevelDate = '2019-12-31 23:59:59',wRemark = N'延期一個月至12月31日' 
			FROM #sUpdateAgentTemp FOR JSON PATH);
	EXEC [spa].[SetAgentAccountTypeTranV4] @sProcessBaseJson, @sProcessJson,'I',10,'N',@pErrCode OUTPUT,@pErrMsg OUTPUT

	IF ISNULL(@pErrCode,0) != 0 BEGIN
		RAISERROR(@pErrMsg,16,1);
	END
	--select * FROM [dbo].[eAgentAccountTypeTranV2] where wupddt > @sNow
	UPDATE dbo.mAgent SET wUpdDt = @sNow WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sUpdateAgentTemp)

	IF @pTestMode = 0
		COMMIT;
	ELSE 
		ROLLBACK;

    IF OBJECT_ID('tempdb..#sUpdateAgentTemp') IS NOT NULL
		DROP TABLE #sUpdateAgentTemp
END
GO
