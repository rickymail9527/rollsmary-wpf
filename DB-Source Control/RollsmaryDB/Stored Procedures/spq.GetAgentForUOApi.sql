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
		wCName,
		wEName,
		wSex,
		wNationality,
		wBirthDate,
		wIDNo,
		wIDType,
		wStatus
	FROM
		mAgent
	where
		wAgentCodeIn = @pAgentCodeIn
	
END

GO
