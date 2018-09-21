IF NOT EXISTS (   SELECT 1
			   FROM dbo.mUsrSMSGroup AS musg
			   WHERE musg.wCompNo = 0
				    AND musg.wSMSGrp = 'SMS_GRP_ACCOUNT'
				    AND musg.wSMSType = 'SMS_WELCOME_UPAGENT_NOTICE'
				    AND musg.wType = 'AGENT'
		    )
BEGIN
    INSERT INTO dbo.mUsrSMSGroup (	  wCompNo,
							  wSMSGrp,
							  wSMSType,
							  wType,
							  wDesc,
							  wSeq
						   )
    VALUES (
			0, 'SMS_GRP_ACCOUNT', 'SMS_WELCOME_UPAGENT_NOTICE', 'AGENT', N'下線新開戶通知上線', 2
		 );
END;