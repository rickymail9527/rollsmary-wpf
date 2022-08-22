INSERT INTO dbo.mSysTable
        ( wItemCode ,
          wDesc ,
          wValue ,
          wType ,
          wCompNo ,
          wIsEditByUser ,
          wLocationGrp
        )
VALUES  ( 'TELEBET_LUCKYSTAR_AGENTCODE' , -- wItemCode - varchar(50)
          N'電投公司幸運星代理號碼' , -- wDesc - nvarchar(100)
          N'ELS888' , -- wValue - nvarchar(3000)
          'COMP_CTRL' , -- wType - varchar(10)
          0 , -- wCompNo - int
          0 , -- wIsEditByUser - smallint
          ''  -- wLocationGrp - varchar(15)
        )

INSERT INTO dbo.mTelebetComp
        ( wType ,
          wStatus ,
          wAgentCodeIn ,
          wCompanyCode ,
          wCompanyName ,
          wCompCurrCode ,
          wCompTel,
		  wIsUnlimit,
		  wGameOpUserIdPreFix
        )
VALUES  ( 'GAME_OPERATOR' , -- wType - varchar(20)
          'A' , -- wStatus - char(1)
          '9500026486' , -- wAgentCodeIn - varchar(14)
          'ELS888' , -- wCompanyCode - varchar(20)
          N'Lucky Star' , -- wCompanyName - nvarchar(40)
          'CNY' , -- wCompCurrCode - varchar(3)
          '',  -- wCompTel - varchar(50)
		  'Y',
		  'mag'
        )