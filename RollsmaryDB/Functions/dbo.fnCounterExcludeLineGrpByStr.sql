SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnCounterExcludeLineGrpByStr]
(
	/*
		select * from fnCounterExcludeLineGrpByStr('10')
		select * from fnCounterExcludeLineGrpByStr('10,21')
	*/
    @pCompanies NVARCHAR(200)
)
RETURNS @sList TABLE
(
    rAgentCodeIn VARCHAR(14),
    rCompNo		 INT
)
AS
BEGIN
	DECLARE @sLineGrp				NVARCHAR(10)
	DECLARE @sLineGrpCount			INT
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)
	DECLARE @sExcludeLineGrp		NVARCHAR(50)
	DECLARE @sCompNo				INT

	DECLARE Cur_1 CURSOR READ_ONLY FOR
		(SELECT wCompNo, wCounterExcludeLineGrp FROM mCompanyLineGrp g 
			WHERE g.wLineGrp = '' AND g.wCompNo IN (SELECT item FROM dbo.fnSplit(@pCompanies,','))
				And g.wExpireYearMth = '' And wCounterExcludeLineGrp <> '')
	
	OPEN Cur_1
	FETCH NEXT FROM Cur_1 INTO @sCompNo,@sExcludeLineGrp
	WHILE (@@FETCH_STATUS = 0)
	BEGIN	
		IF RTRIM(@sExcludeLineGrp) <> ''
		BEGIN
			INSERT INTO @sList(rAgentCodeIn,rCompNo)
				SELECT wAgentCodeIn,@sCompNo 
				FROM mAgent ag
				INNER JOIN (SELECT item as wLineGrp FROM dbo.fnSplit(@sExcludeLineGrp,',')) as ex on ex.wLineGrp In (ag.wLineGrp, ag.wViewGrp)
				--WHERE wLineGrp IN (SELECT item FROM dbo.fnSplit(@sExcludeLineGrp,','))
				--		Or wViewGrp IN (SELECT item FROM dbo.fnSplit(@sExcludeLineGrp,','))
		END
		FETCH NEXT FROM Cur_1 INTO  @sCompNo,@sExcludeLineGrp
	END	
	CLOSE Cur_1
	DEALLOCATE Cur_1

    RETURN;
END


GO
