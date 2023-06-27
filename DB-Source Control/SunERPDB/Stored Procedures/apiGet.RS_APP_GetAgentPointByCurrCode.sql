SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentPointByCurrCode]	
	@pYearMth VARCHAR(6),
	@pAgentCodeIn varchar(14)

	/*
		EXEC [apiGet].[RS_APP_GetAgentPointByCurrCode] '202305',  N'33000000010081'
		EXEC [apiGet].[RS_APP_GetAgentPointByCurrCode]  N'202305', N'33000000010566'
		EXEC [apiGet].[RS_APP_GetAgentPointByCurrCode]  N'202305', N'55000000010268'
	*/
AS
BEGIN
	
	SET NOCOUNT ON;

    ----------------------------------------------------------------------------------------
	EXEC [RollsMary].[spq].[GetAgentPointExp_V2] @pYearMth, @pAgentCodeIn, N'', 0, N''
END
GO
