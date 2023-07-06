SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerMemberClub]
	@pCustomerID	VARCHAR(14) = '',
	@pMemberCodeID	VARCHAR(50) = '',
	@pRecStatus		CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pPageSize		INT = 999,
	@pPageNum		INT = 1
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 
	@sCustomerID VARCHAR(14) = @pCustomerID,
    @sMemberCodeID VARCHAR(50) = @pMemberCodeID,
    @sRecStatus CHAR(1) = @pRecStatus,
	@sPageSize INT = @pPageSize,
	@sPageNum INT = @pPageNum;

	/*
	DECLARE @sResult TABLE (
		CustomerRID		BIGINT, 
		CustomerID		VARCHAR(14), 
		MemberClubCode	VARCHAR(30),
		MemberCodeID	VARCHAR(50), 
		RecStatus		CHAR(1), 
		MemberClub      NVARCHAR(50),
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7),	
		Remark			NVARCHAR(2000),
		RecordCount		INT
	)
	--*/

     ;WITH tResult AS (
	SELECT 
		cmc.CustomerRID,
		c.CustomerID,	
		cmc.MemberClubCode,
        cmc.MemberCodeID,
        cmc.RecStatus,
		mlu.wTitle AS MemberClub,
        cmc.UpdBy,
        cmc.UpdDT,
		cmc.Remark
	FROM dbo.CustomerMemberClub cmc
	INNER JOIN dbo.Customer c
		ON c.RowID = cmc.CustomerRID
	INNER JOIN RollsMary.dbo.mLookUp AS mlu
	ON mlu.wCode = cmc.MemberClubCode
	WHERE 
		(@sCustomerID = '' OR c.CustomerID = @sCustomerID)
		AND (@sMemberCodeID = '' OR cmc.MemberCodeID = @sMemberCodeID)
		AND (@sRecStatus = 'N' OR cmc.RecStatus = @sRecStatus)
		AND mlu.wType = 'MEMBERSHIP_CLUB'
	),tCount AS (
		SELECT RecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, RecordCount
		FROM tResult,tCount
		  ORDER BY tResult.CustomerRID
		  OFFSET @sPageSize * (@sPageNum - 1) ROWS
		  FETCH NEXT @sPageSize ROWS ONLY;
END

GO
