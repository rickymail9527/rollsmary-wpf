SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentExists]
(
	/*
	 版面: 修改戶口
	*/
	@pType			AS nvarchar(50),
	@pValue			AS nvarchar(250),
	@pRowId			AS bigint,

	@pSort			AS varchar(20),
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pMsg			AS varchar(100) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
		
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);

	SET @pType = ISNULL(@pType, '');
	SET @pValue = ISNULL(@pValue, '');
	SET @pRowId = ISNULL(@pRowId, -1);
	SET @pMsg = 'OK';
	WITH tResult AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCode) AS wRowNum
			  ,RowID, wCompNo, wCageCodeIn, wGroupNo, wAgentNo, wAgentCode_Display, wAgentCode, wSubCode, wAgentCodeIn, wCName
			  ,wEName, wNickName, wSex, wTel, wTelSMS, wIDType, wIDNo, wAgentLevel, wUpLvlAgentCodeIn, wStatus
			FROM  dbo.mAgent
			WHERE ((@pType IN ('wAgentCode','wAgentCode_Old') AND (wAgentCode = @pValue OR wAgentCode_Old = @pValue OR wAgentCode_Src = @pValue))
				  OR (@pType = 'wCName' AND wCName = @pValue)
				  OR (@pType = 'wEName' AND wEName = @pValue)
				  OR (@pType = 'wTel' AND wTel = @pValue)
				  OR (@pType = 'wTelSMS' AND wTelSMS = @pValue)
				  OR (@pType = 'wIDNo' AND wIDNo = @pValue)
				  ) AND (wType = 'AGENT') AND (RowID <> @pRowId) AND (wStatus = 'A')
		UNION
		SELECT
			DISTINCT
			wRowNum = 0, ac.RowID, wCompNo = 10, wCageCodeIn = '1000000001', wGroupNo = '', wAgentNo = '',
			wAgentCode_Display = '', wAgentCode = ac.wValue, wSubCode = '', wAgentCodeIn = '', wCName = N'曾經使用的戶號不能重用',
			wEName = '', wNickName = '', wSex = 'M', wTel = '', wTelSMS = '', wIDType = '', wIDNo = '', wAgentLevel = 3, wUpLvlAgentCodeIn = '', wStatus = 'T'
		FROM
			dbo.mAgentCategory ac
		WHERE
			@pType IN ('wAgentCode','wAgentCode_Old')
		AND
			ac.wType = 'RESERVED_ACC_NO' 
		AND 
			ac.wValue = @pValue 
		AND 
			(ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
	), tCount AS (
		SELECT COUNT(*) AS wRecordCount FROM tResult
	)
		
	SELECT RowID, wCompNo, wCageCodeIn, wGroupNo, wAgentNo, wAgentCode_Display, wAgentCode, wSubCode, wAgentCodeIn, wCName
		   ,wEName, wNickName, wSex, wTel, wTelSMS, wIDType, wIDNo, wAgentLevel, wUpLvlAgentCodeIn, wStatus, wRecordCount
		FROM tResult,tCount		
		ORDER BY wRowNum
		OFFSET (@pPageNum-1) * @pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY ;
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();
	EXEC [spa].[WriteErrorLog]
	--(
		@pMainCompNo	= NULL,
		@pCompNo		= NULL,
		@pLogCode		='[spq].[GetAgentExists]',  -- Name of stored procedure or predined event code
		@pLogInfo		= @ErrMsg, -- User define log message
		@pRtnCode		= @dRtnCode OUTPUT,
		@pErrMsg		= @ErrMsg OUTPUT;
	--)
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH

GO
