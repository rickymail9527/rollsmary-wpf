

IF NOT EXISTS( SELECT * FROM dbo.mSysTable WHERE wItemCode = 'EXPRPTPROMOTION') BEGIN
INSERT INTO dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'EXPRPTPROMOTION' , -- wItemCode - varchar(50)
          N'消費報表廣告' , -- wDesc - nvarchar(100)
          N'太阳城BTM卡独家专享四重奏 ─ 专享优惠比现金消费更划算

第【1】重奏：独家88折(为您缔造美丽世界酒水单可专享88折,优惠套餐除外）

第【2】重奏：消费一比一(到美丽世界消费，额度不用折算，消费更尽情)

第【3】重奏：凭卡结账自动汇算0.971(为你确切到消费汇算)

第【4】重奏：配套服务免收额外服务费（于美丽世界的消费模式，让您享有最好优惠）' , -- wValue - nvarchar(3000)
          'SYS' , -- wType - varchar(10)
          0 , -- wCompNo - int
          1 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )



		END