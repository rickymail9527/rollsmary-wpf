SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsr_ByRowID] ( @pRowID BIGINT )
AS
	BEGIN

		DECLARE @sSunpplLock CHAR(1) = 'N'

		;WITH cteLock AS (
			SELECT TOP 5 * 
			FROM SUNERP.dbo.SunpplActionCodeFailLog sl
			WHERE sl.UsrRID = @pRowID
			ORDER BY sl.CrtTimestamp desc
		)
		SELECT @sSunpplLock = 
		CASE WHEN COUNT(1) = 5 THEN 'Y' ELSE 'N' END 
		FROM cteLock cl 
		WHERE cl.LockType = 'INCORRECT_PASSWORD'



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
			u.wNickName,
			u.wDeskTel,
			@sSunpplLock AS wSunpplLock
			, u.wIsLDAP
		FROM
			dbo.mUsr AS u
			LEFT OUTER JOIN dbo.mCompany AS c
			ON u.wCompNo = c.wCompNo
			LEFT JOIN dbo.mUsrCard AS muc
			ON muc.wUsrRid = u.RowID
		WHERE
			u.RowID = @pRowID;
	END;


GO
