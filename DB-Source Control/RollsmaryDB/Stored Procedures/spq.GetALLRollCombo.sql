SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetALLRollCombo]
AS
BEGIN
	SET NOCOUNT ON;;

	SELECT mc.wCompNo,
	     rc.wLocationGrp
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
		,rc.wCompNoAvailable
	FROM mRollCombo rc
	 INNER JOIN dbo.mCompany mc
		ON mc.wLocationGrp = rc.wLocationGrp

END



GO
