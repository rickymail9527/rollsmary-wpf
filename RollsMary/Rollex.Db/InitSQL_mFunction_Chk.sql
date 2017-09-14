--Update 票單管理-->部門設定 的wFunctionCd from DEPARTMENTLST to ACCOUNTING_DEPARTMENTLST,from DEPARTMENTDTL to ACCOUNTING_DEPARTMENTDTL


/*
-- 2016-04-26 Updated to v2db
DELETE FROM dbo.mFunction WHERE wFunctionCd='DEPARTMENTLST' AND wParentCd='ACCOUNTING'
DELETE FROM dbo.mFunction WHERE wFunctionCd='DEPARTMENTDTL' AND wDllName='RollsMary.Accounting.dll'
DELETE FROM dbo.mRoleFunction WHERE wFunctionCd='DEPARTMENTLST' AND wActionType='DELETE'
DELETE FROM dbo.mRoleFunction WHERE wFunctionCd='DEPARTMENTDTL' AND wActionType='DELETE'

UPDATE dbo.mRoleFunction SET wStatus='A' WHERE wFunctionCd='DEPARTMENTDTL' AND wActionType='UPDATE'

--Update 會計模塊Menu的排序
UPDATE dbo.mFunction  SET wSort = '1' WHERE wFunctionCd IN ('CHARTOFACC') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '5' WHERE wFunctionCd IN ('ACCOUNTING_DEPARTMENTLST') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '10' WHERE wFunctionCd IN ('VOULST') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '15' WHERE wFunctionCd IN ('BALANCESHEET') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '20' WHERE wFunctionCd IN ('PROFITANDLOSS') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '25' WHERE wFunctionCd IN ('PROFITANDLOSSSTANDARD') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '30' WHERE wFunctionCd IN ('COMPEXPSHARELST') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '35' WHERE wFunctionCd IN ('FXRATELST') AND wParentCd = 'ACCOUNTING'
UPDATE dbo.mFunction  SET wSort = '40' WHERE wFunctionCd IN ('VOUDTLLSTENQUIRY') AND wParentCd = 'ACCOUNTING'

-- end 2016-04-26 Updated to v2db
*/

--營運管理搜索需要經手人
UPDATE dbo.mFunction SET wChkStaffCard = 'Y' WHERE wFunctionCd = 'OPERATETRANLST' AND wActionType = 'SEARCH'

--營運-->營運公司保證金pupup命名空間
UPDATE dbo.mFunction SET wNamespace = 'RollsMary.Operate.View.OperateCompCreditDtlView',wParentCd='OPERATECOMPCREDIT' WHERE wFunctionCd = 'OPERATECOMPCREDITDTL' AND wActionType = 'UPDATE'