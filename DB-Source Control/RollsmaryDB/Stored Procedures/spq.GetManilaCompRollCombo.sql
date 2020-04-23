SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name : Mark>
-- Create date: <Create Date,, 15/06/2015>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetManilaCompRollCombo]
	/*
		exec spq.GetManilaCompRollCombo 10
		exec spq.GetManilaCompRollCombo 30
		exec spq.GetManilaCompRollCombo 33
	*/
	@pCompNo INT = 0
AS
BEGIN
	SET NOCOUNT ON;;

	WITH cteRollingCombo
	AS (
		SELECT rc.wChipCode,
			rc.wCurrCode,
			mc.wCompNo,
			rc.wPlayType,
			rc.wShowType
		FROM mRollCombo rc
		LEFT JOIN dbo.mCompany mc
			ON rc.wLocationGrp = mc.wLocationGrp
		WHERE (mc.wCompNo = @pCompNo OR @pCompNo = 0)
		GROUP BY rc.wChipCode,
			rc.wCurrCode,
			wCompNo,
			rc.wPlayType,
			rc.wShowType
		)
	SELECT 
		ROW_NUMBER() over (ORDER BY cte.wCurrCode) AS RowID,
		cte.wChipCode,
		cte.wCurrCode,
		cte.wChipCode + '|' + cte.wCurrCode AS wRollCombo,
		isnull(mc.wCName, '') + N'賭' + isnull(mc2.wCName, '') AS wRollComboCName,
		cte.wCompNo,
		cte.wPlayType,
		cte.wShowType
	FROM cteRollingCombo cte
	LEFT JOIN dbo.mChip mc
		ON cte.wChipCode = mc.wChipCode
			AND mc.wCompNo = cte.wCompNo
			AND mc.wStatus = 'A'
	LEFT JOIN dbo.mCurrency mc2
		ON cte.wCurrCode = mc2.wCurrCode
END


GO
