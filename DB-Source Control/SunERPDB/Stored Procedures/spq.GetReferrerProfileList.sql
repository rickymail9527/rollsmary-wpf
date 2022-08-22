SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetReferrerProfileList]
/*
	Description:
	************
	OP# 41371
    推薦人PROFILE 設定 - 推薦人List

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetReferrerProfileList]
		@pFilterJson = N'
		{
			"ReferrerNo": "00000021",
			"ReferrerName": "",
			"TelNo": "",
			"IDNo": ""
		}',
		@pPageNum = 1,
		@pPageSize = 20
	*/
    @pFilterJson					NVARCHAR(MAX)	= '',
	@pPageNum						INT				= 1,
	@pPageSize						INT				= 20
AS
BEGIN
    SET NOCOUNT ON;
	/*
		DECLARE @RtnResult TABLE
		(
			RowID			BIGINT,
			ReferrerName	NVARCHAR(200),
			ReferrerNo		VARCHAR(8),
			IDNo			NVARCHAR(30),
			RecStatus		CHAR(1),
			UpdByName		NVARCHAR(30),
			Photo			VARBINARY(MAX),
			PassportPhoto	VARBINARY(MAX), -- added on 18/11/2020
			RecordCount		INT
		)
	
		SELECT * FROM @sResult
		RETURN;
	--*/

	CREATE TABLE #sTmpResult
	(
		RowID			BIGINT,
		ReferrerName	NVARCHAR(200),
		ReferrerNo		VARCHAR(8),
		IDNo			NVARCHAR(30),
		RecStatus		CHAR(1),
		UpdByName		NVARCHAR(30),
		Photo			VARBINARY(MAX), 
		PassportPhoto	VARBINARY(MAX), -- added on 18/11/2020
		RecordCount		INT
	)
	
	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter
		@sPageNum						BIGINT			= @pPageNum,
		@sPageSize						BIGINT			= @pPageSize,
		
		-- Filter
		@sReferrerNo					VARCHAR(8), -- ID
		@sReferrerName					NVARCHAR(50), -- 名字
		@sTelNo							VARCHAR(20), -- 電話
		@sIDNo							VARCHAR(30) -- 證件號碼

	IF (@sFilterJson <> '') BEGIN
		SELECT
			@sReferrerNo = ISNULL(ReferrerNo, ''),	
			@sReferrerName = ISNULL(ReferrerName, N''),			
			@sTelNo = ISNULL(TelNo, ''),
			@sIDNo	= ISNULL(IDNo, '')
		FROM OPENJSON(@sFilterJson) 
		WITH (
			ReferrerNo				VARCHAR(8)		'$.ReferrerNo',
			ReferrerName			NVARCHAR(50)	'$.ReferrerName',
			TelNo					VARCHAR(20)		'$.TelNo',
			IDNo					VARCHAR(30)		'$.IDNo'
		);
	END


	;WITH cteData AS (
		SELECT
			rp.RowID,
			rp.ReferrerName + CASE WHEN rp.NickName <> '' THEN ' (' + rp.NickName + ')' ELSE '' END AS ReferrerName,
			rp.ReferrerNo,
			ri.IDNo,
			rp.RecStatus,
			rp.UpdBy,
			mu.wCName AS UpdByName,
			ed.wFileData AS Photo, -- added on 18/11/2020
			ed2.wFileData AS PassportPhoto -- added on 18/11/2020
		FROM dbo.ReferrerProfile rp
		INNER JOIN dbo.ReferrerID ri -- only one ID
			ON ri.ReferrerProfileRID = rp.RowID
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON mu.RowID = rp.UpdBy
		/*LEFT JOIN RollsMary.dbo.eUsrSMSTel eust
			ON eust.wReferrerProfileRID = rp.RowID
			AND eust.wSMSGrp = ''
			AND eust.wStatus = 'A'	 */
		LEFT JOIN RollsMary_Doc.dbo.eDocument AS ed
			ON ed.wRefRID = rp.RowID
			AND ed.wRefTable = 'ReferrerProfile'
			AND ed.wCategory = 'REFERRER'
			AND ed.wType = 'PHOTO'
			AND ed.wStatus = 'A'
			AND ed.wSizeType = 'S'
		LEFT JOIN RollsMary_Doc.dbo.eDocument AS ed2
			ON ed2.wRefRID = rp.RowID
			AND ed2.wRefTable = 'ReferrerProfile'
			AND ed2.wCategory = 'REFERRER'
			AND ed2.wType = 'PASSPORT'
			AND ed2.wStatus = 'A'
			AND ed2.wSizeType = 'S'
		WHERE 	
			(@sReferrerNo = '' OR rp.ReferrerNo = @sReferrerNo)
			AND (@sReferrerName = '' OR rp.ReferrerName = @sReferrerName)
			AND (@sIDNo = '' OR ri.IDNo = @sIDNo)
		--	AND (@sTelNo = '' OR eust.wTel = @sTelNo)
	),
	cteCnt AS (
		SELECT COUNT(cd.RowID) AS RecordCount
		FROM cteData cd
	)
	INSERT INTO #sTmpResult
	(
	    RowID,
	    ReferrerName,
	    ReferrerNo,
	    IDNo,
	    RecStatus,
	    UpdByName,
		Photo,
		PassportPhoto,
	    RecordCount
	)
	SELECT 
		cd.RowID,
        cd.ReferrerName,
        cd.ReferrerNo,
        cd.IDNo,
		cd.RecStatus,
		cd.UpdByName,
		cd.Photo,
		cd.PassportPhoto,
		cc.RecordCount
	FROM cteData cd, cteCnt cc
	ORDER BY cd.RowID OFFSET @sPageSize * (@sPageNum - 1) ROWS
	FETCH NEXT @sPageSize ROWS ONLY
		OPTION (RECOMPILE)


	SELECT 
		tr.RowID,
        tr.ReferrerName,
        tr.ReferrerNo,
        tr.IDNo,
        tr.RecStatus,
        tr.UpdByName,
        tr.Photo,
		tr.PassportPhoto,
        tr.RecordCount
	FROM #sTmpResult tr

	IF OBJECT_ID('tempdb..#sTmpResult') IS NOT NULL
		DROP TABLE #sTmpResult
END
GO
