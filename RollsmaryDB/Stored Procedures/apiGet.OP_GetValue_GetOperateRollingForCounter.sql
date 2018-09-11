SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OP_GetValue_GetOperateRollingForCounter](
	/*
	版面:	轉碼-->櫃數表-->月息存/取單總數，轉碼-->營運櫃數表-->轉碼總數
	Remark: 初始化數據時用於讀取RollsMary的Table: mAgent, mUsr
	*/
	@pXML XML,
	@pCompNo		AS INT,
	@pCageCodeIn	AS VARCHAR(14), -- --2017-4-28 加上wCageCodeIn
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10) ----2017-4-28  R#30371 加上wLineGrp處理
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT,
			@sYearMth	AS VARCHAR(6)= CONVERT(varchar(6),@pDate,112 ),
			@sCounterExcludeLineGrp		AS NVARCHAR(10),
			@sInclude AS SMALLINT

	DECLARE @sKeyList TABLE (
	    RowID		 BIGINT, --RollsMary_Operate的eOperateTranDtl的RowID
	    wAgentCodeIn VARCHAR(14),
		wIntroducer  VARCHAR(14),
		wUpdBy		 BIGINT
	)

	DECLARE @sRtnList TABLE (
	    wTableName VARCHAR(30),
	    RowID		 BIGINT, --RollsMary_Operate的eOperateTranDtl的RowID
	    --wAgentCodeIn VARCHAR(14),
		--wIntroducer  VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName	 NVARCHAR(30),
		wIntroducerAgentCName NVARCHAR(30),
		wUpdCName  NVARCHAR(30),
		wLineGrp NVARCHAR(10),
		wViewGrp NVARCHAR(10)
	)

	DECLARE @sLineGrpLst TABLE --2017-4-28  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(RowID,wAgentCodeIn,wIntroducer,wUpdBy)
	SELECT
	    RowID, wAgentCodeIn, wIntroducer, wUpdBy
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wIntroducer  VARCHAR(14),
		wUpdBy		 BIGINT
	)

	SET @pLineGrp = ISNULL(@pLineGrp,'') --2017-4-28  R#30371 加上wLineGrp處理

	SELECT  TOP 1 @sYearMth = CONCAT(wYear,wMonth) 
		FROM mSettlePeriod AS MS
	WHERE @pCompNo = MS.wCompNo AND
		@pCageCodeIn = MS.wCageCodeIn AND
		@pDate > MS.wStartDate AND @pDate <= MS.wEndDate;

	SELECT TOP 1 @sCounterExcludeLineGrp = MC.wCounterExcludeLineGrp --2017-4-28  R#30371 加上wLineGrp處理
		FROM mCompanyLineGrp AS MC
	WHERE MC.wCompNo = @pCompNo AND
		MC.wCageCodeIn = @pCageCodeIn AND
		(wExpireYearMth = '' OR MC.wExpireYearMth = @sYearMth  ) AND
		MC.wLineGrp = '' --2017-4-28  R#30371 加上wLineGrp處理
	ORDER BY wEffectYearMth; --2017-4-28 舊版有加上

	IF (@pLineGrp = '') --2017-4-28  R#30371 加上wLineGrp處理
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT DISTINCT item as wLineGrp FROM dbo.fnSplit(@sCounterExcludeLineGrp,',') Where item!='';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	

	INSERT INTO @sRtnList(wTableName,RowID,wAgentCode,wAgentCode_Display,wAgentCName,wIntroducerAgentCName,wUpdCName,wLineGrp,wViewGrp)
	SELECT 'mAgent',k.RowID, ma.wAgentCode, ma.wAgentCode_Display, ma.wCName AS wAgentCName, mab.wCName AS wIntroducerAgentCName, u.wCName AS wUpdCName, ma.wLineGrp, ma.wViewGrp
	FROM @sKeyList k
	LEFT JOIN mAgent as ma on k.wAgentCodeIn=ma.wAgentCodeIn
	LEFT JOIN mAgent as mab on k.wIntroducer=mab.wAgentCodeIn
    LEFT JOIN mUsr u on u.RowId = k.wUpdBy

	INSERT INTO @sRtnList(wTableName,wLineGrp)
	SELECT 'mCompanyLineGrp',wLineGrp
	FROM @sLineGrpLst

	SELECT * FROM @sRtnList
END
GO
