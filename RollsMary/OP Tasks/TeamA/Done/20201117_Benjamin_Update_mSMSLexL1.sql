USE RollsMary

BEGIN	 TRAN

/*------------------------------------------------------------------------
	SMS_FOREIGN_ADDCAPITAL - Type 5
---------------------------------------------------------------------------*/
SELECT *
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>(加彩)<wForeignSeqNo>
--<wGameSite>
--[<wForeignAgent>](rollsmary://<wAgentCodeIn>)<w2ForeignAgentNickName><wAuthBoss>
--身份：<wAccountType>
--<wSysIdentity>
--客人：<wCustCName>
--本金：<wNewNetCapital>
--加彩：<wCapitalTmpStr>
--總本金：<wCapital>

--<wExangeRateStr><w2CompPortion><w2Remark>
--助理員工和電話：<wFollowStaff>
--服務員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_ADDCAPITAL' AND wRecipientType=5


/*------------------------------------------------------------------------
	SMS_FOREIGN_ADDCAPITAL - Type 6
---------------------------------------------------------------------------*/
SELECT *
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>太陽城海外團(加彩)訊息 <wForeignSeqNo>
--<wGameSite>
--<w2YourAgent><w2AgentLine> <wAgentString>
--身份：<wAccountType>
--客人：<wCustCName>
--出碼日期：<wDate>
--本金：<wNewNetCapital>
--加彩：<wCapitalTmpStr>
--總本金：<wCapital><wExangeRateStr><w2CompPortion>
--<wtxtTableAmt>：<wGambleTableDownAmt> - <wGambleTableUpAmt>

--<wTotalWinLoss>
--總轉碼：<wNewTtlRolling><wTakeCash>

--<wtxtOnTable>：<wOnTableAmtStr><w2Remark>
--助理員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_ADDCAPITAL' AND wRecipientType=6



/*------------------------------------------------------------------------
	SMS_FOREIGN_OPENCONT - Type 5
---------------------------------------------------------------------------*/

SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>(續場)<wForeignSeqNo>
--<wGameSite>
--[<wForeignAgent>](rollsmary://<wAgentCodeIn>)<w2ForeignAgentNickName><wAuthBoss>
--身份：<wAccountType>
--<wSysIdentity>
--客人：<wCustCName>
--本金：<wCapital>

--<wExangeRateStr><w2CompPortion><w2Remark>
--助理員工和電話：<wFollowStaff>
--服務員工和電話：<wFollowTel>
--<w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_OPENCONT' AND wRecipientType=5


/*------------------------------------------------------------------------
	SMS_FOREIGN_OPENCONT - Type 6
---------------------------------------------------------------------------*/
SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>太陽城海外團(續場)訊息 <wForeignSeqNo>
--<wGameSite>
--<w2YourAgent><w2AgentLine> <wAgentString>
--身份：<wAccountType>
--客人：<wCustCName>
--出碼日期：<wDate>
--今場本金：<wCapital><wExangeRateStr><w2CompPortion>
--<wtxtTableAmt>：<wGambleTableDownAmt> - <wGambleTableUpAmt>

--<wTotalWinLoss>
--總轉碼：<wNewTtlRolling><wTakeCash>
--<w2Remark>
--助理員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_OPENCONT' AND wRecipientType=6


/*------------------------------------------------------------------------
	SMS_FOREIGN_OPEN - Type 5
---------------------------------------------------------------------------*/
SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>(開場)<wForeignSeqNo>
--<wGameSite>
--[<wForeignAgent>](rollsmary://<wAgentCodeIn>)<w2ForeignAgentNickName><wAuthBoss>
--身份：<wAccountType>
--<wSysIdentity>
--客人：<wCustCName>
--本金：<wCapital>
--<wExangeRateStr><w2CompPortion><w2Remark>
--助理員工和電話：<wFollowStaff>
--服務員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_OPEN' AND wRecipientType=5


/*------------------------------------------------------------------------
	SMS_FOREIGN_OPEN - Type 6
---------------------------------------------------------------------------*/
SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>太陽城海外團(開場)訊息 <wForeignSeqNo>
--<wGameSite>
--<w2YourAgent><w2AgentLine> <wAgentString>
--身份：<wAccountType>
--客人：<wCustCName>
--出碼日期：<wDate>
--今場本金：<wCapital><wExangeRateStr><w2CompPortion>
--<wtxtTableAmt>：<wGambleTableDownAmt> - <wGambleTableUpAmt><w2Remark>
--助理員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_OPEN' AND wRecipientType=6


/*------------------------------------------------------------------------
	SMS_FOREIGN_CLOSE - Type 5
---------------------------------------------------------------------------*/
SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>(離場)<wForeignSeqNo>
--<wGameSite>
--[<wForeignAgent>](rollsmary://<wAgentCodeIn>)<w2ForeignAgentNickName><wAuthBoss>
--身份：<wAccountType>
--<wSysIdentity>
--客人：<wCustCName>
--本金：<wCapital>

--<wThisWinLoss>
--本場轉碼：<wRolling>

--<wTotalWinLoss>
--總轉碼：<wNewTtlRolling><w2Expense><w2TtlPoint><wTakeCash>
--<wExangeRateStr><w2CompPortion><w2Remark>
--助理員工和電話：<wFollowStaff>
--服務員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_CLOSE' AND wRecipientType=5


/*------------------------------------------------------------------------
	SMS_FOREIGN_CLOSE - Type 6
---------------------------------------------------------------------------*/
SELECT * 
--UPDATE sml SET sml.wTemplateValue = N'<w2IsUpdate>太陽城海外團(離場)訊息 <wForeignSeqNo>
--<wGameSite>
--<w2YourAgent><w2AgentLine> <wAgentString>
--身份：<wAccountType>
--客人：<wCustCName>
--出碼日期：<wDate>
--本金：<wCapital><wExangeRateStr><w2CompPortion>
--<wtxtTableAmt>：<wGambleTableDownAmt> - <wGambleTableUpAmt>

--<wThisWinLoss>
--本場轉碼：<wRolling>

--<wTotalWinLoss>
--總轉碼：<wNewTtlRolling><w2Expense><w2TtlPoint><wTakeCash>

--<wtxtOnTable>：<wOnTableAmtStr>
--<w2Remark>
--助理員工和電話：<wFollowTel><w2GunnerInfo>
--入數日期：<wCurDateTime>'
FROM RollsMary.dbo.mSMSLexL1 sml WHERE wLang='zh-TW' AND wTemplateType='SMS_FOREIGN_CLOSE' AND wRecipientType=6


COMMIT
