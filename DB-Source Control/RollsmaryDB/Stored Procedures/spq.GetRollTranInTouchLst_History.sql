SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec [spq].[GetRollTranInTouchLst_History]
	exec [spq].[GetRollTranInTouchLst_History] '10000000010779'
*/
CREATE PROCEDURE [spq].[GetRollTranInTouchLst_History]
(
	@pRollTranNo VARCHAR(14) = null
)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteInTouch AS
	(
		SELECT t.RowID ,
               t.wCompNo ,
               t.wLatitude ,
               t.wLongitude ,
               t.wPublicIP ,
               t.wRollTranNo ,
               t.wSeq ,
               t.wCurDateTime ,
               t.wRemark ,
               t.wStatus ,
               t.wUpdDt ,
               t.wUpdBy ,
               t.wRecordDatetime ,
               t.wIsAPI FROM eVIPRollTranInTouch t WHERE (@pRollTranNo IS NULL OR t.wRollTranNo = @pRollTranNo)
	),
	cteInTouchAgentIdentity AS (
		SELECT t.RowID ,
               t.wTableRid ,
               t.wTableName ,
               t.wAuthIdentity,
			   mlu.wTitle AS wAuthIdentityCName
		FROM eVIPInTouchAgentIdentity t INNER JOIN dbo.mLookUp mlu ON t.wAuthIdentity = mlu.wCode AND mlu.wType = 'ACCT_AUTHTYPE'
		WHERE t.wTableRid IN (SELECT rowid FROM cteInTouch) AND t.wTableName = 'eVIPRollTranInTouch'
	),
	cteInTouchAgentIdentityToXML AS (
		SELECT t2.wTableRid,  wAgentIdentity = STUFF(
             (SELECT ',' + t1.wAuthIdentityCName
              FROM cteInTouchAgentIdentity t1
              WHERE t1.wTableRid = t2.wTableRid
              FOR XML PATH (''))
             , 1, 1, '') from cteInTouchAgentIdentity t2
		GROUP by wTableRid
	),
	cteInTouchServiceStaff AS (
		SELECT s.*,u.wName,u.wCName FROM eVIPServiceStaff s INNER JOIN dbo.mUsr u ON s.wUsrRID = u.RowID WHERE s.wTableRid IN (SELECT rowid FROM cteInTouch) AND s.wTableName = 'eVIPRollTranInTouch'
	),
	cteInTouchServiceStaffToXML AS (
		SELECT t2.wTableRid,  wStaffName = STUFF(
             (SELECT ',' + t1.wCName
              FROM cteInTouchServiceStaff t1
              WHERE t1.wTableRid = t2.wTableRid
              FOR XML PATH (''))
             , 1, 1, '') from cteInTouchServiceStaff t2
		GROUP by wTableRid
	)
	SELECT 
			t.RowID,
			t.wRollTranNo,
			t.wStatus,
			t.wRemark,
			t.wCurDateTime,
			agentIdentity.wAgentIdentity,
			servicestaff.wStaffName,
			rt.wAgentCodeIn
	FROM 
		eVIPRollTranInTouch t 
		INNER JOIN cteInTouchAgentIdentityToXML agentIdentity ON t.RowID = agentIdentity.wTableRid 
		INNER JOIN cteInTouchServiceStaffToXML servicestaff ON t.RowID  = servicestaff.wTableRid
		INNER JOIN dbo.eRollTran rt ON rt.RowID = t.wRollTranNo
	ORDER BY 
		t.wCurDateTime
	--WHERE t.wStatus NOT IN ('N')

		--SELECT * FROM eVIPRollTranInTouch WHERE wRollTranNo = '10000000010779'
		--SELECT * FROM dbo.eVIPInTouchAgentIdentity WHERE wTableRid = '10000000010000' AND wTableName = 'eVIPRollTranInTouch'
		--SELECT * FROM eVIPServiceStaff WHERE wTableRid = '10000000010000' AND wTableName = 'eVIPRollTranInTouch'

		--SELECT * FROM dbo.mLookUp WHERE wcode LIKE '%AUTH%'

		--SELECT * FROM dbo.mLookUp WHERE wType = 'ACCT_AUTHTYPE'

END
GO
