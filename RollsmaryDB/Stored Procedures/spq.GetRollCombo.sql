SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name : Mark>
-- Create date: <Create Date,, 15/06/2015>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetRollCombo]
	@pCompNo INT = 0
AS
BEGIN
	SET NOCOUNT ON;;

	SELECT mc.wCompNo
		,rc.wLocationGrp
		,rc.wPlayType
		,rc.wChipCode
		,rc.wCurrCode
		,rc.wShowType
		,rc.wCounterChipCode
		,rc.wIOUCurrCode
		,rc.wRollComboCName
		,rc.wRollComboEName
		,rc.wRollCombo
		,rc.wSettleCurrCode
	FROM mRollCombo rc
	INNER JOIN dbo.mCompany mc
		ON mc.wLocationGrp = rc.wLocationGrp
	WHERE mc.wCompNo = @pCompNo
	AND (rc.wCompNoAvailable LIKE '%' + CONVERT(VARCHAR(10),@pCompNo) + '%'
	OR rc.wCompNoAvailable = '')

END
GO
