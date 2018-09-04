USE RollsMary
GO

--Insert data into mUsrSMSGroup
IF NOT EXISTS(SELECT 1 FROM dbo.mUsrSMSGroup WHERE wSMSType = 'SMS_VIP_BIRTHDAY')
BEGIN
 INSERT INTO dbo.mUsrSMSGroup(wCompNo ,wSMSGrp ,wSMSType ,wType ,wDesc ,wSeq)
 VALUES  (0 ,'SMS_GRP_ACCOUNT' ,             'SMS_VIP_BIRTHDAY' ,'AGENT'  ,N'VIP生日提醒-發送客戶' ,1),
         (0 ,'SMS_GRP_VIP_BIRTHDAY_BOSS' ,   'SMS_VIP_BIRTHDAY' ,'MANAGE' ,N'VIP生日提醒-發送華哥' ,1),
         (0 ,'SMS_GRP_VIP_BIRTHDAY_MANAGE' , 'SMS_VIP_BIRTHDAY' ,'MANAGE' ,N'VIP生日提醒-發送華哥以及高層' ,1)
END

--Insert data into [eUsrSMSGroupSet]
declare @sRowID					BIGINT = 0
declare @sLoopStart				INT = 1;

 DECLARE @sDataSet_SetUsrSMSGroupSet AS TABLE (
        wRowNum INT,
        RowID BIGINT, 
        wSMSGrp VARCHAR(50), 
        wAgentCodeIn VARCHAR(14), 
        wCustomerRid BIGINT, 
        wOutputType VARCHAR(10), 
        wStatus CHAR(1)
    );

 INSERT INTO @sDataSet_SetUsrSMSGroupSet(wRowNum,RowID,wSMSGrp ,wAgentCodeIn ,wCustomerRid ,wOutputType ,wStatus)
 VALUES  (1,0,'SMS_GRP_VIP_BIRTHDAY_BOSS' , NULL ,NULL ,N'SUNPPL_ID' ,'A'),
         (2,0,'SMS_GRP_VIP_BIRTHDAY_MANAGE' , NULL ,NULL ,N'SUNPPL_ID' ,'A');

    SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @sDataSet_SetUsrSMSGroupSet))
				BEGIN

					 BEGIN
					
						EXEC spa.GetRowId 10, 'eUsrSMSGroupSet', @sRowID OUTPUT					
				
						INSERT INTO 
							[dbo].[eUsrSMSGroupSet](RowID, wSMSGrp, wAgentCodeIn, wCustomerRid, wOutputType, wStatus)
						SELECT
								@sRowID, ds.wSMSGrp, ds.wAgentCodeIn, ds.wCustomerRid, ds.wOutputType, ds.wStatus
                               
						FROM
							@sDataSet_SetUsrSMSGroupSet ds
                         WHERE  wRowNum = @sLoopStart 
                      END
                            Set @sLoopStart = @sLoopStart + 1
                END

--Insert data into [eUsrSMSTel]
declare @sRowID_2					BIGINT = 0
declare @sLoopStart_2				INT = 1;

 DECLARE @sDataSet_SetUsrSMSTel AS TABLE (
        wRowNum INT,
        RowID BIGINT, 
		wAgentCodeIn VARCHAR(14), 
		wCustomerRid VARCHAR(14), 
		wType VARCHAR(10), 
		wUserLineGrp NVARCHAR(10), 
		wDialCode VARCHAR(5), 
		wTel VARCHAR(20), 
		wSMSGrp VARCHAR(50), 
		wSeq INT,
		wManageLvlAgentCodeIn VARCHAR(14), 
		wCountryCode CHAR(3),
		RecordState VARCHAR(1)
    );

 INSERT INTO @sDataSet_SetUsrSMSTel(wRowNum,RowID,wAgentCodeIn ,wCustomerRid,wType,wUserLineGrp,wDialCode,wTel,wSMSGrp,wSeq,wManageLvlAgentCodeIn,wCountryCode)
 VALUES  (1,0, NULL,NULL,'MANAGE','','',N'Alvin','SMS_GRP_VIP_BIRTHDAY_BOSS' , 0 ,NULL ,NULL),
         (2,0, NULL,NULL,'MANAGE','','',N'Alvin','SMS_GRP_VIP_BIRTHDAY_MANAGE' , 0 ,NULL ,NULL);

    SET @sLoopStart_2 = 1
				WHILE (@sLoopStart_2 <= (SELECT COUNT(*) FROM @sDataSet_SetUsrSMSTel))
				BEGIN

					 BEGIN
					
						EXEC spa.GetRowId 10, 'eUsrSMSTel', @sRowID_2 OUTPUT					
				
						INSERT INTO 
							[dbo].[eUsrSMSTel](RowID,wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wSeq, wManageLvlAgentCodeIn, wCountryCode)
						SELECT
									@sRowID_2,ds.wAgentCodeIn, ds.wCustomerRid, ds.wType, ds.wUserLineGrp, ds.wDialCode, ds.wTel, ds.wSMSGrp, ISNULL(ds.wSeq, 0), ds.wManageLvlAgentCodeIn, ds.wCountryCode
                               
						FROM
							@sDataSet_SetUsrSMSTel ds
                         WHERE  wRowNum = @sLoopStart_2
                      END
                            Set @sLoopStart_2 = @sLoopStart_2 + 1
                END