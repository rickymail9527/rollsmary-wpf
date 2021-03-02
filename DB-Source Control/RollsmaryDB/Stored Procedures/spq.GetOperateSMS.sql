SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	;WITH cteAllOperateTranSMS AS (
	   SELECT eots.RowID,
			eots.wDate,
			eots.wSMSType,
			eots.wAgentCodeIn,
			eots.wOperateTranRID,
			eots.wOperateTranDtlRID,
			eots.wMessage,
			eots.wSendDateTime,
			eots.wStatus,
			eots.wUpdBy,
			eots.wNeedNotSend
	   FROM dbo.eOperateTranSMS AS eots
	--    UNION ALL
	--    SELECT vots.RowID,
	-- 		vots.wDate,
	-- 		vots.wSMSType,
	-- 		vots.wAgentCodeIn,
	-- 		vots.wOperateTranRID,
	-- 		vots.wOperateTranDtlRID,
	-- 		vots.wMessage,
	-- 		vots.wSendDateTime,
	-- 		vots.wStatus,
	-- 		vots.wUpdBy,
	-- 		vots.wNeedNotSend 
	--    FROM arch.vwOperateTranSMS AS vots
	),
	cteData
	AS(
		SELECT s.RowID, s.wSMSType, s.wAgentCodeIn, ag.wAgentCode, ag.wCName AS wAgentCName, ag.wTelSMS, s.wOperateTranRID, s.wOperateTranDtlRID,
				s.wMessage, s.wNeedNotSend, 0 AS wIsSelect, (CASE WHEN s.wStatus = 'C' THEN 'Y' ELSE 'N' END) AS wSend,	
				s.wStatus, s.wSendDateTime, u.wCName AS wUserName, ag.wAgentCode_Display
		FROM cteAllOperateTranSMS s
			inner join dbo.mAgent ag ON ag.wAgentCodeIn = s.wAgentCodeIn
			inner join dbo.mUsr u ON u.RowID = s.wUpdBy
		WHERE s.wStatus In ('O','C')
			And s.wDate = @pDate
			And (@pAgentCodeIn = '' Or s.wAgentCodeIn = @pAgentCodeIn)
			And (s.wSMSType = @pSMSType)
	),cteCnt
		AS(
			SELECT COUNT(cteData.RowID) AS wCnt
			 FROM cteData
		)
		SELECT cd.*,cc.wCnt FROM
			cteData cd,
			cteCnt cc
		ORDER BY cd.wAgentCode
		OFFSET @pPageSize * (@pPageNum -1) ROWS
		FETCH  NEXT @pPageSize ROWS ONLY
END    



GO
