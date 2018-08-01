SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name : Mark>
-- Create date: <Create Date,, 15/06/2015>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[spqGetManilaCompRollCombo]
	/*
		exec spqGetManilaCompRollCombo 10
		exec spqGetManilaCompRollCombo 30
		exec spqGetManilaCompRollCombo 33
	*/
	@pCompNo INT
AS
BEGIN
	SET NOCOUNT ON;;

	WITH cteRollingCombo
	AS (
		SELECT 
			distinct
			vmrc.wChipCode,
			vmrc.wCurrCode
		FROM vwManilaRollCombo vmrc
		LEFT JOIN dbo.mCompany mc
			ON vmrc.wLocationGrp = mc.wLocationGrp
		WHERE mc.wCompNo = @pCompNo
			and (vmrc.wLocationGrp = 'philip01' or vmrc.wLocationGrp = 'philip02')
		GROUP BY vmrc.wChipCode,
			vmrc.wCurrCode
		)
	SELECT 
		ROW_NUMBER() over (ORDER BY cte.wCurrCode) AS RowID,
		cte.wChipCode,
		cte.wCurrCode,
		cte.wChipCode + '|' + cte.wCurrCode AS wRollCombo,
		isnull(mc.wCName, '') + N'賭' + isnull(mc2.wCName, '') AS wRollComboCName
	FROM cteRollingCombo cte
	LEFT JOIN dbo.mChip mc
		ON cte.wChipCode = mc.wChipCode
			AND mc.wCompNo = @pCompNo
			AND mc.wStatus = 'A'
	LEFT JOIN dbo.mCurrency mc2
		ON cte.wCurrCode = mc2.wCurrCode
END


GO
