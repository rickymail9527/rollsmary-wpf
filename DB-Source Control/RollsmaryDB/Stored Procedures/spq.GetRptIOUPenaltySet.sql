SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptIOUPenaltySet] (
	/*
		From  Wcf.Views.cs.GetVwIOUPenaltySet   &  IOUPenaltySetLst.xaml.cs
		版面: 罰息設定管理

		exec [spq].[GetRptIOUPenaltySet] N'', N'QQ', '', '', 'mac01'
	*/
	@pLineGrp AS NVARCHAR(10),
	@pShareGroup AS NVARCHAR(10),
	@pAgentCodeIn_Share AS VARCHAR(14),
	@pAgentCodeIn AS VARCHAR(14),
	@pCompLocationGrp AS VARCHAR(15)
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pShareGroup = ISNULL(@pShareGroup, '');
	SET @pAgentCodeIn_Share = ISNULL(@pAgentCodeIn_Share, '');
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pCompLocationGrp = ISNULL(@pCompLocationGrp, '');

	WITH cteAllIOUPenaltySet AS (
	   SELECT
		  eips.RowID, eips.wCompNo, eips.wCageCodeIn, eips.wCurDateTime, eips.wAgentCodeIn_Group, eips.wAgentCodeIn_Share, eips.wCreditDay_Share,
		  eips.wPenaltyRate_Share, eips.wAgentCodeIn, eips.wCreditDay, eips.wPenaltyRate, eips.wType, eips.wStatus, eips.wRemark, eips.wUpdBy, eips.wUpdDt,
		  eips.wCurrCode, eips.wRollSource
	   FROM dbo.eIOUPenaltySet AS eips
	--    UNION ALL
	--    SELECT
	-- 	  vips.RowID, vips.wCompNo, vips.wCageCodeIn, vips.wCurDateTime, vips.wAgentCodeIn_Group, vips.wAgentCodeIn_Share, vips.wCreditDay_Share,
	-- 	  vips.wPenaltyRate_Share, vips.wAgentCodeIn, vips.wCreditDay, vips.wPenaltyRate, vips.wType, vips.wStatus, vips.wRemark, vips.wUpdBy, vips.wUpdDt,
	-- 	  vips.wCurrCode, vips.wRollSource
	--    FROM arch.vwIOUPenaltySet AS vips
     )
	SELECT s.RowID,
		s.wCompNo,
		mc.wLocationGrp AS wCompLocationGrp,
		mc.wLocation AS wCompLocation,
		s.wCageCodeIn,
		s.wCurDateTime,
		s.wAgentCodeIn_Group,
		s.wAgentCodeIn_Share,
		(
			CASE WHEN s.wAgentCodeIn_Share IS NULL
					OR s.wAgentCodeIn_Share = '' THEN NULL ELSE s.wCreditDay_Share END
			) AS wCreditDay_Share,
		(
			CASE WHEN s.wAgentCodeIn_Share IS NULL
					OR s.wAgentCodeIn_Share = '' THEN NULL ELSE s.wPenaltyRate_Share END
			) AS wPenaltyRate_Share,
		s.wAgentCodeIn,
		s.wCreditDay,
		s.wPenaltyRate,
		s.wType,
		s.wStatus,
		s.wRemark,
		s.wUpdBy,
		s.wUpdDt,
		a1.wAgentCode AS wShareGroup,
		a1.wAgentCode_Old AS wShareGroup_Old,
		a2.wAgentCode AS wShare,
		a2.wCName AS wShareCName,
		a2.wAgentCode AS wShareEName,
		a3.wAgentCode AS wAgentCode,
		a3.wCName AS wAgentCName,
		a3.wAgentCode AS wAgentEName,
		a3.wAgentCode_Display AS wAgentCode_Display,
		u.wCName AS wUserCName,
		a1.wLineGrp
	FROM cteAllIOUPenaltySet s
	LEFT JOIN mAgent a1
		ON a1.wAgentCodeIn = s.wAgentCodeIn_Group
	LEFT JOIN mAgent a2
		ON a2.wAgentCodeIn = s.wAgentCodeIn_Share
	LEFT JOIN mAgent a3
		ON a3.wAgentCodeIn = s.wAgentCodeIn
	LEFT JOIN mUsr u
		ON u.RowID = s.wUpdBy
	LEFT JOIN dbo.mCompany mc
		ON s.wCompNo = mc.wCompNo
	WHERE (
			@pLineGrp = ''
			OR a1.wLineGrp = @pLineGrp
			)
		AND s.wStatus = 'O'
		AND (
			@pCompLocationGrp = ''
			OR mc.wLocationGrp = @pCompLocationGrp
			)
		AND (
			@pShareGroup = ''
			OR a1.wAgentCode = @pShareGroup
			OR a1.wAgentCode_Old = @pShareGroup
			)
		AND (
			@pAgentCodeIn_Share = ''
			OR s.wAgentCodeIn_Share = @pAgentCodeIn_Share
			)
		AND (
			@pAgentCodeIn = ''
			OR s.wAgentCodeIn = @pAgentCodeIn
			)
	ORDER BY wShareGroup,
		wType,
		wShare,
		wAgentCode
END
GO
