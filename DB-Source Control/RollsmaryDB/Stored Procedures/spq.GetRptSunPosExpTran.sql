SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptSunPosExpTran](
	/*
		版面:SUNPOS消費管理-->報表
		EXEC [spq].[GetRptSunPosExpTran] 0,'','','202008',''
		--2020-08-11 OP#39220, 新會籍SunPos消費
	*/
	@pCompNo		INT, 
	@pCurrCode		VARCHAR(3),
	@pAgentCodeIn	VARCHAR(14), 
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheExpTran VARCHAR(1);

	SET @sTable = 'eExpTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheExpTran OUTPUT;

	;WITH cteAllExpTran AS(
		SELECT eet.RowID, eet.wAgentCodeIn, eet.wAgentCodeIn_Auth, eet.wDate, eet.wCurDateTime, eet.wPeriodCodeIn, eet.wCompNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wExpGroup, eet.wRemark, eet.wUpdBy
		FROM dbo.eExpTran eet WITH (NOLOCK)

		UNION ALL

		SELECT vet.RowID, vet.wAgentCodeIn, vet.wAgentCodeIn_Auth, vet.wDate, vet.wCurDateTime, vet.wPeriodCodeIn, vet.wCompNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wExpGroup, vet.wRemark, vet.wUpdBy
		FROM arch.vwExpTran AS vet WITH (NOLOCK)
		WHERE @sUseArcheExpTran = 'Y'
	)
	SELECT caet.wAgentCodeIn, 
		   ma.wAgentCode,
		   caet.wDate, 
		   caet.wCurDateTime, 
		   mc.wCName AS wCompCName,
		   ma.wAgentCode_Display,
		   ma.wCName AS wAgentCName,
		   auth.wCName AS wAuthCName,
		   caet.wExpType,
		   caet.wCurCode,
		   caet.wAmount,
		   caet.wRemark,
		   mu.wCName AS wUpdByCName
	FROM cteAllExpTran caet
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = caet.wAgentCodeIn
	LEFT JOIN dbo.mAgent auth ON auth.wAgentCodeIn = caet.wAgentCodeIn_Auth
	LEFT JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = caet.wPeriodCodeIn
	LEFT JOIN dbo.mCompany mc ON mc.wCompNo = caet.wCompNo
	LEFT JOIN dbo.mUsr mu ON mu.RowID = caet.wUpdBy
	WHERE (@pCompNo = 0 OR caet.wCompNo = @pCompNo) AND
		  (ISNULL(@pCurrCode,'') = '' OR caet.wCurCode = @pCurrCode) AND
		  (ISNULL(@pAgentCodeIn,'') = '' OR caet.wAgentCodeIn = @pAgentCodeIn) AND
          (msp.wYear + msp.wMonth = @pYearMth) AND
		  (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) AND
          caet.wExpGroup = 'SUNPOS'
END
GO
