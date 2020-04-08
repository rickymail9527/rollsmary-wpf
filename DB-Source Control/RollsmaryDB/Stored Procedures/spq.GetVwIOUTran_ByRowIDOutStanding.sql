SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVwIOUTran_ByRowIDOutStanding]
/*
	Date : 2016-07-15
	Page : BasePrint Function (GetIOUTran_Base_PrintData)
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
*/
	@pRowID	 BIGINT,
	@pRefNo	 VARCHAR(15),
	@pBorrower	NVARCHAR(30) OUTPUT,
	@pCustIDNo VARCHAR(30) OUTPUT,
	@pResult DECIMAL(18,2) OUTPUT
AS
BEGIN
	DECLARE @pDateTime		AS DATETIME2, 
			@pOutStanding	AS DECIMAL(18,2),
			@pAmount		AS DECIMAL(18,2),
			@pGuid			AS VARCHAR(30)
	/*

	SELECT TOP 1 @pDateTime = wCurDateTime
	FROM [dbo].[vwIOUTran] iou
	WHERE iou.RowID = @pRowID;

	SELECT @pOutStanding = SUM(wAmount) FROM [dbo].[vwIOUTran] q
	WHERE wRefNo = @pRefNo AND wCurDateTime <= @pDateTime 
	AND (q.wTranType <> 'CIO' AND q.wTranType <> 'SO' AND q.wTranType <> 'IO');

	SELECT @pAmount = SUM(wAmount) FROM [dbo].[vwIOUTran] q
	WHERE q.wRefNo = @pRefNo 
	AND (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO')

	SELECT TOP 1 @pBorrower = wBorrower FROM [dbo].[vwIOUTran] q
	WHERE q.wRefNo = @pRefNo 
	AND (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO')
	*/

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCurDateTime FROM arch.vwIOUTran AS vit
	)
	SELECT TOP 1 @pDateTime=iou.wCurDateTime	
	FROM    cteAllIOUTran AS iou
	WHERE iou.RowID = @pRowID;
	--q => q.wRefNo == pRefNo && q.wCurDateTime <= pDateTime && (q.wTranType != "CIO" && q.wTranType != "SO" && q.wTranType != "IO")

	-- Change for Multi Marker 2016-07-18

	WITH cteAllIOUTran AS (
		  SELECT wRefNo, wGuid, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wGuid, wTranType FROM arch.vwIOUTran AS vit
	)
	SELECT @pGuid = wGuid FROM cteAllIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O'

	;WITH cteAllIOUTran AS (
		  SELECT wRefNo, wGuid, wTranType, RowID, wAmount, wCurDateTime, wAgentCodeIn, wCustomerRid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wGuid, wTranType, RowID, wAmount, wCurDateTime, wAgentCodeIn, wCustomerRid FROM arch.vwIOUTran AS vit
	),
	cteMarker AS (
		SELECT wRefNo FROM cteAllIOUTran WHERE wGuid = @pGuid OR (ISNULL(@pGuid,'') = '' AND wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O')
	),cteView AS(
		SELECT  iou.RowID,iou.wAmount,iou.wRefNo,iou.wCurDateTime,iou.wTranType,ISNULL(mc.wCustCName, '') AS wBorrower, ISNULL(mc.wIDNo,'') AS wCustIDNo
		FROM    cteAllIOUTran AS iou INNER JOIN
				dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	)
	SELECT @pOutStanding = (SELECT SUM(wAmount)
							FROM cteView q
							INNER JOIN cteMarker cm
							ON q.wRefNo = cm.wRefNo
							-- 如果綜合同時還多單...回單時間有誤差
							WHERE wCurDateTime <= DATEADD(SECOND,15,@pDateTime) AND 
							(q.wTranType <> 'CIO' AND q.wTranType <> 'SO' AND q.wTranType <> 'IO' AND q.wTranType <> 'PO')),
			@pAmount = (SELECT SUM(wAmount) 
						FROM cteView q
						INNER JOIN cteMarker cm
						ON q.wRefNo = cm.wRefNo
						WHERE (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO' OR q.wTranType = 'PO')),
			@pBorrower = (SELECT TOP 1 wBorrower 
						 FROM cteView q
						 INNER JOIN cteMarker cm
						 ON q.wRefNo = cm.wRefNo
						 WHERE (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO' OR q.wTranType = 'PO')),
			@pCustIDNo = (SELECT TOP 1 wCustIDNo 
						 FROM cteView q
						 INNER JOIN cteMarker cm
						 ON q.wRefNo = cm.wRefNo
						 WHERE (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO' OR q.wTranType = 'PO'))


	SET @pResult = ISNULL(@pAmount,0) - ISNULL(@pOutStanding,0)

END

GO
