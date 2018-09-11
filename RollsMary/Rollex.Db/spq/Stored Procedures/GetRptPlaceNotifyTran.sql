CREATE PROCEDURE [spq].[GetRptPlaceNotifyTran] (
/*
	版面:	現金確認資料報表
	Remark :
	exec  [spq].[GetRptPlaceNotifyTran]  0,'','2016-05-16','2017-05-16','N',''
		
*/
	@pCompNo BIGINT = 0,
	@pAgentCodeIn VARCHAR(14) = '',
	@pStartDate DATETIME2(7),
	@pEndDate DATETIME2(7),
	@pShowConfirmed CHAR(1),
	@pLineGrp	VARCHAR(10)		--20170516 R#30577 加上wLineGrp處理
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT epnt.RowID, wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo,mc.wCName as wCompCName, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, wDescrption, wAmount, wCurDateTime, wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, wConfirmBy, wConfirmDt, wMarketResponseStaff, mcu.wCName AS wConfirmedCName,
	mcu.wUsrId
	FROM dbo.ePlaceNotifyTran epnt
	INNER JOIN dbo.eRollTran ert ON epnt.wRollTranRID = ert.RowID
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = epnt.wAgentCodeIn
	LEFT JOIN dbo.mUsr mu ON epnt.wCreateBy = mu.RowID
	LEFT JOIN dbo.mUsr mcu ON epnt.wConfirmBy = mcu.RowID
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = epnt.wCompNo
	LEFT JOIN dbo.mAgentAssistance maa ON maa.wAgentCodeIn = epnt.wAgentCodeIn
	WHERE (epnt.wCompNo = @pCompNo OR @pCompNo = 0)
	AND (@pShowConfirmed = 'N' OR (@pShowConfirmed = 'Y' AND epnt.wConfirmBy IS NOT NULL))
	AND (epnt.wCurDateTime BETWEEN @pStartDate AND @pEndDate)
	AND (@pAgentCodeIn = '' OR @pAgentCodeIn = epnt.wAgentCodeIn)
	AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)	--20170516 R#30577 加上wLineGrp處理
	ORDER BY ert.wInDateTime DESC
END