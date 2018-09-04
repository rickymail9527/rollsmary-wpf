INSERT INTO RollsMary.dbo.mLookUp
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
VALUES  ( 'GameType' , -- wType - varchar(15)
          'BACCARAT' , -- wCode - varchar(30)
          1 , -- wSeqNo - smallint
          N'百家樂' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        ),
		( 'GameType' , -- wType - varchar(15)
          'ROULETTE' , -- wCode - varchar(30)
          2 , -- wSeqNo - smallint
          N'輪盤' , -- wTitle - nvarchar(50)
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
		( 'GameType' , -- wType - varchar(15)
          'JUMBO' , -- wCode - varchar(30)
          3, -- wSeqNo - smallint
          N'大細' , -- wTitle - nvarchar(50)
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
		( 'GameType' , -- wType - varchar(15)
          'BLACKJACK' , -- wCode - varchar(30)
          4, -- wSeqNo - smallint
          N'廿一點' , -- wTitle - nvarchar(50)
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
		( 'GameType' , -- wType - varchar(15)
          'POKER' , -- wCode - varchar(30)
          5, -- wSeqNo - smallint
          N'POKER' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'N' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )

DROP TABLE RollsMary.dbo.mGame