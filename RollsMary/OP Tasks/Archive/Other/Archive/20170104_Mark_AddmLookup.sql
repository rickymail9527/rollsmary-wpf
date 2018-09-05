INSERT INTO dbo.mLookUp
        ( wType ,
          wCode ,
          wSeqNo ,
          wTitle ,
          wDescr ,
          wActive ,
          wUpdBy ,
          wUpdDt ,
          wUserLineGrp ,
          wParentCode ,
          wCanEdit ,
          wCanSelect
        )
VALUES  ( 'TelbFundActType' , -- wType - varchar(15)
          'LIVE_PLAY_EXIT' , -- wCode - varchar(30)
          6 , -- wSeqNo - smallint
          N'차놓(�{놓)' , -- wTitle - nvarchar(50)
          NULL , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000001 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          NULL , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )