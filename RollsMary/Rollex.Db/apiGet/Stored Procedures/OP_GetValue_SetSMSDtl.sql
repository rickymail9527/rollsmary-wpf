CREATE PROCEDURE [apiGet].[OP_GetValue_SetSMSDtl]
	/*
		版面:	SMS查詢(營運)
		Remark:  重發,		@OnResendSMS  function
	*/
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRtnList TABLE(
	    wKey	VARCHAR(100),
		wValue  NVARCHAR(3000)
	);

	INSERT INTO @sRtnList(wKey,wValue)
	SELECT T.wItemCode, ISNULL(T.wValue, '')
			FROM dbo.mSysTable AS T
		WHERE (T.wType IN ('SYS','COMP_CTRL') AND T.wItemCode IN ('SMS_PROVIDER','SMS_PROVIDER_URL','SMS_ID','SMS_PW','SMS_FROM','SHOW_SMS_SEQNO','SUNCITY_SMS_API')) OR
		      (T.wItemCode = 'IS_ENABLE_SMS_MULTLANG')

	SELECT * FROM @sRtnList
END