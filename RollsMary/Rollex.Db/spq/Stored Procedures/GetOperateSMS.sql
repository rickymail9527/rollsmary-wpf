
/*
	借貸到期/過期SMS
*/
CREATE PROCEDURE [spq].[GetOperateSMS]
(
	/*		
		exec spqGetOperateSMS '', 'DAILY', '2013/02/06'
		exec spqGetOperateSMS '1000010180', 'DAILY', '2013/02/06'
	*/
	@pAgentCodeIn	    AS			VARCHAR(14) = null,	
	@pSMSType			AS			NVARCHAR(20)=null,
	@pDate				AS			DATETIME = NULL,
	@pPageNum			AS			INT = 1,
	@pPageSize			AS			INT = 20			
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;        
	-------------------------------------------------------------------------------
	--- Status (S [Send], CS [Can Send], NS [Not Send])
	WITH cteData
	AS(
		SELECT s.RowID, s.wSMSType, s.wAgentCodeIn, ag.wAgentCode, ag.wCName AS wAgentCName, ag.wTelSMS, wOperateTranRID, s.wOperateTranDtlRID,
				s.wMessage, s.wNeedNotSend, 0 AS wIsSelect, (CASE WHEN s.wStatus = 'C' THEN 'Y' ELSE 'N' END) AS wSend,	
				s.wStatus, s.wSendDateTime, u.wCName AS wUserName, ag.wAgentCode_Display
		FROM eOperateTranSMS s
			inner join mAgent ag ON ag.wAgentCodeIn = s.wAgentCodeIn
			inner join mUsr u ON u.RowID = s.wUpdBy
		WHERE s.wStatus In ('O','C')
			And s.wDate = @pDate
			And (@pAgentCodeIn = '' Or s.wAgentCodeIn = @pAgentCodeIn)
			And (wSMSType = @pSMSType)
	),cteCnt
		AS(
			SELECT COUNT(RowID) AS wCnt
			 FROM cteData
		)
		SELECT cd.*,cc.wCnt FROM
			cteData cd,
			cteCnt cc
		ORDER BY wAgentCode
		OFFSET @pPageSize * (@pPageNum -1) ROWS
		FETCH  NEXT @pPageSize ROWS ONLY
END    



