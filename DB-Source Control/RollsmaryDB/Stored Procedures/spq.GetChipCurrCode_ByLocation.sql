SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipCurrCode_ByLocation] 
(
   /*
     版面: 佣金设定V2,新增get下拉貨幣，OP#29498
 	2020-06-09_11:53:10  佣金設定V2->新增->地區要傳 LocationGrp
	 exec [spq].[GetChipCurrCode_ByLocation]  'mac01'
	
   */
	@pLocationGrp VARCHAR(15)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mc.wLocationGrp, rc.wCurrCode FROM dbo.mRollCombo rc
		INNER JOIN mChip mch ON rc.wChipCode=mch.wChipCode AND rc.wLocationGrp = rc.wLocationGrp
		INNER JOIN dbo.mCompany mc ON mch.wCompNo = mc.wCompNo
		WHERE mch.wStatus = 'A' AND rc.wShowType IN ('', 'E') AND (rc.wPlayType = 'LIVE' OR rc.wPlayType = '')
		   AND (ISNULL(@pLocationGrp,'') = '' OR mc.wLocationGrp = @pLocationGrp)
		GROUP BY mc.wLocationGrp, rc.wCurrCode
END
GO
