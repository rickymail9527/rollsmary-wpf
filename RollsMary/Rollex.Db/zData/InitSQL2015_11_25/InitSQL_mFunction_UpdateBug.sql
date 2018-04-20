--2015.08.12 之前的InitSQL Copy to zData/InitSQL2015_08_12
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_v2_2015-08-12.sql

Update mFunction Set wParentCd  = 'AGENT_SUMMARY' where wFunctionCd = 'SETTLEINSTANT'

Update mFunction set wParentCd = 'IOUPENALTYADJLST_IOU' where wFunctionCd = 'IOUPENALTYADJDTL_IOU'