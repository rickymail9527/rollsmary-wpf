SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetOperateAppSMS]
(
	-- Example: exec spqGetOperateAppSMS '1000010180', 20, 1000325652, 'N'
	@pAgentCodeIn 			varchar(14),
    @pPageSize				INT = 20,
    @pSmsRID				BIGINT = 0,
    @pIsForward				VARCHAR(1) = 'Y',
    @pSMSType				VARCHAR(50) = '',
    @pDateFrom				DATETIME2 = '0001-01-01',
    @pDateTo				DATETIME2 = '0001-01-01'
)
AS
BEGIN
	SET NOCOUNT ON;
    
    SELECT 
		smsd.RowID, wAppReadStatus = (case when smsd.wAppReadStatus = 'Y' then '' else N'未讀' end),
 		sms.wCompNo, sms.wCageCodeIn, sms.wDate, sms.wCurDateTime, sms.wShift, sms.wSendGrp, sms.wMessage,
		sms.wSendDateTime, sms.wType, sms.wLineGrp, sms.wStatus, sms.wUpdBy, sms.wUpdDt,
		sms.wRelatedAgentCodeIn, sms.wRoomId, sms.wIsSentUpLvl, sms.wBatchNo, sms.wAgentLevel, sms.wReferRid
    FROM
		(	SELECT TOP (@pPageSize) RowID, wAppReadStatus, wRefRowID
			FROM eSMSDtl 
			WHERE wAgentCodeIn = @pAgentCodeIn 
			AND wAppsID = 'RollexOperate' 
			ORDER BY (CASE WHEN @pIsForward = 'Y' THEN wSendDateTime ELSE '2001-01-01' END), 
					 (CASE WHEN @pIsForward = 'N' THEN wSendDateTime ELSE '2001-01-01' END) DESC
		)  smsd
     INNER JOIN
     	eSMS sms ON smsd.wRefRowID = sms.RowID 
    WHERE
     	(ISNULL(@pSMSType,'') = '' OR sms.wType = @pSMSType)
     AND
     	(ISNULL(@pDateFrom, '0001-01-01') = '0001-01-01' OR sms.wCurDateTime >= @pDateFrom)
     AND
     	(ISNULL(@pDateTo, '0001-01-01') = '0001-01-01' OR sms.wCurDateTime < DATEADD(DAY, 1, @pDateTo))
     ORDER BY
     	sms.wCurDateTime DESC
   
END




GO
