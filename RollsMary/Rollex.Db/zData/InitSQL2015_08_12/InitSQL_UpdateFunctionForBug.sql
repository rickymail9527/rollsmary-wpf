--2015.07.20 之前的InitSQL Copy to zData/InitSQL2015_07_20
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction2015_07_20_v2db.sql

DELETE mFunction WHERE wFunctionCd = 'WINLOSE'

DELETE  mFunction WHERE wFunctionCd = 'ROLLINGDTL' and wActionType = 'menu'

DELETE mFunction WHERE wFunctionCd = 'AGENTLST' AND wParentCd = 'SYSTEM'

DELETE mFunction WHERE wFunctionCd = 'AGENTREMARKHISLST' AND wParentCd = 'SYSTEM'

DELETE mFunction WHERE wFunctionCd = 'AGENT_SUMMARY' AND wActionType IN('COMPALLSTATUS','CREDITCONTROL','CREDITSTATUS','CUSTOMER','LASTESTWINLOSS','MEMBERCARD','ROLLINGAMT');