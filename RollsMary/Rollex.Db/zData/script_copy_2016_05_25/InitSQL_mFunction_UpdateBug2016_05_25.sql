--2015.11.25 之前的InitSQL Copy to zData/InitSQL2015_11_25
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_mParam_v2db_2015_11_25.sql

DELETE mFunction where wFunctionCd = 'AGENTREMARKHISLST' and wParentCd = 'SYSTEM'

UPDATE mFunction set wParentCd = 'DEVICELST' where wFunctionCd = 'DEVICEDTL' and wActionType = 'EDIT'
UPDATE mFunction set wParentCd = 'REMITTANCETRANLST' where wFunctionCd = 'REMITTANCETRANDTL' and wActionType in('DELETE','UPDATE')