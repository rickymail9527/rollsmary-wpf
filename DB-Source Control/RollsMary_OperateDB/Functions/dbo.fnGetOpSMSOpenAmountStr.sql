SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetOpSMSOpenAmountStr] (
	/*
		Select [dbo].[fnGetOpSMSOpenAmountStr](1, 1)
	*/
	@pOperateTranDtlRID BIGINT,
	@pSectionNo	INT
)   RETURNS NVARCHAR(1000)
AS  
BEGIN 
	DECLARE @sOpenAmountSMSStr NVARCHAR(1000),
			@sSeqNo INT

	SELECT @sSeqNo = otd.wSeqNo
	FROM dbo.eOperateTranDtl otd
	WHERE otd.RowID = @pOperateTranDtlRID


	IF @sSeqNo > 1 --從第二場開始需要開工金額
	BEGIN
		SELECT TOP 1 @sOpenAmountSMSStr  = [dbo].[FormatNumber] (wCurCapital/10000,4,0)
		FROM [dbo].[eOperateTranDtlCapital] AS otdc
		WHERE otdc.wOperateTranDtlRID = @pOperateTranDtlRID AND wType = 'OPEN'
		ORDER BY otdc.wStep

		SELECT @sOpenAmountSMSStr += ' + ' +[dbo].[FormatNumber] (wOpAmount/10000,4,0) 	
		FROM dbo.eOperateTranDtlCapital AS otdc 
		WHERE wOperateTranDtlRID = @pOperateTranDtlRID AND
				otdc.wSectionNo < = @pSectionNo AND
				wType LIKE '%ADDCAPITAL' ORDER BY wSectionNo,wStep;
    END
	RETURN  @sOpenAmountSMSStr
 
END



GO
