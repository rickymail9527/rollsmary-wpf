SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ExpTran]
(
	/*
		版面:查數易

		EXEC [spq].[GetAgentSummary_ExpTran] '5000033586','201706','',N'住',''
	*/
	@pAgentCodeIn   VARCHAR(14),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10),
	@pExpCategory	NVARCHAR(10), -- 所有/食/住/行/購/樂/其他
	@pExpTypeCode	VARCHAR(30),
	@pPageSize INT = 20,
	@pPageNum INT = 1
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCurDateTime, eet.wShopName, eet.wTranNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wRemark, eet.wDate, eet.wCustName, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode,
		  eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRoomCfmCode, eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
		  eet.wExpSite, eet.wAmountActual_CRM, eet.wInvoiceDateTime_CRM, eet.wExtUpdBy, eet.wExpDesc, eet.wExpCategory, eet.wUpdBy, eet.wPeriodCodeIn, eet.wCardCodeIn, eet.wExpTargetCode,
		  eet.wExpCode, eet.wExpSubCode1 FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT vet.RowID, vet.wCurDateTime, vet.wShopName, vet.wTranNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wRemark, vet.wDate, vet.wCustName, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode,
		  vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRoomCfmCode, vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
		  vet.wExpSite, vet.wAmountActual_CRM, vet.wInvoiceDateTime_CRM, vet.wExtUpdBy, vet.wExpDesc, vet.wExpCategory, vet.wUpdBy, vet.wPeriodCodeIn, vet.wCardCodeIn, vet.wExpTargetCode,
		  vet.wExpCode, vet.wExpSubCode1 FROM arch.vwExpTran AS vet WITH ( NOLOCK ) WHERE @sUseArcheExpTran = 'Y'
	),
	cteExp AS(
		SELECT
				e.RowID, 
				sp.wYear + sp.wMonth AS wYearMth, 
				e.wCurDateTime, 
				ac.wCardNo AS wMemberCardNo, 
				a.wAgentCode,
				a.wCName AS wAgentCName, 
				e.wShopName, 
				e.wTranNo, 
				e.wCurCode, 
				e.wAmount, 
				e.wExpType, 
				e.wRemark,
				p.wCName AS wUpdCName, 
				e.wDate, 
				c.wCName AS wCompCName, 
				cg.wCName AS wCageCName, 
				e.wCustName,
				e.wVoucherNo, 
				e.wRoomNo, 
				e.wExpTypeCode,
				ISNULL(em1.wCName, N'') + ( CASE	WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') <> '' THEN ' - '	ELSE ''	END ) + ( CASE	WHEN em2.wCName IS NOT NULL THEN em2.wCName	ELSE ''	END )
				+ ( CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - '	ELSE ''	END ) + ( CASE	WHEN em3.wCName IS NOT NULL THEN em3.wCName	ELSE ''	END ) AS wExpDesc, 
				e.wUnit, 
				CONVERT(NUMERIC(18, 4), e.wPrice) AS wPrice, 
				e.wRoomExpAmt,
				e.wRoomBookDt, 
				e.wRoomCheckInDt, 
				e.wRoomDeptDt, 
				e.wRoomCfmCode, 
				e.wVoucherDt, 
				e.wCompNo, 
				e.wCageCodeIn,
				e.wAgentCodeIn, 
				e.wDate AS wFmDate, 
				e.wDate AS wToDate, 
				em1.wPrtGrp, 
				e.wExpGroup, 
				e.wExpSite, 
				a.wLineGrp,
				a.wViewGrp, 
				c.wLocationGrp AS wCompLocationGrp, 
				e.wAmountActual_CRM, 
				e.wInvoiceDateTime_CRM, 
				e.wExtUpdBy,
				e.wExpDesc AS wOrgExpDesc, 
				a.wAgentCode_Display,
				e.wExpCategory
			FROM
				cteAllExpTran AS e
			LEFT OUTER JOIN dbo.mCompany AS c
				ON c.wCompNo = e.wCompNo
			LEFT OUTER JOIN dbo.mCage AS cg
				ON cg.wCageCodeIn = e.wCageCodeIn
			LEFT OUTER JOIN dbo.mUsr AS p WITH ( NOLOCK )
				ON p.RowID = e.wUpdBy
			LEFT OUTER JOIN dbo.mAgent AS a WITH ( NOLOCK )
				ON a.wAgentCodeIn = e.wAgentCodeIn
			LEFT OUTER JOIN dbo.mSettlePeriod AS sp
				ON sp.wPeriodCodeIn = e.wPeriodCodeIn
			LEFT OUTER JOIN dbo.mAgentCard AS ac WITH ( NOLOCK )
				ON ac.wAgentCodeIn = e.wAgentCodeIn
					AND ac.wCardCodeIn = e.wCardCodeIn
			LEFT OUTER JOIN dbo.mExpense AS em1 WITH ( NOLOCK )
				ON em1.wCompNo = e.wCompNo
					AND em1.wCageCodeIn = e.wCageCodeIn
					AND em1.wExpCode = e.wExpTargetCode
					AND em1.wType = 'TARGET'
			LEFT OUTER JOIN dbo.mExpense AS em2 WITH ( NOLOCK )
				ON em2.wCompNo = e.wCompNo
					AND em2.wCageCodeIn = e.wCageCodeIn
					AND em2.wExpCode = e.wExpCode
					AND em2.wType = 'EXPITEM'					
			LEFT OUTER JOIN dbo.mExpense AS em3 WITH ( NOLOCK )
				ON em3.wCompNo = e.wCompNo
					AND em3.wCageCodeIn = e.wCageCodeIn
					AND em3.wExpCode = e.wExpSubCode1
					AND em3.wType = 'EXPITEM'
			WHERE 
				 a.wType = 'AGENT'
				 AND e.wAgentCodeIn = @pAgentCodeIn
				 AND sp.wYear + sp.wMonth = @pYearMth
				 AND @pLineGrp IN (a.wLineGrp, ISNULL(a.wViewGrp, ''))
				 AND (
					@pExpCategory = ''
					OR (@pExpCategory IN (N'食', N'住', N'行', N'購', N'樂',N'DINE',N'STAY',N'TRAVEL',N'SHOPPING',N'ENTERTAINMENT')
						AND e.wExpCategory = @pExpCategory)
					OR (@pExpCategory NOT IN (N'食', N'住', N'行', N'購', N'樂',N'DINE',N'STAY',N'TRAVEL',N'SHOPPING',N'ENTERTAINMENT', '')
						AND e.wExpCategory NOT IN (N'食', N'住', N'行', N'購', N'樂',N'DINE',N'STAY',N'TRAVEL',N'SHOPPING',N'ENTERTAINMENT')))
				--AND e.wExpTypeCode = @pExpCategory
	),tCount AS (
		SELECT COUNT(cteExp.RowID) AS wRecordCount,SUM(cteExp.wAmount) AS wTotalAmount FROM cteExp
	)
	SELECT t.*, e.wRecordCount,e.wTotalAmount
		FROM cteExp AS t, tCount AS e 
   ORDER BY t.wYearMth Desc OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
END
GO
