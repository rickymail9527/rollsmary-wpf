SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [audit].[vwUsr] AS 
SELECT mu.RowID,
       mu.wCompNo,
       mu.wCageCodeIn,
       mu.wUsrId,
       mu.wRoleCd,
       mu.wTitle,
       mu.wCName,
       mu.wName,
       mu.wEmail,
       mu.wLineGrp,
       mu.wStatus,
       mu.wLstLogin,
       mu.wLstFailed,
       mu.wFailCnt,
       mu.wCrtBy,
       mu.wCrtDt,
       mu.wUpdBy,
       mu.wUpdDt,
       mu.wTerminationDate,
       mu.wDept,
       mu.wSysLang,
       mu.wACExpiryDate,
       mu.wPwdExpiryDate,
       mu.wStaffSMS,
       mu.wDomain,
       mu.wUserDefActionCode,
       mu.wStaffCardActionCode,
       mu.wCardActCodeCrtDt,
       mu.wCheckActionMode,
       mu.wSMSOption,
       mu.wSMSTel,
       mu.wPrivateTel,
       mu.wAutoCheck,
       mu.wTelExt,
       mu.wIDNo,
       mu.wSex,
       mu.wSMSTelCountryCode,
       mu.wPrivateTelCountryCode,
       mu.wADAccount,
       mu.wNickName　FROM dbo.mUsr mu
GO
