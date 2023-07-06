SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[SeteChipIntTmp_Hold_INT_Update] (
	/*
		[util].[SeteChipIntTmp_Hold_INT_Update] '10000000010112' , '202012'
	*/
	@pAgentCodeIn	VARCHAR(14),
	@pYearMth		VARCHAR(6)
)



AS
BEGIN
	SET NOCOUNT ON
	DECLARE @sCount INT = 0;

	/* Checking */

	IF (SELECT COUNT(*) FROM RollsMary.dbo.mAgent ma WHERE @pAgentCodeIn = ma.wAgentCodeIn) <= 0
	BEGIN
		PRINT('Error: AgentCodeIn Not Found ');
	END

	/* End Checking */

	IF (SELECT COUNT(*) FROM SUNERP.dbo.AgentChipIntType acit WHERE acit.ChipIntType = 'EXPIRE_INT' AND acit.YearMth = @pYearMth AND acit.AgentCodeIn = @pAgentCodeIn) >= 1
	BEGIN
			
			SET @sCount = (SELECT Count (*) FROM RollsMary.dbo.eChipIntTmp ecit
							WHERE ecit.wRecType = 'HOLD_INT' AND ecit.wStatus = 'O' AND (ecit.wYear + ecit.wMonth) < @pYearMth AND ecit.wAgentCodeIn = @pAgentCodeIn)

			IF (@sCount > 0)
			BEGIN
				UPDATE RollsMary.dbo.eChipIntTmp
				SET wStatus = 'C'
				WHERE wRecType = 'HOLD_INT' AND wStatus = 'O' AND (wYear + wMonth) < @pYearMth AND wAgentCodeIn = @pAgentCodeIn
			END
			
			PRINT('Info:' + @pAgentCodeIn + ' ' + @pYearMth +' eChipIntTmp Update Record Count: ' + CONVERT(VARCHAR(MAX),@sCount));

	END
	ELSE
	BEGIN
		PRINT('Info: '+ @pAgentCodeIn + ' ' + @pYearMth  + ' AgentChipIntType EXPIRE_INT Not Found ');
	END



END


GO
