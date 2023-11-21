SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentForUOApi]
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON;


	SELECT
		RowId,
		wAgentCodeIn,
		wType,
		wAgentCode,
		wCName = LEFT(wCName,1) + REPLICATE ('?', LEN(wCName) - 1),
		wEName = LEFT(wEName,1) + REPLICATE ('?', LEN(wEName) - 1),
		wSex,
		wNationality,
		wBirthDate,
		wIDNo = '?',
		wIDType,
		wStatus
	FROM
		mAgent
	where
		wAgentCodeIn = @pAgentCodeIn
	
END

GO
