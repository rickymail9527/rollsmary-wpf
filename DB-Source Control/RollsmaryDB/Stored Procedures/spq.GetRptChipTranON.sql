SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	新舊存款報表
*/

CREATE PROCEDURE [spq].[GetRptChipTranON]
(
	@pAgentCodeIn VARCHAR(14),
	@pDepositor NVARCHAR(30),
	@pCompNo INT ,
	@pCageCodeIn VARCHAR(14) ,
	@pFDateTime DATETIME2 ,
	@pTDateTime DATETIME2 ,
	@pType VARCHAR(20)
)
AS

--DECLARE
--	@pAgentCodeIn VARCHAR(14) = '',
--	@pDepositor NVARCHAR(30) = '',
--	@pCompNo INT = 0,
--	@pCageCodeIn VARCHAR(14) = '',
--	@pFDateTime DATETIME2 = '2021-01-30 04:55:27.3930000',
--	@pTDateTime DATETIME2 = '2021-04-30 04:55:27.3930000',
--	@pType VARCHAR(20) = 'ALL'


BEGIN

SET NOCOUNT ON

	--DECLARE @rtn TABLE ( [wGuid] varchar(30), [wCurDateTime] datetime2(7), [wCompNo] int, [wAgentCodeIn] varchar(14), [wDepositor] nvarchar(50), [wTranType] varchar(2), [wStoreType] varchar(3), [wAmt] decimal(38,4), [wTotSetAmt_Cash] decimal(18,4), [wGrpTotAmt_Cash] decimal(18,4), [wIsSysTran] varchar(1), [wRemark] nvarchar(1500), [wSysRemark] nvarchar(1500), [wDate] date, [wUpdBy] bigint, [wCurrCode] varchar(3), [wIsTransfer] varchar(1), [wIsAPlay] varchar(1), [wIsBPlay] varchar(1), [wIsCRM] varchar(1), [wIsProgram] varchar(1), [wIsMarker] varchar(1), [wLabel] nvarchar(5), [wUpdByCName] nvarchar(30), [wDeptCName] nvarchar(50), [wAgentCName] nvarchar(50), [wAgentCode_Display] nvarchar(30), [wCompCName] nvarchar(30) )
	--SELECT * FROM @rtn
	--return

    --ALL, TRANSFER, ATA, BTA, PROGRAM, MARKER, CRM
	DECLARE 
	@sAgentCodeIn VARCHAR(14) = ISNULL(@pAgentCodeIn,''),
	@sDepositor NVARCHAR(30) = ISNULL(@pDepositor,''),
	@sCompNo INT = ISNULL(@pCompNo,0),
	@sCageCodeIn VARCHAR(14) = ISNULL(@pCageCodeIn,''),
	@sFDateTime DATETIME2 = @pFDateTime,
	@sTDateTime DATETIME2 = @pTDateTime,
	@sType VARCHAR(20) = ISNULL(@pType,'ALL') 

	DECLARE @sLabel VARCHAR(20) = ''

	--SELECT @sLabel = mai.wType FROM dbo.mAgentIdentity mai 
	--WHERE mai.wAgentCodeIn = @sAgentCodeIn
	--AND mai.wType = 'CF_NON_STANDARD'
	--AND mai.wValue = 'Y'

	--SELECT @sLabel = mai.wType FROM dbo.mAgentIdentity mai 
	--WHERE mai.wAgentCodeIn = @sAgentCodeIn
	--AND mai.wType = 'CF_INACTIVE'
	--AND mai.wValue = 'Y'

	--CREATE TABLE #sAgentLst ( wAgentCodeIn varchar(14), wCF_NON_STANDARD CHAR(1), wCF_INACTIVE CHAR(1) )
	
	SELECT ma.wAgentCodeIn, ISNULL(mai.wValue, 'N') AS 'wCF_NON_STANDARD', ISNULL(mai2.wValue, 'N') AS 'wCF_INACTIVE'
	INTO #sAgentLst
	FROM dbo.mAgent ma 
	LEFT JOIN dbo.mAgentIdentity mai 
	ON ma.wAgentCodeIn = mai.wAgentCodeIn
	AND mai.wType = 'CF_NON_STANDARD'
	LEFT JOIN dbo.mAgentIdentity mai2
	ON ma.wAgentCodeIn = mai2.wAgentCodeIn
	AND mai2.wType = 'CF_INACTIVE'	 
	WHERE (@sAgentCodeIn = '' OR ma.wAgentCodeIn = @sAgentCodeIn)
	AND ma.wType IN ('AGENT','STORE')
	AND ma.wStatus IN ('A','I')

	CREATE CLUSTERED  INDEX idx_AgentLst ON #sAgentLst (wAgentCodeIn); 

	;WITH cteChipTran AS (
		SELECT ect.wGuid,
			   ect.wCurDateTime,
			   ect.wCompNo,
			   ect.wAgentCodeIn,
			   ISNULL(ect.wDepositor,'') AS wDepositor,
			   ect.wTranType,
			   IIF(ect.wStoreType IN ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN'), 'OLD','NEW') AS wStoreType,
			   ect.wCashChip,
			   ect.wTotSetAmt_Cash,
			   ect.wGrpTotAmt_Cash,
			   IIF(RIGHT(ect.wGuid, 3) IN ( 'STC', 'BTC', 'RTC', 'CTC' ), 'N', 'Y') AS wIsSysTran,
			   ISNULL(wRemark, '') AS wRemark,
			   ISNULL(ect.wSysRemark, '') AS wSysRemark,
			   wDate,
			   ect.wUpdBy,
			   ect.wCurrCode
		FROM dbo.eChipTran ect WITH (INDEX (PI_eChipTran04))
		INNER JOIN #sAgentLst al
		ON ect.wAgentCodeIn = al.wAgentCodeIn
		WHERE ect.wCurDateTime BETWEEN @sFDateTime AND @sTDateTime
		AND ect.wIsInternal = 'N'
		AND ect.wType = 'B'
		AND (@sDepositor = '' OR ect.wDepositor = @sDepositor)
		AND (@sCompNo = 0 OR ect.wCompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR ect.wCageCodeIn = @sCageCodeIn)
	), cteChipGrp AS (
		SELECT cc.wGuid,
			   MAX(cc.wCurDateTime) AS wCurDateTime,
			   cc.wCompNo,
			   cc.wAgentCodeIn,
			   cc.wDepositor,
			   cc.wTranType,
			   cc.wStoreType,
			   SUM(cc.wCashChip) AS wAmt,
			   MAX(cc.wTotSetAmt_Cash) AS wTotSetAmt_Cash_CS,
			   MIN(cc.wTotSetAmt_Cash) AS wTotSetAmt_Cash_CR,
			   MAX(cc.wGrpTotAmt_Cash) AS wGrpTotAmt_Cash_CS,
			   MIN(cc.wGrpTotAmt_Cash) AS wGrpTotAmt_Cash_CR,
			   cc.wIsSysTran,
			   cc.wRemark,
			   cc.wSysRemark,
			   cc.wDate,
			   cc.wUpdBy,
			   cc.wCurrCode,
			   RIGHT(cc.wGuid, 3) AS wProcessType 
		FROM cteChipTran cc
		GROUP BY
			   cc.wGuid,
			   cc.wCompNo,
			   cc.wAgentCodeIn,
			   cc.wDepositor,
			   cc.wTranType,
			   cc.wStoreType,
			   cc.wIsSysTran,
			   cc.wRemark,
			   cc.wSysRemark,
			   cc.wDate,
			   cc.wUpdBy, 
			   cc.wCurrCode 
	),	cteRollingCentre AS (
		SELECT DISTINCT ercd.wGuid, 
		CASE WHEN erc.wPlayType IN ('B','BE') OR LEFT(erc.wRefNo,3) = 'BTA' THEN 'B' 	
		ELSE 'A' END AS wGamePlay
		FROM RollsMary.dbo.eRollingCentreDtl ercd 
		INNER JOIN RollsMary.dbo.eRollingCentre erc
		ON erc.wBatchGuid = ercd.wBatchGuid
		INNER JOIN #sAgentLst al
		ON erc.wAgentCodeIn = al.wAgentCodeIn
		WHERE ercd.wCurDateTime BETWEEN @sFDateTime AND @sTDateTime
		AND ercd.wType = 'ECHIP_B'
	), cteBPlay AS (
		SELECT DISTINCT ect.wGuid FROM RollsMary.dbo.eChipTran ect 
		INNER JOIN RollsMary.dbo.eChipTranMapping ectm
		ON ect.RowID = ectm.wChipTranRid
		INNER JOIN #sAgentLst al
		ON ect.wAgentCodeIn = al.wAgentCodeIn
		WHERE ect.wCurDateTime BETWEEN @sFDateTime AND @sTDateTime
	), cteGamePlay AS (
		SELECT DISTINCT wGuid, wGamePlay
		FROM (
			SELECT wGuid, wGamePLay FROM cteRollingCentre
			UNION ALL 
			SELECT wGuid, 'B' AS wGamePLay FROM cteBPlay
			) a
	), cteProgramBatch AS (
		SELECT DISTINCT ercd.wBatchGuid
		FROM SUNERP.dbo.ProgramCentre pc
		INNER JOIN sunerp.dbo.ProgramCentreDtl pcd
		ON pc.RowID = pcd.ProgramCentreRID
		INNER JOIN RollsMary.dbo.eRollingCentreDtl ercd
		ON pcd.UUID = ercd.wGuid
		INNER JOIN #sAgentLst al
		ON pc.AgentCodeIn = al.wAgentCodeIn
		WHERE pcd.RecType = 'ROLLING'
	), cteProgramGuid AS (
		SELECT DISTINCT ercd.wGuid
		FROM dbo.eRollingCentreDtl ercd 
		INNER JOIN cteProgramBatch pb
		ON ercd.wBatchGuid = pb.wBatchGuid
	), cteResult AS (
		SELECT cg.wGuid,
			   cg.wCurDateTime,
			   cg.wCompNo,
			   cg.wAgentCodeIn,
			   cg.wDepositor,
			   cg.wTranType,
			   cg.wStoreType,
			   cg.wAmt,
			   CASE WHEN cg.wTranType = 'CS' THEN cg.wTotSetAmt_Cash_CS ELSE cg.wTotSetAmt_Cash_CR END AS wTotSetAmt_Cash,
			   CASE WHEN cg.wTranType = 'CS' THEN cg.wGrpTotAmt_Cash_CS ELSE cg.wGrpTotAmt_Cash_CR END AS wGrpTotAmt_Cash,
			   cg.wIsSysTran,
			   cg.wRemark,
			   cg.wSysRemark,
			   cg.wDate,
			   cg.wUpdBy,
			   cg.wCurrCode,
			   CASE WHEN wProcessType IN ('SUN') OR cg.wSysRemark LIKE N'%轉帳%' THEN 'Y' ELSE 'N' END wIsTransfer,
			   CASE WHEN wProcessType IN ('RTC','RCO','RCC','RCW','RCI','RCR','RCP') OR gp.wGamePLay = 'A' THEN 'Y' ELSE 'N' END AS wIsAPlay,
			   CASE WHEN wProcessType IN ('BTC','BPE') OR gp.wGamePLay = 'B' THEN 'Y' ELSE 'N' END AS wIsBPlay,
			   CASE WHEN wProcessType IN ('CTC','CTR') THEN 'Y' ELSE 'N' END AS wIsCRM,
			   CASE WHEN wProcessType IN ('PCE','PER') OR pg.wGuid IS NOT NULL THEN 'Y' ELSE 'N' END AS wIsProgram
		FROM cteChipGrp cg
		LEFT JOIN cteGamePlay gp
		ON gp.wGuid = cg.wGuid
		LEFT JOIN cteProgramGuid pg
		ON cg.wGuid = pg.wGuid
	), cteiou AS (
		SELECT DISTINCT eit.wGuid FROM cteResult cr
		INNER JOIN dbo.eIOUTran eit	
		ON cr.wGuid = eit.wGuid
	), ctespiou AS (
		SELECT DISTINCT eit.wGuid FROM cteResult cr
		INNER JOIN dbo.eSpecialIOUTran eit	
		ON cr.wGuid = eit.wGuid
	), cteCapital AS (
		SELECT DISTINCT eit.wGuid FROM cteResult cr
		INNER JOIN dbo.eCapitalTran eit	
		ON cr.wGuid = eit.wGuid
		AND eit.wType = 'F'
	), cteMarker AS (
		SELECT DISTINCT wGuid FROM 
		(
			SELECT wGuid FROM cteiou
			UNION ALL
			SELECT wGuid FROM ctespiou
			UNION ALL
			SELECT wGuid FROM cteCapital
		) a
	), cteFinalResult AS (
		SELECT cr.wGuid,
		cr.wCurDateTime,
		cr.wCompNo,
		cr.wAgentCodeIn,
		cr.wDepositor,
		cr.wTranType,
		cr.wStoreType,
		cr.wAmt,
		cr.wTotSetAmt_Cash,
		cr.wGrpTotAmt_Cash,
		cr.wIsSysTran,
		cr.wRemark,
		cr.wSysRemark,
		cr.wDate,
		cr.wUpdBy,
		cr.wCurrCode,
		cr.wIsTransfer,
		cr.wIsAPlay,
		cr.wIsBPlay,
		cr.wIsCRM,
		cr.wIsProgram,
		ma.wCName AS wAgentCName, 
		ma.wAgentCode_Display, 
		mc.wCName AS wCompCName,
		CASE WHEN cm.wGuid IS NOT NULL THEN 'Y' ELSE 'N' END AS wIsMarker,
		CASE WHEN ma.wType != 'AGENT' THEN N'公司戶口'
		WHEN al.wCF_INACTIVE = 'Y' THEN N'合資不活躍'
		WHEN al.wCF_NON_STANDARD = 'Y' THEN N'合資不達標'
		ELSE N'達標' END AS wLabel,
		mu.wCName AS wUpdByCName,
		md.wCName AS wDeptCName
		FROM cteResult cr
		INNER JOIN dbo.mAgent ma
		ON cr.wAgentCodeIn = ma.wAgentCodeIn
		INNER JOIN #sAgentLst al
		ON ma.wAgentCodeIn = al.wAgentCodeIn
		INNER JOIN dbo.mCompany AS mc
		ON mc.wCompNo = cr.wCompNo
		LEFT JOIN dbo.mUsr mu
		ON cr.wUpdBy = mu.RowID
		LEFT JOIN dbo.mDepartment md
		ON mu.wDept = md.wCode
		AND mu.wLineGrp = md.wUserLineGrp
		LEFT JOIN cteMarker cm
		ON cr.wGuid = cm.wGuid
	)




	SELECT cr.wGuid,
		   cr.wCurDateTime,
		   cr.wCompNo,
		   cr.wAgentCodeIn,
		   cr.wDepositor,
		   cr.wTranType,
		   cr.wStoreType,
		   cr.wAmt,
		   cr.wTotSetAmt_Cash,
		   cr.wGrpTotAmt_Cash,
		   cr.wIsSysTran,
		   cr.wRemark,
		   cr.wSysRemark,
		   cr.wDate,
		   cr.wUpdBy,
		   cr.wCurrCode, 
		   cr.wIsTransfer,
		   cr.wIsAPlay,
		   cr.wIsBPlay,
		   cr.wIsCRM,
		   cr.wIsProgram,
		   cr.wIsMarker,
		   cr.wLabel,
		   cr.wUpdByCName,
		   cr.wDeptCName,
		   cr.wAgentCName,
		   cr.wAgentCode_Display,
		   cr.wCompCName
	FROM cteFinalResult cr
	WHERE @sType = 'ALL'
	OR (@sType = 'TRANSFER' AND cr.wIsTransfer = 'Y')
	OR (@sType = 'ATA' AND cr.wIsAPlay = 'Y')
	OR (@sType = 'BTA' AND cr.wIsBPlay = 'Y')
	OR (@sType = 'PROGRAM' AND cr.wIsProgram = 'Y')
	OR (@sType = 'MARKER' AND cr.wIsMarker = 'Y')
	OR (@sType = 'CRM' AND cr.wIsCRM = 'Y')


	IF object_id('tempdb..#sAgentLst') IS NOT NULL
	DROP TABLE #sAgentLst	

END

GO
