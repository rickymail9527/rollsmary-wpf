SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateTranDtl_ByCustomerList]
/*
	版面:	運營客人
	Remark:  是加多兩個參數 @pXML,  @
	參考 RollsMary.[apiGet].[OP_GetValue_OperateCompDtl]
	
		DECLARE @pXML XML;
	SET @pXML = convert(xml,N'<DataSet>
	  <Record RowID="1000094044"></Record>
	  	  <Record RowID="1000094148"></Record>
	</DataSet>')
	EXEC  [spq].[GetOperateTranDtl_ByCustomerList] @pXML,'YTA014538',1,30,''
*/
(
    @pXML			  AS XML,  --要改為@pXML，接收多個參數,
	--@pCustomerRID	  AS BIGINT,--要改為@pXML，接收多個參數
	@pNickName		  AS NVARCHAR(80),
	@pRefNo           AS VARCHAR(20) = NULL, --新增的一個參數，可以參考[spq].[GetOperateTranDtl]  ->@pRefNo  
	@pPageNum		  AS INT = 1,
	@pPageSize		  AS INT = 30,
	@pSort			  AS VARCHAR(200) =''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle INT,
			@sCustXMLCnt INT,
			@sRefNoCustomerRID  BIGINT;

	DECLARE @sKeyList TABLE(	  
		 RowID  bigint);


	SET @pRefNo = ISNULL(@pRefNo,'');

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO @sKeyList(RowID)
	SELECT 
	   RowID
	FROM OPENXML(@sDocHandle, 'DataSet/Record',1)
	WITH(
	     RowID bigint);
 
   SELECT @sCustXMLCnt = COUNT(*) FROM @sKeyList;
	
	IF @pRefNo <> ''
	BEGIN
		SELECT @sRefNoCustomerRID = wCustomerRID FROM eOperateTran  WHERE wRefNo = @pRefNo; 
	END


	SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wUpdDt_DESC|' ELSE @pSort END;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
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
  ),
  cteCust AS(
	SELECT RowID FROM  @sKeyList GROUP BY RowID
  ),
  cteCustWithNickName AS (
	SELECT RowID,wNickName FROM dbo.mCustomer 
	WHERE wNickName LIKE '%' + @pNickName + '%'   

  ),
  cteDataFilter AS(
	SELECT	DISTINCT -- 去除重複
		otd.RowID, otd.wOperateTranRID, otd.wSeqNo, otd.wLastSectionNo,otd.wLastSectionRolling, otd.wLastSectionWinLoss, 
		otd.wLastRolling, otd.wLastWinLoss, otd.wCompNo, otd.wCageCodeIn, otds.wCurDateTime, otd.wDate, otd.wShift, otd.wGameSite, 
		otd.wGameSiteTax, otd.wAgentCodeIn, otd.wIntroducer, otd.wMutiplyPercentage, 
		(CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN '2' ELSE otd.wStatusPlace END) AS wStatusPlace, --以前局顯示已經確認 --2017-04-14 excel營運系統20170405 
		(CASE WHEN otds.wSectionNo <> otd.wLastSectionNo THEN (CASE WHEN otd.wStatusOperate = '11' THEN '11' ELSE '10' END) ELSE otd.wStatusOperate END) AS wStatusOperate, --如果單沒結算，以前局顯示已經離場，否則為已結算 --2017-04-14 excel營運系統20170405 
		otds.wStatusSMS, --短訊狀態跟回局，用eOperateTranDtlSection --2017-04-14 excel營運系統20170405
		otds.wCapital, otd.wCapitalCurrCode, otd.wCustCurrCode, otds.wRolling, otds.wWinLoss, otds.wUpdBy, otds.wUpdDt, 
		otd.wStartBy, otd.wEndBy, otd.wFollowStaff, ot.wCustomerRID, otd.wCustFxRateDiv, otd.wCapitalFxRateDiv, ot.wRefNo, 
		ot.wRefNoOutside, ot.RowID AS wHRowID, ot.wEndDate, ot.wOccupiedPercentage, otd.wAuthBy, otd.wSettleCurrCode, otds.wSectionNo
	FROM 
		eOperateTran ot
	INNER JOIN
		eOperateTranDtl otd ON ot.RowID=otd.wOperateTranRID
	LEFT JOIN
		dbo.eOperateTranDtlSection otds ON otds.wOperateTranDtlRID = otd.RowID
	LEFT JOIN cteCust AS k ON ot.wCustomerRID = k.RowID 
	LEFT JOIN cteCustWithNickName AS nc ON nc.RowID = ot.wCustomerRID 
	WHERE (ot.wCustomerRID = @sRefNoCustomerRID OR ISNULL(@pRefNo, '') = '') AND (k.RowID IS NOT NULL OR @sCustXMLCnt = 0)
			AND (ISNULL(@pNickName,'') = '' OR nc.RowID IS NOT NULL )
	),cteCnt AS(
		SELECT COUNT(RowID) AS wCnt
			FROM cteDataFilter
	),cteData AS(
		SELECT wRowNum= ROW_NUMBER() OVER (ORDER BY
		CASE WHEN CHARINDEX('|wCurDateTime_DESC|',@pSort) = 1
		THEN wCurDateTime
		END DESC,
		CASE WHEN CHARINDEX('|wCurDateTime|',@pSort)  = 1
		THEN wCurDateTime
		END,
		CASE WHEN CHARINDEX('|wSeqNo_DESC|',@pSort)  = 1
		THEN wSeqNo
		END DESC,
		CASE WHEN CHARINDEX('|wSeqNo|',@pSort)  = 1
		THEN wSeqNo
		END,
		CASE WHEN CHARINDEX('|wSectionNo_DESC|',@pSort)  = 1
		THEN wSectionNo
		END DESC,
		CASE WHEN CHARINDEX('|wSectionNo|',@pSort)  = 1
		THEN wSectionNo
		END,
		CASE WHEN CHARINDEX('|wRefNoOutside_DESC|',@pSort)  = 1
		THEN wRefNoOutside
		END DESC,
		CASE WHEN CHARINDEX('|wRefNoOutside|',@pSort)  = 1
		THEN wRefNoOutside
		END,
		CASE WHEN CHARINDEX('|wMutiplyPercentage_DESC|',@pSort)  = 1
		THEN wMutiplyPercentage
		END DESC,
		CASE WHEN CHARINDEX('|wMutiplyPercentage|',@pSort)  = 1
		THEN wMutiplyPercentage
		END,
		CASE WHEN CHARINDEX('|wOccupiedPercentage_DESC|',@pSort)  = 1
		THEN wOccupiedPercentage
		END DESC,
		CASE WHEN CHARINDEX('|wOccupiedPercentage|',@pSort)  = 1
		THEN wOccupiedPercentage
		END,
		CASE WHEN CHARINDEX('|wCapital_DESC|',@pSort)  = 1
		THEN wCapital
		END DESC,
		CASE WHEN CHARINDEX('|wCapital|',@pSort)  = 1
		THEN wCapital
		END,
		CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort)  = 1
		THEN wRolling
		END DESC,
		CASE WHEN CHARINDEX('|wRolling|',@pSort)  = 1
		THEN wRolling
		END,
		CASE WHEN CHARINDEX('|wWinLoss_DESC|',@pSort)  = 1
		THEN wWinLoss
		END DESC,
		CASE WHEN CHARINDEX('|wWinLoss|',@pSort)  = 1
		THEN wWinLoss
		END,
		CASE WHEN CHARINDEX('|wStatusOperate_DESC|',@pSort)  = 1
		THEN wStatusOperate
		END DESC,
		CASE WHEN CHARINDEX('|wStatusOperate|',@pSort)  = 1
		THEN wStatusOperate
		END,
		CASE WHEN CHARINDEX('|wStatusPlace_DESC|',@pSort)  = 1
		THEN wStatusPlace
		END DESC,
		CASE WHEN CHARINDEX('|wStatusPlace|',@pSort)  = 1
		THEN wStatusPlace
		END,
		CASE WHEN CHARINDEX('|wStatusSMS_DESC|',@pSort)  = 1
		THEN wStatusSMS
		END DESC,
		CASE WHEN CHARINDEX('|wStatusSMS|',@pSort)  = 1
		THEN wStatusSMS
		END,
		CASE WHEN CHARINDEX('|wEndDate_DESC|',@pSort)  = 1
		THEN wEndDate
		END DESC,
		CASE WHEN CHARINDEX('|wEndDate|',@pSort)  = 1
		THEN wEndDate
		END,
		CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  = 1
		THEN wUpdDt
		END DESC,
		CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  = 1
		THEN wUpdDt
		END,--More than one
		CASE WHEN CHARINDEX('|wCurDateTime_DESC|',@pSort) > 1
		THEN wCurDateTime
		END DESC,
		CASE WHEN CHARINDEX('|wCurDateTime|',@pSort)  > 1
		THEN wCurDateTime
		END,
		CASE WHEN CHARINDEX('|wSeqNo_DESC|',@pSort)  > 1
		THEN wSeqNo
		END DESC,
		CASE WHEN CHARINDEX('|wSeqNo|',@pSort)  > 1
		THEN wSeqNo
		END,
		CASE WHEN CHARINDEX('|wSectionNo_DESC|',@pSort)  > 1
		THEN wSectionNo
		END DESC,
		CASE WHEN CHARINDEX('|wSectionNo|',@pSort)  > 1
		THEN wSectionNo
		END,
		CASE WHEN CHARINDEX('|wRefNoOutside_DESC|',@pSort)  > 1
		THEN wRefNoOutside
		END DESC,
		CASE WHEN CHARINDEX('|wRefNoOutside|',@pSort)  > 1
		THEN wRefNoOutside
		END,
		CASE WHEN CHARINDEX('|wMutiplyPercentage_DESC|',@pSort)  > 1
		THEN wMutiplyPercentage
		END DESC,
		CASE WHEN CHARINDEX('|wMutiplyPercentage|',@pSort)  > 1
		THEN wMutiplyPercentage
		END,
		CASE WHEN CHARINDEX('|wOccupiedPercentage_DESC|',@pSort)  > 1
		THEN wOccupiedPercentage
		END DESC,
		CASE WHEN CHARINDEX('|wOccupiedPercentage|',@pSort)  > 1
		THEN wOccupiedPercentage
		END,
		CASE WHEN CHARINDEX('|wCapital_DESC|',@pSort)  > 1
		THEN wCapital
		END DESC,
		CASE WHEN CHARINDEX('|wCapital|',@pSort)  > 1
		THEN wCapital
		END,
		CASE WHEN CHARINDEX('|wRolling_DESC|',@pSort)  > 1
		THEN wRolling
		END DESC,
		CASE WHEN CHARINDEX('|wRolling|',@pSort)  > 1
		THEN wRolling
		END,
		CASE WHEN CHARINDEX('|wWinLoss_DESC|',@pSort)  > 1
		THEN wWinLoss
		END DESC,
		CASE WHEN CHARINDEX('|wWinLoss|',@pSort)  > 1
		THEN wWinLoss
		END,
		CASE WHEN CHARINDEX('|wStatusOperate_DESC|',@pSort)  > 1
		THEN wStatusOperate
		END DESC,
		CASE WHEN CHARINDEX('|wStatusOperate|',@pSort)  > 1
		THEN wStatusOperate
		END,
		CASE WHEN CHARINDEX('|wStatusPlace_DESC|',@pSort)  > 1
		THEN wStatusPlace
		END DESC,
		CASE WHEN CHARINDEX('|wStatusPlace|',@pSort)  > 1
		THEN wStatusPlace
		END,
		CASE WHEN CHARINDEX('|wStatusSMS_DESC|',@pSort)  > 1
		THEN wStatusSMS
		END DESC,
		CASE WHEN CHARINDEX('|wStatusSMS|',@pSort)  > 1
		THEN wStatusSMS
		END,
		CASE WHEN CHARINDEX('|wEndDate_DESC|',@pSort)  > 1
		THEN wEndDate
		END DESC,
		CASE WHEN CHARINDEX('|wEndDate|',@pSort)  > 1
		THEN wEndDate
		END,
		CASE WHEN CHARINDEX('|wUpdDt_DESC|',@pSort)  > 1
		THEN wUpdDt
		END DESC,
		CASE WHEN CHARINDEX('|wUpdDt|',@pSort)  > 1
		THEN wUpdDt
		END),cd.*,cc.wCnt 
		FROM
			cteDataFilter cd,
			cteCnt cc
		ORDER BY wRowNum
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY    
	)
	SELECT 
		cd.RowID, cd.wOperateTranRID, cd.wSeqNo, cd.wLastSectionNo,cd.wLastSectionRolling, cd.wLastSectionWinLoss, 
		cd.wLastRolling, cd.wLastWinLoss, cd.wCompNo, cd.wCageCodeIn, cd.wCurDateTime, cd.wDate, cd.wShift, cd.wGameSite, 
		cd.wGameSiteTax, cd.wAgentCodeIn, cd.wIntroducer, cd.wMutiplyPercentage, cd.wStatusPlace, cd.wStatusOperate, cd.wStatusSMS, 
		cd.wCapital, cd.wCapitalCurrCode, cd.wCustCurrCode, cd.wRolling, cd.wWinLoss, cd.wUpdBy, cd.wUpdDt, cd.wStartBy, cd.wEndBy,
		cd.wFollowStaff, cd.wCustomerRID, cd.wCustFxRateDiv, cd.wCapitalFxRateDiv, cd.wRefNo, cd.wRefNoOutside, cd.wHRowID, cd.wEndDate,
		cd.wOccupiedPercentage, wGameSiteName = '', cd.wAuthBy, cd.wSettleCurrCode, cd.wSectionNo,
		wTotalCurRolling = ISNULL(seq.wRolling, 0),
		wTotalCurWinLoss = ISNULL(seq.wWinLoss, 0),
		seq.wLastSeqNo,
		wLastSeqCapital = otdLast.wCapital,
		wLastSeqCustCurrency = otdLast.wCustCurrCode,
		wLastSeqCapitalCurrency = otdLast.wCapitalCurrCode,
		wLastSeqCustFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(cd.wCustFxRateDiv),
		wLastSeqCapitalFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(cd.wCapitalFxRateDiv),
		wLastSeqCommRate = otdLast.wCommRate,
		wFollower = CAST((SELECT  CAST( t.wFollowBy AS VARCHAR(200) ) + ',' FROM (SELECT wFollowBy  FROM eOperateTranStaff WHERE ( wStatus = 'O' OR wStatus = 'F') AND wOperateTranDtlRID = cd.RowID )
				AS t FOR XML PATH('')) AS VARCHAR(200)) ,	
		CAST(NULL AS NVARCHAR) wFollowerCName,--分Db,RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
		wPendingFollower = CAST((SELECT  CAST( t.wFollowBy AS VARCHAR(200) ) + ',' FROM (SELECT wFollowBy  FROM eOperateTranStaff WHERE ( wStatus = 'P' OR wStatus = 'E') AND wOperateTranDtlRID = cd.RowID )
			AS t 	FOR XML PATH('')) AS VARCHAR(200))	,		
		CAST(NULL AS NVARCHAR) wPendingFollowerCName, --分Db, RollsMary->[apiGet].[Op_GetValue_GetOpUsr_ByKeyList]
		c.wCustCName,
		cd.wCnt,
		c.wNickName AS wCustNickName
	FROM cteData cd
	LEFT JOIN
		cteOperateTranSeqNo seq ON cd.wOperateTranRID = seq.wOperateTranRID
	LEFT JOIN
		[dbo].[eOperateTranDtl] otdLast ON cd.wOperateTranRID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo AND otdlast.wStatusOperate != '9'-- 獲取最後一場非取消單號的本金
	LEFT JOIN 
		[dbo].[mCustomer] c ON cd.wCustomerRID = c.RowID
	ORDER BY cd.wRowNum
END






GO
