--2015.08.12 之前的InitSQL Copy to zData/InitSQL2015_08_12
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction_v2_2015-08-12.sql

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFunctionCd IN ('EXPTRANOTHERDTL','AUTHORSOURCE','MONITORPHOTODTL','TABLETRAN','CHIPTRAN_I_DTL','POPUPSTORECTRANSFERTO') AND wActionType = 'UPDATE'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFunctionCd IN ('CHIPTRAN_I_DTL') AND wActionType = 'UPDATEPRINT'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFunctionCd IN ('CHIPTRAN_I_DTL') AND wActionType = 'PRINT'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFunctionCd IN ('EXPTRANOTHERDTL','MONITORPHOTODTL') AND wActionType = 'DELETE'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFucntionCd IN ('POINTSSTATUS') AND wActionType = 'VIEW'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y' WHERE wFucntionCd IN ('POPUPSTORECTRANSFERTO') AND wActionType = 'UPDATE'

UPDATE [dbo].[mFunction] SET wChkStaffCard = 'Y',wChkAuthStaffCard = 'Y'  WHERE wFunctionCd = 'MTHINTERWORKLST' AND wActionType = 'VOID_INTEREST'