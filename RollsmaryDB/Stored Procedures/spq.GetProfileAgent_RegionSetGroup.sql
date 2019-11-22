SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
 CREATE PROCEDURE [spq].[GetProfileAgent_RegionSetGroup]
 (
 /*
	版面: OP#23173 月結master ->Filter時用到的 區域 &  場地 Group

	exec [spq].[GetProfileAgent_RegionSet] ''
 */
	@pSetType VARCHAR(30) --MTHEND  月結
 )
 AS
 BEGIN
	SET NOCOUNT ON;
	SET  @pSetType  = ISNULL(@pSetType, '')

	;WITH cteMain AS (
		SELECT rs2.wSetType, rs2.wRegionGrp, rs2.wGroupName, rs2.wLocGrp, min(rs2.wLocSeq) as wLocSeq,		
				(	
					SELECT  CONVERT(VARCHAR(10), rs1.wCompNo) + ',' AS [text()]
					FROM dbo.mProfileAgent_RegionSet rs1		
					WHERE rs1.wSetType=rs2.wSetType AND rs1.wRegionGrp=rs2.wRegionGrp AND rs1.wGroupName=rs2.wGroupName AND rs1.wLocGrp=rs2.wLocGrp
					ORDER BY rs1.wSetType, rs1.wRegionGrp, rs1.wGroupName, rs1.wLocGrp
					FOR XML PATH ('')
				) AS RegionSet,
					(	
					SELECT CONVERT(NVARCHAR(30), cg.wCName) + ',' AS [text()]
					FROM dbo.mProfileAgent_RegionSet rs1
					INNER JOIN dbo.mCompany AS c ON rs1.wCompNo = c.wCompNo
					INNER JOIN dbo.mCage AS cg ON rs1.wCompNo = cg.wCompNo AND rs1.wCageCodeIn = cg.wCageCodeIn				
					WHERE rs1.wSetType=rs2.wSetType AND rs1.wRegionGrp=rs2.wRegionGrp AND rs1.wGroupName=rs2.wGroupName AND rs1.wLocGrp=rs2.wLocGrp
					ORDER BY rs1.wSetType, rs1.wRegionGrp, rs1.wGroupName, rs1.wLocGrp
					FOR XML PATH ('')
				) AS RegionSetName	
			FROM dbo.mProfileAgent_RegionSet rs2	
			WHERE (@pSetType = '' OR rs2.wSetType = @pSetType)
			GROUP BY rs2.wSetType, rs2.wRegionGrp, rs2.wGroupName, rs2.wLocGrp  
	)
		SELECT main.wSetType, main.wRegionGrp, main.wGroupName, main.wLocGrp,				
		   LEFT(main.RegionSet,Len(main.RegionSet)-1) As wRegionSet, LEFT(main.RegionSetName,Len(main.RegionSetName)-1) As wRegionSetName			
	FROM cteMain AS main		
				
	ORDER BY main.wLocSeq, main.wSetType, main.wRegionGrp, main.wGroupName, main.wLocGrp


 END
GO
