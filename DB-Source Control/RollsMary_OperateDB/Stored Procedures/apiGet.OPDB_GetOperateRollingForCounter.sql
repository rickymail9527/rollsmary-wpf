SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetOperateRollingForCounter]
/*
 版面：轉碼-->櫃數表-->月息存/取單總數，轉碼-->營運櫃數表-->轉碼總數
 Remark: RollsMary中GetOperateRollingForCounter分Db
*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS Varchar(14), -- --2017-4-28 加上wCageCodeIn
	@pDate			AS DATETIME,
	@pLineGrp		AS NVARCHAR(10), ----2017-4-28  R#30371 加上wLineGrp處理
	@pPageNum		AS int,
	@pPageSize		AS int,
	@pXML			AS XML,
	@pMsg			AS varchar(100) OUTPUT
AS
BEGIN TRY
	SET NOCOUNT ON;

	SET @pCompNo = ISNULL(@pCompNo,0);
	SET @pPageSize = ISNULL(@pPageSize,0);
	SET @pPageNum = ISNULL(@pPageNum,1);

	DECLARE @sDocHandle	INT,
		    @sInclude AS SMALLINT

	DECLARE @sKeyList TABLE (
		wTableName VARCHAR(30),
	    RowID		 BIGINT, --RollsMary_Operate的eOperateTranDtl的RowID
	    --wAgentCodeIn VARCHAR(14),
		--wIntroducer  VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName	 NVARCHAR(30),
		wIntroducerAgentCName NVARCHAR(30),
		wUpdCName  NVARCHAR(30),
		wLineGrp NVARCHAR(10), --2017-4-28  R#30371 加上wLineGrp處理
		wViewGrp NVARCHAR(10) 
	)

	DECLARE @sLineGrpLst TABLE --2017-4-26  R#30371 加上wLineGrp處理
    (
        wLineGrp nvarchar(10) PRIMARY KEY
    );

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	INSERT INTO @sKeyList(RowID,wAgentCode,wAgentCode_Display,wAgentCName,wIntroducerAgentCName,wUpdCName,wLineGrp,wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
	SELECT
	    RowID, wAgentCode, wAgentCode_Display, wAgentCName, wIntroducerAgentCName, wUpdCName, wLineGrp, wViewGrp --2017-4-28  R#30371 加上wLineGrp處理
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
	    RowID BIGINT,
		wAgentCode NVARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wAgentCName	 NVARCHAR(30),
		wIntroducerAgentCName NVARCHAR(30),
		wUpdCName  NVARCHAR(30),
		wLineGrp NVARCHAR(10), --2017-4-28  R#30371 加上wLineGrp處理
		wViewGrp NVARCHAR(10) 
	)

	INSERT INTO @sLineGrpLst
	SELECT wLineGrp
	FROM @sKeyList
	WHERE wTableName = 'mCompanyLineGrp'

	IF (@pLineGrp = '') --2017-4-28  R#30371 加上wLineGrp處理
	BEGIN
		SET @sInclude = 0;
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
	END	
	
	SET @pMsg = 'OK';
	WITH cteOperateTranSeqNo AS (
		SELECT
    		wOperateTranRID,
			wLastSeqNo = MAX(wSeqNo),
			wRolling = SUM(wRolling),
			wWinLoss = SUM(wWinLoss)
		FROM
    		eOperateTranDtl
		WHERE
    		wStatusOperate != '9'
		GROUP BY
    		wOperateTranRID
	),cteView
	AS(
		select	
			otd.RowID, otd.wSeqNo, otd.wCompNo, otd.wCurDateTime, 
			otd.wDate, otd.wAgentCodeIn, otd.wIntroducer, otd.wMutiplyPercentage,
			otd.wStatusPlace, otd.wStatusOperate, otd.wCapital, otd.wRolling, 
			otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, 
			wAgentCode = ISNULL(k.wAgentCode,otd.wExternalAgentCodeName),--ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName)
			wAgentCode_Display = ISNULL(k.wAgentCode_Display,otd.wExternalAgentCodeName),--ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName)
			wAgentCName = ISNULL(k.wAgentCName,otd.wExternalAgentCodeName),--ISNULL(ma.wCName, otd.wExternalAgentCodeName)
			k.wUpdCName, --p.wCName
			ot.wRefNo,
			ot.wEndDate,
			otd.wGameSite,
			wGameSiteName = '',
			k.wIntroducerAgentCName,--mab.wCName
			otd.wCageCodeIn,
			k.wLineGrp, --2017-4-28  R#30371 加上wLineGrp處理
			k.wViewGrp
		From 
			eOperateTran ot
		Inner Join
			eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
		LEFT JOIN
    		cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
		--LEFT JOIN
  --  		eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
		--LEFT Join 
		--	mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn
		--LEFT Join 
		--	mAgent as mab on otd.wIntroducer=mab.wAgentCodeIn
		--Left Join 
  --  		mUsr p on p.RowId = otd.wUpdBy
		--Left Join 
  --  		mUsr pS on pS.RowId = otd.wStartBy
		--Left Join 
  --  		mUsr pE on pE.RowId = otd.wEndBy
		--LEFT JOIN
  --  		mCustomer c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A'
		-- #26556 移到Mary 的db
		--LEFT JOIN
    	--	mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
		--LEFT JOIN
  --  		mCurrency curCust ON curCust.wCurrCode = otdLast.wCustCurrCode
		--LEFT JOIN
  --  		mCurrency curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode
		--LEFT JOIN
  --  		mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
		LEFT JOIN @sKeyList k ON k.RowID = otd.RowID AND k.wTableName ='mAgent'
		),cteData 
		AS
		(
			SELECT  ROW_NUMBER() OVER (ORDER BY wAgentCode ASC, wCurDateTime DESC) AS wRowNum,RowID,wCurDateTime,wSeqNo,wGameSiteName,wGameSite,
			wAgentCode_Display,wAgentCName,--ma.wAgentCodeIn
			wIntroducerAgentCName,--mab.wIntroducer
				wRefNo,wMutiplyPercentage,wCapital,wRolling,wWinLoss,wStatusOperate,wStatusPlace,wEndDate,wDate,wCompNo,
				wUpdCName,--otd.wUpdBy
				wAgentCodeIn,wIntroducer,wUpdBy,--key
				wUpdDt,(CASE WHEN ((wStatusOperate = '2' AND wStatusPlace = '2') OR
							wStatusOperate = '3' OR wStatusOperate = '5' OR
						((wStatusOperate = '4' OR wStatusOperate = '6') AND wStatusPlace = '1'))
						THEN '1'
						WHEN ((wStatusOperate = '4' AND wStatusPlace = '2') OR (wStatusOperate = '9'))
							THEN '3'
               
						WHEN((wStatusOperate = '6' AND wStatusPlace = '2') OR wStatusOperate = '10')
							THEN '4'
						WHEN (wStatusOperate = '11') 
							THEN '5'
               
						ELSE '2' END) 
					AS wGameStatus 
			FROM cteView cv
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (cv.wLineGrp,cv.wViewGrp) --2017-4-28  R#30371 加上wLineGrp處理
			WHERE (@pCompNo = 0 OR wCompNo = @pCompNo) AND
				  (@pCageCodeIn = '' OR wCageCodeIn = @pCageCodeIn) AND --2017-4-28 加上wCageCodeIn
				  (@pDate IS NULL OR wDate = @pDate) AND
				  ((@sInclude = 0 And g.wLineGrp is null) or (@sInclude = 1 And g.wLineGrp is not null)) --2017-4-28  R#30371 加上wLineGrp處理
			),cteCnt 
			AS(
			SELECT COUNT(RowID) AS  wCnt
			FROM cteData
			)
		SELECT *
		FROM cteData,cteCnt
		ORDER BY wRowNum
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
			FETCH NEXT @pPageSize ROWS ONLY;
END TRY
BEGIN CATCH	
	SET @pMsg = 'SYSTEM_ERROR';
	
	-- Raise an error with the details of the exception
	DECLARE @ErrMsg AS nvarchar(4000), @ErrSeverity AS int, @dRtnCode AS int;
	SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY();	
	RAISERROR(@ErrMsg, @ErrSeverity, 1);
END CATCH
GO
