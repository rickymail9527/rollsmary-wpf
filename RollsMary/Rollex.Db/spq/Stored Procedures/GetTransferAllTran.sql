-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetTransferAllTran] 
	@pGuid AS VARCHAR(30)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;


	Declare @Result AS TABLE (
		[wTransferType] VARCHAR(7),
		[RowID] BIGINT,
		[wCurDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wCageCodeIn] VARCHAR(14),
		[wCageCName] NVARCHAR(30),
		[wCounter] VARCHAR(2),
		[wAgentCode_Display] NVARCHAR(30),
		[wAgentCName] NVARCHAR(30),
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

	
	SELECT 
	wTransferType = 'CHIP'
	,ct.RowID
	,ct.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ct.wCageCodeIn
	,wCageCName = mca.wCName
	,ct.wCounter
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

	FROM echiptran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN dbo.mCage mca
	ON ct.wCageCodeIn = mca.wCageCodein
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE ct.wGuid = @pGuid  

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

	FROM dbo.eCapitalTran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN dbo.mCage mca
	ON ct.wCageCodeIn = mca.wCageCodein
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE ct.wGuid = @pGuid  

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

	FROM dbo.eIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN dbo.mCage mca
	ON iou.wCageCodeIn = mca.wCageCodein
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE iou.wGuid = @pGuid 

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

	FROM dbo.eSpecialIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN dbo.mCage mca
	ON iou.wCageCodeIn = mca.wCageCodein
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE iou.wGuid = @pGuid 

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
		dbo.eUsrChipTran AS euct
		INNER JOIN mCompany mc
		ON euct.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage mca
		ON euct.wCageCodeIn = mca.wCageCodein
		INNER JOIN mAgent ag
		ON euct.wAgentCodeIn = ag.wAgentCodeIn
		LEFT JOIN dbo.mUsr AS mu
		ON euct.wUsrRid = mu.RowID

		LEFT JOIN dbo.mUsr usr1
		ON euct.wUpdBy = usr1.RowID
		LEFT JOIN dbo.mUsr usr2
		ON euct.wAuthBy = usr2.RowID

	WHERE
		CAST(euct.RowID AS VARCHAR(MAX)) = @pGuid


	ORDER BY wCurDateTime

END