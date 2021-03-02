SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineCageIOUDetail]
(

	@pCompNo			AS int,
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1

)
AS
BEGIN
	SET NOCOUNT ON; 
	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END 

	;WITH cteAllIOUTran AS (
		  SELECT RowID, wDate, wCompNo, wCurrCode, wAmount, wCurDateTime, wRefNo, wStatus, wCreditDay, wIOUType, wAgentCodeIn, wCustomerRid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wDate, wCompNo, wCurrCode, wAmount, wCurDateTime, wRefNo, wStatus, wCreditDay, wIOUType, wAgentCodeIn, wCustomerRid FROM arch.vwIOUTran AS vit
	),
	cteView
	AS(


		SELECT  iou.RowID,
				--a.wAgentCode,
				a.wAgentCode_Old as wAgentCode,
				ISNULL(mc.wCustCName, '') AS wBorrower,iou.wDate,a.wLineGrp,iou.wCompNo, iou.wCurrCode, iou.wAmount,
				iou.wCurDateTime,iou.wRefNo,iou.wStatus,iou.wCreditDay,iou.wIOUType
		FROM  cteAllIOUTran AS iou INNER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	),tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY 
							v.wAgentCode,							
							v.wBorrower,v.wDate DESC) AS wRowNum,v.*
			FROM cteView AS v
			WHERE v.wLineGrp = 'V' AND (v.wCompNo= @pCompNo)
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wAgentCode, wBorrower, wCurrCode, wAmount, wDate, wCurDateTime, wRefNo, 
		   Case when wStatus = 'O' then DATEDIFF(day,wCurDateTime,Dateadd(HOUR, 8, getutcdate())) - wCreditDay else 0 end AS wDayPassed, 
		   wCreditDay,wIOUType, wStatus ,tCount.wRecordCount
	FROM tResult, tCount
	--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
	ORDER BY wRowNum
	OFFSET (@pPageNo-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
