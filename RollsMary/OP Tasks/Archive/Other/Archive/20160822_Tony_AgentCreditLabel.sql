SELECT * FROM dbo.mLookUp AS mlu WHERE wtype = 'agentcreditlbl';


IF(SELECT COUNT(1) FROM mlookup WHERE wtype = 'agentcreditlbl')<=0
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
VALUES  ( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '100NORETURN' , -- wCode - varchar(30)
          4 , -- wSeqNo - smallint
          N'欠M 100天或以上' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '30NORETURNNOROLLING' , -- wCode - varchar(30)
          6 , -- wSeqNo - smallint
          N'欠M，無轉碼且30天無回數' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '30NORETURNROLLING' , -- wCode - varchar(30)
          5 , -- wSeqNo - smallint
          N'欠M，有轉碼且30天無回數' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '30RETURNNOROLLING' , -- wCode - varchar(30)
          9 , -- wSeqNo - smallint
          N'欠M，無轉碼且30天有回數' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '30RETURNROLLING' , -- wCode - varchar(30)
          8 , -- wSeqNo - smallint
          N'欠M，有轉碼且30天有回數' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          '60NORETURN' , -- wCode - varchar(30)
          3 , -- wSeqNo - smallint
          N'欠M 60天無回數' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          'BADDEBT' , -- wCode - varchar(30)
          2 , -- wSeqNo - smallint
          N'壞帳' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          'NEWCREDITEXPIRED' , -- wCode - varchar(30)
          11 , -- wSeqNo - smallint
          N'新批額過期' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          'REDUCEM' , -- wCode - varchar(30)
          10 , -- wSeqNo - smallint
          N'減M' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          'REOWEM' , -- wCode - varchar(30)
          7 , -- wSeqNo - smallint
          N'復M' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'AGENTCREDITLBL' , -- wType - varchar(15)
          'STOPM' , -- wCode - varchar(30)
          1 , -- wSeqNo - smallint
          N'停M' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )


END



