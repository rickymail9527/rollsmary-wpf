INSERT INTO dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'SYNC_UOAPP_URL' , -- wItemCode - varchar(50)
          N'UOAPP接收數據位置' , -- wDesc - nvarchar(100)
          N'http://10.200.63.11/account.php?r=CustomerData/CustomerInformation' , -- wValue - nvarchar(3000)
          'SYS' , -- wType - varchar(10)
          0 , -- wCompNo - int
          0 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )