CREATE PROCEDURE [spq].[GetUsrSMSTel_ForManage]
	@pUserLineGrp nvarchar(10) = '',
	@pSMSType varchar(50) = '',
	@pLvlAgentCodeIn varchar(14) = '',
	@pCompNo int = 0
AS
BEGIN
	SET NOCOUNT ON;

	SELECT '+'+ eus.wDialCode +'-'+ eus.wTel AS wTel, eus.wSMSGrp,
	ISNULL(euss1.wStatus,'T') AS wIsIntApp, ISNULL(euss2.wStatus,'T') AS wIsUOApp,ISNULL(euss3.wStatus,'T') AS wIsUOSMS,ISNULL(euss4.wStatus,'T') AS wIsSunPeople
	FROM dbo.eUsrSMSTel eus
	INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType
	LEFT JOIN dbo.eUsrSMSGroupSet euss1 ON euss1.wSMSGrp = eus.wSMSGrp AND euss1.wOutputType = 'APP_SC'
	LEFT JOIN dbo.eUsrSMSGroupSet euss2 ON euss2.wSMSGrp = eus.wSMSGrp AND euss2.wOutputType = 'APP_UO'
	LEFT JOIN dbo.eUsrSMSGroupSet euss3 ON euss3.wSMSGrp = eus.wSMSGrp AND euss3.wOutputType = 'SMS_UO'
	LEFT JOIN dbo.eUsrSMSGroupSet euss4 ON euss4.wSMSGrp = eus.wSMSGrp AND euss4.wOutputType = 'SUNPEOPLE'
	WHERE 
	eus.wType = 'MANAGE'
	AND 
	(ISNULL(eus.wUserLineGrp,'') = @pUserLineGrp)
	AND
	@pSMSType = mus.wSMSType
	AND
	(eus.wManageLvlAgentCodeIn = @pLvlAgentCodeIn OR @pLvlAgentCodeIn = '' OR ISNULL(eus.wManageLvlAgentCodeIn,'') = '')
	AND (mus.wCompNo = @pCompNo OR mus.wCompNo = 0)
	GROUP BY eus.wDialCode, eus.wTel,eus.wSMSGrp, euss1.wStatus, euss2.wStatus, euss3.wStatus, euss4.wStatus
END