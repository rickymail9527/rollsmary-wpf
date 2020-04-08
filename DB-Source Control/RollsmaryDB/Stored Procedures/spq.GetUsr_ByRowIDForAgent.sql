SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetUsr_ByRowIDForAgent] ( @pRowID BIGINT )
AS
	BEGIN
		SELECT
			u.RowID,
			u.wCompNo,
			c.wCName AS wCompCName,
			u.wCageCodeIn,
			u.wUsrId,
			u.wPass,
			u.wRoleCd,
			u.wTitle,
			u.wCName,
			u.wName,
			u.wEmail,
			u.wLineGrp,
			u.wStatus,
			u.wLstLogin,
			u.wLstFailed,
			u.wFailCnt,
			u.wCrtBy,
			u.wCrtDt,
			u.wUpdBy,
			u.wUpdDt,
			u.wTerminationDate,
			u.wActionCode,
			u.wDept,
			u.wSysLang,
			u.wACExpiryDate,
			u.wPwdExpiryDate,
			u.wStaffSMS,
			u.wDomain,
			u.wUserDefActionCode,
			u.wCardActCodeCrtDt,
			u.wStaffCardActionCode,
			u.wCheckActionMode,
			u.wTelExt,
			u.wIDNo,
			muc.wBTMCardNo,
            u.wSex,
            u.wPrivateTel,
            u.wSMSTelCountryCode,
            u.wPrivateTelCountryCode,
			u.wADAccount,
			md.wCName AS wDeptDesc
		FROM
			dbo.mUsr AS u
			LEFT OUTER JOIN dbo.mCompany AS c
			ON u.wCompNo = c.wCompNo
			LEFT JOIN dbo.mUsrCard AS muc
			ON muc.wUsrRid = u.RowID
			LEFT JOIN dbo.mDepartment md
			ON md.wCode = u.wDept
		WHERE
			u.RowID = @pRowID;
	END;

GO
