SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetPitRequestTransferAllTran] 
     --EXEC [spq].[GetTransferAllTran] ''
    @pPitTranRequestRID AS BIGINT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

		-- Gonna check back to use main db to ensure data exists, remove following block in next update
	--if exists(select * from sys.servers where name = N'RMDB-RLM-DB01' and [catalog] = 'Rollsmary') BEGIN
	--	exec [RMDB-RLM-DB01].[Rollsmary].[spq].[GetTransferAllTran] @pGuid
	--	Return;
	--END
	--
	Declare @Result AS TABLE (
		[wTransferType] VARCHAR(7),
		[RowID] BIGINT,
		[wCurDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wCageCodeIn] VARCHAR(14),
		[wCageCName] NVARCHAR(30),
		[wCounter] VARCHAR(2),
		[wAgentCodeIn] VARCHAR(14),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(50),
		[wCustName] NVARCHAR(30),
		[wTranType] VARCHAR(50),
		[wAmount] NUMERIC(18, 6),
		[wPenalty] NUMERIC(18, 6),
		[wCurrCode] VARCHAR(3),
		[wSubType] VARCHAR(10),
		[wRefNo] VARCHAR(50),
		[wType] VARCHAR(50),
		[wRemark] NVARCHAR(1500),
		[wSysRemark] NVARCHAR(1500),
		[wIsInternal] VARCHAR(1),
		[wIsVoid] CHAR(1),
		[wCanVoid] CHAR(1),
		[wUpdByCName] NVARCHAR(30),
		[wAuthByCName] NVARCHAR(30),
		[wUpdDt] DATETIME2(7),
		[wRollBackUpdByCName] NVARCHAR(30),
		[wRollBackAuthByCName] NVARCHAR(30),
		[wRollBackUpdDt] DATETIME2(7),
		[wRollBackRemark] NVARCHAR(500),
		[wMainCompNo] INT,
		[wMainCompNoCName] NVARCHAR(30),
		[wShiftDate] DATE,
		[wShift] CHAR(1)
	)

	--SELECT * FROM @Result RETURN 
	CREATE TABLE #sTransferGUID(
	   wGUID   VARCHAR(30)
	)
	INSERT INTO  #sTransferGUID
	SELECT 
	ptrd.ReferNo
	FROM dbo.PitTranRequestDtl AS ptrd
	WHERE ptrd.RollType = 'TRANSFER' AND ptrd.PitTranRequestRID = @pPitTranRequestRID

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wCurDateTime, wCounter, wType, wTranType, wAmount, wCurrCode, wRefNo, wRemark, wSysRemark, 
		wIsInternal, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wGuid 
		FROM RollsMary.dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wCounter, wType, wTranType, wAmount, wCurrCode, wRefNo, wRemark, wSysRemark, 
		wIsInternal, wCompNo, wCageCodeIn, wAgentCodeIn, wCustomerRid, wGuid  
		FROM RollsMary.arch.vwCapitalTran AS vct WITH (nolock) 
	),
	cteAllChipTran AS (
		SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wType, wTranType, wCashChip, wCurrCode, wStoreType, wRefNo, wRemark,
		wSysRemark, wIsInternal, wCompNo, wAgentCodeIn, wCustomerRid, wGuid
		FROM RollsMary.dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wType, wTranType, wCashChip, wCurrCode, wStoreType, wRefNo, wRemark,
		wSysRemark, wIsInternal, wCompNo, wAgentCodeIn, wCustomerRid, wGuid 
		FROM RollsMary.arch.vwChipTran AS vct WITH (nolock) 
	),
	cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo,
		  wIOUType, wRemark, wSysRemark, wCompNo, wAgentCodeIn, wGuid, wCustomerRid 
		  FROM RollsMary.dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo,
		  wIOUType, wRemark, wSysRemark, wCompNo, wAgentCodeIn, wGuid, wCustomerRid  
		  FROM RollsMary.arch.vwIOUTran AS vit WITH (nolock)
	),
	cteAllUsrChipTran AS (
		SELECT RowID, wCurDateTime, wCounter, wTranType, wCashChip, wCurrCode, wType, wRemark, wSysRemark, wUpdDt,
		wShift, wCompNo, wCageCodeIn, wAgentCodeIn, wUsrRid, wUpdBy, wAuthBy
		FROM RollsMary.dbo.eUsrChipTran AS euct WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wCounter, wTranType, wCashChip, wCurrCode, wType, wRemark, wSysRemark, wUpdDt,
		wShift, wCompNo, wCageCodeIn, wAgentCodeIn, wUsrRid, wUpdBy, wAuthBy 
		FROM RollsMary.arch.vwUsrChipTran AS vuct WITH (nolock)
	), cteAllTransferCentre AS (
		SELECT wGuid, wRollBackGuid, wCanVoid, wUpdDt, wRollBackUpdDt, wRollBackRemark, wCompNo, wShiftDate, wShift, wUpdBy,
		wAuthBy, wRollBackUpdBy, wRollBackAuthBy
		FROM RollsMary.dbo.eTransferCentre AS etc WITH (nolock)
		-- UNION ALL
		-- SELECT wGuid, wRollBackGuid, wCanVoid, wUpdDt, wRollBackUpdDt, wRollBackRemark, wCompNo, wShiftDate, wShift, wUpdBy,
		-- wAuthBy, wRollBackUpdBy, wRollBackAuthBy 
		-- FROM arch.vwTransferCentre AS vtc WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo,
		wType, wRemark, wSysRemark, wCompNo, wAgentCodeIn, wGuid, wCustomerRid
		FROM RollsMary.dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime, wCageCodeIn, wCounter, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo,
		wType, wRemark, wSysRemark, wCompNo, wAgentCodeIn, wGuid, wCustomerRid 
		FROM RollsMary.arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT 
	wTransferType = 'CHIP'
	,ct.RowID
	,ct.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ct.wCageCodeIn
	,wCageCName = mca.wCName
	,ct.wCounter
	,ag.wAgentCodeIn
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName 
	,wTranType = CASE WHEN ct.wType = 'I' THEN CONCAT ('I',ct.wTranType) ELSE ct.wTranType END
	,wAmount = ct.wCashChip
	,wPenalty = 0 
	,ct.wCurrCode
	,wSubType = ct.wStoreType
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift

	FROM cteAllChipTran  ct
	INNER JOIN RollsMary.dbo.mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN RollsMary.dbo.mCage mca
	ON ct.wCageCodeIn = mca.wCageCodein
	INNER JOIN RollsMary.dbo.magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN RollsMary.dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN RollsMary.dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN RollsMary.dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	--WHERE ct.wGuid = @pGuid   
	INNER JOIN #sTransferGUID AS stg 
	ON ct.wGuid = stg.wGUID

	UNION

	SELECT 
	wTransferType = 'CAPITAL'
	,ct.RowID
	,ct.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ct.wCageCodeIn
	,wCageCName = mca.wCName
	,ct.wCounter
	,ag.wAgentCodeIn
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName
	,wTranType = CONCAT(ct.wType,ct.wTranType)
	,wAmount = ct.wAmount
	,wPenalty = 0
	,ct.wCurrCode
	,wSubType = ''
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift

	FROM cteAllCapitalTran  ct
	INNER JOIN RollsMary.dbo.mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN RollsMary.dbo.mCage mca
	ON ct.wCageCodeIn = mca.wCageCodein
	INNER JOIN RollsMary.dbo.magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN RollsMary.dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN RollsMary.dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN RollsMary.dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	INNER JOIN #sTransferGUID AS stg 
	ON ct.wGuid = stg.wGUID

	UNION

	SELECT 
	wTransferType = 'IOU'
	,iou.RowID
	,iou.wCurDateTime
	,mc.wCompNo
	,mc.wCName AS wCompCName
	,iou.wCageCodeIn
	,wCageCName = mca.wCName
	,iou.wCounter
	,ag.wAgentCodeIn
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,iou.wTranType
	,iou.wAmount AS wAmount
	,iou.wPenaltyRtnAmount AS wPenalty
	,iou.wCurrCode
	,iou.wReturnType AS wSubType
	,iou.wRefNo
	,iou.wIOUType AS wType
	,iou.wRemark
	,iou.wSysRemark
	,wIsInternal = 'N'
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift

	FROM cteAllIOUTran iou
	INNER JOIN RollsMary.dbo.mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN RollsMary.dbo.mCage mca
	ON iou.wCageCodeIn = mca.wCageCodein
	INNER JOIN RollsMary.dbo.magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN RollsMary.dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN RollsMary.dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN RollsMary.dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	INNER JOIN #sTransferGUID AS stg 
	ON iou.wGuid = stg.wGUID

	UNION

	SELECT 
	wTransferType = 'SPIOU'
	,iou.RowID
	,iou.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,iou.wCageCodeIn
	,wCageCName = mca.wCName
	,iou.wCounter
	,ag.wAgentCodeIn
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName
	,iou.wTranType
	,wAmount = iou.wAmount
	,wPenalty = iou.wPenaltyRtnAmount
	,iou.wCurrCode
	,wSubType = iou.wReturnType
	,iou.wRefNo
	,iou.wType AS wType 
	,iou.wRemark
	,iou.wSysRemark
	,wIsInternal = 'N'
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift

	FROM cteAllSpecialIOUTran iou
	INNER JOIN RollsMary.dbo.mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN RollsMary.dbo.mCage mca
	ON iou.wCageCodeIn = mca.wCageCodein
	INNER JOIN RollsMary.dbo.magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN RollsMary.dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN RollsMary.dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN RollsMary.dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN RollsMary.dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	INNER JOIN #sTransferGUID AS stg 
	ON iou.wGuid = stg.wGUID

    UNION

	SELECT
		wTransferType = 'EMI'
		,euct.RowID
		,euct.wCurDateTime
		,mc.wCompNo
		,wCompCName = mc.wCName
		,euct.wCageCodeIn
		,wCageCName = mca.wCName
		,euct.wCounter
		,ag.wAgentCodeIn
		,ag.wAgentCode_Display
		,wAgentCName = ag.wCName
		,wCustName = mu.wCName
		,euct.wTranType
		,wAmount = euct.wCashChip
		,wPenalty = 0
		,euct.wCurrCode
		,wSubType = 'WIN'
		,wRefNo = ''
		,euct.wType
		,euct.wRemark
		,euct.wSysRemark
		,wIsInternal = 'N'
		,wIsVoid = 'N'
		,wCanVoid = 'N'
		,wUpdByCName = usr1.wCName
		,wAuthByCName = usr2.wCName
		,euct.wUpdDt
		,wRollBackUpdByCName = NULL
		,wRollBackAuthByCName = NULL
		,wRollBackUpdDt = NULL
		,wRollBackRemark = NULL
		,wMainCompNo = NULL
		,wMainCompNoCName = NULL
		,wShiftDate = NULL
		,euct.wShift
	FROM
		cteAllUsrChipTran AS euct
		INNER JOIN RollsMary.dbo.mCompany mc
		ON euct.wCompNo = mc.wCompNo
		INNER JOIN RollsMary.dbo.mCage mca
		ON euct.wCageCodeIn = mca.wCageCodein
		INNER JOIN RollsMary.dbo.mAgent ag
		ON euct.wAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN RollsMary.dbo.mUsr AS mu
		ON euct.wUsrRid = mu.RowID

		LEFT JOIN RollsMary.dbo.mUsr usr1
		ON euct.wUpdBy = usr1.RowID
		LEFT JOIN RollsMary.dbo.mUsr usr2
		ON euct.wAuthBy = usr2.RowID
        INNER JOIN #sTransferGUID AS stg
		ON CAST(euct.RowID AS VARCHAR(MAX)) = stg.wGUID
	--WHERE
	--	CAST(euct.RowID AS VARCHAR(MAX)) = @pGuid


	ORDER BY wCurDateTime

END

GO
