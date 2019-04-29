--2015.08.12 之前的InitSQL Copy to zData/InitSQL2015_08_12
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_v2_2015-08-12.sql
--update the wParentCd 
UPDATE [dbo].[mFunction] SET wParentCd = 'SYSTEM' WHERE wParentCd = 'BASE'
UPDATE [dbo].[mfunction] SET wActionType = 'UPDATEPOINT' WHERE wFunctionCd = 'PRINTOUTBASE' AND wActionType = 'UPDATE'



--截更
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COMP_SHIFTCUT','ROOT','RollsMary.Rolling.View.RollingLstView', 'SEARCH','A','RollsMary.Rolling.dll',
		   '1','N','N','N', 'N','N','N' )

update mFunction set wActionType='SHIFTCUT',wChkStaffCard='Y' WHERE wActionType='INSERT' and wFunctionCd='COMP_SHIFTCUT'
update mRoleFunction set wActionType='SHIFTCUT' WHERE wActionType='INSERT'and wFunctionCd='COMP_SHIFTCUT'
update mFunction set wActionType='SHIFTCUT',wChkStaffCard='Y' WHERE wActionType='INSERT' and wFunctionCd='PLACE_SHIFTCUT'
update mRoleFunction set wActionType='SHIFTCUT' WHERE wActionType='INSERT'and wFunctionCd='PLACE_SHIFTCUT'

--delete the needn't wActionType
DELETE [dbo].[mFunction] WHERE wFunctionCd IN ('CURRENCY_RATE_DTL')
AND wActionType = 'INSERT'

--欠前消費管理Dtl
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANOTHERDTL','EXPTRANOTHERLST','RollsMary.Expense.View.ExpTranOtherDtlView', 'UPDATE','A','RollsMary.Expense.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANOTHERDTL','EXPTRANOTHERLST','RollsMary.Expense.View.ExpTranOtherDtlView', 'DELETE','A','RollsMary.Expense.dll',
		   '1','Y','N','N', 'N','N','N' )

--場面-->場面管理-->截更
--截更
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('PLACE_SHIFTCUT','PLACE','RollsMary.Rolling.View.RollingLstView', 'SEARCH','A','RollsMary.Place.dll',
		   '1','N','N','N', 'N','N','N' )

update mFunction set wActionType='SHIFTCUT',wChkStaffCard='Y' WHERE wActionType='INSERT' and wFunctionCd='PLACE_SHIFTCUT'
update mRoleFunction set wActionType='SHIFTCUT' WHERE wActionType='INSERT'and wFunctionCd='PLACE_SHIFTCUT'

--delete the wActionType in EXPTRANOTHERLST
DELETE [dbo].[mFunction] WHERE wActionType IN('UPDATE','DELETE') AND wFunctionCd = 'EXPTRANOTHERLST'

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AUTHORSOURCE','SYSTEM','RollsMary.Master.View.AuthorSourceView', 'UPDATE','A','RollsMary.Master.dll',
		   '1','Y','N','N', 'N','N','N' )

--MonitorPhotoLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONITORPHOTOLST','SYSTEM','RollsMary.Master.View.MonitorPhotoLstView', 'MENU','A','RollsMary.Master.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONITORPHOTOLST','SYSTEM','RollsMary.Master.View.MonitorPhotoLstView', 'SEARCH','A','RollsMary.Master.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONITORPHOTOLST','SYSTEM','RollsMary.Master.View.MonitorPhotoLstView', 'INSERT','A','RollsMary.Master.dll',
		   '1','N','N','N', 'N','N','N' )
--MonitorPhotoDtl
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONITORPHOTODTL','MONITORPHOTOLST','RollsMary.Master.View.MonitorPhotoDtlView', 'UPDATE','A','RollsMary.Master.dll',
		   '1','Y','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONITORPHOTODTL','MONITORPHOTOLST','RollsMary.Master.View.MonitorPhotoDtlView', 'DELETE','A','RollsMary.Master.dll',
		   '1','Y','N','N', 'N','N','N' )

--TableTran
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TABLETRAN','TABLETRANLST','RollsMary.Place.View.TableTranView', 'UPDATE','A','RollsMary.Place.dll',
		   '1','Y','N','N', 'N','N','N' )

--The wActionType For Report 
DELETE FROM dbo.mFunction WHERE wFunctionCd IN('CHIPSTORE2RPT') AND wActionType = 'PRINT'
DELETE FROM dbo.mFunction WHERE wFunctionCd IN('CHIPSTORE1RPT') AND wActionType = 'EXPORT'


INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTDTL','AGENTLST','RollsMary.Agent.View.AgentDtlView', 'SMS','A','RollsMary.Agent.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CAPITALTRAN_H_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'PRINT','A','RollsMary.Store.dll',
		   '3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CAPITALTRAN_F_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'PRINT','A','RollsMary.Store.dll',
		   '3','N','N','N', 'N','N','N' )


INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CHIPTRAN_B_LST','STORE','RollsMary.Store.View.ChipTranBLstView', 'EXPORT','A','RollsMary.Store.dll',
		   '1','N','N','N', 'N','N','N' )

--CHIPTRAN_I_LST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CHIPTRAN_I_LST','STORE','RollsMary.Store.View.ChipTranBLstView', 'EXPORT','A','RollsMary.Store.dll',
		   '1','N','N','N', 'N','N','N' )
--CAPITALTRAN_M_LST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CAPITALTRAN_M_LST','STORE','RollsMary.Store.View.CapitalTranMLstView', 'EXPORT','A','RollsMary.Store.dll',
		   '1','N','N','N', 'N','N','N' )
--CAPITALTRAN_H_LST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CAPITALTRAN_H_LST','STORE','RollsMary.Store.View.CapitalTranHLstView', 'EXPORT','A','RollsMary.Store.dll',
		   '1','N','N','N', 'N','N','N' )

--OTHERJUNKERLST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OTHERJUNKETLST','OTHER','RollsMary.Others.View.OtherJunketLstView', 'MENU','A','RollsMary.Others.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OTHERJUNKETLST','OTHER','RollsMary.Others.View.OtherJunketLstView', 'INSERT','A','RollsMary.Others.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OTHERJUNKETLST','OTHER','RollsMary.Others.View.OtherJunketLstView', 'EDIT','A','RollsMary.Others.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OTHERJUNKETLST','OTHER','RollsMary.Others.View.OtherJunketLstView', 'SEARCH','A','RollsMary.Others.dll',
		   '1','N','N','N', 'N','N','N' )

--OTHERJUNKETDTL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OTHERJUNKERDTL','OTHERJUNKERLST','RollsMary.Others.View.OtherJunketDTLView', 'UPDATE','A','RollsMary.Others.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PROFILE','SYSTEM','RollsMary.Core.View.ProfileView','UPDATE','A','RollsMary.Core.dll',2,'Y','N','N', 'N','N','N')

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('POINTSSTATUS','AGENT_SUMMARY','RollsMary.Agent.View.AgentSummaryView','VIEW','A','RollsMary.Agent.dll','1','Y','N','N','N','N','N')

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('AGENTSPECIAL','AGENTDTL','RollsMary.Agent.View.AgentDtlView','VIEW','A','RollsMary.Agent.dll','1','N','N','N','N','N','N')

UPDATE mFunction SET wParentCd = 'AGENTDTL' WHERE wFunctionCd IN ('AGENTJUNKETLST','AGENTJUNKETSALESLST')

--CHIPTRAN_I_DTL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHIPTRAN_I_DTL','CHIPTRAN_I_LST','RollsMary.Store.View.ChipTranDtlView','PRINT','A','RollsMary.Store.dll','1','Y','N','N','N','N','N')
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHIPTRAN_I_DTL','CHIPTRAN_I_LST','RollsMary.Store.View.ChipTranDtlView','RESET','A','RollsMary.Store.dll','1','N','N','N','N','N','N')
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHIPTRAN_I_DTL','CHIPTRAN_I_LST','RollsMary.Store.View.ChipTranDtlView','UPDATE','A','RollsMary.Store.dll','1','Y','N','N','N','N','N')
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('CHIPTRAN_I_DTL','CHIPTRAN_I_LST','RollsMary.Store.View.ChipTranDtlView','UPDATEPRINT','A','RollsMary.Store.dll','1','Y','N','N','N','N','N')


INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('EXPENDCARDINOROUTSIDE','MEMBERCARD','RollsMary.Agent.Popup.View.PopupByCageItemView','EXPORT','A','RollsMary.AGENT.dll','1','N','N','N','N','N','N')

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('POPUPSTORECTRANSFERTO','AGENT_SUMMARY','RollsMary.Agent.Popup.View.PopupStoreCTransferToView','UPDATE','A','RollsMary.AGENT.dll','1','Y','N','N','N','N','N')


--MTHINTERWORKLST,CANCEL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('MTHINTERWORKLST','STORE','RollsMary.Store.View.MthInterWorkLstView','VOID_INTEREST','A','RollsMary.STORE.dll','1','Y','N','Y','N','N','N')

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y',wChkAuthStaffCard = 'Y'  WHERE wFunctionCd = 'MTHINTERWORKLST' AND wActionType = 'VOID_INTEREST'
