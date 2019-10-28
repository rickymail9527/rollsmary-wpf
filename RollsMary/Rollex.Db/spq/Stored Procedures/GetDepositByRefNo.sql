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
		 
		FROM dbo.eCapitalTran AS ct WITH (NOLOCK)			
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn	 
		WHERE (wTranType = 'CS' ) AND
			(wRefNo = @pRefNo) AND
			(ISNULL(@pUserLineGrp,'') = '' OR a.wLineGrp = @pUserLineGrp)		
	END
	ELSE BEGIN	 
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
		FROM dbo.eChipTran AS ct WITH (NOLOCK)			
		LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
			ON ct.wAgentCodeIn = a.wAgentCodeIn	
		WHERE (wTranType = 'CS' ) AND
			(wRefNo = @pRefNo) AND
			(ISNULL(@pUserLineGrp,'') = '' OR a.wLineGrp = @pUserLineGrp)
		
	END 

	IF (SELECT COUNT(*) FROM  #sDataSet) <> 1 BEGIN	
		IF @pType = 'A'	  BEGIN
			SELECT ct.RowID,
						ct.wTranType, 
						ct.wRefNo,  
						a.wAgentCode,
						a.wCName AS wAgentCName,
						a.wEName AS wAgentEName,
						a.wLineGrp,			
						a.wAgentCode_Old,
						a.wAgentCode_Src
			FROM dbo.eCapitalTran AS ct WITH (NOLOCK)			
			LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
				ON ct.wAgentCodeIn = a.wAgentCodeIn	 
			WHERE (wTranType = 'CS') AND
				  (ISNULL(@pUserLineGrp,'') = '' OR a.wLineGrp = @pUserLineGrp) AND
				  (wRefNo LIKE @pRefNo + '%' OR wAgentCode LIKE @pRefNo + '%' OR wAgentCode_Old LIKE @pRefNo + '%' OR
				   wAgentCode_Src LIKE @pRefNo + '%' OR a.wCName LIKE @pRefNo + '%' OR a.wEName LIKE @pRefNo + '%')
		END
		ELSE BEGIN
			SELECT ct.RowID,
						ct.wTranType, 
						ct.wRefNo,  
						a.wAgentCode,
						a.wCName AS wAgentCName,
						a.wEName AS wAgentEName,
						a.wLineGrp,			
						a.wAgentCode_Old,
						a.wAgentCode_Src
			FROM dbo.eChipTran AS ct WITH (NOLOCK)			
			LEFT OUTER JOIN dbo.mAgent AS a WITH (NOLOCK)
				ON ct.wAgentCodeIn = a.wAgentCodeIn	 
			WHERE (wTranType = 'CS') AND
				  (ISNULL(@pUserLineGrp,'') = '' OR a.wLineGrp = @pUserLineGrp) AND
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

