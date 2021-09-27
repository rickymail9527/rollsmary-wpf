USE RollsMary

BEGIN	 TRAN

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
