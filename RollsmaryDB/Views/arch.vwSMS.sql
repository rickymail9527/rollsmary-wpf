SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [arch].[vwSMS] AS 

SELECT
[RowID]
,[wCompNo]
,[wCageCodeIn]
,[wDate]
,[wCurDateTime]
,[wShift]
,[wSendGrp]
,[wMessage]
,[wSendDateTime]
,[wType]
,[wLineGrp]
,[wStatus]
,[wUpdBy]
,[wUpdDt]
,[wRelatedAgentCodeIn]
,[wRoomId]
,[wIsSentUpLvl]
,[wBatchNo]
,[wAgentLevel]
,[wReferRid]
,[wActionDt]
,[wSendType]
FROM RollsMary.dbo.eSMS
WHERE 1=0







GO
