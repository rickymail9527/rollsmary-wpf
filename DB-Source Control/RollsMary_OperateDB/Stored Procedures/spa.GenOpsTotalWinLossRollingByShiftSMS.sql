SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenOpsTotalWinLossRollingByShiftSMS]
/*
  版面:  改為由[spa].[GenOpsManTableHisTotalAndDetailSMS] 調用(每日的 00:30， 8:30， 16:30),  ob call sp為不再直接調這個SP	
   OP#20207   OPSMAN 營運總匯SMS 6/29  2018-07-04
 Remark:2018-07-10 OP#20440 OPSMAN SMS 的發送次序調整, 改為由[spa].[GenOpsManTableHisTotalAndDetailSMS] 調用 ,
   并且更改wProcsType,  wProcsType='READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS'
 exec [spa].[GenOpsTotalWinLossRollingByShiftSMS]
*/

AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sXML  XML,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sThisDayStartDateTime DATETIME2(7),
			@sThisDayEndDateTime DATETIME2(7);

	SET @sThisDayStartDateTime = DATEADD(HOUR,-24,@sNow);
	SET @sThisDayEndDateTime = @sNow;
	SELECT @sXML = (SELECT @sThisDayStartDateTime AS wThisDayStartDateTime,
							@sThisDayEndDateTime AS wThisDayEndDateTime,
							'ByShift' AS wType
					FOR XML RAW('Record'), ROOT('DataSet'));
--SELECT @sXML;
		--SELECT *  FROM #ResultStatusHis ORDER BY wOperateTranRID,  ;
		--SELECT @sXML
		--OP#20440 等Check到Details完成后, 再改wProcsType為 'OPSTOTALWINLOSSROLLINGBYDATESMS'
		EXEC [spa].[SetQueProcs] 'READYTO_OPSTOTALWINLOSSROLLINGBYDATESMS', @sXML, 0, '';

END	
GO
