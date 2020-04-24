SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRActionVerifyRequestByRowID]
(
	/*

			版面: 查數易 --> 認證 --> IVR認證 --> 語音行動認證
			Remark: 

			exec [spq].[GetIVRActionVerifyRequestByRowID] 10000000010001
	*/
	@pRowID	BIGINT
)
AS
BEGIN
    BEGIN
        SET NOCOUNT ON;
    
        SELECT iavr.RowID, iavr.wCurDateTime, iavr.wAgentCodeIn, iavr.wTelExt_In, iavr.wGuid, iavr.wLang, iavr.wIsTeleBet, iavr.wStatus, 
			   iavr.wUpdBy, iavr.wUpdDt, ma.wAgentCode, ma.wAgentCode_Old, ma.wCName AS wAgentCName, ma.wAgentCode_Display,
			   mu.wCName AS wUpdCName
		FROM dbo.eIVRActionVerifyRequest iavr
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = iavr.wAgentCodeIn
		LEFT JOIN dbo.mUsr mu ON mu.RowID = iavr.wUpdBy      
		WHERE iavr.RowID = @pRowID
    END;
END

GO
