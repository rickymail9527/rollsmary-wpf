SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/****71- mUsr ****/
CREATE PROCEDURE [spa].[SetUsrDisableMail]
	(
	--2019-12-13,OP#35774,權限加停用,停用加check
	  @pXML XML,
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	)
AS
	BEGIN
		SET NOCOUNT ON;
        --SET FMTONLY OFF;

	--	SELECT * FROM @sReturnRowID RETURN;

		-- Customer gunner group set no expire action code
		DECLARE @vEmailContent NVARCHAR(MAX) = '',
				@vDummyTable XML = '',
				@vRecipients NVARCHAR(500),
				@sDocHandle INT;

		DECLARE @rtn TABLE(RowID BIGINT)

		--SELECT * FROM @rtn AS r RETURN

		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	--  mUsr
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
			*
		INTO
			#sDataSet
		FROM
			OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wUsrId VARCHAR(15),
			wPass VARCHAR(64),
			wRoleCd VARCHAR(15),
			wTitle NVARCHAR(50),
			wCName NVARCHAR(30),
			wName NVARCHAR(40),
			wEmail NVARCHAR(100),
			wLineGrp NVARCHAR(10),
			wStatus VARCHAR(10),
			wLstLogin DATETIME2(7),
			wLstFailed DATETIME2(7),
			wFailCnt SMALLINT,
			wCrtBy BIGINT,
			wCrtDt DATETIME2(7),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			wTerminationDate DATE,
			wActionCode VARCHAR(64),
			wDept VARCHAR(15),
			wSysLang VARCHAR(20),
			wACExpiryDate DATE,
			wPwdExpiryDate DATE,
			wStaffSMS VARCHAR(15),
			wDomain VARCHAR(50),
			wUserDefActionCode VARCHAR(64),
			wStaffCardActionCode VARCHAR(64),
			wCardActCodeCrtDt DATETIME2(7),
			wCheckActionMode CHAR(1),
			wTelExt VARCHAR(10),
			wIDNo VARCHAR(50),
			wBTMCardNo VARCHAR(50),
            wSex CHAR(1),
            wPrivateTel VARCHAR(20),
            --wSMSTelCountryCode VARCHAR(10),
            wPrivateTelCountryCode VARCHAR(10),
			wADAccount varchar(40),
			wNickName NVARCHAR(40),
			wDeskTel varchar(20)
			);
		SELECT RowID FROM #sDataSet AS sds

		IF EXISTS(SELECT TOP 1 1 FROM #sDataSet) BEGIN
				SET @vEmailContent = N'<h3>Rollsmary User Disable List</h3><p />';
				SET @vDummyTable = util.CreateHTMLTable((
									SELECT ds.wUsrId, ds.wCName, ds.wADAccount
									FROM #sDataSet ds
									FOR XML RAW,ELEMENTS XSINIL));
				SET @vEmailContent = CONCAT(@vEmailContent, CAST(@vDummyTable AS NVARCHAR(MAX)), '<br /><br />');
				SELECT @vRecipients = mst.wValue FROM dbo.mSysTable AS mst WHERE mst.wItemCode = 'LDAP_DISABLE_EMAIL'
			END

			IF @vEmailContent <> '' 
			EXEC msdb.dbo.sp_send_dbmail @profile_name = 'SUNCITY', 
									@recipients= @vRecipients,
									@subject = 'Rollsmary User Disable',
									@body = @vEmailContent,
									@body_format = 'HTML';


		EXEC sp_xml_removedocument @sDocHandle;
	END;




GO
