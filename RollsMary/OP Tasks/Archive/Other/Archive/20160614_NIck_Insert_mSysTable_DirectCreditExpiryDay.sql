-- DirectCreditExpiryDay

INSERT dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'DIRECTCREDITEXPIRYDAY' , -- wItemCode - varchar(50)
          N'批額到期日數' , -- wDesc - nvarchar(100)
          N'90' , -- wValue - nvarchar(3000)
          'SYS' , -- wType - varchar(10)
          0 , -- wCompNo - int
          0 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )