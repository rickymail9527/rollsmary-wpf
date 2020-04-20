SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetAgentDatingTaskSheetLst] (
/*
	[apiGet].[SUNMD_GetAgentDatingTaskSheetLst] 99000000010000,'zh-TW'

*/
	@pContactTranRid			BIGINT,
	@pLangCd					VARCHAR(30) = 'zh-TW'
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT   
			ts.RowID ,
            ts.wCompNo ,
            CASE WHEN @pLangCd = 'en-GB' THEN c.wEName
                ELSE c.wCName
            END AS wCompName ,
            ts.wCounterRid ,
            ts.wDeptCd ,
			lu.wTitle AS wDeptName ,
            ts.wUsrRid ,
			CASE WHEN @pLangCd = 'en-GB' THEN usr.wName
                    ELSE usr.wCName
            END AS wUsrName ,
            ts.wDate ,
            ts.wTaskType ,
            ts.wSubTaskType ,
            ts.wIsInhouse ,
            ts.wContent ,
            ts.wRemark ,
            ts.wRelateAgentCodeIn ,
            ts.wRelatedType ,
            ts.wRelatedRid ,
            ts.wHasDoc ,
            ts.wStatus ,
            ts.wCrtDt ,
            ts.wUpdDt ,
			ts.wCrtBy,
			ts.wUpdBy,
            wTaskTypeTitle = tst.wTitle ,
            wSubTaskTypeTitle = tstSub.wTitle ,
            CASE WHEN @pLangCd = 'en-GB' THEN uusr.wName
			ELSE uusr.wCName
            END AS wUpdByName ,
            CASE WHEN @pLangCd = 'en-GB' THEN crusr.wName
                    ELSE crusr.wCName
            END AS wCrtByName ,
            ts.wTaskSheetStatus ,
            sc.wName AS wServiceCounterName, 
            rAgent.wAgentCode_Display AS wReqAgentCode_Display,
			CASE WHEN @pLangCd = 'en-GB' THEN rAgent.wEName
			ELSE rAgent.wCName END AS wReqAgentName
    FROM    CRM.dbo.eTaskSheet ts
            LEFT JOIN CRM.dbo.mServiceCounter sc ON sc.RowID = ts.wCounterRid
            LEFT JOIN dbo.mCompany c ON c.wCompNo = ts.wCompNo
            LEFT JOIN [RollsMary].[dbo].[mUsr] uusr ON uusr.RowID = ts.wUpdBy
            LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ts.wCrtBy
			LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ts.wUsrRid
            LEFT JOIN CRM.dbo.mTaskSheetType tst ON ts.wTaskType = tst.wCode
                                            AND ts.wDeptCd = tst.wDepartmentCode
            LEFT JOIN CRM.dbo.mTaskSheetType tstSub ON ts.wSubTaskType = tstSub.wCode
                                            AND tstSub.wParentCode = ts.wTaskType
                                            AND ts.wDeptCd = tst.wDepartmentCode
											AND ts.wDeptCd = tstSub.wDepartmentCode
            LEFT JOIN [RollsMary].[dbo].[mAgent] rAgent ON rAgent.wAgentCodeIn = ts.wRelateAgentCodeIn
			LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'DEPARTMENT'
											AND lu.wLangCd = @pLangCd
											AND lu.wCode = ts.wDeptCd
    WHERE   ts.wRelatedRid = @pContactTranRid AND ts.wRelatedType = 'eContactTran'
END
GO
