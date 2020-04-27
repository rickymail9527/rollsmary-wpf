SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysURL_SUNPBX]
(
    /*
	Remark:	根據wItemCode, wCompNo , wLocationGrp 獲取 [dbo].[mSysTable]的wValue

	EXEC [spq].[GetSysURL_SUNPBX] 'CISCO_CLICK_TO_CALL_URL' , 30
	*/
    @pItemCode VARCHAR(50),
	@pCompNo INT
)
AS
BEGIN
	DECLARE
	@sItemCode VARCHAR(50) = @pItemCode,
	@sCompNo INT = @pCompNo,
	@sLocationGrp VARCHAR(15) = ''
	
	SELECT 
	@sLocationGrp = mc.wLocationGrp
	FROM RollsMary.dbo.mCompany mc
	WHERE mc.wCompNo = @sCompNo

	 ;WITH cteSysTable AS (
		SELECT
		RowID,
		wCompNo AS CompNo,
		wItemCode AS ItemCode,
		wDesc AS ItemDesc,
		wValue AS ItemValue,
		mst.wLocationGrp AS LocationGrp
		FROM RollsMary.dbo.mSysTable mst
		WHERE 
		mst.wItemCode = @sItemCode
	),cteCount AS(
		SELECT 
		COUNT(*) AS recCount
		FROM
		cteSysTable cst
		WHERE cst.CompNo = @sCompNo 
	)
	SELECT
	cst.RowID,
    cst.ItemCode,
    cst.ItemDesc,
    cst.ItemValue
	FROM cteSysTable cst, cteCount cc
	WHERE 
	( cst.CompNo = @sCompNo
	or
	cst.LocationGrp = CASE WHEN cc.recCount = 0 THEN @sLocationGrp ELSE NULL END) -- 用compNo去搵, 搵唔到就睇LocationGrp

END;
GO
