SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPlaceExcludeLineGrp] (
	/*
		版面：場面管理,報表:場面客人報表, 上/下數 > 場面管理,場面管理 (輸嬴數)
		Remark:
		exec [spq].[GetPlaceExcludeLineGrp] 10,'1000000001','',''
	*/
	@pCompNo INT
	,@pCageCodeIn varchar(14)
	,@pLineGrp nvarchar(10)
	,@pYearMth varchar(6)
	)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT wPlaceExcludeLineGrp
	FROM [dbo].[mCompanyLineGrp]
	WHERE wLineGrp = @pLineGrp
		AND wCompNo = @pCompNo
		AND (ISNULL(@pCageCodeIn,'') = '' OR wCageCodeIn = @pCageCodeIn)
		AND (
			(
				@pYearMth = ''
				AND wExpireYearMth = ''
				)
			OR (
				@pYearMth <> ''
				AND (
					@pYearMth >= wEffectYearMth
					AND (
						wExpireYearMth = ''
						OR wExpireYearMth >= @pYearMth
						)
					)
				)
			)
END



GO
