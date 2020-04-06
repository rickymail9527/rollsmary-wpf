SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [dbo].[vwForeignTranAgent]
AS
	Select 
		eft.RowID, eft.wForeignTranRID, eft.wAgentCodeIn,  eft.wRatio, eft.wCommRate, eft.wUpdBy, eft.wUpdDt,
		(CASE WHEN eft.wParticipantName !='' THEN eft.wParticipantName ELSE m.wCName END) as wCName, eft.wParticipantType, eft.wParticipantName,
		m.wAgentCode, m.wAgentCode_Old, m.wSex, m.wAgentLevel, m.wStatus, m.wStoreLock, m.wStoreNegative, m.wCageCodeIn, m.wRemark,	   
		m.wSort1, m.wSort2, m.wSort3
	From 
		eForeignTranAgent eft
	Left Join 
		mAgent m on eft.wAgentCodeIn =m.wAgentCodeIn








GO
