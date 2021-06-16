SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRemarkHis_ByRowID]
(
   @pRowID  AS BIGINT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	;WITH vwView AS(
			SELECT     
			arh.RowID, arh.wCompNo, arh.wCageCodeIn, arh.wAgentCodeIn, arh.wCurDateTime, arh.wForCompNo, arh.wRemark, arh.wLocation, arh.wImportance, 
			arh.wExpireDatetime, arh.wCrtBy, arh.wUserLineGrp, arh.wType, arh.wUpdBy, arh.wUpdDt, arh.wCrtDept, arh.wForFunction,
			c.wCName AS wForCompCName, a.wAgentCode, 
			a.wCName AS wAgentCName, uc.wCName AS wCrtByCName, uu.wCName AS wUpdByCName, uc.wUsrId
			,a.wLineGrp, a.wAgentCode_Display, arh.wIsIncludeSubLevel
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
	)
	SELECT RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCurDateTime,wForCompNo,wRemark,wLocation,wImportance,wExpireDatetime
		,wCrtBy,wUserLineGrp,wType,wUpdBy,wUpdDt,wCrtDept,wForCompCName,wAgentCode, wAgentCName,wCrtByCName
		,wUpdByCName,wUsrId, wLineGrp,wAgentCode_Display, wForFunction
		,ISNULL(wForCompCName,N'集團') AS wForCompCNameForDG, wIsIncludeSubLevel
		 FROM vwView 
	WHERE RowID = @pRowID;
END

GO
