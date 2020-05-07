SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [dbo].[fnCounterExcludeLineGrp_Ym]
(
	/*
		select * from fnCounterExcludeLineGrp_Ym(10,'201410')
		select * from fnCounterExcludeLineGrp_Ym(21,'201410')
	*/
    @pCompNo INT,
	@pCageCodeIn VARCHAR(14),
    @pYearMth varchar(6)
)
RETURNS @sList TABLE
(
    rAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	DECLARE @sLineGrp				NVARCHAR(10)
	DECLARE @sLineGrpCount			INT
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)

	SET @sCounterExcludeLineGrp = ISNULL((SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										  WHERE g.wLineGrp = '' AND g.wCompNo = @pCompNo AND g.wCageCodeIn = @pCageCodeIn
										  And (g.wEffectYearMth <= @pYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @pYearMth))), '');

	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO @sList(rAgentCodeIn)
			SELECT wAgentCodeIn 
				FROM mAgent ag
				INNER JOIN (SELECT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
				--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
				--		Or wViewGrp IN (SELECT item FROM dbo.fnSplit(@sCounterExcludeLineGrp,','))
	END

    RETURN;
END


GO
