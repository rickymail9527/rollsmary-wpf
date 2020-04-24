SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingUsrLst] (
/*
	[apiGet].[SUNMD_GetAgentDatingUsrLst] 99000000010002,'zh-TW'

*/
	@pContactTranRid			BIGINT,
	@pLangCd					VARCHAR(30) = 'zh-TW'
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT   
		ctu.RowID ,
        ctu.wContactTranRid ,
        ctu.wUsrRid ,
        CASE WHEN @pLangCd = 'en-GB' THEN u_ctu.wName
			ELSE u_ctu.wCName
        END AS wUsrName ,
        CASE WHEN @pLangCd = 'en-GB' THEN c.wEName
            ELSE c.wCName
        END AS wCompName ,
        c.wCompNo,
        ctu.wDeptCd ,
        lu.wTitle AS wDeptName ,
        ctu.wStatus ,
        ctu.wCrtDt ,
        ctu.wCrtBy ,
        CASE WHEN @pLangCd = 'en-GB' THEN u_cb.wName
          ELSE u_cb.wCName
        END AS wCrtByName ,
        ctu.wUpdDt ,
        ctu.wUpdBy ,
        CASE WHEN @pLangCd = 'en-GB' THEN u.wName
          ELSE u.wCName
        END AS wUpdByName
        FROM CRM.dbo.eContactTranUsr ctu
        LEFT JOIN dbo.mUsr u ON u.RowID = ctu.wUpdBy
        LEFT JOIN dbo.mUsr u_cb ON u_cb.RowID = ctu.wCrtBy
        LEFT JOIN dbo.mUsr u_ctu ON u_ctu.RowID = ctu.wUsrRid
        LEFT JOIN dbo.mCompany c ON c.wCompNo = u_ctu.wCompNo
        LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'DEPARTMENT'
			AND lu.wLangCd = @pLangCd
            AND lu.wCode = ctu.wDeptCd
        WHERE    ctu.wContactTranRid = @pContactTranRid
END
GO
