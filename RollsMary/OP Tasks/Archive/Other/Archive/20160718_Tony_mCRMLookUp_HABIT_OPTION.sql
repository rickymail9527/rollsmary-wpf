USE RollsMary;

DECLARE @Habit_Option varchar(15) = 'HABIT_OPTION';

SELECT * FROM dbo.mCRMLookUp mclu 
WHERE wType = @Habit_Option;

/*
INSERT INTO dbo.mCRMLookUp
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
VALUES  ( @Habit_Option , -- wType - varchar(15)
          '1' , -- wCode - varchar(36)
          1 , -- wSeqNo - smallint
          N'喜歡' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'Y' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( @Habit_Option , -- wType - varchar(15)
          '2' , -- wCode - varchar(36)
          2 , -- wSeqNo - smallint
          N'不喜歡' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'Y' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )
		,
		( @Habit_Option , -- wType - varchar(15)
          '3' , -- wCode - varchar(36)
          3 , -- wSeqNo - smallint
          N'敏感' , -- wTitle - nvarchar(50)
          N'' , -- wDescr - nvarchar(500)
          'Y' , -- wActive - char(1)
          1000000000 , -- wUpdBy - bigint
          SYSDATETIME() , -- wUpdDt - datetime2
          N'' , -- wUserLineGrp - nvarchar(10)
          '' , -- wParentCode - varchar(15)
          'Y' , -- wCanEdit - char(1)
          'Y'  -- wCanSelect - char(1)
        )

		*/