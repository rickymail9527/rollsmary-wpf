SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwOperateCompDtl]
AS
select oc.RowID, oc.wOperateCompRID,oc.wCurDateTime,oc.wAgentCodeIn,oc.wCName,oc.wTelSMS, oc.wRemark,oc.wShare, 
		oc.wCreateDateTime,	oc.wTerminatedDateTime,oc.wStatus, oc.wIsSMSShowAgent, oc.wIsSMSShowAllRatio, oc.wIsManagement, c.wMain, oc.wUpdBy, oc.wUpdDt,
	   oc.wUseAppNotify, oc.wSendSMS, 
       p.wCName as wUpdCName, p.wName as wUpdEName,mg.wAgentCode_Display 
	From mOperateCompDtl oc
	left join mOperateComp c on c.RowID = oc.wOperateCompRID
	left join mAgent mg on mg.wAgentCodeIn = oc.wAgentCodeIn
	Left Join mUsr p on p.RowId = oc.wUpdBy




GO
