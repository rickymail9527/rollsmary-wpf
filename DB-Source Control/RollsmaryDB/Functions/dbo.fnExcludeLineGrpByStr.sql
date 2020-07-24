SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnExcludeLineGrpByStr]
(
	/*
		Select * from fnExcludeLineGrpByStr('10', '201410')
		Select * from fnExcludeLineGrpByStr('10,21', '201410')
	*/
    @pCompanies NVARCHAR(200),
    @pYearMth varchar(6)
)
RETURNS @sList TABLE
(
    rLineGrp	NVARCHAR(10)
)
AS
BEGIN
	DECLARE @sLineGrp				NVARCHAR(10)
	DECLARE @sLineGrpCount			INT
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	DECLARE @sExcludeLineGrp		NVARCHAR(50)
	DECLARE @sCompNo				INT

	DECLARE Cur_1 CURSOR READ_ONLY FOR
		(SELECT wCounterExcludeLineGrp FROM mCompanyLineGrp g 
			WHERE g.wLineGrp = '' AND g.wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))
				And (g.wEffectYearMth <= @pYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @pYearMth))
				And wCounterExcludeLineGrp <> '')		
	
	OPEN Cur_1
	FETCH NEXT FROM Cur_1 INTO @sExcludeLineGrp
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		IF RTRIM(@sExcludeLineGrp) <> ''
		BEGIN
			INSERT INTO @sList(rLineGrp)
			SELECT item FROM dbo.fnSplit(@sExcludeLineGrp,',')
		END
		FETCH NEXT FROM Cur_1 INTO @sExcludeLineGrp
	END	
	CLOSE Cur_1
	DEALLOCATE Cur_1

    RETURN;
END


GO
