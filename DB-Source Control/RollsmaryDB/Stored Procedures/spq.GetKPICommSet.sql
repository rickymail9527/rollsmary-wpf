SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetKPICommSet](
	@pRowID BIGINT = 0,
	@pYear VARCHAR(6) = NULL,
	@pMth VARCHAR(2) = NULL,
	@pDeptRID BIGINT = 0,
	@pGroup VARCHAR(10) = NULL,
	@pAddRecord VARCHAR(1) = 'N',
	@pTeamLocation VARCHAR(50) = NULL
)
AS
BEGIN
	/*
		exec [spq].[GetKPICommSet] 0,'2018','09'
		select * from eKPICommSet
		select * from mDepartment
	*/

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sMDDeptRID BIGINT,
			@sRecordCount INT;

	DECLARE @sOrgYear VARCHAR(6) = @pYear,
			@sOrgMth VARCHAR(2) = @pMth;

	SELECT TOP 1 @sMDDeptRID = RowID FROM dbo.mDepartment WHERE wDeptCode_CRM = 'MD';

	IF(@pYear IS NOT NULL AND @pMth IS NOT NULL)
	BEGIN
		SELECT @sRecordCount = COUNT(*) FROM eKPICommSet WHERE wYear = @pYear AND wMonth = @pMth;

	IF(@sRecordCount = 0 AND @pAddRecord = 'Y')
		BEGIN
			SELECT TOP 1 @pYear = wYear, @pMth = wMonth FROM eKPICommSet ORDER BY wYear DESC, wMonth DESC
		END
	END
    


	SELECT c.RowID ,
           IIF(@pAddRecord = 'Y', @sOrgYear, c.wYear) AS wYear ,
           IIF(@pAddRecord = 'Y', @sOrgMth, c.wMonth) AS wMonth,
           c.wDeptRid ,
           c.wGroupID ,
           c.wCommType ,
           c.wLocation ,
           c.wType ,
           c.wWinLossType ,
           c.wCurrCode ,
           c.wCommRate ,
		   c.wStatus,
           c.wUpdBy ,
           c.wUpdDt,
			u.wName AS wUpdByName,
			u.wCName AS wUpdByCName,
			d.wCode AS wDeptCode,
			d.wCName AS wDeptCName,
			d.wEName AS wDeptEName,
			c.wTeamLocation,
			c.wIsBossCustomer
	FROM dbo.eKPICommSet c INNER JOIN dbo.mUsr u ON c.wUpdBy = u.RowID
	INNER JOIN dbo.mDepartment d ON c.wDeptRid = d.RowID AND d.wActive = 'A'
	WHERE
		(@pRowID = 0 OR c.RowID = @pRowID) AND
        ((@pYear IS NULL OR @pMth IS null) OR (@pYear = c.wYear AND @pMth = c.wMonth)) AND
		(@pDeptRID = 0 OR (c.wDeptRid = @sMDDeptRID)) AND
        c.wGroupID = IIF(@pGroup = 'PLAYER' OR @pGroup = 'AGENT', @pGroup, ISNULL(@pGroup,'')) AND
		(@pTeamLocation IS NULL OR c.wTeamLocation = @pTeamLocation) AND 
        c.wStatus = 'A'
	ORDER BY
		c.wYear DESC ,c.wMonth desc
       
END
GO
