SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDepositByRefNo]
	@pUserLineGrp   NVARCHAR(10),
	@pRefNo			VARCHAR(15),
	@pType			CHAR(1)
AS
BEGIN
	SET NOCOUNT ON;

	/*
	DECLARE @cteView TABLE
	(
		RowID			BIGINT,
		wTranType		CHAR(2),
		wRefNo			VARCHAR(15),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wAgentEName		NVARCHAR(40),
		wLineGrp		NVARCHAR(10),
		wAgentCode_Old	NVARCHAR(20),
		wAgentCode_Src	NVARCHAR(20)
	)
	SELECT * FROM  @cteView
	*/

 
	CREATE TABLE #sDataSet 
	(
		RowID			BIGINT,
		wTranType		CHAR(2),
		wRefNo			VARCHAR(15),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(30),
		wAgentEName		NVARCHAR(40),
		wLineGrp		NVARCHAR(10),
		wAgentCode_Old	NVARCHAR(20),
		wAgentCode_Src	NVARCHAR(20)
	)
 
 
	IF ISNULL(@pType,'') = 'A' BEGIN	
		;WITH cteAllCapitalTran AS (
			SELECT RowID, wTranType, wRefNo,wAgentCodeIn FROM dbo.eCapitalTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wTranType, wRefNo,wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock)
		)
		INSERT INTO #sDataSet
		SELECT ct.RowID,
					ct.wTranType, 
					ct.wRefNo,  
					a.wAgentCode,
					a.wCName AS wAgentCName,
					a.wEName AS wAgentEName,
					a.wLineGrp,			
					a.wAgentCode_Old,
					a.wAgentCode_Src
		 
		FROM cteAllCapitalTran AS ct WITH (NOLOCK)			
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn	 
		WHERE (wTranType = 'CS' ) AND
			(wRefNo = @pRefNo) AND
			(ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp))		
	END
	ELSE BEGIN	 
		;WITH cteAllChipTran AS (
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn FROM dbo.eChipTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wTranType, wRefNo, wAgentCodeIn FROM arch.vwChipTran AS vct WITH (nolock) 
		)
		INSERT INTO #sDataSet
		SELECT ct.RowID,
					ct.wTranType, 
					ct.wRefNo,  
					a.wAgentCode,
					a.wCName AS wAgentCName,
					a.wEName AS wAgentEName,
					a.wLineGrp,			
					a.wAgentCode_Old,
					a.wAgentCode_Src 
		FROM cteAllChipTran AS ct WITH (NOLOCK)			
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn	
		WHERE (wTranType = 'CS' ) AND
			(wRefNo = @pRefNo) AND
			(ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp))
		
	END 

	IF (SELECT COUNT(*) FROM  #sDataSet) <> 1 BEGIN	
		IF @pType = 'A'	  BEGIN
			;WITH cteAllCapitalTran AS (
				SELECT RowID, wTranType, wRefNo,wAgentCodeIn FROM dbo.eCapitalTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wTranType, wRefNo,wAgentCodeIn FROM arch.vwCapitalTran AS vct WITH (nolock)
			)
			SELECT ct.RowID,
						ct.wTranType, 
						ct.wRefNo,  
						a.wAgentCode,
						a.wCName AS wAgentCName,
						a.wEName AS wAgentEName,
						a.wLineGrp,			
						a.wAgentCode_Old,
						a.wAgentCode_Src
			FROM cteAllCapitalTran AS ct WITH (NOLOCK)			
			LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
				ON ct.wAgentCodeIn = a.wAgentCodeIn	 
			WHERE (wTranType = 'CS') AND
				  (ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp)) AND
				  (wRefNo LIKE @pRefNo + '%' OR wAgentCode LIKE @pRefNo + '%' OR wAgentCode_Old LIKE @pRefNo + '%' OR
				   wAgentCode_Src LIKE @pRefNo + '%' OR a.wCName LIKE @pRefNo + '%' OR a.wEName LIKE @pRefNo + '%')
		END
		ELSE BEGIN
			;WITH cteAllChipTran AS (
				SELECT RowID, wTranType, wRefNo, wAgentCodeIn FROM dbo.eChipTran AS ect WITH (nolock)
				UNION ALL
				SELECT RowID, wTranType, wRefNo, wAgentCodeIn FROM arch.vwChipTran AS vct WITH (nolock) 
			)
			SELECT ct.RowID,
						ct.wTranType, 
						ct.wRefNo,  
						a.wAgentCode,
						a.wCName AS wAgentCName,
						a.wEName AS wAgentEName,
						a.wLineGrp,			
						a.wAgentCode_Old,
						a.wAgentCode_Src
			FROM cteAllChipTran AS ct WITH (NOLOCK)			
			LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
				ON ct.wAgentCodeIn = a.wAgentCodeIn	 
			WHERE (wTranType = 'CS') AND
				  (ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp)) AND
				  (wRefNo LIKE @pRefNo + '%' OR wAgentCode LIKE @pRefNo + '%' OR wAgentCode_Old LIKE @pRefNo + '%' OR
				   wAgentCode_Src LIKE @pRefNo + '%' OR a.wCName LIKE @pRefNo + '%' OR a.wEName LIKE @pRefNo + '%')
		END
	END 
	ELSE BEGIN
		SELECT  RowID,wTranType, wRefNo,wAgentCode,wAgentCName,wAgentEName,wLineGrp,wAgentCode_Old,wAgentCode_Src
		FROM #sDataSet
	END
	
	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL 
		DROP TABLE #sDataSet	 	
END



GO
