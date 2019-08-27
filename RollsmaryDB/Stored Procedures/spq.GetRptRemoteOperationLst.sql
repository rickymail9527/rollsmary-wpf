SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	遙距指令報表
*/
CREATE PROCEDURE [spq].[GetRptRemoteOperationLst]
(
	/*
		版面: 遙距指令報表
		exec [spq].[GetRptRemoteOperationLst] 0,null,null,''
	*/
    @pCompNo INT,
	@pFDate  DATETIME,
	@pTDate  DATETIME,
	@pType   varchar(10) = '',
	@pLineGrp NVARCHAR(10) = '' --20170504  R#30577 加上wLineGrp處理
)
AS
BEGIN
    SET NOCOUNT ON;
	SET @pType = ISNULL(@pType, '');
	SET @pCompNo = ISNULL(@pCompNo, 0);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(ISNULL(@pFDate, '1900-01-01'))
	
	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eRollTran';
		SET @sDateTime = ISNULL(@pFDate, '1900-01-01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)	

	;With cteAllRemoteOperation AS (
	   SELECT ero.RowID,
			ero.wRequestID,
			ero.wType,
			ero.wAgentCodeIn,
			ero.wCompNo,
			ero.wData,
			ero.wStatus,
			ero.wRequestUpdBy,
			ero.wRequestDt,
			ero.wUpdBy,
			ero.wUpdDt,
			ero.wRefRID FROM dbo.eRemoteOperation AS ero
	  -- UNION ALL
	  -- SELECT vro.RowID,
			--vro.wRequestID,
			--vro.wType,
			--vro.wAgentCodeIn,
			--vro.wCompNo,
			--vro.wData,
			--vro.wStatus,
			--vro.wRequestUpdBy,
			--vro.wRequestDt,
			--vro.wUpdBy,
			--vro.wUpdDt,
			--vro.wRefRID FROM arch.vwRemoteOperation AS vro
	),
	cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wStatus, wRolling from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wStatus, wRolling from dbo.eRollTran WITH (nolock)
	)
	SELECT r.RowID, r.wRequestID, r.wType, r.wAgentCodeIn, r.wCompNo, r.wData, r.wStatus, r.wRequestUpdBy, r.wRequestDt, r.wUpdBy, r.wUpdDt, r.wRefRID
		   ,ISNULL(a.wAgentCode,'') AS wAgentCode, ISNULL(c.wCName, '') AS wCompCName, ISNULL(u.wCName, '') AS wUsrCName, ISNULL(u.wUsrId, '') AS wUsrId
		   , (CASE WHEN (SELECT COUNT(1) 
							FROM dbo.mAgent AS ma 
								 INNER JOIN cteAllRollTran AS et ON ma.wAgentCodeIn = et.wAgentCodeIn AND et.wStatus = 'O' AND et.wRolling > 0 
							WHERE ma.wAgentCode = '' AND ma.wType = 'AGENT') > 0 THEN 0 ELSE 1 END) AS wIsNeededAddCapital
		FROM cteAllRemoteOperation AS r
			 LEFT OUTER JOIN dbo.mAgent AS a ON r.wAgentCodeIn = a.wAgentCodeIn
			 LEFT OUTER JOIN dbo.mCompany AS c ON r.wCompNo = c.wCompNo
			 LEFT OUTER JOIN dbo.mUsr AS u ON r.wRequestUpdBy = u.RowID
		WHERE (r.wType = @pType OR @pType = '') AND
			  (r.wCompNo = @pCompNo OR @pCompNo = 0) AND
			  (r.wRequestDt >= @pFDate OR @pFDate IS NULL) AND
			  (r.wRequestDt <= @pTDate OR @pTDate IS NULL) AND
			  (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) --20170504  R#30577 加上wLineGrp處理
		ORDER BY r.wRequestDt;
END


GO
