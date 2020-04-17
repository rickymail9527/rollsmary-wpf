SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingParticipantLst] (
/*
	[apiGet].[SUNMD_GetAgentDatingParticipantLst] 99000000010000,'zh-TW'

*/
	@pContactTranRid			BIGINT,
	@pLangCd					VARCHAR(30) = 'zh-TW'
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT   
		ctp.RowID ,
		ctp.wContactTranRid ,
        ctp.wAgentCodeIn ,
        a.wAgentCode_Display ,
        CASE WHEN @pLangCd = 'en-GB' THEN a.wEName
			ELSE a.wCName
        END AS wAgentName ,
        ctp.wParticipated ,
        ctp.wStatus ,
        ctp.wCrtDt ,
        ctp.wCrtBy ,
        CASE WHEN @pLangCd = 'en-GB' THEN u_cb.wName
			ELSE u_cb.wCName
        END AS wCrtByName ,
        ctp.wUpdDt ,
        ctp.wUpdBy ,
        CASE WHEN @pLangCd = 'en-GB' THEN u.wName
			ELSE u.wCName
        END AS wUpdByName
        FROM     CRM.dbo.eContactTranParticipant ctp
        LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ctp.wUpdBy
        LEFT JOIN RollsMary.dbo.mUsr u_cb ON u_cb.RowID = ctp.wCrtBy
        LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = ctp.wAgentCodeIn
        WHERE    ctp.wContactTranRid = @pContactTranRid
END










GO
