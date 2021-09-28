SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetExpTranCard]
(
/*版面: 消費管理, 卡消費管理*/
	@mainCompNo		INT,
	@pLineGrp		NVARCHAR (10),
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR (14),
	@pAgentCodeIn   VARCHAR (14),
	@pExpCode		VARCHAR (30),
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

    DECLARE @dFromDate	AS datetime = @pFromDate,
			@dToDate		AS datetime = @pToDate;

	DECLARE @sExpTran AS TABLE(
		wRowID		  BIGINT,
		wRecordCount  INT,
		wTotalAmount  DECIMAL(18,4)
	);
	DECLARE @sCount AS int, @sTotalAmount AS decimal(18,4);

	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	Declare @mainCageCodeIn varchar(14)

	IF @pYearMth <> ''
	BEGIN
		IF(@pCompNo!=-1 OR @pCompNo =0)
			EXEC dbo.spqGetMainCompNo @pCompNo,'',@mainCompNo output
		ELSE
			EXEC dbo.spqGetMainCompNo @pCompNo,@pLocationGrp,@mainCompNo output

		SELECT @mainCageCodeIn = wCageCodeIn From mCage Where wCompNo = @mainCompNo And wCageCode ='001'
		SELECT TOP 1 @dFromDate = wStartDate, @dToDate = wEndDate FROM mSettlePeriod
			 WHERE wCompNo = @mainCompNo AND wCageCodeIn = @mainCageCodeIn AND wYear + wMonth = @pYearMth;
	END

	;WITH cteView AS(
	       SELECT   e.RowID, e.wCurDateTime, e.wCurCode, e.wAmount,e.wDate,
		            e.wExpType, e.wVoucherNo,e.wRoomNo, e.wExpTypeCode,
					e.wCompNo, e.wCageCodeIn,e.wAgentCodeIn, e.wDate AS wFmDate, e.wDate AS wToDate,em1.wPrtGrp,e.wExpGroup,
					e.wExpSite,a.wLineGrp,a.wViewGrp,c.wLocationGrp as wCompLocationGrp,CONVERT(DATE,e.wVoucherDt) AS wFmVoucherDate,CONVERT(DATE,e.wVoucherDt) AS wToVoucherDate
           FROM     dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
                    dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
					dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
                    dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
					dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo  AND em1.wCageCodeIn = e.wCageCodeIn
					AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' 
	),tResult AS (
		SELECT [RowID], [wAmount],wDate,wCurDateTime
		FROM cteView as q
		WHERE (@pCompNo = -1 OR @pCompNo = 0 OR q.wCompNo = @pCompNo)
			AND (ISNULL(@pCageCodeIn,'') = '' OR q.wCageCodeIn = @pCageCodeIn)
			AND (ISNULL(@pAgentCodeIn,'') = '' OR q.wAgentCodeIn = @pAgentCodeIn)
			AND (ISNULL(@pExpCode,'') = '' OR q.wExpTypeCode = @pExpCode)
			AND (@pFromDate IS NULL OR q.wFmVoucherDate >= @dFromDate)
			AND (@pToDate IS NULL OR q.wFmVoucherDate <= @dToDate)
			AND (ISNULL(@pPrtGrp,'') = '' OR q.wPrtGrp = @pPrtGrp)
			AND (ISNULL(@pVoucherNo,'') = '' OR q.wVoucherNo = @pVoucherNo)
			AND (ISNULL(@pRoomNo,'') = '' OR q.wRoomNo LIKE (@pRoomNo + '%'))
			AND (@pExpGroup IS NULL OR (@pExpGroup = '' AND q.wExpGroup != 'UO') OR (@pExpGroup != '' AND q.wExpGroup = @pExpGroup))
			AND (@pExpSite = 'ALL' OR ISNULL(q.wExpSite, '') = @pExpSite)
			AND (ISNULL(@pLineGrp,'') = '' OR q.wLineGrp = @pLineGrp OR q.wViewGrp = @pLineGrp)
			AND (ISNULL(@pLocationGrp,'') = '' OR q.wCompLocationGrp = @pLocationGrp)
			AND (ISNULL(@pCurrCode,'') = '' OR q.wCurCode = @pCurrCode)
			--AND q.RowID = 99000000065901
	)
	--SELECT * FROM tResult
	,tCount AS (
		SELECT COUNT(*) AS wRecordCount,SUM(wAmount) AS wTotalAmount FROM tResult
	)
	--INSERT INTO @sExpTran(wRowID, wRecordCount, wTotalAmount)
		SELECT RowID,  wRecordCount,  wTotalAmount
		INTO #sExpTran
			FROM tResult, tCount
			--ORDER BY wDate DESC, wCurDateTime DESC OFFSET @pPageSize * (@pPageNum - 1) ROWS
			ORDER BY RowID ASC OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY;
			SELECT * FROM @sExpTran

	;WITH cteView2 AS(
	       SELECT   e.RowID,sp.wYear + sp.wMonth AS wYearMth, e.wCurDateTime,ac.wCardNo AS wMemberCardNo,a.wAgentCode,a.wCName AS wAgentCName,e.wShopName,e.wTranNo, e.wCurCode,e.wAmount,
		            e.wExpType,e.wRemark,p.wCName AS wUpdCName,e.wDate,c.wCName AS wCompCName, cg.wCName AS wCageCName, e.wCustName, e.wVoucherNo,e.wRoomNo, e.wExpTypeCode,ISNULL(em1.wCName, N'') 
                    + (CASE WHEN isnull(em1.wCName, '') <> '' AND isnull(em2.wCName, '') <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL 
                    THEN em2.wCName ELSE '' END) + (CASE WHEN isnull(em2.wCName, '') <> '' AND isnull(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
                    + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc,e.wUnit, convert(numeric(18,4),e.wPrice) as wPrice,e.wRoomExpAmt,e.wRoomBookDt,
					e.wRoomCheckInDt,e.wRoomDeptDt,e.wRoomCfmCode, e.wVoucherDt,e.wCompNo, e.wCageCodeIn,e.wAgentCodeIn, e.wDate AS wFmDate, e.wDate AS wToDate,em1.wPrtGrp,e.wExpGroup,
					e.wExpSite,a.wLineGrp,a.wViewGrp,c.wLocationGrp as wCompLocationGrp,e.wAmountActual_CRM,e.wInvoiceDateTime_CRM,e.wExtUpdBy,e.wExpDesc AS wOrgExpDesc, a.wAgentCode_Display
           FROM     dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
                    dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
					dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
                    dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
                    dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
                    dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
                    dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn AND ac.wCardCodeIn = e.wCardCodeIn LEFT OUTER JOIN
					dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
                    dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
                    dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' 
		   WHERE    ISNULL(@pCardNo,'') = '' OR ac.wCardNo LIKE '%' + @pCardNo + '%'
	),tResult AS (	
		SELECT DISTINCT([RowID]), [wYearMth], [wCurDateTime], [wMemberCardNo], [wAgentCode], [wAgentCName], [wShopName], [wTranNo], [wCurCode], [wAmount], [wExpType], [wRemark], [wUpdCName]
			,[wDate], [wCompCName], [wCageCName], [wCustName], [wVoucherNo], [wRoomNo], [wExpTypeCode], [wExpDesc], [wUnit], [wPrice], [wRoomExpAmt], [wRoomBookDt]
			,[wRoomCheckInDt], [wRoomDeptDt], [wRoomCfmCode], [wVoucherDt], [wCompNo], [wCageCodeIn], [wAgentCodeIn], [wFmDate], [wToDate], [wPrtGrp], [wExpGroup], [wExpSite], [wLineGrp]
			,[wViewGrp], [wCompLocationGrp],[wAmountActual_CRM],[wInvoiceDateTime_CRM],[wExtUpdBy],[wOrgExpDesc], [wAgentCode_Display]
		FROM cteView2 as q
	)
	SELECT t.*--, e.wRecordCount,e.wTotalAmount
		FROM tResult AS t 
		--INNER JOIN
		--	 @sExpTran AS e ON t.RowID = e.wRowID


END
GO
