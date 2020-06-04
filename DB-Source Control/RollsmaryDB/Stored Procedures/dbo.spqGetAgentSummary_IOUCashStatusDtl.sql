SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_IOUCashStatusDtl] (
	-- this is use for 查數易, IOU Detail Popup		
	/*			
		exec spqGetAgentSummary_IOUCashStatusDtl '1000010180', 0, '', 'N', 'N', 'N', 'N','CH'	-- AA1
		exec spqGetAgentSummary_IOUCashStatusDtl '1000010180', 0, '', 'N', 'Y', 'N', 'N','CH'	-- AA1
		exec spqGetAgentSummary_IOUCashStatusDtl '1000010180', 0, '', 'N', '', 'N', 'N','CH'	-- AA1
	*/
	@pAgentCodeIn AS VARCHAR(14), 
	@pCompNo AS INT, 
	@pTranType AS VARCHAR(5) = '',
	@pWithDownLv AS VARCHAR(1) = 'N', 
	@pIsExpire AS VARCHAR(1), --''=己簽, 'N'=未過期, 'Y'=已過期
	@pShow2ndShareIOU AS VARCHAR(1) = 'N', 
	@pIsSHRMode AS VARCHAR(1) = 'N', 
	@pIOUType AS VARCHAR(5) = 'CH'
	)
AS
BEGIN
	SET NOCOUNT ON
	
	DECLARE @sCutOffDate DATETIME, @sIOUPenalty NUMERIC (18,4)

	SET @sCutOffDate = CONVERT(DATE, Getdate())

	--;With cteIOUBonusHold as (
	--	SELECT 
	--		rtd.wIOURefNo, 'Y' AS 'wHasIOUBonusHold'
	--	FROM
	--		eRollTranDtl rtd WITH (NOLOCK)
	--	INNER JOIN
	--		eIOUBonus iouB ON iouB.wRollTranNo = rtd.wTranNo
	--	WHERE
	--		iouB.wStatus='H'
	--	GROUP BY
	--		rtd.wIOURefNo
	--)
	SELECT ROW_NUMBER() OVER (
			ORDER BY ag.wAgentCode, e.wCurDateTime) AS RowID,
		c.wShortName as wCompShortName,
		'' AS wHasIOUBonusHold,
		ag.wAgentCode, ag.wCName AS wAgentCName, e.wCurDateTime, isnull(mc.wCustCName, '') AS wBorrower, e.wRefNo, e.wAmount, (e.wAmount - e.wTotSetAmt) AS wPendingAmount, 
		e.wRemark, e.wCreditDay, (datediff(day, Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate) + 1) AS wDaysPassed, e.wTranType, u.wCName AS wUserName,e.wCurrCode
	FROM eIOUTran e
	INNER JOIN mAgent ag WITH (NOLOCK) ON ag.wAgentCodeIn = e.wAgentCodeIn
	--Left Join cteIOUBonusHold iouBH ON iouBH.wIOURefNo = e.wRefNo
	LEFT JOIN mCompany c WITH (NOLOCK) ON c.wCompNo = e.wCompNo
	LEFT JOIN mCustomer mc WITH (NOLOCK) ON mc.RowID = e.wCustomerRid
	LEFT JOIN mUsr AS u WITH (NOLOCK) ON u.RowID = e.wUpdBy
	WHERE (@pIsExpire = '' OR 
			(@pIsExpire = 'Y' AND (datediff(day, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate) + 1 - e.wCreditDay) > 0) OR 
			(@pIsExpire = 'N' AND (datediff(day, CONVERT(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime)), @sCutOffDate) + 1 - e.wCreditDay) <= 0)) 
		AND e.wAgentCodeIn = @pAgentCodeIn 
		AND e.wIOUType = @pIOUType
		AND wTranType LIKE '%O'
		AND e.wstatus = 'O' 
		AND (@pCompNo = 0 OR e.wCompNo = @pCompNo)
	ORDER BY ag.wAgentCode, e.wCurDateTime DESC
END




GO
