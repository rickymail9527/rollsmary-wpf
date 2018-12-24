SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentRemarkHis_ByUsrRID] 
(    
	/*		
		戶口備註
		exec [spq].[GetAgentRemarkHis_ByUsrRId] 
	*/
	@pUpdByRid		AS BIGINT,	--最後經手人
	@pPageNum		AS INT = 1,
	@pPageSize		AS INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

	--SET @pExpireDatetime = ISNULL(@pExpireDatetime,'');
	;WITH vwView AS(
		SELECT     
			arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
			arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, arh.wCrtDept, arh.wForFunction,
			c.wCName AS wForCompCName, a.wAgentCode, 
			a.wCName AS wAgentCName, uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId
			,a.wLineGrp, a.wAgentCode_Display
		FROM         
			dbo.mAgentRemarkHis AS arh 
		LEFT JOIN
			mCompany AS c ON arh.wForCompNo = c.wCompNo 
		LEFT JOIN
			mAgent AS a ON arh.wAgentCodeIn = a.wAgentCodeIn 
		LEFT JOIN
			dbo.mUsr AS uc ON arh.wCrtBy = uc.RowID 
		LEFT JOIN
			dbo.mUsr AS uu ON arh.wUpdBy = uu.RowID
		where arh.wExpireDatetime is null or ISNULL(arh.wExpireDatetime,@sNow) >= @sNow
	)
	SELECT COUNT(RowID) OVER () AS wCnt,
		RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime
		,wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,wCrtDept,wForCompCName,wAgentCode, wAgentCName,wCrtByCName
		,wUpdByCName,wUsrId, wLineGrp,wAgentCode_Display, wForFunction,
		ISNULL(wForCompCName,N'集團') AS wForCompCNameForDG
	FROM vwView 
	WHERE  wUpdBy = @pUpdByRid
	ORDER BY RowID
	OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
END



GO
