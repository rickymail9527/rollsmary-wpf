SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
exec [spq].[GetAgentRemarkHisForAgentSummay_MDD] '1000010299',''
*/

CREATE PROCEDURE [spq].[GetAgentRemarkHisForAgentSummay_MDD] (
	@pUserRid BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pConditionXML XML
	)
AS
BEGIN
	SET NOCOUNT ON
	/*
	Declare @result table(
		wCnt int,
		RowID Bigint,
		wCompNo int,
		wCageCodeIn varchar(14),
		wAgentCodeIn varchar(14),
		wCurDateTime datetime2,
		wForCompNo int,
		wRemark nvarchar(500),
		wLocation nvarchar(100),
		wImportance smallint,
		wExpireDatetime datetime2,
		wCrtBy bigint,
		wUserLineGrp nvarchar(20), 
		wType varchar(20),
		wUpdBy bigint,
		wUpdDt datetime2,
		wCrtDept varchar(100),
		wForCompCName Nvarchar(100),
		wAgentCode Nvarchar(50),
		wAgentCName Nvarchar(50),
		wCrtByCName Nvarchar(50),
		wUpdByCName Nvarchar(50),
		wUsrId varchar(50),
		wLineGrp varchar(50),
		wAgentCode_Display Nvarchar(50),
		wForFunction varchar(50),
		wDeptDesc Nvarchar(500),
		wForCompCNameForDG Nvarchar(500)
	
	)

	select * from @result
	
	return;
	--*/
	/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM [dbo].[fnGetSearchCondition](@pConditionXML) AS fgsc;
		   DECLARE
			  @cImportance			SMALLINT,
			  @cRemark				NVARCHAR(2000),
			  @cLocation			NVARCHAR(200),
			  @cUpdDt				DATETIME2,
			  @cUpdDtTo				DATETIME2,
			  @cUpdByCName			NVARCHAR(30),
			  @cDeptCode			NVARCHAR(200),
			  @cForFunction			VARCHAR(200)

		   DECLARE
			  @cImportanceCon				VARCHAR(20),
			  @cRemarkCon					VARCHAR(20),
			  @cLocationCon					VARCHAR(20),
			  @cUpdDtCon					VARCHAR(20),
			  @cUpdByCNameCon				VARCHAR(20),
			  @cDeptCodeCon					VARCHAR(20),
			  @cForFunctionCon				VARCHAR(20)

		SELECT @cImportance = CAST(sc.wValue AS SMALLINT), @cImportanceCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wImportance';
		SELECT @cRemark = CAST(sc.wValue AS NVARCHAR(2000)), @cRemarkCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRemark';
		SELECT @cLocation = CAST(sc.wValue AS NVARCHAR(200)), @cLocationCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wLocation';
		SELECT @cUpdDt = CAST(sc.wValue AS DATETIME2), @cUpdDtTo = CAST(sc.wValue_TO AS DATETIME2), @cUpdDtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wUpdDt';
		SELECT @cUpdByCName = CAST(sc.wValue AS NVARCHAR(30)), @cUpdByCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wUpdByCName';
		SELECT @cDeptCode = CAST(sc.wValue AS NVARCHAR(200)), @cDeptCodeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wDeptCode';
		SELECT @cForFunction = CAST(sc.wValue AS VARCHAR(200)), @cForFunctionCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wForFunction';
		
	----------------------------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sDept VARCHAR(15)

	SELECT TOP 1 @sDept = ISNULL(wDept, '')
	FROM dbo.mUsr mu
	WHERE RowID = @pUserRid;;

	;WITH vwView
	AS (
		SELECT arh.RowID,
			arh.wCompNo,
			arh.wCageCodeIn,
			arh.wAgentCodeIn,
			arh.wCurDateTime,
			arh.wForCompNo,
			arh.wRemark,
			arh.wLocation,
			arh.wImportance,
			arh.wExpireDatetime,
			arh.wCrtBy,
			arh.wUserLineGrp,
			arh.wType,
			arh.wUpdBy,
			arh.wUpdDt,
			arh.wCrtDept,
			arh.wForFunction,
			c.wCName AS wForCompCName,
			a.wAgentCode,
			a.wCName AS wAgentCName,
			uc.wCName AS wCrtByCName,
			uu.wCName AS wUpdByCName,
			uc.wUsrId,
			md.wCName AS wDeptDesc,
			a.wLineGrp,
			a.wAgentCode_Display
		FROM dbo.mAgentRemarkHis AS arh
		LEFT JOIN mCompany AS c
			ON arh.wForCompNo = c.wCompNo
		LEFT JOIN mAgent AS a
			ON arh.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN dbo.mUsr AS uc
			ON arh.wCrtBy = uc.RowID
		LEFT JOIN dbo.mUsr AS uu
			ON arh.wUpdBy = uu.RowID
		--LEFT JOIN mLookUp lu
		--	ON lu.wCode = uu.wDept
		--		AND lu.wUserLineGrp = uu.wLineGrp
		--		AND lu.wType = 'DEPT'
		LEFT JOIN dbo.mDepartment md
			ON md.wCode = uu.wDept
				AND md.wUserLineGrp = uu.wLineGrp
		where (@cDeptCode IS NULL OR (md.wCode = @cDeptCode AND @cDeptCodeCon = 'EQUAL'))
		)
	SELECT COUNT(RowID) OVER () AS wCnt,
		RowID,
		wCompNo,
		wCageCodeIn,
		wAgentCodeIn,
		wCurDateTime,
		wForCompNo,
		wRemark,
		wLocation,
		wImportance,
		wExpireDatetime,
		wCrtBy,
		wUserLineGrp,
		wType,
		wUpdBy,
		wUpdDt,
		wCrtDept,
		wForCompCName,
		wAgentCode,
		wAgentCName,
		wCrtByCName,
		wUpdByCName,
		wUsrId,
		wLineGrp,
		wAgentCode_Display,
		wForFunction,
		wDeptDesc,
		ISNULL(wForCompCName, N'集團') AS wForCompCNameForDG
	FROM vwView
	WHERE (wExpireDatetime IS NULL OR wExpireDatetime >= GETDATE())
		AND (wAgentCodeIn = @pAgentCodeIn)
		AND (@cImportance IS NULL OR (wImportance = @cImportance AND @cImportanceCon = 'EQUAL'))
		AND (@cRemark IS NULL OR ((wRemark = @cRemark AND @cRemarkCon = 'EQUAL') OR (wRemark LIKE '%' + @cRemark + '%' AND @cRemarkCon = 'LIKE')))
		AND ((@cLocation IS NULL OR [dbo].[fnIsForLocationExist](@cLocation, wLocation) > 0) AND wLocation LIKE '%' + @sDept + '%')
		AND (@cUpdDt IS NULL OR (wUpdDt > @cUpdDt))
		AND (@cUpdDtTo IS NULL OR (wUpdDt <= @cUpdDtTo))
		AND (@cUpdByCName IS NULL OR ((wUpdByCName = @cUpdByCName AND @cUpdByCNameCon = 'EQUAL') OR (wUpdByCName LIKE '%' + @cUpdByCName + '%' AND @cUpdByCNameCon = 'LIKE')))
		AND (@cForFunction IS NULL OR [dbo].[fnIsForFuncExist](@cForFunction, wForFunction) > 0)
	ORDER BY wImportance DESC,
		wCurDateTime DESC
		OPTION(RECOMPILE);
END
GO
