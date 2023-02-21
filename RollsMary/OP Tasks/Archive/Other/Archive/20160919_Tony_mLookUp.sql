--SELECT * FROM mlookup WHERE wType = 'AGENTLABEL' AND wCode = 'AUTOPAY'

IF(SELECT COUNT(1) FROM mlookup WHERE wType = 'AGENTLABEL' AND wCode = 'AUTOPAY') =0
BEGIN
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
          'AUTOPAY' , -- wCode - varchar(30)
          7 , -- wSeqNo - smallint
          N'自動轉帳' , -- wTitle - nvarchar(50)
          N'代理標籤' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          NULL , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'N'  -- wCanSelect - char(1)
        )
END