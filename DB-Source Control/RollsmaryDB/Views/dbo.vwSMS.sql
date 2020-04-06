SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwSMS]
AS
SELECT
	s.RowID, s.wCompNo, s.wCageCodeIn, s.wDate, s.wCurDateTime, s.wShift, s.wSendGrp, s.wMessage, s.wSendDateTime, s.wType, s.wLineGrp, s.wStatus, 
	s.wUpdBy, s.wUpdDt, s.wRelatedAgentCodeIn, s.wIsSentUpLvl, s.wAgentLevel, s.wBatchNo, s.wRoomId, s.wReferRid,
    s.wActionDt, 
    sd.wSuccessCnt, sd.wFailCnt, sd.wNotSendCnt, sd.wTranID, sd.wSeqNo,
    u.wCName AS wUpdByCName,
    a.wLineGrp AS wAgentLineGrp, a.wViewGrp AS wAgentViewGrp, a.wWrittenLang AS wSMSLang
FROM 
	eSMS s WITH (NOLOCK)
LEFT JOIN
	mAgent a WITH (NOLOCK) ON LEFT(s.wSendGrp, 10) = a.wAgentCodeIn
LEFT JOIN
   	mUsr u ON s.wUpdBy = u.RowID
Left join 
	(Select wRefRowID, wTranID = '', wSeqNo, [C1] as wSuccessCnt, [F] as wFailCnt, [O] as wNotSendCnt
		From (Select wRefRowID, wTranID = '', wSeqNo, wStatus From eSMSDtl WITH (NOLOCK)) as p
		PIVOT (COUNT(wStatus) FOR wStatus IN ([C1], [F], [O])) as pvt) as sd
	on sd.wRefRowID = s.RowID





GO
