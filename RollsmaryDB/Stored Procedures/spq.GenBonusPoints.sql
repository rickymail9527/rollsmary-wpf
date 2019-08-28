SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GenBonusPoints]
	@pYearMth VARCHAR(6)
	,@pCompNo BIGINT
	,@pCageCodeIn VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	--SELECT 'Successful' as wResult; 
	--return
--Check Appoved
IF ((SELECT COUNT(*) FROM eBonusPointsLog WHERE wYearMth = @pYearMth AND wBatchNo > 0 AND wIsVoid = 'N' AND wApproveBy is not null) = 0)
BEGIN
	SELECT ag.wAgentCodeIn AS wOrgAgentCodeIn
		,al.wAgentCodeIn
		,ag.wAgentCode
		,al.wAgentLevel
		,ag.wLineGrp
	INTO #tAgent
	FROM magent AS ag
	INNER JOIN mAgentLevel AS al
		ON ag.wAgentCodeIn = al.wLvlAgentCodeIn
	WHERE  ag.wLineGrp NOT IN (
			SELECT wLinegrp
			FROM mCompanyLineGrp
			WHERE wExpireYearMth = ''
			GROUP BY wLinegrp
			) -- not ExcludeLineGrp
		AND al.wEffectYearMth <= @pYearMth
		AND CASE WHEN al.wExpireYearMth = '' THEN @pYearMth ELSE al.wExpireYearMth END >= @pYearMth
		--AND ag.wAgentCodeIn IN ('1000048718', '1000048722', '1000048719', '1000048723')
		;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);							

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wRolling, wPeriodCodeIn, wShowType from arch.vwRollTran WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wRolling, wPeriodCodeIn, wShowType from dbo.eRollTran
	),
	cteRolling
	AS (
		SELECT wAgentCodeIn
			,(sp.wYear + sp.wMonth) AS wYearMth
			,SUM(wRolling) AS wRolling
		FROM cteAllRollTran AS rt
		INNER JOIN mSettlePeriod AS sp
			ON rt.wPeriodCodeIn = sp.wPeriodCodeIn
		INNER JOIN mCompany AS mc
			ON rt.wCompNo = mc.wCompNo
		INNER JOIN mCage cg
			ON cg.wCageCodeIn = sp.wCageCodeIn
		WHERE mc.wLocationGrp = 'mac01' --mac 01 only
			AND (sp.wYear + sp.wMonth) = @pYearMth -- check month
			AND ISNULL(rt.wShowType,'') in ('','BX','E')
		GROUP BY wAgentCodeIn
			,(sp.wYear + sp.wMonth)
		)
		,cteTTLRoll
	AS (
		--select all sub level agent with rolling
		SELECT ag.wOrgAgentCodeIn
			,ag.wAgentCode
			,ag.wAgentCodeIn
			,ag.wLineGrp
			,ag.wAgentLevel
			,wYearMth
			,sum(CASE WHEN ag.wOrgAgentCodeIn = rt.wAgentCodeIn THEN rt.wRolling ELSE 0 END) AS wRolling
			,sum(CASE WHEN ag.wOrgAgentCodeIn <> rt.wAgentCodeIn THEN rt.wRolling ELSE 0 END) AS wSubRolling
			,sum(rt.wRolling) AS wLineRolling
		FROM #tAgent AS ag
		LEFT JOIN cteRolling AS rt
			ON ag.wAgentCodeIn = rt.wAgentCodeIn
		GROUP BY ag.wOrgAgentCodeIn
			,ag.wAgentCode
			,ag.wAgentCodeIn
			,ag.wLineGrp
			,ag.wAgentLevel
			,wYearMth
		)
	SELECT wOrgAgentCodeIn AS wAgentCodeIn
		,wAgentCode
		,wYearMth
		,wLineGrp
		,wAgentLevel
		,SUM(wRolling) AS wRolling
		,SUM(wSubRolling) AS wSubRolling
		,SUM(wLineRolling) AS wLineRolling
		,CASE 
			--WHEN Sum(wLineRolling) >= 5000000000 THEN 500000 
			--WHEN Sum(wLineRolling) >= 1500000 THEN 200000 
			--WHEN Sum(wLineRolling) >= 1000000 THEN 150000 
			--WHEN Sum(wLineRolling) >= 800000 THEN 100000 
			--WHEN Sum(wLineRolling) >= 400000 THEN 50000 ELSE 0 END AS wPoints
			WHEN Sum(wLineRolling) >= 5000000000 THEN 500000 
			WHEN Sum(wLineRolling) >= 2000000000 THEN 200000 
			WHEN Sum(wLineRolling) >= 1500000000 THEN 150000 
			WHEN Sum(wLineRolling) >= 1000000000 THEN 100000 
			WHEN Sum(wLineRolling) >= 500000000 THEN 50000 ELSE 0 END AS wPoints
		--Conditions
	INTO #tPoints
	FROM cteTTLRoll
	GROUP BY wAgentCode
		,wOrgAgentCodeIn
		,wYearMth
		,wLineGrp
		,wAgentLevel

	CREATE TABLE #tResult (
		wAgentCodeIn VARCHAR(14)
		,wAgentCode NVARCHAR(20)
		,wYearMth VARCHAR(6)
		,wLineGrp NVARCHAR(10)
		,wAgentLevel INT
		,wRolling NUMERIC(18, 4) DEFAULT 0
		,wSubRolling NUMERIC(18, 4) DEFAULT 0
		,wLineRolling NUMERIC(22, 4) DEFAULT 0
		,wPoints NUMERIC(18, 0) DEFAULT 0
		,wReceive NUMERIC(18, 0) DEFAULT 0
		,wSubReceive NUMERIC(18, 0) DEFAULT 0
		);

	DECLARE @LoopLevel INT = 10

	--Loop 10 level to cal sub receive
	WHILE (@LoopLevel >= 1)
	BEGIN
		INSERT INTO #tResult
		SELECT ag.wOrgAgentCodeIn AS wAgentCodeIn
			,ag.wAgentCode
			,tp.wYearMth
			,ag.wLineGrp
			,ag.wAgentLevel
			,SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wRolling ELSE 0 END) AS wRolling
			,SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wSubRolling ELSE 0 END) AS wSubRolling
			,SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wLineRolling ELSE 0 END) AS wLineRolling
			,SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wPoints ELSE 0 END) AS wPoints
			,CASE WHEN (SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wPoints ELSE 0 END) - SUM(isnull(tr.wReceive, 0)) > 0) THEN SUM(CASE WHEN ag.wOrgAgentCodeIn = tp.wAgentCodeIn THEN tp.wPoints ELSE 0 END) - SUM(isnull(tr.wReceive, 0)) ELSE 0 END AS wReceive
			,SUM(isnull(tr.wReceive, 0)) AS wSubReceive
		FROM #tAgent AS ag
		INNER JOIN (
			SELECT *
			FROM #tPoints
			WHERE wLineRolling >= 500000000
			) AS tp -- Rolling > 0.5 billion
			ON ag.wAgentCodeIn = tp.wAgentCodeIn
		LEFT JOIN #tResult AS tr
			ON ag.wAgentCodeIn = tr.wAgentCodeIn
		WHERE ag.wAgentLevel = @LoopLevel
		GROUP BY ag.wOrgAgentCodeIn
			,ag.wAgentCode
			,ag.wAgentLevel
			,tp.wYearMth
			,ag.wLineGrp

		SET @LoopLevel = @LoopLevel - 1
	END


