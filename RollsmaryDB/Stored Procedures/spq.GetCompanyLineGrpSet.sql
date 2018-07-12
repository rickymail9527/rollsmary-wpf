SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompanyLineGrpSet]
AS
BEGIN
	/*
		----------------------------------------------------------
		-- RollsMary 外線設定

		Basic SP for Get mCompanyLineGrpSet.

		--------------------------------------------------------
		Sample:
		EXEC [spq].[GetCompanyLineGrpSet]

		SELECT @pErrCode, @pErrMsg

	*/
	SET NOCOUNT ON;

	SELECT
		mclgs.RowID,
		mclgs.wCompNo,
		mclgs.wCageCodeIn,
		mclgs.wType,
		mclgs.wLineGrp,
		mclgs.wGroupID,
		mclgs.wEffectYearMth,
		mclgs.wExpireYearMth
	FROM
		dbo.mCompanyLineGrpSet mclgs
		
END
GO
