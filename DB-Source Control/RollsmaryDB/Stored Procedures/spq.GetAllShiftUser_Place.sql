SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAllShiftUser_Place] (
	/*場面跟單人*/
	@pDate date,
	@pCompNo int = 0,
	@pDeptCode varchar(30) = 'FRONT',
	@pShift char(1) = '4',
	@pSetDatetime datetime2(7)
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pSetDatetime)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheShiftUser VARCHAR(1);

	SET @sTable = 'eShiftUser';
	SET @sDateTime = @pSetDatetime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheShiftUser OUTPUT; 	
							
	;WITH cteAllShiftUser AS (
		SELECT RowID, wDutyCompNo, wDate, wShift, wUserRID, wDeptCode, wStartDt, wEndDt FROM dbo.eShiftUser AS esu WITH (nolock)
		UNION ALL
		SELECT RowID, wDutyCompNo, wDate, wShift, wUserRID, wDeptCode, wStartDt, wEndDt FROM arch.vwShiftUser AS vsu WITH (nolock) WHERE @sUseArcheShiftUser = 'Y'
	)
	SELECT esu.wDutyCompNo,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName, mu.wUsrId, mu.wName, ISNULL(ecwls.wStatus,'') AS wStatus
	FROM cteAllShiftUser esu
	LEFT JOIN dbo.eCustWinLossStaff ecwls ON ecwls.wFollowBy = esu.wUserRID AND (ecwls.wStatus = 'O')
	LEFT JOIN dbo.mUsr mu ON esu.wUserRID = mu.RowID
	WHERE 
		--(esu.wDate = @pDate OR  esu.wDate = DATEADD(day, -1, @pDate) OR esu.wDate = DATEADD(day, 1, @pDate))
		--AND 
		esu.wDutyCompNo = @pCompNo 
		AND esu.wDeptCode = @pDeptCode
		--AND ((esu.wShift = '4' AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt OR esu.wStartDt IS NULL))
		--or esu.wShift = @pShift)
		AND (@pSetDatetime BETWEEN esu.wStartDt AND esu.wEndDt)
	GROUP BY esu.wDutyCompNo,esu.wDate,esu.wShift,esu.wUserRID,mu.wCName, mu.wUsrId, mu.wName, ecwls.wStatus
END
GO
