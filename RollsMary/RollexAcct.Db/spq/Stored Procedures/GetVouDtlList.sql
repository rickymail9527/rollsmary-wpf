CREATE PROCEDURE [spq].[GetVouDtlList]
(
--會計 ->票單查詢
  @pAccCode AS varchar(25),
  @pCompNo AS int,
  @pDeptCode  AS varchar(25),	
  @pYearMth AS nvarchar(6),
  @pEventCode AS NVARCHAR(50),
  @pLocationGrp AS nvarchar(15),
  @pVouId AS int,
  @pSort AS VARCHAR(200)=''	
)
AS
BEGIN
	SET NOCOUNT ON;
	IF ISNULL(@pSort,'')=''
	BEGIN
       SET @pSort = '|wVouId_DESC|' 
    END ;
	WITH cteView AS(
		SELECT  vd.RowID, vd.wVouId,  vd.wRefNo, vd.wBalType, vd.wVouAmt, vd.wCurrCode, vd.wCurrRate, 
                vd.wVouAmtMain,vd.wDeptCode, c.wAcctName, d.wDeptName, (CASE WHEN vd.wCompNo = 0 THEN N'集團' ELSE rc.wCName END) 
                AS wCompName, vd.wVouDtlId, vd.wCompNo, vd.wIsAutoGen, vd.wEventCode, vd.wUpdDt, (CASE WHEN (SELECT COUNT(RowID) FROM dbo.GlVouImage WHERE wVouDtlId = vd.wVouDtlId OR wVouId = vd.wVouId) > 0 THEN 1 ELSE 0 END) AS wIsHaveImage
		FROM    dbo.GlVouDtl AS vd LEFT OUTER JOIN
				dbo.GlVou AS v ON vd.wVouId = v.wVouId LEFT OUTER JOIN
				dbo.GlCoa AS c ON vd.wAcctCode = c.wAcctCode LEFT OUTER JOIN
				dbo.GlDept AS d ON vd.wDeptCode = d.wDeptCode LEFT OUTER JOIN
				dbo.RollsMary_Company AS rc ON vd.wCompNo = rc.wCompNo
		WHERE(@pAccCode = '' OR vd.wAcctCode = @pAccCode) AND 
			(vd.wCompNo = @pCompNo OR @pCompNo = -1) AND
			(vd.wDeptCode = @pDeptCode OR @pDeptCode = 'Empty')AND
			(vd.wVouId = @pVouId OR @pVouId = -1)AND
			(v.wVouYearMth	= @pYearMth OR @pYearMth = '')AND
			(vd.wEventCode = @pEventCode OR @pEventCode = '') AND
			(rc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '') 
	) 
	SELECT *
	FROM cteView AS w	
			ORDER BY 
			CASE WHEN CHARINDEX('|wVouId_DESC|',@pSort) = 1
			THEN wVouId
			END DESC,
			CASE WHEN CHARINDEX('|wVouId|',@pSort) = 1
			THEN wVouId
			END,
			CASE WHEN CHARINDEX('|wCompName_DESC|',@pSort) = 1
			THEN wCompName
			END DESC,
			CASE WHEN CHARINDEX('|wCompName|',@pSort) = 1
			THEN wCompName
			END,
			CASE WHEN CHARINDEX('|wEventCode_DESC|',@pSort) = 1
			THEN wEventCode
			END DESC,
			CASE WHEN CHARINDEX('|wEventCode|',@pSort) = 1
			THEN wEventCode
			END,
			CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort) = 1
			THEN wUpdDt
			END DESC,
			CASE WHEN CHARINDEX('|wUpdDt|',@pSort) = 1
			THEN wUpdDt
			END,--More than one
			CASE WHEN CHARINDEX('|wVouId_DESC|',@pSort) > 1
			THEN wVouId
			END DESC,
			CASE WHEN CHARINDEX('|wVouId|',@pSort) > 1
			THEN wVouId
			END,
			CASE WHEN CHARINDEX('|wCompName_DESC|',@pSort) > 1
			THEN wCompName
			END DESC,
			CASE WHEN CHARINDEX('|wCompName|',@pSort) > 1
			THEN wCompName
			END,
			CASE WHEN CHARINDEX('|wEventCode_DESC|',@pSort) > 1
			THEN wEventCode
			END DESC,
			CASE WHEN CHARINDEX('|wEventCode|',@pSort) > 1
			THEN wEventCode
			END,
			CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort) > 1
			THEN wUpdDt
			END DESC,
			CASE WHEN CHARINDEX('|wUpdDt|',@pSort) > 1
			THEN wUpdDt
			END
 		 
END