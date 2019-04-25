/****** Script for SelectTopNRows command from SSMS  ******/
--AtRptCounterBalSettleV2Report.cs
--exec [spq].[GetCounterChipCompNo] 26
CREATE PROCEDURE [spq].[GetCounterChipCompNo]
	@pCompNo	INT,
	@pShowtype	varchar(3)
AS
BEGIN
	SET NOCOUNT ON;

  SELECT rc.wCounterChipCode
  FROM dbo.mRollCombo rc
  INNER JOIN dbo.mCompany mc
  ON rc.wLocationGrp = mc.wLocationGrp
  WHERE (mc.wCompNo = @pCompNo OR @pCompNo = 0) 
  AND (rc.wShowType = @pShowtype OR @pShowtype = '')
  GROUP BY rc.wCounterChipCode

END