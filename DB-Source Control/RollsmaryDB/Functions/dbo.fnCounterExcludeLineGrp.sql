SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnCounterExcludeLineGrp]
(
	/*
		Select * from fnCounterExcludeLineGrp(10)
		Select * from fnCounterExcludeLineGrp(21)
	*/
    @pCompNo INT,
	@pCageCodeIn VARCHAR(14) = '' -- mod by Ivan Tsang 28/2/2017
)
RETURNS @sList TABLE
(
    rAgentCodeIn VARCHAR(14) PRIMARY KEY
)
AS
BEGIN
	DECLARE @sLineGrp				NVARCHAR(10)
	DECLARE @sLineGrpCount			INT
	DECLARE @sCounterExcludeLineGrp	NVARCHAR(MAX)

	SET @sCounterExcludeLineGrp = ISNULL((SELECT Distinct wCounterExcludeLineGrp FROM mCompanyLineGrp g 
										 WHERE g.wLineGrp = '' 
										 AND g.wCompNo = @pCompNo 
										 AND g.wCageCodeIn = @pCageCodeIn
										 AND g.wExpireYearMth =''),'')	

	IF RTRIM(@sCounterExcludeLineGrp) <> ''
	BEGIN
		INSERT INTO @sList(rAgentCodeIn)

			SELECT wAgentCodeIn 
				FROM mAgent ag (NOLOCK)
				INNER JOIN dbo.fnSplit(@sCounterExcludeLineGrp,',') as ex on ex.item = ag.wLineGrp --In (ag.wLineGrp, ag.wViewGrp)
            GROUP BY
            	ag.wAgentCodeIn
			UNION ALL
			SELECT wAgentCodeIn 
				FROM mAgent ag (NOLOCK)
				INNER JOIN dbo.fnSplit(@sCounterExcludeLineGrp,',') as ex on ex.item = ag.wViewGrp --In (ag.wLineGrp, ag.wViewGrp)
            GROUP BY
            	ag.wAgentCodeIn
	END

    RETURN;
END


GO
