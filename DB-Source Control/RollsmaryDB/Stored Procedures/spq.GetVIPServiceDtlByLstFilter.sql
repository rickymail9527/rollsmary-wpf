SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

--exec [spq].[GetVIPServiceDtlByLstFilter] 0,null,null,'',0,''

CREATE PROCEDURE  [spq].[GetVIPServiceDtlByLstFilter] (
	    @pRowID BIGINT,
		@pFromDate DATETIME2,
	    @pToDate DATETIME2,
		@pAgentCodeIn VARCHAR(14),
		@pUsrId BIGINT

)


AS
BEGIN
	SET NOCOUNT ON



   ; With cteVIPService AS(
		SELECT vs.RowID, vs.wCompNo, vs.wAgentCodeIn, vs.wInTouchType, vs.wServiceCategory, vs.wServiceSubCategory, vs.wRollTranNo,
		vs.wCurDateTime, vs.wUpdBy, vs.wUpdDt, vs.wIsCrossBorder, vss.wUsrRID
		--INTO #sVIPService
		FROM dbo.eVIPService vs
		INNER JOIN eVIPServiceStaff vss
		ON vss.wTableRid = vs.RowID AND wTableName = 'eVIPService'
		WHERE (vs.wCurDateTime >= @pFromDate OR @pFromDate IS NULL)
		AND (vs.wCurDateTime < DATEADD(DAY, 1, @pToDate) OR @pToDate IS NULL)
		AND (vs.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn ,'') = '')
		--AND (vs.wStatus = @pStatus OR ISNULL(@pStatus, ' ') = ' ')
		AND (vs.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
	)
		SELECT vd.*, u.wUsrId, u.wName AS wUpdByEName,
			   u.wCName AS wUpdByCName
		FROM eVIPService vs
		INNER JOIN eVIPServiceDtl vd
		ON vs.RowID = wVIPServiceRid
		INNER JOIN dbo.mUsr u ON vd.wUpdBy = u.RowID
		
	
	
	

	
END



GO
