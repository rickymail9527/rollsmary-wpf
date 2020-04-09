SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RoliPad_GetLookUpLangList] (	
	@pType VARCHAR(15)
	,@pUsrLineGrp NVARCHAR(10) = 'ALL'
	,@pCode VARCHAR(15) = ''
	,@pLang VARCHAR(10) = ''
	,@pFilterMethod CHAR(1) = '1' -- '1' = exactly equal to wType, '2' = start with @pType in wType
)
AS
BEGIN
	IF (@pFilterMethod = '1')
	BEGIN
		SELECT l.RowID
			,l.wType
			,l.wCode
			,l.wSeqNo
			,ml.wTitle AS wTitle
			,l.wDescr
			,l.wActive
			,l.wUpdBy
			,l.wUserLineGrp
			,l.wParentCode
			,ml.wLang
		FROM mLookUp l
		LEFT JOIN mLookUpLang ml
			ON l.wType = ml.wType
				AND l.wCode = ml.wCode
		WHERE wActive = 'Y'
			AND l.wType = @pType
			AND (
				@pUsrLineGrp = 'ALL'
				OR l.wUserLineGrp = @pUsrLineGrp
				)
			AND (
				@pCode = ''
				OR l.wCode = @pCode
				)
			AND (
				@pLang = ''
				OR ml.wLang = @pLang
				)
	END
	ELSE
	BEGIN
		SELECT l.RowID
			,l.wType
			,l.wCode
			,l.wSeqNo
			,ml.wTitle AS wTitle
			,l.wDescr
			,l.wActive
			,l.wUpdBy
			,l.wUserLineGrp
			,l.wParentCode
			,ml.wLang
		FROM mLookUp l
		LEFT JOIN mLookUpLang ml
			ON l.wType = ml.wType
				AND l.wCode = ml.wCode
		WHERE wActive = 'Y'
			AND l.wType LIKE @pType + '%'
			AND (
				@pUsrLineGrp = 'ALL'
				OR l.wUserLineGrp = @pUsrLineGrp
				)
			AND (
				@pCode = ''
				OR l.wCode = @pCode
				)
			AND (
				@pLang = ''
				OR ml.wLang = @pLang
				)
	END
END




GO
