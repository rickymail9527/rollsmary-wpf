SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetVLineWinlossLst]
(
	/*
	exec [spq].[GetVLineWinlossLst] '', 0, '', '', 1000,1 
	*/
	@pAgentCode			AS nvarchar(20) = '',
	@pCompNo			AS int = 0,
	@pTranNo			AS nvarchar(10) = '',
	@pYearMonth			AS nvarchar(10) = '',
	@pPageSize			AS int = 0,
	@pPageNo			AS int = 1

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @dFDate AS Datetime,
			@dTDate AS Datetime,
			@dData	AS Datetime;


	IF @pPageSize <=0 BEGIN
		SET @pPageSize = 0;
	END

	IF @pPageNo <=0 BEGIN
		SET @pPageNo = 1;
	END


	IF ISNULL(@pYearMonth,'') = '' OR LEN(@pYearMonth) <> 6 BEGIN
		SET @dFDate = NULL;
		SET @dTDate = NULL;
	END ELSE BEGIN
		SET @dData = CONVERT(DATETIME,@pYearMonth+'01');
			--FirstDayOfMonth & LastDayOfMonth
		SET @dFDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData ), 0) ;
		SET @dTDate =  DATEADD(mm , DATEDIFF (mm, 0, @dData )+1, -1 );
	END

	SET @pCompNo = ISNULL(@pCompNo,0)

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@dFDate, '1900-01-01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCustWinLossTran VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eCustWinLossTran';
		SET @sDateTime = ISNULL(@dFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCustWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@dFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)
	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wShowType from dbo.eRollTran WITH (nolock)
	),  cteAllCustWinLossTran AS (
		SELECT RowID, wWinLoss, wLeaveRemark,wCapitalRemark,wStartTime, wEndTime, wRollTranNo, wCompNo, wTableCodeIn,
		wCustomerRid, wDate
		FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
		UNION ALL
		SELECT RowID, wWinLoss, wLeaveRemark,wCapitalRemark,wStartTime, wEndTime, wRollTranNo, wCompNo, wTableCodeIn,
		wCustomerRid, wDate 
		FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCustWinLossTran = 'Y'
	),  tResult AS(
		SELECT  ROW_NUMBER() OVER(ORDER BY 
							--ag.wAgentCode,
							ag.wAgentCode_Old,
							a.wDate) AS wRowNum,a.*, 
			ISNULL(mc.wCustCName,'') wCustCName,
			--ag.wAgentCode
			ag.wAgentCode_Old as wAgentCode
			FROM cteAllCustWinLossTran AS a
				INNER JOIN cteAllRollTran r ON a.wRollTranNo = r.wTranNo 
				INNER JOIN mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn   
				INNER JOIN mCompany c ON a.wCompNo = c.wCompNo 
				LEFT JOIN mTable t ON a.wTableCodeIn = t.wTableCodeIn
				LEFT JOIN mCustomer mc on a.wCustomerRid=mc.RowID
			WHERE ag.wLineGrp = 'V' 
			--AND (@pAgentCode = ''  OR wAgentCode = @pAgentCode) 
			AND (@pAgentCode = ''  OR wAgentCode_Old = @pAgentCode) 
			AND (a.wRollTranNo= @pTranNo OR @pTranNo = '') 
			AND (a.wCompNo = @pCompNo OR @pCompNo = 0) 
			AND (@dFDate IS NULL OR a.wDate BETWEEN @dFDate AND @dTDate)
			AND ISNULL(r.wShowType,'') in ('','BX','E')
	),tCount AS(
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
	SELECT RowID, wCompNo, 
		wAgentCode,		
		wCustCName AS wCustName, wWinLoss, wLeaveRemark,wCapitalRemark,wStartTime, wEndTime,wRollTranNo,tCount.wRecordCount
		FROM tResult, tCount
		--WHERE wRowNum BETWEEN @dFirstRow AND (CASE WHEN @dLastRow = 0 THEN tCount.wRecordCount ELSE @dLastRow END)
		ORDER BY wRowNum
		OFFSET (@pPageNo -1)*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY;
END
GO