-----------------------------------------------------------------
--Check Void Record
IF	((SELECT COUNT(*) FROM eBonusPointsLog WHERE wYearMth = @pYearMth AND wBatchNo > 0 AND wIsVoid = 'N') > 0)
BEGIN
	UPDATE eBonusPointsLog set wIsVoid = 'Y' , wUpdDt = DATEADD(HOUR,8,GETUTCDATE()) where wBatchNo = 
	(SELECT TOP 1 wBatchNo FROM eBonusPointsLog WHERE wYearMth = @pYearMth AND wBatchNo > 0 AND wIsVoid = 'N' GROUP BY wBatchNo )
END

	--INSERT TO eBonusPointsLog
	Declare @sBatchNo AS VARCHAR(20) = (SELECT MAX(wBatchNo) + 1 FROM eBonusPointsLog)

	INSERT INTO eBonusPointsLog(wBatchNo, wYearMth, wCurDateTime, wCompNo, wLineGrp, wAgentCodeIn, wLineRolling, wPoints, wReceive, wSubReceive, wExpired, wUpdBy, wUpdDt, wApproveBy, wApproveDt, wStatus, wSMSStatus, wIsVoid, wRemark, wRealReceive, wRolling)
	SELECT isnull(@sBatchNo, 1) AS wBatchNo
		,wYearMth
		,DATEADD(HOUR, 8, GETUTCDATE()) AS wCurDateTime
		,@pCompNo AS wCompNo
		,wLineGrp
		,wAgentCodeIn
		,wLineRolling
		,wPoints
		,wReceive
		,wSubReceive
		,2 AS wExpired
		,NULL AS wUpdBy
		,NULL AS wUpdDt
		,NULL AS wApproveBy
		,NULL AS wApproveDt
		,'N' AS wStatus
		,'N' AS wSMSStatus
		,'N' AS wIsVoid
		,NULL AS wRemark
		,wReceive
		,wRolling
	FROM #tResult

	ORDER BY wAgentLevel
		,wLineGrp

	--SELECT * FROM eBonusPointsLog WHERE wBatchNo = @sBatchNo
	SELECT 'Successful' as wResult;

	DROP TABLE #tAgent
	,#tPoints
	,#tResult

END
ELSE
BEGIN
	SELECT 'Record Appoved' as wResult;
END

	IF OBJECT_ID('tempdb..#tResult') IS NOT NULL 
		DROP TABLE #tResult

END





GO
