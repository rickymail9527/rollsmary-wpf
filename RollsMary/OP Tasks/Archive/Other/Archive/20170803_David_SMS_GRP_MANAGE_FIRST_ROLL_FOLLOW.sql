IF NOT EXISTS (   SELECT 1
			   FROM dbo.mUsrSMSGroup AS musg
			   WHERE musg.wCompNo = 0
				    AND musg.wSMSGrp = 'SMS_GRP_MANAGE_FIRST_ROLL_FOLLOW'
				    AND musg.wSMSType = 'SMS_FIRST_ROLL_FOLLOW'
				    AND musg.wType = 'MANAGE'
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
			0, 'SMS_GRP_MANAGE_FIRST_ROLL_FOLLOW', 'SMS_FIRST_ROLL_FOLLOW', 'MANAGE', N'首次入場/回流客人自動分配跟進人功能', 1
		 );
END;