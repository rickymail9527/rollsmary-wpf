SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocument_Agent]
(
	@pAgentCodeInJson	NVARCHAR(MAX)=N'[]',
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

		   /*
	SELECT ed.RowID,
			   ed.wCompNo,
			   ed.wCageCodeIn,
			   ed.wRefTable,
			   ed.wRefRID,
			   ed.wFileDataStreamID,
			   ed.wFileData,
			   ed.wDocName,
			   ed.wDocExt,
			   ed.wType,
			   ed.wCategory,
			   ed.wDesc,
			   ed.wStatus,
			   ed.wUpdBy,
			   ed.wUpdDt,
			   ed.wSysRemark,
			   ed.wGuid,
			   ed.wSizeType,
			   ma.wIDNo,
			   ma.wIDType,
			   ma.wEName,
			   ma.wCName,
			   ma.wSex,
			   ma.wBirthDate,
			   ma.wAgentCodeIn
		FROM RollsMary_Doc.dbo.eDocument ed
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.RowID=ed.RowID

		--for dbml	*/

	 CREATE TABLE #DataSet_Agent (	  		
			[AgentCodeIn] [varchar] (14) 	  		
	)

	IF(@pAgentCodeInJson<>'') BEGIN
		INSERT INTO #DataSet_Agent(
				AgentCodeIn	)
		SELECT 
			AgentCodeIn
		FROM OPENJSON(@pAgentCodeInJson) 
		WITH (			 	  
			AgentCodeIn VARCHAR(14) '$.AgentCodeIn' 			
		);	 
	END		
	
		
			

	IF (SELECT COUNT(1) FROM #DataSet_Agent)>0 BEGIN	      

			SELECT ed.RowID,
			   ed.wCompNo,
			   ed.wCageCodeIn,
			   ed.wRefTable,
			   ed.wRefRID,
			   ed.wFileDataStreamID,
			   ed.wFileData,
			   ed.wDocName,
			   ed.wDocExt,
			   ed.wType,
			   ed.wCategory,
			   ed.wDesc,
			   ed.wStatus,
			   ed.wUpdBy,
			   ed.wUpdDt,
			   ed.wSysRemark,
			   ed.wGuid,
			   ed.wSizeType,
			   ma.wIDNo,
			   ma.wIDType,
			   ma.wEName,
			   ma.wCName,
			   ma.wSex,
			   ma.wBirthDate,
			   ma.wAgentCodeIn
		FROM #DataSet_Agent	dsa
		INNER JOIN 	 RollsMary.dbo.mAgent 	 ma	  ON ma.wAgentCodeIn=dsa.AgentCodeIn
		INNER JOIN 	RollsMary_Doc.dbo.eDocument ed	ON ed.wRefRID=ma.RowID
		WHERE ed.wRefTable='mAgent' AND ed.wType IN('ID','PASSPORT') AND ed.wSizeType='O'
		AND ed.wStatus='A'
		ORDER BY ed.wUpdDt DESC
	--	OFFSET  ISNULL(@pPageSize,0) * (ISNULL(@pPageNum,0)-1)  ROWS 
	--	FETCH NEXT ISNULL(@pPageSize,0)  ROWS ONLY
				

	 END ELSE begin
	
			SELECT ed.RowID,
			   ed.wCompNo,
			   ed.wCageCodeIn,
			   ed.wRefTable,
			   ed.wRefRID,
			   ed.wFileDataStreamID,
			   ed.wFileData,
			   ed.wDocName,
			   ed.wDocExt,
			   ed.wType,
			   ed.wCategory,
			   ed.wDesc,
			   ed.wStatus,
			   ed.wUpdBy,
			   ed.wUpdDt,
			   ed.wSysRemark,
			   ed.wGuid,
			   ed.wSizeType,
			   ISNULL(ma.wIDNo,'') wIDNo,
			  ISNULL( ma.wIDType,'') wIDType,
			   ISNULL(ma.wEName,'') wEName,
			  ISNULL( ma.wCName,'') wCName,
			   ISNULL(ma.wSex,'') wSex,
			   ma.wBirthDate,
			   ma.wAgentCodeIn
		FROM RollsMary_Doc.dbo.eDocument ed
		left JOIN RollsMary.dbo.mAgent ma ON ma.RowID=ed.RowID
		WHERE ed.wRefTable='mAgent' AND ed.wType IN('ID','PASSPORT') AND ed.wSizeType='O'
		AND ed.wStatus='A'
		ORDER BY ed.wUpdDt DESC
		OFFSET  ISNULL(@pPageSize,0) * (ISNULL(@pPageNum,0)-1)  ROWS 
		FETCH NEXT ISNULL(@pPageSize,0)  ROWS ONLY
	END

	END			   

GO
