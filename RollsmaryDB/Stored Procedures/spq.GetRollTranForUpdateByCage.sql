SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetRollTranForUpdateByCage] 10,'1000000001','','\0','',null,'2017-03-09','2017-07-10','','','|wInDateTime|',1,100
--exec [spq].[GetRollTranForUpdateByCage] 10,'1000000001','','\0','',null,'2017-03-09','2017-07-10','','','|wAgentCode_Display_DESC|',3,10
CREATE PROCEDURE [spq].[GetRollTranForUpdateByCage]
	@mainCompNo	int,
	@pCageCodeIn varchar(14), 
	@pLineGrp nvarchar(10),
	@pShift char(1),
	@pAgentCodeIn varchar(14), 
	@pCardCode nvarchar(5),
	@pInDateTimeFrom datetime2,
	@pInDateTimeTo datetime2,
	@pRefNo varchar(650),
	@pChipType varchar(3),
	@pSort			AS varchar(200),
	@pPageNum		AS int,
	@pPageSize		AS int
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sOffSetNum  AS int;
	--SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 1);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	SET @sOffSetNum = (@pPageNum-1)*@pPageSize;
	DECLARE @tblRollTran AS TABLE(
		wRank INT IDENTITY(1, 1),
		RowID BIGINT
	);

	--組合SQL語句
	DECLARE @sSql	AS  NVARCHAR(MAX),
			@sSort	AS nvarchar(500),
			@sJoin	AS nvarchar(200),
			@sWhere	AS	varchar(max),
			@sCount	AS int;

	--Join Agent  wLineGrp Filter 
	SET @sJoin = ' LEFT OUTER JOIN [dbo].[mAgent] AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = ''A''';

	--Filter
	SET @sWhere = ' wShift <= 3 ';
	IF ISNULL(@pCageCodeIn,'') <> '' SET @sWhere += ' AND rt.wCageCodeIn = ''' + REPLACE(@pCageCodeIn,'''','''''') + '''';
	IF ISNULL(@pAgentCodeIn,'') <> '' SET @sWhere += ' AND rt.wAgentCodeIn = ''' + REPLACE(@pAgentCodeIn,'''','''''') + '''';
	IF ISNULL(@pCardCode,'') <> ''  SET @sWhere += ' AND wCardCode = ''' + REPLACE(@pCardCode, '''','''''') + '''';
	IF @pInDateTimeFrom IS NOT NULL SET @sWhere += ' AND wInDateTime >= ''' + CAST(@pInDateTimeFrom AS varchar(30))+ '''';
	IF @pInDateTimeTo IS NOT NULL SET @sWhere += ' AND wInDateTime <= ''' + CAST(@pInDateTimeTo AS varchar(30))+ '''';

	IF ISNULL(@pRefNo,'') <> '' 
	BEGIN
		SET @sWhere += ' AND ( CASE WHEN ISNULL(wRefNoOperate,'''') = '''' THEN '''' ELSE wRefNoOperate +'','' END  + CASE WHEN ISNULL(wRefNoForeign,'''') = '''' THEN '''' ELSE wRefNoForeign + '','' END '+ 
		' + ISNULL(wRefNoBPlay,'''')) LIKE N''%' + REPLACE(@pRefNo,'''','''''') + '%'+ ''''
	END
	IF ISNULL(@pChipType,'') <> '' 
	BEGIN
		SET @sWhere += ' AND ((''' + REPLACE(@pChipType,'''','''''') + ''' = ''A'''+ ' AND ISNULL(wShowType,'''') IN ('''',''BX'',''E''))' +
				' OR (''' + REPLACE(@pChipType,'''','''''') + ''' = ''B'''+ ' AND ISNULL(wShowType,'''') IN (''B'',''BG'', ''BE'')))'
	END	
	SET @sWhere += ' AND rt.wCompNo = ' +  CAST(ISNULL(@mainCompNo,0) AS VARCHAR(10));
	--  Filter Agent wLineGrp
	SET @sWhere +=  ' AND ( '''+ REPLACE(ISNULL(@pLineGrp,''),'''','''''') + ''' = '''' OR wLineGrp = ''' +  REPLACE(ISNULL(@pLineGrp,''),'''','''''') + '''' +
					' OR wViewGrp = ''' +  REPLACE(ISNULL(@pLineGrp,''),'''','''''') + ''')';
	--Order
	--SET @sSort = ' ORDER BY wInDateTime';
	
	--default sorting
    IF ISNULL(@pSort, '') = ''
        BEGIN
            SET @pSort = '|wInDateTime|'
        END

	SET @sSort = 
	CASE WHEN CHARINDEX('|wAgentCode_Display_DESC|', @pSort) = 1
			THEN 'ORDER BY wAgentCode_Display DESC'
		 WHEN CHARINDEX('|wCName_DESC|', @pSort) = 1
			THEN 'ORDER BY wCName DESC' 
		 WHEN CHARINDEX('|wInDateTime_DESC|', @pSort) = 1
			THEN 'ORDER BY wInDateTime DESC'
		 WHEN CHARINDEX('|wChipCode_DESC|', @pSort) = 1
			THEN 'ORDER BY wChipCode DESC'
		 WHEN CHARINDEX('|wCurrCode_DESC|', @pSort) = 1
			THEN 'ORDER BY wCurrCode DESC'
		 WHEN CHARINDEX('|wCustWinLoss_DESC|', @pSort) = 1
			THEN 'ORDER BY wCustWinLoss DESC'
		 WHEN CHARINDEX('|wShowType_DESC|', @pSort) = 1
			THEN 'ORDER BY wShowType DESC'
		 WHEN CHARINDEX('|wRank|', @pSort) = 1
			THEN 'ORDER BY wRank'	
		WHEN CHARINDEX('|wAgentCode_Display|', @pSort) = 1
			THEN 'ORDER BY wAgentCode_Display'		
		WHEN CHARINDEX('|wCName|', @pSort) = 1
			THEN 'ORDER BY wCName'		
		WHEN CHARINDEX('|wInDateTime|', @pSort) = 1
			THEN 'ORDER BY wInDateTime'		
		WHEN CHARINDEX('|wChipCode|', @pSort) = 1
			THEN 'ORDER BY wChipCode'		
		WHEN CHARINDEX('|wCurrCode|', @pSort) = 1
			THEN 'ORDER BY wCurrCode'		
		WHEN CHARINDEX('|wCustWinLoss|', @pSort) = 1
			THEN 'ORDER BY wCustWinLoss'		
		WHEN CHARINDEX('|wShowType|', @pSort) = 1
			THEN 'ORDER BY wShowType'
		WHEN CHARINDEX('|wRefNo|', @pSort) = 1
			THEN 'ORDER BY (CASE WHEN ISNULL(wRefNoOperate, '''') = '''' THEN '''' ELSE wRefNoOperate + '','' END + 
        				 CASE WHEN ISNULL(wRefNoForeign, '''') = '''' THEN '''' ELSE wRefNoForeign + '','' END + 
						 ISNULL(wRefNoBPlay, ''''))'
		WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1
			THEN 'ORDER BY (CASE WHEN ISNULL(wRefNoOperate, '''') = '''' THEN '''' ELSE wRefNoOperate + '','' END + 
        				 CASE WHEN ISNULL(wRefNoForeign, '''') = '''' THEN '''' ELSE wRefNoForeign + '','' END + 
						 ISNULL(wRefNoBPlay, '''')) DESC'

			
	END

	------------------------------------------------------------------------------------------------

	--查找Record Count
	--SET @sSql = 'SELECT @sCount = COUNT(rt.RowID) FROM [dbo].[eRollTran] AS rt '+ @sJoin + ' WHERE' + @sWhere;
	--EXEC sp_executesql @sSql, N'@sCount AS INT OUTPUT', @sCount = @sCount OUTPUT;
	SET @sSql = 'SELECT @sCount = COUNT(rt.RowID) FROM ( SELECT rt.RowID FROM [dbo].[eRollTran] AS rt'+ @sJoin + ' WHERE' + @sWhere
	+ ' UNION SELECT rt.RowID FROM [arch].[vwRollTran] AS rt' + @sJoin + ' WHERE' + @sWhere +') AS rt'  ;
	EXEC sp_executesql @sSql, N'@sCount AS INT OUTPUT', @sCount = @sCount OUTPUT;

	SELECT @sSql = 'Select RowID From (SELECT rt.* FROM [dbo].[eRollTran] AS rt '+ @sJoin + ' WHERE' + @sWhere + 'UNION ' +
					'SELECT rt.* FROM [arch].[vwRollTran] AS rt '+ @sJoin + ' WHERE' + @sWhere + ') AS rt ' +					
					@sSort + ' OFFSET @sOffSetNum ROWS' +
					' FETCH NEXT @pPageSize ROWS ONLY';
					PRINT(@sSql);

	--Get eRollTran RowId to temp table
	INSERT INTO @tblRollTran(RowID)
		EXEC sp_executesql @sSql,N'@sOffSetNum  AS INT, @pPageSize as INT',  @sOffSetNum = @sOffSetNum ,  @pPageSize =  @pPageSize;

	-- Join & Load Data
	;WITH cteAllIOUBonus AS (
		SELECT wRollTranNo, wStatus, wPartialPercentage FROM dbo.eIOUBonus AS eib WITH (NOLOCK)
		UNION ALL
		SELECT wRollTranNo, wStatus, wPartialPercentage FROM arch.vwIOUBonus AS vib WITH (NOLOCK)
	), cteIOUB
	AS
	(
		SELECT  wRollTranNo
			FROM  cteAllIOUBonus
			WHERE  (wStatus = 'I') AND (wPartialPercentage > 0)
    ),cteAgent
	AS(
	    SELECT wAgentCodeIn,
		wAgentCode,
		--(CASE WHEN wLineGrp = 'V' THEN wAgentCode_Old ELSE wAgentCode END) AS wAgentCode,
		wCName,wLineGrp,wViewGrp,wType,
		wAgentCode_Display
		--(CASE WHEN wLineGrp = 'V' THEN '('+wAgentCode_Old+')'+wAgentCode ELSE wAgentCode_Display END) AS wAgentCode_Display
			FROM [dbo].[mAgent] (NOLOCK)
			WHERE wStatus='A' AND
				  (ISNULL(@pLineGrp,'') = '' OR wLineGrp = @pLineGrp OR wViewGrp = @pLineGrp)
	),cteAllRollTran 
	AS(
	   Select
		  RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
		  wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wRefNoOperate, wRefNoForeign,
		  wRefNoBPlay, wShowType, wTableCheckOutAmt, wTips, wWinLoss, wSettleCurrCode
	   FROM arch.vwRollTran WITH (NOLOCK)
	   UNION ALL
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift, wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode, wCardCode,
		  wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS, wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wRefNoOperate, wRefNoForeign,
		  wRefNoBPlay, wShowType, wTableCheckOutAmt, wTips, wWinLoss, wSettleCurrCode
	   FROM dbo.eRollTran WITH (NOLOCK)
	),cteRollTran
	AS(
	   SELECT p.wRank, r.RowID,wCompNo,wCageCodeIn,wTranNo,wDate,wShift,wInDateTime,wOutDateTime,wCounter,wRollCount,wChipCode,wAgentCodeIn, 
	          wCurrCode,wCardCode,wRolling,wRollingKey,wCustWinLoss,wStatus,wStatus_Place,wStatus_SMS,wPeriodCodeIn,wUpdBy,wUpdDt,wAgentStaffName,
			  (CASE WHEN ISNULL(wRefNoOperate, '') = '' THEN '' ELSE wRefNoOperate + ',' END + 
        				 CASE WHEN ISNULL(wRefNoForeign, '') = '' THEN '' ELSE wRefNoForeign + ',' END + 
						 ISNULL(wRefNoBPlay, '')) as wRefNo, wRefNoOperate, wRefNoForeign, wRefNoBPlay, isnull(wShowType,'') as wShowType,
						 r.wTableCheckOutAmt,r.wTips,r.wWinLoss, r.wSettleCurrCode
		 FROM  cteAllRollTran AS r (NOLOCK) INNER JOIN
				@tblRollTran AS p ON r.RowID = p.RowID	         
	)        
		SELECT  rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, 
                rt.wAgentStaffName, a.wAgentCode, a.wCName, a.wLineGrp, a.wViewGrp, a.wType AS wAgentType,wAgentCode_Display + wCardCode AS wAgentCode_Display, rt.wRollingKey AS wCapital, 
                CASE WHEN iouB.wRollTranNo IS NULL THEN 0 ELSE 1 END AS wIsIOUBonusI,rt.wRefNo, wRefNoOperate, wRefNoForeign, wRefNoBPlay, rt.wShowType,rt.wTableCheckOutAmt,rt.wTips,rt.wWinLoss, rt.wSettleCurrCode,
				@sCount AS wRecordCount
			FROM cteRollTran AS rt LEFT OUTER JOIN
				cteAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
				cteIOUB AS iouB WITH (NOLOCK) ON rt.RowID = iouB.wRollTranNo
			

END
GO
