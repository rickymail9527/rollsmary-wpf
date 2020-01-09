
-- CRM SEND Complaint TO Sun People API 
-- R#38595 客戶在CRM做了投訴，投訴的內容要經 sun people (suncity app) send 出去俾內部自己查閱，因此要做API
-- 每日 00:00 系統自動行一個schedule job, 去整理投訴記錄
-- Please help to create Sql Job to call [RollsMary][spa].[SetCRMSendComplaint] 
--- 
-- exec RollsMary.[spa].[SetCRMSendComplaint]

IF NOT EXISTS ( SELECT  1
                FROM    RollsMary.dbo.mSysTable
                WHERE   wItemCode = 'COMPLAINT_SUNPEOPLE_URL' )
    BEGIN 

        INSERT  INTO RollsMary.dbo.mSysTable
                ( wItemCode ,
                  wDesc ,
                  wValue ,
                  wType ,
                  wCompNo ,
                  wIsEditByUser ,
                  wLocationGrp
                )
                SELECT  'COMPLAINT_SUNPEOPLE_URL' ,
                        'SUN PEOPLE COMPLAINT API URL' ,
                        'http://sunpeople-api.suncity-group.com/api/rtm/article' ,
                        'SYS' ,
                        0 ,
                        0 ,
                        ''
				UNION
				SELECT  'COMPLAINT_SUNPEOPLE_NAME' ,
                        'SUN PEOPLE COMPLAINT API - Name List' ,
                        '' ,
                        'SYS' ,
                        0 ,
                        0 ,
                        ''
				UNION
				SELECT  'COMPLAINT_SUNPEOPLE_GROUPID' ,
                        'SUN PEOPLE COMPLAINT API - Group ID' ,
                        '' ,
                        'SYS' ,
                        0 ,
                        0 ,
                        '';
    END;
            