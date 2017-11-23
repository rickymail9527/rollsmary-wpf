IF NOT EXISTS ( SELECT  *
                FROM    dbo.mSysTable
                WHERE   wItemCode = 'IS_ENABLE_CRM_AGENT_CONTRACT' )
    BEGIN
        INSERT  INTO dbo.mSysTable
                ( wItemCode ,
                  wDesc ,
                  wValue ,
                  wType ,
                  wCompNo ,
                  wIsEditByUser ,
                  wLocationGrp
                )
                SELECT  'IS_ENABLE_CRM_AGENT_CONTRACT' ,
                        N'6¤j¦X¦P' ,
                        '	Y' ,
                        'SYS' ,
                        0 ,
                        0 ,
                        '';
    END; 