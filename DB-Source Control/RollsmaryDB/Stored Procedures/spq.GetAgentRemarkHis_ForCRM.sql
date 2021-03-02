SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRemarkHis_ForCRM]
(
	@pAgentCode      AS NVARCHAR(20),
	@pLocation       AS NVARCHAR(200), --顯示部門
	@pForCompNo      AS INT            --顯示公司	
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @pAgentCode = ISNULL(@pAgentCode,'');
	SET @pLocation = ISNULL(@pLocation,'');

	SELECT a.wAgentCode_Display, arh.wCurDateTime, arh.wImportance, arh.wExpireDatetime, arh.wRemark, uc.wCName AS wCrtByCName
	FROM dbo.mAgentRemarkHis AS arh
		 LEFT JOIN dbo.mAgent AS a ON arh.wAgentCodeIn = a.wAgentCodeIn
		 LEFT JOIN dbo.mUsr AS uc ON arh.wCrtBy = uc.RowID
	WHERE (arh.wLocation = '' OR  (CHARINDEX(@pLocation, arh.wLocation) >= 1)) AND --SQL Profiler: ((( CAST(CHARINDEX(@p__linq__2, [Extent1].[wLocation]) AS int)) - 1) >= 0)
		 (arh.wForCompNo IS NULL OR  arh.wForCompNo = @pForCompNo) AND
		 (a.wAgentCode = @pAgentCode) AND
		 (arh.wExpireDatetime IS NULL OR arh.wExpireDatetime >= DATEADD(HOUR,8,GETUTCDATE()))
	ORDER BY wImportance DESC, wCurDateTime DESC;
END
GO
