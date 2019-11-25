UPDATE [RollsMary].[dbo].[mSMSLexL1] SET wTemplateValue=N'<w2IsCashCustomer><wCompName>
[<wAgentCode_Display>](rollsmary://<wAgentCodeIn>)
<wAgentCName><w2AgentNickName><wAuthBoss>
身份級別：[<wAccountType><w2LevelType>] [<wSysIdentity>]
帳房離場：<wOutDateTimeStr>
本金 : <wRollingKeyStr>
轉碼 : <wRollingStr>
上下數 : <wWinLossStr> <wSMSAgentFollowStr>'
  -- select * from [RollsMary].[dbo].[mSMSLexL1]
  WHERE RowID='10000000021733' AND  wTemplateType='SMS_ROLLTRAN_EXPIRED_HOLD'  
