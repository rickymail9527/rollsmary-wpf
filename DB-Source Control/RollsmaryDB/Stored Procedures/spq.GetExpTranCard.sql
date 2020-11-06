SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetExpTranCard] 0,'',0,'','','','','','',null,null,'','','','','','','','',1,20

CREATE PROCEDURE [spq].[GetExpTranCard] 
(
	/*
		版面: 消費管理, 卡消費管理, SUNPOS消費管理
		--2020-08-07 OP#39220, 新會籍SunPos消費
	*/
	@mainCompNo		INT,
	@pLineGrp		NVARCHAR (10),
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR (14),
	@pAgentCodeIn   VARCHAR (14),
	@pExpCode		VARCHAR (30),
	@pExpCategory	VARCHAR (30),
	@pPrtGrp		VARCHAR (5),
	@pYearMth		VARCHAR (6),
	@pFromDate		DATETIME,
	@pToDate		DATETIME,
	@pVoucherNo		NVARCHAR (400),
	@pRoomNo		NVARCHAR (200),
	@pExpGroup		VARCHAR (14),
	@pExpSite		VARCHAR (10),
	@pLocationGrp	VARCHAR (15),
	@pCurrCode		VARCHAR (3),
	@pCardNo        VARCHAR (50),
	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE 
		@sCount			INT = 0, 
		@sTotalAmount	DECIMAL(18,4) = 0;

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @pFromDate = ISNULL(@pFromDate, '1900-01-01');
	SET @pToDate = ISNULL(@pToDate, '9999-12-31');  
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	Declare @mainCageCodeIn varchar(14)

	IF @pYearMth <> ''
	BEGIN
		IF(@pCompNo!=-1 OR @pCompNo =0)
			EXEC dbo.spqGetMainCompNo @pCompNo,'',@mainCompNo output
		ELSE
			EXEC dbo.spqGetMainCompNo @pCompNo,@pLocationGrp,@mainCompNo output

		SELECT @mainCageCodeIn = wCageCodeIn From dbo.mCage Where wCompNo = @mainCompNo And wCageCode ='001'
	
	END

	
	;WITH cteAllExpTran AS (
			SELECT eet.RowID, eet.wCurDateTime, eet.wCurCode, eet.wAmount, eet.wDate, eet.wExpType, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode, eet.wExpCategory,
			eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup, eet.wExpSite, eet.wVoucherDt, eet.wExpTargetCode, wPeriodCodeIn FROM dbo.eExpTran AS eet WITH (NOLOCK)
			UNION ALL
			SELECT vet.RowID, vet.wCurDateTime, vet.wCurCode, vet.wAmount, vet.wDate, vet.wExpType, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode, vet.wExpCategory,
			vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup, vet.wExpSite, vet.wVoucherDt, vet.wExpTargetCode, wPeriodCodeIn FROM arch.vwExpTran AS vet WITH (NOLOCK)
	)
	SELECT   
		@sCount = COUNT(e.RowID), 
		@sTotalAmount = SUM(e.wAmount)
	FROM cteAllExpTran AS e 
	INNER JOIN dbo.mCompany AS c WITH (NOLOCK) 
		ON c.wCompNo = e.wCompNo 
	INNER JOIN dbo.mCage AS cg WITH (NOLOCK) 
		ON cg.wCageCodeIn = e.wCageCodeIn 
	INNER JOIN dbo.mAgent AS a WITH (NOLOCK) 
		ON a.wAgentCodeIn = e.wAgentCodeIn 
		AND a.wType = 'AGENT'
	INNER JOIN dbo.mSettlePeriod AS sp WITH (NOLOCK) 
		ON sp.wPeriodCodeIn = e.wPeriodCodeIn 
	LEFT JOIN dbo.mExpense AS em1 WITH (NOLOCK) 
		ON em1.wCompNo = e.wCompNo  
		AND em1.wCageCodeIn = e.wCageCodeIn
		AND em1.wExpCode = e.wExpTargetCode 
		AND em1.wType = 'TARGET' 
	WHERE 
		(@pCompNo = -1 OR @pCompNo = 0 OR e.wCompNo = @pCompNo)
		AND (ISNULL(@pCageCodeIn,'') = '' OR e.wCageCodeIn = @pCageCodeIn)
		AND (ISNULL(@pAgentCodeIn,'') = '' OR e.wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pExpCode,'') = '' OR e.wExpTypeCode = @pExpCode)
		AND (ISNULL(@pExpCategory,'') = '' OR e.wExpCategory = @pExpCategory)
		AND (@pFromDate <= e.wDate AND @pToDate > e.wDate)
		AND (ISNULL(@pPrtGrp,'') = '' OR em1.wPrtGrp = @pPrtGrp)
		AND (ISNULL(@pVoucherNo,'') = '' OR e.wVoucherNo = @pVoucherNo)
		AND (ISNULL(@pRoomNo,'') = '' OR e.wRoomNo LIKE (@pRoomNo + '%'))
		AND (@pExpGroup IS NULL OR (@pExpGroup = '' AND e.wExpGroup != 'UO') OR (@pExpGroup != '' AND e.wExpGroup = @pExpGroup))
		AND (@pExpSite = '' OR @pExpSite = 'ALL' OR e.wExpSite = @pExpSite)
		AND (ISNULL(@pLineGrp,'') = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
		AND (ISNULL(@pLocationGrp,'') = '' OR c.wLocationGrp = @pLocationGrp)
		AND (ISNULL(@pCurrCode,'') = '' OR e.wCurCode = @pCurrCode)
		AND (ISNULL(@pYearMth, '') = '' OR sp.wYear + sp.wMonth = @pYearMth)

	;WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCurDateTime, eet.wCurCode, eet.wAmount, eet.wDate, eet.wExpType, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode, eet.wExpCategory,
		  eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup, eet.wExpSite, eet.wVoucherDt, eet.wExpTargetCode, wShopName,
		  wTranNo, wRemark, wCustName, wUnit, wPrice, wRoomExpAmt, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wRoomCfmCode, wAmountActual_CRM,
		  wInvoiceDateTime_CRM, wExtUpdBy, wExpDesc, wUpdBy, wPeriodCodeIn, wCardCodeIn, wExpCode, wExpSubCode1, eet.wAgentCodeIn_Auth FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID, vet.wCurDateTime, vet.wCurCode, vet.wAmount, vet.wDate, vet.wExpType, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode, vet.wExpCategory,
		  vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup, vet.wExpSite, vet.wVoucherDt, vet.wExpTargetCode, wShopName,
		  wTranNo, wRemark, wCustName, wUnit, wPrice, wRoomExpAmt, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wRoomCfmCode, wAmountActual_CRM,
		  wInvoiceDateTime_CRM, wExtUpdBy, wExpDesc, wUpdBy, wPeriodCodeIn, wCardCodeIn, wExpCode, wExpSubCode1, vet.wAgentCodeIn_Auth FROM arch.vwExpTran AS vet WITH (NOLOCK)
	),
	tResult AS(
	    SELECT   
			e.RowID, sp.wYear + sp.wMonth AS wYearMth, e.wCurDateTime,ac.wCardNo AS wMemberCardNo,a.wAgentCode,a.wCName AS wAgentCName,e.wShopName,e.wTranNo, e.wCurCode,e.wAmount,
		    e.wExpType,e.wRemark,p.wCName AS wUpdCName,e.wDate,c.wCName AS wCompCName, cg.wCName AS wCageCName, e.wCustName, e.wVoucherNo,e.wRoomNo, e.wExpTypeCode, e.wExpCategory, ISNULL(em1.wCName, N'') 
            + (CASE WHEN isnull(em1.wCName, '') <> '' AND isnull(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
            THEN em2.wCName ELSE '' END) + (CASE WHEN isnull(em2.wCName, '') <> '' AND isnull(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
            + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc,e.wUnit, convert(numeric(18,4),e.wPrice) as wPrice,e.wRoomExpAmt,e.wRoomBookDt,
			e.wRoomCheckInDt,e.wRoomDeptDt,e.wRoomCfmCode, e.wVoucherDt,e.wCompNo, e.wCageCodeIn,e.wAgentCodeIn, e.wDate AS wFmDate, e.wDate AS wToDate,em1.wPrtGrp,e.wExpGroup,
			e.wExpSite,a.wLineGrp,a.wViewGrp,c.wLocationGrp as wCompLocationGrp,e.wAmountActual_CRM,e.wInvoiceDateTime_CRM,e.wExtUpdBy,e.wExpDesc AS wOrgExpDesc, a.wAgentCode_Display,
			e.wAgentCodeIn_Auth, ma.wCName AS wAuthCName
        FROM cteAllExpTran AS e 
		INNER JOIN dbo.mCompany AS c WITH (NOLOCK) 
			ON c.wCompNo = e.wCompNo 
		INNER JOIN dbo.mCage AS cg WITH (NOLOCK) 
			ON cg.wCageCodeIn = e.wCageCodeIn 
		INNER JOIN dbo.mAgent AS a WITH (NOLOCK) 
			ON a.wAgentCodeIn = e.wAgentCodeIn 
			AND a.wType = 'AGENT'
		INNER JOIN dbo.mSettlePeriod AS sp WITH (NOLOCK) 
			ON sp.wPeriodCodeIn = e.wPeriodCodeIn
		LEFT JOIN dbo.mUsr AS p WITH (NOLOCK) 
			ON p.RowID = e.wUpdBy 
		LEFT JOIN dbo.mAgentCard AS ac WITH (NOLOCK) 
			ON ac.wAgentCodeIn = e.wAgentCodeIn 
			AND ac.wCardCodeIn = e.wCardCodeIn 
		LEFT JOIN dbo.mExpense AS em1 WITH (NOLOCK) 
			ON em1.wCompNo = e.wCompNo 
			AND em1.wCageCodeIn = e.wCageCodeIn 
			AND em1.wExpCode = e.wExpTargetCode 
			AND em1.wType = 'TARGET' 
		LEFT JOIN dbo.mExpense AS em2 WITH (NOLOCK) 
			ON em2.wCompNo = e.wCompNo 
			AND em2.wCageCodeIn = e.wCageCodeIn 
			AND em2.wExpCode = e.wExpCode 
			AND em2.wType = 'EXPITEM' 
		LEFT JOIN dbo.mExpense AS em3 WITH (NOLOCK) 
			ON em3.wCompNo = e.wCompNo 
			AND em3.wCageCodeIn = e.wCageCodeIn 
			AND em3.wExpCode = e.wExpSubCode1 
			AND em3.wType = 'EXPITEM'
		LEFT JOIN dbo.mAgent ma WITH (NOLOCK)
			ON ma.wAgentCodeIn = e.wAgentCodeIn_Auth
		WHERE    
			(ISNULL(@pCardNo,'') = '' OR ac.wCardNo LIKE '%' + @pCardNo + '%')
			AND (@pCompNo = -1 OR @pCompNo = 0 OR e.wCompNo = @pCompNo)
			AND (ISNULL(@pCageCodeIn,'') = '' OR e.wCageCodeIn = @pCageCodeIn)
			AND (ISNULL(@pAgentCodeIn,'') = '' OR e.wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pExpCode,'') = '' OR e.wExpTypeCode = @pExpCode)
			AND (ISNULL(@pExpCategory,'') = '' OR e.wExpCategory = @pExpCategory)
			AND (@pFromDate <= e.wDate AND @pToDate > e.wDate)
			AND (ISNULL(@pPrtGrp,'') = '' OR em1.wPrtGrp = @pPrtGrp)
			AND (ISNULL(@pVoucherNo,'') = '' OR e.wVoucherNo = @pVoucherNo)
			AND (ISNULL(@pRoomNo,'') = '' OR e.wRoomNo LIKE (@pRoomNo + '%'))
			AND (@pExpGroup IS NULL OR (@pExpGroup = '' AND e.wExpGroup NOT IN ('UO','SUNPOS')) OR (@pExpGroup != '' AND e.wExpGroup = @pExpGroup))
			AND (@pExpSite = '' OR @pExpSite = 'ALL' OR e.wExpSite = @pExpSite)
			AND (ISNULL(@pLineGrp,'') = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp)
			AND (ISNULL(@pLocationGrp,'') = '' OR c.wLocationGrp = @pLocationGrp)
			AND (ISNULL(@pCurrCode,'') = '' OR e.wCurCode = @pCurrCode)
			AND (ISNULL(@pYearMth, '') = '' OR sp.wYear + sp.wMonth = @pYearMth)	
	)
	SELECT t.*, @sCount AS wRecordCount, @sTotalAmount AS wTotalAmount
		FROM tResult AS t 
	ORDER BY t.wDate DESC, t.wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END

GO
