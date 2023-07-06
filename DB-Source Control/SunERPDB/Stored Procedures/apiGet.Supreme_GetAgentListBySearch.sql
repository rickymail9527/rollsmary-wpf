SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentListBySearch]
(						  
	@pSearchString NVARCHAR(50)
	--,@pPageNum INT = 1,
	--@pPageSize INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
		@sTotalCount int

	SET @pSearchString = ISNULL(@pSearchString, '')

    CREATE TABLE #sResultTable
	(
		DialCodeAndTel varchar (30),
		DialCode varchar (5),
		Tel varchar (20),
		FullName VARCHAR(100),
		NeedAuth bit,
		NeedSpecialOTP  bit,
		InactiveLogout bit,
		SysStatus VARCHAR(1),
		AppStatus_Macau NVARCHAR(20),
		AppStatus_International NVARCHAR(20),
		AuthCount_Binding int,
		AuthCount_Applied int,
		AuthCount_Cancelled int,
		IsOTPLock bit,
		AccountStatus  NVARCHAR(20),
		IsResetPW bit,
		IsTempPW bit,

		RowNumber int,
		AccSource VARCHAR(20),
		Seq int,
		SunBinding bit,
		AgentCodeIn varchar (14),
		AgentCode_Old  NVARCHAR(20),
		AgentCode NVARCHAR(20),
		CName NVARCHAR(50),
		AgType  VARCHAR(50),
		AuthIdentity VARCHAR(10),
		TypeTitle NVARCHAR(50),
		AccountType VARCHAR(10),
		SeqNo int,
		AccStatus  VARCHAR(20),
		AccStatusTitle  NVARCHAR(20),
		AppRefNo VARCHAR(30),
		GrantorTitleName NVARCHAR(100),
		RelatedAgentCount INT,
		TotalCount int
	)

;WITH tFinApp AS (
	SELECT DISTINCT
		DialCode = eust.wDialCode,
		Tel = eust.wTel, 
		FullName = ISNULL(sacrli.UserName, ''),
		NeedAuth = ISNULL(fali.NeedAuth, 'N'),
		NeedSpecialOTP = ISNULL(fali.NeedSpecialOTP, 'N'),
		InactiveLogout = ISNULL(fali.InactiveLogout, 'N'),
		ISNULL(fali.SysStatus, 'T') AS SysStatus,
		AppStatus_Macau = CASE WHEN fals_Macau.AppsLastLoginSuccess IS NULL THEN N'未激活' ELSE  N'已激活' END,
		AppStatus_International = CASE WHEN  fals_intl.AppsLastLoginSuccess IS NULL THEN N'未激活' ELSE  N'已激活' END,
		IsOTPLock = ISNULL(fali.NeedSpecialOTP, 'N'),
		fali.IsActive -- falid.LoginStatus
	FROM RollsMary.dbo.mAgent ma
		LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		LEFT JOIN SUNERP.dbo.FinAppLoginInfo AS fali ON fali.DialCode = eust.wDialCode AND fali.Tel = eust.wTel 
		LEFT JOIN SUNERP.dbo.SupremeAgentChatRoomLoginInfo AS sacrli ON sacrli.DialCode = fali.DialCode AND sacrli.Tel = fali.Tel
		LEFT JOIN  SUNERP.dbo.FinAppLoginStatus AS fals_Macau ON fals_Macau.DialCode = fali.DialCode AND fals_Macau.Tel = fali.Tel AND fals_Macau.AppType = 'MACAU'
		LEFT JOIN  SUNERP.dbo.FinAppLoginStatus AS fals_intl ON fals_intl.DialCode = fali.DialCode AND fals_intl.Tel = fali.Tel AND fals_intl.AppType = 'INTERNATIONAL'
	WHERE fali.SysStatus = 'A' 
		AND (
			ma.wAgentCode LIKE '%' + @pSearchString + '%'
			OR ma.wCName LIKE  '%' + @pSearchString + '%'
			OR ma.wAgentCode_Old LIKE '%' + @pSearchString + '%'
			OR (fali.DialCode + fali.Tel LIKE '%' + @pSearchString + '%')
			OR sacrli.UserName LIKE '%' + @pSearchString + '%'
		)
) 
SELECT 
	tFinApp.DialCode,
    tFinApp.Tel,
    tFinApp.FullName,
    tFinApp.NeedAuth,
    tFinApp.NeedSpecialOTP,
    tFinApp.InactiveLogout,
    tFinApp.SysStatus,
    tFinApp.AppStatus_Macau,
    tFinApp.AppStatus_International,
    tFinApp.IsOTPLock,
    AccountStatus = CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_RESET_AGENT_PW' THEN N'重置密碼中' ELSE CASE WHEN tFinApp.IsActive = 'Y' THEN N'正常' ELSE N'已停用' END END,
	CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_RESET_AGENT_PW' THEN 'Y' ELSE 'N' END AS IsResetPW,
	CASE WHEN ISNULL(faaat.ProcessType, '') = 'BO_TEMP_AGENT_PW' THEN 'Y' ELSE 'N' END AS IsTempPW
INTO #sTop_DataSet 
FROM tFinApp
	OUTER APPLY(
			SELECT TOP (1) aat.RowID, aat.PasswordType, aat.ProcessType, aatd.StartDateTime
			FROM SUNERP.dbo.FinanceAppsApiAuthTran AS aat 
			INNER JOIN SUNERP.dbo.FinanceAppsApiAuthTranDtl AS aatd ON aat.RowID = aatd.RefRowID  AND aatd.ProcessID = 'REQUEST'
			WHERE aat.DialCode = tFinApp.DialCode AND aat.Tel = tFinApp.Tel AND aat.RecStatus = 'O' --AND (aat.AgentCodeIn = tFinApp.wAgentCodeIn OR aat.AgentCodeIn = '') 
			ORDER BY aatd.StartDateTime DESC
	) faaat	

	SELECT @sTotalCount  = COUNT(1) FROM #sTop_DataSet AS stds


	SELECT DISTINCT DialCode, Tel 
	INTO #sParTel_Table
	FROM #sTop_DataSet 



	-- Child 1 SMSTel
	SELECT DISTINCT
		DENSE_RANK() OVER(ORDER BY  mlu.wSeqNo, ma.wAgentCodeIn, eust.RowID) AS RowNumber,
		AccSource = 'RollsMary',
		ISNULL(eust.wSeq, 0) AS wSeq,
		ISNULL(eust.wDialCode, '') AS DialCode,
		ISNULL(eust.wTel, '') AS Tel,
		CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,
		AgentCodeIn = ma.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wCName,
		ma.wType,
		ma.wAuthIdentity,
		TypeTitle = mlu.wTitle,
		ma.wAccountType,
		mlu.wSeqNo,
		AccStatus = CASE WHEN eust.RowID IS NOT NULL THEN 'BOUND' ELSE 'APPLYING' END,  --  '取消綁定中 , 申請綁定中' -- TODO
		AccStatusTitle = CASE WHEN eust.RowID IS NOT NULL THEN N'已綁定' ELSE '申請綁定中' END,  --  '取消綁定中 , 申請綁定中' -- TODO
		AppRefNo = '',	-- sab.AgentApplicationRefNo
		GrantorTitleName = ''
	INTO #sUsrSMSTel_Table
	FROM RollsMary.dbo.mAgent ma
	LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wAgentCodeIn = ma.wAgentCodeIn AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
	LEFT JOIN RollsMary.dbo.mLookUp mlu ON mlu.wCode = CASE WHEN ma.wType = 'AGENT' THEN ma.wType ELSE ma.wAuthIdentity END AND mlu.wType = 'AUTH_IDENT'
	LEFT JOIN dbo.AgentApplication AS aa ON aa.AgentCodeIn = ma.wAgentCodeIn AND aa.RecType = 'ACCTINFO_APP' AND aa.RecStatus IN ('W', 'P', 'A', 'F')
	LEFT JOIN dbo.SupremeAgentBinding AS sab ON sab.DialCode = eust.wDialCode AND sab.Tel = eust.wTel
	WHERE ma.wAgentLevel >= 3 AND ma.wStatus = 'A'
		AND (
			ma.wAgentCode LIKE '%' + @pSearchString + '%'
			OR ma.wCName LIKE  '%' + @pSearchString + '%'
			OR ma.wAgentCode_Old LIKE '%' + @pSearchString + '%'
			OR (eust.wDialCode + eust.wTel LIKE '%' + @pSearchString + '%')
		)

	OPTION (RECOMPILE)


	-- Child 2 #FinApp Auth User
	SELECT DISTINCT
		DENSE_RANK() OVER(ORDER BY  mluAuth.wSeqNo, maAuth.wAgentCodeIn) AS RowNumber,
		AccSource = 'SunSupreme',
		ISNULL(eust.wSeq, 0) AS wSeq,
		saasd.DialCode,
		saasd.Tel,
		CASE WHEN eust.RowID IS NULL THEN 'N' ELSE 'Y' END AS SunBinding,
		AgentCodeIn = saasd.AppAuthAgentCodeIn,
		maAuth.wAgentCode_Old,
		maAuth.wAgentCode,
		saas.AuthName,
		maAuth.wType,
		maAuth.wAuthIdentity,
		TypeTitle = mluAuth.wTitle,
		maAuth.wAccountType,
		mluAuth.wSeqNo,
		AccStatus = CASE WHEN eust.RowID IS NOT NULL THEN 'BOUND' ELSE 'APPLYING' END,  --  'CANCELLING  -- TODO
		AccStatusTitle = CASE WHEN eust.RowID IS NOT NULL THEN N'已綁定' ELSE '申請綁定中' END,  --  '取消綁定中 , 申請綁定中' -- TODO
		AppRefNo = '',	-- sab.AgentApplicationRefNo
		GrantorTitleName = CONCAT(ISNULL(mlu.wTitle, '') , CASE WHEN mlu.wTitle IS NULL AND ma.wCName IS NULL THEN '' ELSE ' - ' END, ma.wCName )

	INTO #sFinApp_Table
		FROM SUNERP.dbo.SupremeAppAuthSetting AS saas
		INNER JOIN SUNERP.dbo.SupremeAppAuthSettingDtl AS saasd ON saasd.AppAuthAgentCodeIn = saas.AppAuthAgentCodeIn AND saasd.RecStatus = 'A'
				AND saasd.AppAuthDialCode = saas.AppAuthDialCode AND saasd.AppAuthTel = saas.AppAuthTel 
		LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wDialCode = saasd.AppAuthDialCode AND eust.wTel = saasd.AppAuthTel AND eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wStatus <> 'T'
		INNER	JOIN RollsMary.dbo.mAgent AS maAuth ON maAuth.wAgentCodeIn = saasd.AppAuthAgentCodeIn AND maAuth.wStatus = 'A'
		INNER JOIN RollsMary.dbo.mLookUp AS mluAuth ON mluAuth.wCode = CASE WHEN maAuth.wType = 'AGENT' THEN maAuth.wType ELSE maAuth.wAuthIdentity END AND mluAuth.wType = 'AUTH_IDENT'
		LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = saasd.AgentCodeIn AND ma.wStatus = 'A'
		LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wCode = CASE WHEN ma.wType = 'AGENT' THEN ma.wType ELSE ma.wAuthIdentity END AND mlu.wType = 'AUTH_IDENT'
		LEFT JOIN dbo.SupremeAgentBinding AS sab ON sab.DialCode = saasd.DialCode AND sab.Tel = saasd.Tel 
		--LEFT JOIN SUNERP.dbo.FinAppLoginInfo AS faliAuth ON faliAuth.DialCode = saasd.AppAuthDialCode AND faliAuth.Tel = saasd.AppAuthTel
		INNER JOIN #sParTel_Table AS sptt ON sptt.DialCode = saasd.DialCode AND sptt.Tel = saasd.Tel
		WHERE saas.RecStatus = 'A'


	;WITH tRelatedAcc AS (
			SELECT 
			RowNumber,
            AccSource,
            wSeq,
            DialCode,
            Tel,
            SunBinding,
            AgentCodeIn,
            wAgentCode_Old,
            wAgentCode,
            wCName,
            wType,
            wAuthIdentity,
            TypeTitle,
            wAccountType,
            wSeqNo,
            AccStatus,
            AccStatusTitle,
            AppRefNo,
            GrantorTitleName
		FROM #sUsrSMSTel_Table 
		UNION
		SELECT 
			RowNumber,
            AccSource,
            wSeq,
            DialCode,
            Tel,
            SunBinding,
            AgentCodeIn,
            wAgentCode_Old,
            wAgentCode,
            AuthName,
            wType,
            wAuthIdentity,
            TypeTitle,
            wAccountType,
            wSeqNo,
            AccStatus,
            AccStatusTitle,
            AppRefNo,
            GrantorTitleName
		FROM #sFinApp_Table 
	)
	SELECT 
		DENSE_RANK() OVER(ORDER BY  AccSource, tRelatedAcc.RowNumber) AS RowNumber,
		--tRelatedAcc.RowNumber,
        tRelatedAcc.AccSource,
        tRelatedAcc.wSeq,
        tRelatedAcc.DialCode,
        tRelatedAcc.Tel,
        tRelatedAcc.SunBinding,
        tRelatedAcc.AgentCodeIn,
        tRelatedAcc.wAgentCode_Old,
        tRelatedAcc.wAgentCode,
        tRelatedAcc.wCName,
        tRelatedAcc.wType,
        tRelatedAcc.wAuthIdentity,
        tRelatedAcc.TypeTitle,
        tRelatedAcc.wAccountType,
        tRelatedAcc.wSeqNo,
        tRelatedAcc.AccStatus,
        tRelatedAcc.AccStatusTitle,
        tRelatedAcc.AppRefNo,
        tRelatedAcc.GrantorTitleName
	INTO #sRelatedAcc_Table
	FROM tRelatedAcc

	-- Application Count
	;WITH	tAgApp AS (
		SELECT DISTINCT AgentCodeIn FROM #sRelatedAcc_Table
	)
	SELECT 
		aa.AgentCodeIn,
		COUNT(aa.RowID) AS ApplicationCount,
		MAX(aa.RefNo) AS AppRefNo
	INTO #tmpAgentApplicationCount
	FROM dbo.AgentApplication AS aa
	INNER JOIN tAgApp  AS taa ON taa.AgentCodeIn = aa.AgentCodeIn
	WHERE aa.RecType = 'ACCTINFO_APP' AND aa.RecStatus IN ('W', 'P', 'A', 'F')
	GROUP BY aa.AgentCodeIn


	;WITH tCntBind AS (
		SELECT DialCode, Tel, Cnt= COUNT(1) FROM #sRelatedAcc_Table WHERE AccStatus = 'BOUND' GROUP BY DialCode, Tel
	), tCntApplyBind AS (
		SELECT DialCode, Tel, Cnt= COUNT(1) FROM #sRelatedAcc_Table WHERE AccStatus = 'APPLYING' GROUP BY DialCode, Tel
	), tCntCancelBind AS (
		SELECT DialCode, Tel, Cnt= COUNT(1) FROM #sRelatedAcc_Table WHERE AccStatus = 'CANCELLING' GROUP BY DialCode, Tel
	)
	INSERT INTO #sResultTable
	(
	    DialCodeAndTel,
		DialCode,
	    Tel,
	    FullName,
	    NeedAuth,
	    NeedSpecialOTP,
	    InactiveLogout,
	    SysStatus,
	    AppStatus_Macau,
	    AppStatus_International,
	    AuthCount_Binding,
	    AuthCount_Applied,
	    AuthCount_Cancelled,
	    IsOTPLock,
	    AccountStatus,
	    IsResetPW,
	    IsTempPW,
	    RowNumber,
	    AccSource,
	    Seq,
	    SunBinding,
	    AgentCodeIn,
	    AgentCode_Old,
	    AgentCode,
	    CName,
	    AgType,
	    AuthIdentity,
	    TypeTitle,
	    AccountType,
	    SeqNo,
	    AccStatus,
	    AccStatusTitle,
	    AppRefNo,
	    GrantorTitleName,
		RelatedAgentCount,
		TotalCount
	)
	SELECT 
		DialCodeAndTel = CONCAT('+', stds.DialCode, '-', stds.Tel),
		stds.DialCode,
        stds.Tel,
        stds.FullName,
		NeedAuth = CASE WHEN stds.NeedAuth = 'Y' THEN 1 ELSE 0 END,
		NeedSpecialOTP = CASE WHEN stds.NeedSpecialOTP = 'Y' THEN 1 ELSE 0 END,
		InactiveLogout = CASE WHEN stds.InactiveLogout = 'Y' THEN 1 ELSE 0 END,
        stds.SysStatus,
        stds.AppStatus_Macau,
        stds.AppStatus_International,
		ISNULL(cApply.Cnt, 0),
		ISNULL(cBind.Cnt, 0),
		ISNULL(cCancel.Cnt, 0),
        IsOTPLock =  CASE WHEN stds.IsOTPLock = 'Y' THEN 1 ELSE 0 END,
		stds.AccountStatus,
		IsResetPW = CASE WHEN stds.IsResetPW = 'Y' THEN 1 ELSE 0 END,
        IsTempPW = CASE WHEN stds.IsTempPW = 'Y' THEN 1 ELSE 0 END,
		ra.RowNumber,
        ra.AccSource,
        ra.wSeq,
        --ra.DialCode,
        --ra.Tel,
        SunBinding = CASE WHEN ra.SunBinding = 'Y' THEN 1 ELSE 0 END,
        ra.AgentCodeIn,
        ra.wAgentCode_Old,
        ra.wAgentCode,
        ra.wCName,
        ra.wType,
        ra.wAuthIdentity,
        ra.TypeTitle,
        ra.wAccountType,
        ra.wSeqNo,
        ra.AccStatus,
        ra.AccStatusTitle,
        AppRefNo = CASE WHEN ra.AccStatus = 'BOUND' THEN '' ELSE	 ISNULL(aacnt.AppRefNo, '') END, --ra.AppRefNo,
        ra.GrantorTitleName,
		RelatedAgentCount = ISNULL(cApply.Cnt,0) + ISNULL(cBind.Cnt,0) + ISNULL(cCancel.Cnt, 0),
		TotalCount = @sTotalCount
	FROM #sTop_DataSet AS stds
	LEFT JOIN #sRelatedAcc_Table AS ra ON ra.DialCode = stds.DialCode AND ra.Tel = stds.Tel
	LEFT JOIN #tmpAgentApplicationCount AS aacnt ON aacnt.AgentCodeIn = ra.AgentCodeIn
	LEFT JOIN  tCntApplyBind AS cApply ON  cApply.DialCode = stds.DialCode AND cApply.Tel = stds.Tel
	LEFT JOIN  tCntBind AS cBind ON cBind.DialCode = stds.DialCode AND cBind.Tel = stds.Tel
	LEFT JOIN  tCntCancelBind AS cCancel ON cCancel.DialCode = stds.DialCode AND cCancel.Tel = stds.Tel
	ORDER BY ra.AccSource, ra.RowNumber

	SELECT * FROM #sResultTable
	ORDER BY AccSource, RowNumber


	DROP TABLE IF EXISTS #sResultTable
	DROP TABLE IF EXISTS #sTop_DataSet
	DROP TABLE IF EXISTS #sFinApp_Table
	DROP TABLE IF EXISTS #tmpAgentApplicationCount
	DROP TABLE IF EXISTS #sUsrSMSTel_Table
END
GO
