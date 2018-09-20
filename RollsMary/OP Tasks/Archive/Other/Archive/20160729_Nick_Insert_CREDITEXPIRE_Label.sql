SELECT * FROM dbo.mLookUp
WHERE wType = 'AGENTLABEL'

/*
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
VALUES  ( 'AGENTLABEL' , -- wType - varchar(15)
          'CREDITEXPIRE' , -- wCode - varchar(30)
          6 , -- wSeqNo - smallint
          N'批額到期' , -- wTitle - nvarchar(50)
          N'代理標籤' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          null , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'N'  -- wCanSelect - char(1)
        )
*/