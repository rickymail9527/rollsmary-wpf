SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pStartDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pStartDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wCardCode, wInDateTime from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wCardCode, wInDateTime from dbo.eRollTran WITH (nolock)
	),
	cteAllPlaceNotifyTran AS (
		  SELECT epnt.RowID, epnt.wRollTranRID, epnt.wCompNo, epnt.wType, epnt.wAgentCodeIn, epnt.wDescrption, epnt.wAmount, epnt.wCurDateTime, epnt.wCreateBy,
		  epnt.wUpdDt, epnt.wConfirmBy, epnt.wConfirmDt FROM dbo.ePlaceNotifyTran AS epnt
		  UNION ALL
		  SELECT vpnt.RowID, vpnt.wRollTranRID, vpnt.wCompNo, vpnt.wType, vpnt.wAgentCodeIn, vpnt.wDescrption, vpnt.wAmount, vpnt.wCurDateTime, vpnt.wCreateBy,
		  vpnt.wUpdDt, vpnt.wConfirmBy, vpnt.wConfirmDt FROM arch.vwPlaceNotifyTran AS vpnt WHERE @sUseArchRollTran = 'Y'
	)
	SELECT epnt.RowID, wRollTranRID, ma.wCName, ma.wEName, ma.wAgentCode_Display + ISNULL(ert.wCardCode,'') AS wAgentCode_Display, epnt.wCompNo,mc.wCName as wCompCName, epnt.wType, epnt.wAgentCodeIn, ert.wInDateTime, wDescrption, wAmount, wCurDateTime, wCreateBy, 
	mu.wCName AS wCreateCName, epnt.wUpdDt, wConfirmBy, wConfirmDt, wMarketResponseStaff, mcu.wCName AS wConfirmedCName,
	mcu.wUsrId
	FROM cteAllPlaceNotifyTran epnt
	INNER JOIN cteAllRollTran ert ON epnt.wRollTranRID = ert.RowID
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
GO
