SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSLineBPlay] (
	/*
	
		exec spqGetSMSLineIOUOutstanding '10','IOU','', '1000010209','HKD','BTA00354','dfsd'	-- AA1
		exec spq.GetSMSLineIOUOutstanding '10','IOU','', '1000010209','HKD','BTA00354','dfsd'	-- AA1
	*/
	@pAgentCodeIn varchar(14),
	@pBPlayRefNo varchar(15) = ''
	)
AS
--DECLARE @pAgentCodeIn VARCHAR(14) = '3400023558',
--        @pBPlayRefNo VARCHAR(15) = 'BTA254081';

BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	CREATE TABLE #sAgentLevel(
		wLvlAgentCodeIn varchar(14),
		wIsShareGrp char(1),
		wType varchar(10),
		wAgentLevel INT,
		wLineGrp NVARCHAR(10),
		wIsSameLineGrp VARCHAR(1)
	)

	CREATE Table #sBPlayShareTelList (
		rowID bigint,
		wBPlayTranRID bigint,
		wAgentCName nvarchar(50),
		wType varchar(5),  -- A-Agent, U-Upper Agent, S is Share (佔成)
		wAgentCodeIn varchar(14),
		wShareCName nvarchar(50),
		wTelSMS nvarchar(1000),
		wIsSMSShowAllRatio varchar(1),
		wIsSMSShowAgent varchar(1),
		wIsManagement varchar(1),
		wAgentPortionStr nvarchar(100),
		wBPlayAgent nvarchar(100),
		wCustomerCName nvarchar(30)
	);

	CREATE TABLE #sBPlayResultList(
		wAgentCodeIn varchar(14),
		wAgentLevel int,
		wBPlayRefNo NVARCHAR(20),
		wBPlayAgentPortionStr NVARCHAR(300),
		wBPlayCompAgentPortionStr  NVARCHAR(300),
		wBPlayIsSecretPlay CHAR(1),
		wRatio numeric(18,4),
		wIsSameLineGrp VARCHAR(1)
	)
	DECLARE @sBPlayResultList TABLE(
		AgentCodeIn varchar(14),
		AgentLevel int,
		BPlayRefNo NVARCHAR(20),
		BPlayAgentPortionStr NVARCHAR(300),
		BPlayCompAgentPortionStr  NVARCHAR(300),
		BPlayIsSecretPlay CHAR(1),
		Ratio numeric(18,4),
		IsSameLineGrp VARCHAR(1)
	)
	--SELECT * FROM @sBPlayResultList RETURN

	DECLARE @sBPlayRowID			AS BIGINT,
			@sBPlayDtlRowID			AS BIGINT,
			@sBPlayIsSecretPlay			AS CHAR(1) ='N'

	;WITH cteData AS (
		SELECT mal.wLvlAgentCodeIn, mal.wIsShareGrp,mal.wType,mal.wAgentLevel FROM RollsMary.dbo.mAgentLevel mal
		WHERE mal.wAgentCodeIn = @pAgentCodeIn
		AND mal.wType = 'AGENT' And mal.wExpireYearMth = ''
	)
	INSERT INTO #sAgentLevel
	(
	    wLvlAgentCodeIn,
	    wIsShareGrp,
	    wType,
	    wAgentLevel,
	    wLineGrp,
		wIsSameLineGrp
	)
	SELECT mal.wLvlAgentCodeIn, mal.wIsShareGrp,mal.wType,mal.wAgentLevel, ma.wLineGrp, 'Y' FROM cteData mal
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	--WHERE mal.wAgentCodeIn = @pAgentCodeIn
	--AND mal.wType = 'AGENT' And mal.wExpireYearMth = ''
	ORDER BY mal.wAgentLevel DESC;

	/************************************************Insert Other Line Agent************************************************/
	WITH cteData AS (
		SELECT mal.wLvlAgentCodeIn,
			   mal.wIsShareGrp,
			   mal.wType,
			   mal.wAgentLevel
		FROM RollsMary.dbo.mAgentLevel           AS mal
		INNER JOIN RollsMary.dbo.eBPlayTranAgent AS ebpta
			ON ebpta.wAgentCodeIn = mal.wAgentCodeIn
			   AND mal.wAgentCodeIn = mal.wLvlAgentCodeIn
		INNER JOIN RollsMary.dbo.eBPlayTran      AS ebpt
			ON ebpt.RowID = ebpta.wBPlayTranRID
			   AND ebpt.wRefNo = @pBPlayRefNo
		LEFT JOIN #sAgentLevel         AS al
			ON al.wLvlAgentCodeIn = ebpta.wAgentCodeIn
		WHERE mal.wAgentCodeIn <> @pAgentCodeIn
			  AND mal.wType = 'AGENT'
			  AND mal.wExpireYearMth = ''
			  AND al.wLvlAgentCodeIn IS NULL
	)
	INSERT INTO #sAgentLevel
	(
	    wLvlAgentCodeIn,
	    wIsShareGrp,
	    wType,
	    wAgentLevel,
	    wLineGrp,
		wIsSameLineGrp
	)
	SELECT mal.wLvlAgentCodeIn, mal.wIsShareGrp,mal.wType,mal.wAgentLevel, ma.wLineGrp, 'N' FROM cteData mal
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn
	ORDER BY mal.wAgentLevel DESC;
	/************************************************Insert Other Line Agent************************************************/

	IF (@pBPlayRefNo != '') BEGIN
		WITH cteAllBPlayTran AS
	     (
		  SELECT RowID, wIsSecretPlay, wRefNo FROM RollsMary.dbo.eBPlayTran AS ebpt
		  UNION ALL
		  SELECT RowID, wIsSecretPlay, wRefNo FROM RollsMary.arch.vwBPlayTran AS vbpt
	     )
		SELECT @sBPlayRowID = RowID,@sBPlayIsSecretPlay = ISNULL(wIsSecretPlay,'N') FROM cteAllBPlayTran ebt WHERE ebt.wRefNo = @pBPlayRefNo;
		
		WITH cteAllBPlayTranDtl AS
	     (
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM RollsMary.dbo.eBPlayTranDtl AS ebptd
		  UNION ALL
		  SELECT RowID, wBPlayTranRID, wStatusPlace, wSeqNo FROM RollsMary.arch.vwBPlayTranDtl AS vbptd
	     )
		SELECT TOP 1 @sBPlayDtlRowID = ISNULL(RowID,-1) 
		FROM cteAllBPlayTranDtl ebtd 
		WHERE ebtd.wBPlayTranRID = @sBPlayRowID 
		AND (ebtd.wStatusPlace != '1' AND ebtd.wStatusPlace != '9') ORDER BY ebtd.wSeqNo DESC
		
		--SELECT @sBPlayDtlRowID
		
		IF (@sBPlayDtlRowID != -1) BEGIN 
			INSERT INTO #sBPlayShareTelList
			EXEC Rollsmary.spq.GetSMSBPlayShareTelLst @sBPlayDtlRowID;
		END 
	END 

	;WITH cteAllBPlayTran AS
     (
	   SELECT RowID, wRefNo FROM RollsMary.dbo.eBPlayTran AS ebpt
	   UNION ALL
	   SELECT RowID, wRefNo FROM RollsMary.arch.vwBPlayTran AS vbpt
     ),
	cteAllBPlayTranAgent AS
	(
	   SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM RollsMary.dbo.eBPlayTranAgent AS ebpta
	   UNION ALL
	   SELECT wRatio, wBPlayTranRID, wAgentCodeIn FROM RollsMary.arch.vwBPlayTranAgent AS vbpta
	)
	INSERT INTO #sBPlayResultList
	SELECT wAgentCodeIn = sal.wLvlAgentCodeIn,
		   wAgentLevel = sal.wAgentLevel,
		   wBPlayRefNo = CAST(@pBPlayRefNo AS NVARCHAR(20)),
		   wBPlayAgentPortionStr = CAST('' AS NVARCHAR(300)),
		   wBPlayCompAgentPortionStr = CAST('' AS NVARCHAR(300)),
		   wBPlayIsSecretPlay = CASE WHEN sal.wLvlAgentCodeIn = @pAgentCodeIn THEN @sBPlayIsSecretPlay ELSE 'N' END,
		   ISNULL(ebta.wRatio, 0) AS wRatio,
		   sal.wIsSameLineGrp
	FROM #sAgentLevel sal
	INNER JOIN cteAllBPlayTran ebt ON ebt.wRefNo = @pBPlayRefNo
	LEFT JOIN cteAllBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = sal.wLvlAgentCodeIn
	LEFT JOIN #sAgentLevel AS thisline ON thisline.wLvlAgentCodeIn = @pAgentCodeIn;
	--SELECT '1', * FROM #sBPlayShareTelList
	--SELECT '2', * FROM #sBPlayResultList
	--SELECT '3', * FROM #sAgentLevel

	DECLARE @wLvlAgentCodeIn varchar(14),@wAgentLevel INT, @wIsSameLineGrp CHAR(1)
	DECLARE cuAgentLevel CURSOR FORWARD_ONLY FOR		
	SELECT wLvlAgentCodeIn, wAgentLevel,wIsSameLineGrp FROM #sAgentLevel
	ORDER BY wAgentLevel DESC

	OPEN cuAgentLevel
	FETCH NEXT FROM cuAgentLevel INTO @wLvlAgentCodeIn,@wAgentLevel,@wIsSameLineGrp
	WHILE (@@FETCH_STATUS = 0) BEGIN
		--SELECT 'loop',@wLvlAgentCodeIn,@wAgentLevel,@wIsSameLineGrp
		DECLARE @sBPlayCount AS INT = 0
		DECLARE @sBPlayAgentPortionStr AS NVARCHAR(300) = ''
		SELECT @sBPlayCount = COUNT(*) FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wLvlAgentCodeIn
		
		SELECT @sBPlayAgentPortionStr = wAgentPortionStr FROM #sBPlayShareTelList WHERE wAgentCodeIn = @wLvlAgentCodeIn
		--((@wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay != 'Y') OR (@wAgentCodeIn != @pAgentCodeIn)) AND
		IF  @sBPlayCount > 0 AND  @sBPlayAgentPortionStr != '' BEGIN
			UPDATE a SET wBPlayAgentPortionStr = CASE WHEN wAgentCodeIn = @pAgentCodeIn AND @sBPlayIsSecretPlay = 'Y' THEN '' ELSE @sBPlayAgentPortionStr + wBPlayAgentPortionStr/*CASE WHEN a.wRatio = 0 AND a.wAgentLevel <> 3 THEN '' ELSE @sBPlayAgentPortionStr + wBPlayAgentPortionStr END*/ END
			FROM #sBPlayResultList a 
			WHERE a.wAgentCodeIn = @wLvlAgentCodeIn OR (a.wAgentLevel < @wAgentLevel AND a.wIsSameLineGrp = @wIsSameLineGrp)

			--SELECT * FROM #sBPlayResultList a 
			--WHERE a.wAgentCodeIn = @wLvlAgentCodeIn OR (a.wAgentLevel < @wAgentLevel AND a.wIsSameLineGrp = @wIsSameLineGrp)
		END

		FETCH NEXT FROM cuAgentLevel INTO @wLvlAgentCodeIn,@wAgentLevel,@wIsSameLineGrp
	END
	CLOSE cuAgentLevel
	DEALLOCATE cuAgentLevel
	--SELECT '4', * FROM #sBPlayResultList
	--Request AgentLevel 1 收全部佔成
	DECLARE @sCompAgentPortionStr  AS NVARCHAR(300) =''
	SELECT @sCompAgentPortionStr = ISNULL(wAgentPortionStr,'') FROM #sBPlayShareTelList WHERE rowID = -1
	UPDATE a SET wBPlayCompAgentPortionStr = @sCompAgentPortionStr --,wBPlayAgentPortionStr = CASE WHEN wAgentLevel = 1 THEN @sCompAgentPortionStr ELSE wBPlayAgentPortionStr END
			FROM #sBPlayResultList a 

	INSERT INTO @sBPlayResultList
	(
	    AgentCodeIn,
	    AgentLevel,
	    BPlayRefNo,
	    BPlayAgentPortionStr,
	    BPlayCompAgentPortionStr,
	    BPlayIsSecretPlay,
	    Ratio,
	    IsSameLineGrp
	)
	SELECT sbrl.wAgentCodeIn,
           sbrl.wAgentLevel,
           sbrl.wBPlayRefNo,
           sbrl.wBPlayAgentPortionStr,
           sbrl.wBPlayCompAgentPortionStr,
           sbrl.wBPlayIsSecretPlay,
           sbrl.wRatio,
		   sbrl.wIsSameLineGrp 
	FROM #sBPlayResultList sbrl
	ORDER BY sbrl.wAgentLevel;

	SELECT * FROM @sBPlayResultList AS sbprl;

	IF OBJECT_ID('tempdb..#sAgentLevel') IS NOT NULL
	DROP TABLE #sAgentLevel

	IF OBJECT_ID('tempdb..#sBPlayShareTelList') IS NOT NULL
	DROP TABLE #sBPlayShareTelList

	IF OBJECT_ID('tempdb..#sBPlayResultList') IS NOT NULL
	DROP TABLE #sBPlayResultList
END


GO
