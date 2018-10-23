IF NOT EXISTS (   SELECT 1
			   FROM dbo.mUsrSMSGroup AS musg
			   WHERE musg.wSMSGrp = 'SMS_GRP_SUNPEOPLE_FOREIGN_FOLLOW' AND musg.wSMSType = 'SMS_FOREIGN_FOLLOW' AND musg.wType = 'MANAGE'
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
			0, 'SMS_GRP_SUNPEOPLE_FOREIGN_FOLLOW', 'SMS_FOREIGN_FOLLOW', 'MANAGE', N'海外廳客戶跟進SMS', 1
		 );
END;
ELSE
    PRINT 'Record exist.';
