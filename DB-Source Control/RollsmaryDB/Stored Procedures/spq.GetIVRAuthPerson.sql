SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIVRAuthPerson](
	/*
		Remark:IVR的popup戶口和授權人電話
		EXEC [spq].[GetIVRAuthPerson] '1000010180'

		2019-07-08 R#59923,OP#30229，刪除Phase1的相關SP & Table，即是舊版個人化設定停用
	*/
    @pAgentCodeIn VARCHAR(14)
)
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

		;WITH cteAuthAccess AS (
			SELECT maaa.wAgentCodeIn,
				ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
				ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
				ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
				ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
				ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
			FROM dbo.mLookUp mlu
			LEFT JOIN dbo.mAgentAuthAccess maaa
				ON maaa.wAuTypeCode = mlu.wCode
			WHERE mlu.wType = 'AG_AUTH_ACCESS'
				AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
			GROUP BY maaa.wAgentCodeIn
		), 
		cteUsrSMSTel
            AS (SELECT  DISTINCT
						ust.RowID,
                        ust.wAgentCodeIn,
                        ust.wDialCode,
                        ust.wTel,
                        ust.wSeq,
						mas.wAppCode,
						mas.wSIPNumber
                FROM    dbo.eUsrSMSTel ust
				LEFT JOIN dbo.mAppSIP mas ON mas.wAppCode = 'SUNAPP' AND mas.wAgentCodeIn = ust.wAgentCodeIn AND mas.wDialCode = ust.wDialCode AND mas.wTel = ust.wTel
                WHERE   ust.wSMSGrp IN ( 'TEL_GRP_OTHERS', 'TEL_GRP_TEL' ) AND ust.wStatus <>'T'),
        cteAgent
            AS ( SELECT   a.wAgentCodeIn,
                        a.wAgentCode,
                        a.wAgentCode_Display,
						a.wAgentCode_Old,
                        a.wCName,
                        a.wType,
                        a.wTel,
                        a.wIVRPwd,
                        a.wLang1,
                        CASE WHEN ISNULL(a.wIVRPwd, '') = '' THEN 'N'
                                ELSE 'Y'
                        END AS wHasIVRPwd,
                        ISNULL(a.wAuStore, 'N') AS wAuStore,
                        ISNULL(a.wAuIOU, 'N') AS wAuIOU,
                        ISNULL(a.wAuComm, 'N') AS wAuComm,
						a.wUpLvlAgentCodeIn
                FROM     mAgent a
				
                WHERE    a.wAgentCodeIn = @pAgentCodeIn
                        OR ( a.wUpLvlAgentCodeIn = @pAgentCodeIn
                                AND a.wStatus = 'A'
                                AND a.wType = 'AUTH'
                                AND a.wAuthIdentity IN ( 'BOSS', 'OWNER', 'AUTH' ) )
		)
        SELECT  ROW_NUMBER() OVER ( PARTITION BY a.wAgentCodeIn ORDER BY ust.wSeq ) AS wGrpSeq,
                a.wAgentCodeIn ,
                a.wAgentCode ,
                a.wAgentCode_Display ,
				a.wAgentCode_Old,
                a.wCName ,
                a.wType ,
                a.wIVRPwd ,
                a.wLang1 ,
                a.wHasIVRPwd ,
                ISNULL(caa.wAuStore, 'N') AS wAuStore ,
                ISNULL(caa.wAuIOU, 'N') AS wAuIOU ,
                ISNULL(caa.wAuComm, 'N') AS wAuComm ,
                ust.wDialCode ,
                ust.wSeq,
                '+' + ust.wDialCode + '-' + ust.wTel AS wTel,
				ust.wAppCode,
				ust.wSIPNumber,
				a.wUpLvlAgentCodeIn		 				
        FROM    cteAgent a
		LEFT JOIN cteAuthAccess caa
			ON caa.wAgentCodeIn = a.wAgentCodeIn
        LEFT JOIN cteUsrSMSTel ust
			ON a.wAgentCodeIn = ust.wAgentCodeIn
    END;

GO
