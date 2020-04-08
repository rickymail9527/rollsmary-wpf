SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTranByAgentCodeCage]
(
	@pAgentCode nvarchar(20),
	@pCompNo	int, 
	@pYearMth	varchar(6)
)
AS
BEGIN
	DECLARE @_FmDateTime AS DATETIME = CONVERT(DATETIME,@pYearMth + '01');
	SET @_FmDateTime = ISNULL(@_FmDateTime, DATEADD(HOUR,8 ,GETUTCDATE()));
	DECLARE @_ToDateTime AS DATETIME = DATEADD(MONTH,1,@_FmDateTime);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@_FmDateTime)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);

	SET @sTable = 'eIOUTran';
	SET @sDateTime = @_FmDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wTranType, wAmount, wRefNo, wCreditDay, wCurDateTime, wCheckOutDateTime, wStatus, wDate, wTotSetAmt,
		  wAgentCodeIn, wCustomerRid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wTranType, wAmount, wRefNo, wCreditDay, wCurDateTime, wCheckOutDateTime, wStatus, wDate, wTotSetAmt,
		  wAgentCodeIn, wCustomerRid FROM arch.vwIOUTran AS vit WHERE @sUseArcheIOUTran = 'Y'
	)
	SELECT  iou.RowID,iou.wCompNo, m.wCName AS wCompCName,a.wAgentCode,a.wCName AS wAgentCName,ISNULL(mc.wCustCName, '') AS wBorrower,
			iou.wTranType,iou.wAmount,iou.wRefNo,iou.wCreditDay,iou.wCurDateTime,iou.wCheckOutDateTime,a.wAgentCode_Old,iou.wStatus,iou.wDate,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount
	FROM    cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	WHERE (a.wAgentCode = @pAgentCode OR a.wAgentCode_Old = @pAgentCode)
	AND (@pCompNo = 0 OR @pCompNo = iou.wCompNo)
	AND iou.wStatus = 'O'
	AND iou.wTranType IN ('SO', 'IO', 'CIO','PO')
	AND iou.wCurDateTime BETWEEN @_FmDateTime AND @_ToDateTime
	ORDER BY iou.wCurDateTime
END


GO
