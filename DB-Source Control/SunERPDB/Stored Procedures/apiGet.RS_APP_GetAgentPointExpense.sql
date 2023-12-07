SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentPointExpense]
    @pYearMth VARCHAR(6),
    @pAgentCodeIn VARCHAR(14),
	@pErrCode  INT OUTPUT
	,@pErrMsg nvarchar(2000) output

/*
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentPointExpense] '202305',  N'33000000010081', '', ''
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentPointExpense]  N'202305', N'33000000010566', '', ''
		EXEC [SUNERP].[apiGet].[RS_APP_GetAgentPointExpense]   N'202305', N'55000000010268', '', ''
	*/
AS
BEGIN

    SET NOCOUNT ON;
    --DECLARE @pErrCode INT
            --,@pErrMsg NVARCHAR(2000);
    ----------------------------------------------------
    EXEC [RollsMary].[spq].[GetAgentPointExp_V2] @pYearMth,
                                                 @pAgentCodeIn,
                                                 N'',
												 @pErrCode OUTPUT,
                                                 @pErrMsg OUTPUT;
                                                 --@pRtnCode=@pErrCode OUTPUT,
                                                 --@pErrMessage=@pErrMsg OUTPUT;
												 --SELECT @pErrCode, @pErrMsg
	

END;
GO
