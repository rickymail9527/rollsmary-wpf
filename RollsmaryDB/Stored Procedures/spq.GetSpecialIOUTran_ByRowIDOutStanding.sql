SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTran_ByRowIDOutStanding]
/*
	Date : 2016-07-15
	Page : BasePrint Function (GetIOUTran_Base_PrintData)
	版面: 綜合理財, 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
*/
	@pRowID	 BIGINT,
	@pRefNo	 VARCHAR(15),
	@pBorrower	NVARCHAR(30) OUTPUT,
	@pResult DECIMAL(18,2) OUTPUT
AS
BEGIN
	DECLARE @pDateTime		AS DATETIME2, 
			@pOutStanding	AS DECIMAL(18,2),
			@pAmount		AS DECIMAL(18,2),
			@pGuid			AS VARCHAR(30)
	
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCurDateTime FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCurDateTime FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT TOP 1 @pDateTime=iou.wCurDateTime	
	FROM    cteAllSpecialIOUTran AS iou
	WHERE iou.RowID = @pRowID;
	--q => q.wRefNo == pRefNo && q.wCurDateTime <= pDateTime && (q.wTranType != "CIO" && q.wTranType != "SO" && q.wTranType != "IO")

	-- Change for Multi Marker 2016-07-18
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wGuid, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wGuid, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT @pGuid = wGuid FROM cteAllSpecialIOUTran WHERE wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O'

	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wGuid, wAmount, wTranType, wCurDateTime, wAgentCodeIn, wCustomerRid FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wGuid, wAmount, wTranType, wCurDateTime, wAgentCodeIn, wCustomerRid FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),cteMarker AS (
		SELECT wRefNo FROM cteAllSpecialIOUTran WHERE wGuid = @pGuid OR (ISNULL(@pGuid,'') = '' AND wRefNo = @pRefNo AND RIGHT(wTranType,1) = 'O')
	),cteView AS(
		SELECT  iou.RowID,iou.wAmount,iou.wRefNo,iou.wCurDateTime,iou.wTranType,ISNULL(mc.wCustCName, '') AS wBorrower
		FROM    cteAllSpecialIOUTran AS iou INNER JOIN
				dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	)
	SELECT @pOutStanding = (SELECT SUM(wAmount)
							FROM cteView q
							INNER JOIN cteMarker cm
							ON q.wRefNo = cm.wRefNo
							-- 如果綜合同時還多單...回單時間有誤差
							WHERE wCurDateTime <= DATEADD(SECOND,15,@pDateTime) AND 
							(q.wTranType <> 'CIO' AND q.wTranType <> 'SO' AND q.wTranType <> 'IO')),
			@pAmount = (SELECT SUM(wAmount) 
						FROM cteView q
						INNER JOIN cteMarker cm
						ON q.wRefNo = cm.wRefNo
						WHERE (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO')),
			@pBorrower = (SELECT TOP 1 wBorrower 
						 FROM cteView q
						 INNER JOIN cteMarker cm
						 ON q.wRefNo = cm.wRefNo
						 WHERE (q.wTranType = 'CIO' OR q.wTranType = 'SO' OR q.wTranType = 'IO'))

	SET @pResult = ISNULL(@pAmount,0) - ISNULL(@pOutStanding,0)

END

GO
