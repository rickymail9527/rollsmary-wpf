IF(SELECT COUNT(1) FROM dbo.mLookUp AS mlu WHERE wType ='REMIT_STORE')= 0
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
VALUES  ( 'REMIT_STORE' , -- wType - varchar(15)
          'WIN2' , -- wCode - varchar(30)
          1 , -- wSeqNo - smallint
          N'WIN2' , -- wTitle - nvarchar(50)
          N'1' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'REMIT_STORE' , -- wType - varchar(15)
          'CS1' , -- wCode - varchar(30)
          2 , -- wSeqNo - smallint
          N'CS1' , -- wTitle - nvarchar(50)
          N'2' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'REMIT_STORE' , -- wType - varchar(15)
          'MA4' , -- wCode - varchar(30)
          3 , -- wSeqNo - smallint
          N'馬4' , -- wTitle - nvarchar(50)
          N'3' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'REMIT_STORE' , -- wType - varchar(15)
          'MA5' , -- wCode - varchar(30)
          4 , -- wSeqNo - smallint
          N'馬5' , -- wTitle - nvarchar(50)
          N'4' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )		
		,
		( 'REMIT_STORE' , -- wType - varchar(15)
          'MA6' , -- wCode - varchar(30)
          5 , -- wSeqNo - smallint
          N'馬6' , -- wTitle - nvarchar(50)
          N'5' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
END

IF(SELECT COUNT(1) FROM dbo.mLookUp AS mlu WHERE wType = 'REMIT_LOC')=0 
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
VALUES  ( 'REMIT_LOC' , -- wType - varchar(15)
          'MAC' , -- wCode - varchar(30)
          1 , -- wSeqNo - smallint
          N'澳門' , -- wTitle - nvarchar(50)
          N'1' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'REMIT_LOC' , -- wType - varchar(15)
          'PHP' , -- wCode - varchar(30)
          2 , -- wSeqNo - smallint
          N'菲律賓' , -- wTitle - nvarchar(50)
          N'2' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)

        )
		,
		( 'REMIT_LOC' , -- wType - varchar(15)
          'AUS' , -- wCode - varchar(30)
          3 , -- wSeqNo - smallint
          N'澳洲' , -- wTitle - nvarchar(50)
          N'3' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( 'REMIT_LOC' , -- wType - varchar(15)
          'KOR' , -- wCode - varchar(30)
          4 , -- wSeqNo - smallint
          N'韓國' , -- wTitle - nvarchar(50)
          N'4' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          0 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
END
