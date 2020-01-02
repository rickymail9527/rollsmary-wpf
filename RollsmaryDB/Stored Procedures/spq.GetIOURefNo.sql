SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOURefNo]
	@pUserLineGrp   NVARCHAR(10),
	@pRefNo			VARCHAR(15) = '',
	@pType			VARCHAR(3) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;	
	 
	CREATE TABLE #sDataSet 
	(
		RowID			BIGINT,
		wType			VARCHAR(50),
		wRefNo			VARCHAR(15),
		wAgentCode		NVARCHAR(20),
		wAgentCName		NVARCHAR(50),
		wAgentEName		NVARCHAR(40),
		wLineGrp		NVARCHAR(10),
		wAgentCode_Old	NVARCHAR(20),
		wAgentCode_Src	NVARCHAR(20)
	)

	--DECLARE @Rtn TABLE
	--( 
	--	RowID			BIGINT,
	--	wType			VARCHAR(50),
	--	wRefNo			VARCHAR(15),
	--	wAgentCode		NVARCHAR(20),
	--	wAgentCName		NVARCHAR(50),
	--	wAgentEName		NVARCHAR(40),
	--	wLineGrp		NVARCHAR(10),
	--	wAgentCode_Old	NVARCHAR(20),
	--	wAgentCode_Src	NVARCHAR(20)
	--)
	--SELECT * FROM @Rtn

	SET @pType = 'IOU';
	WITH cteAllIOUTran AS (
		  SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn FROM dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn FROM arch.vwIOUTran AS vit WITH (NOLOCK)
	)
	INSERT INTO
		#sDataSet
	SELECT iou.RowID,iou.wIOUType,iou.wRefNo,a.wAgentCode,a.wCName AS wAgentCName,a.wEName AS wAgentEName,a.wLineGrp,a.wAgentCode_Old,a.wAgentCode_Src
	FROM  cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo LEFT OUTER JOIN
		dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn	
	WHERE (iou.wRefNo = @pRefNo) AND
		 	(iou.wTranType LIKE '%O')	AND
			(ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp))

	IF (SELECT COUNT(*) FROM #sDataSet) <> 1 BEGIN
		DELETE FROM #sDataSet;
		WITH cteAllIOUTran AS (
			 SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn FROM arch.vwIOUTran AS vit
		)
		INSERT INTO 
			#sDataSet
		SELECT iou.RowID,iou.wIOUType,iou.wRefNo,a.wAgentCode,a.wCName AS wAgentCName,a.wEName AS wAgentEName,a.wLineGrp,a.wAgentCode_Old,a.wAgentCode_Src
		FROM cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo  LEFT OUTER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn	
		WHERE (iou.wTranType LIKE '%O')	AND
				(ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp)) AND
				(iou.wRefNo LIKE @pRefNo + '%' OR wAgentCode LIKE @pRefNo + '%' OR wAgentCode_Old LIKE @pRefNo + '%' OR
				wAgentCode_Src LIKE @pRefNo + '%' OR a.wCName LIKE @pRefNo + '%' OR a.wEName LIKE @pRefNo + '%')
	END

	IF (SELECT COUNT(*) FROM #sDataSet) = 0 BEGIN
		SET @pType = 'SP'
		;WITH cteAllSpecialIOUTran AS (
			SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn, wType FROM dbo.eSpecialIOUTran AS esit
			UNION ALL
			SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn, wType FROM arch.vwSpecialIOUTran AS vsit
		)
		INSERT INTO 
			#sDataSet
		SELECT iou.RowID,iou.wType,iou.wRefNo,a.wAgentCode,a.wCName AS wAgentCName,a.wEName AS wAgentEName,a.wLineGrp,a.wAgentCode_Old,a.wAgentCode_Src
		FROM cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
			cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo  LEFT OUTER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn	
		WHERE (iou.wRefNo = @pRefNo) AND
		 	  (iou.wTranType LIKE '%O')	AND
			  (ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp))
		IF (SELECT COUNT(*) FROM #sDataSet) <> 1 BEGIN
			DELETE FROM #sDataSet

			;WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn, wType FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wIOUType, wRefNo, wTranType, wAgentCodeIn, wType FROM arch.vwSpecialIOUTran AS vsit
			)
			INSERT INTO 
				#sDataSet
			SELECT iou.RowID,iou.wType,iou.wRefNo,a.wAgentCode,a.wCName AS wAgentCName,a.wEName AS wAgentEName,a.wLineGrp,a.wAgentCode_Old,a.wAgentCode_Src
			FROM cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
				cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo  LEFT OUTER JOIN
				dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn	
			WHERE (iou.wTranType LIKE '%O')	AND
				  (ISNULL(@pUserLineGrp,'') = '' OR @pUserLineGrp IN (a.wLineGrp, a.wViewGrp)) AND
				  (iou.wRefNo LIKE @pRefNo + '%' OR wAgentCode LIKE @pRefNo + '%' OR wAgentCode_Old LIKE @pRefNo + '%' OR
				   wAgentCode_Src LIKE @pRefNo + '%' OR a.wCName LIKE @pRefNo + '%' OR a.wEName LIKE @pRefNo + '%')
		END
	END
	SELECT *
	FROM #sDataSet

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
END




GO
