SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_ExpTran_ByExpCategory]
(
	/*
		版面:查數易  分區消費歷史
		Remark新查數易 --> 消費總額 (食, 住, 行, 購, 樂) --> 點數字popup所有歷史

		EXEC [spq].[GetAgentSummary_ExpTran_ByExpCategory] '1000010230','','TRAVEL',null
	*/
	@pAgentCodeIn   VARCHAR(14),
	@pLineGrp		NVARCHAR(10),
	@pExpCategory	NVARCHAR(20), -- ''/DINE/STAY/TRAVEL/SHOPPING/ENTERTAINMENT  =ALL /食/住/行/購/樂/
	@pTopNum		BIGINT  --'-1'/'5',  @pExpCategory=''時,每個食/住/行/購/樂都會分別Get @pTopNum
)
AS
BEGIN	
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--dbml
	/*
	DECLARE @sRtnTable AS TABLE(
		RowID   BIGINT IDENTITY(1,1),
		wExpCategory NVARCHAR(20), --
		wNum INT,
		wShopName NVARCHAR(30),
		wTotalCount INT,
		wTotalAmount NUMERIC(18,4),
		wCompCName NVARCHAR(30),
		wRoomNo NVARCHAR(200),
		wExpTypeCode VARCHAR(30),
		wDepartureAirport NVARCHAR(50),
		wArrivalAirport NVARCHAR(50)

	);

	SELECT *  FROM @sRtnTable ; RETURN;
	*/

	SET @pExpCategory = ISNULL(@pExpCategory,'');
	SET @pTopNum =  CASE WHEN @pTopNum > 0 THEN @pTopNum ELSE  0x7fffffffffffffff END; --NULL時取得所有(bigint 最大值)

	PRINT(@pTopNum);
	/*
	1.名次,  wNum
	2.商戶名稱,  wShopName
	3.總次數,  wTotalCount
	4.總消費金額 wTotalAmount
	5.公司  wCompCName
	6.房號  wRoomNo
	7.消費項目 wExpTypeCode
	8.出發機場 wDepartureAirport
	9.抵達機場 wArrivalAirport

	--食/購/樂: 1.名次, 2.商戶名稱, 3.總次數, 4.總消費金額, 
	--     住: 1.名次, 3.總次數, 4.總消費金額,5.公司,6.房號,7.消費項目
	--     行: 1.名次, 3.總次數, 4.總消費金額,8.出發機場, 9.抵達機場
	*/



	CREATE TABLE #sRtnTable(
		RowID   BIGINT IDENTITY(1,1),
		wExpCategory NVARCHAR(20), --
		wNum INT,
		wShopName NVARCHAR(30),
		wTotalCount INT,
		wTotalAmount NUMERIC(18,4),
		wCompCName NVARCHAR(30),
		wRoomNo NVARCHAR(200),
		wExpTypeCode NVARCHAR(30),
		wDepartureAirport NVARCHAR(50),
		wArrivalAirport NVARCHAR(50)
	);

	--食 (拎卡內消費, 消費5項:食):
	IF  @pExpCategory = '' OR @pExpCategory = 'DINE' 
	BEGIN
		;WITH cteAllExpTran AS (
		  SELECT eet.RowID,  eet.wShopName,  eet.wCurCode, eet.wAmount, eet.wExpType, eet.wDate,  eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
		  eet.wExpCategory FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT vet.RowID,vet.wShopName,  vet.wCurCode, vet.wAmount, vet.wExpType,  vet.wDate,  vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
		   vet.wExpCategory FROM arch.vwExpTran AS vet WITH ( NOLOCK )
		),
		 cteFilterExpTran AS(
			SELECT et.wExpCategory,et.wShopName,COUNT(1) AS wTotalCount,SUM(ISNULL(et.wAmount,0)) AS wTotalAmount
				FROM cteAllExpTran AS et
				WHERE et.wAgentCodeIn = @pAgentCodeIn AND et.wExpCategory = 'DINE' --AND ISNULL(et.wShopName,'') <> '' 
				GROUP BY et.wExpCategory,et.wShopName
		 ),cteNumExpTran AS(
				SELECT *,	wNum = (ROW_NUMBER() OVER ( ORDER BY wTotalAmount DESC))	  FROM 
					cteFilterExpTran AS cfet			 				
			 )
		 INSERT INTO #sRtnTable
				 ( wExpCategory ,
				   wNum ,
				   wShopName ,
				   wTotalCount ,
				   wTotalAmount ,
				   wCompCName ,
				   wRoomNo ,
				   wExpTypeCode ,
				   wDepartureAirport ,
				   wArrivalAirport
				 )
	
		SELECT TOP(@pTopNum) fx.wExpCategory,fx.wNum,fx.wShopName,fx.wTotalCount,fx.wTotalAmount,
				NULL,NULL,NULL,NULL,NULL FROM  cteNumExpTran AS fx
				ORDER BY fx.wNum
	 

	END

	--購 (拎卡外消費, 消費5項:購):
	IF  @pExpCategory = '' OR @pExpCategory  = 'SHOPPING'
	BEGIN
		;WITH cteAllExpTran AS (
		  SELECT eet.RowID,  eet.wShopName,  eet.wCurCode, eet.wAmount, eet.wExpType, eet.wDate,  eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
		  eet.wExpCategory FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT vet.RowID,vet.wShopName,  vet.wCurCode, vet.wAmount, vet.wExpType,  vet.wDate,  vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
		   vet.wExpCategory FROM arch.vwExpTran AS vet WITH ( NOLOCK )
		),
		 cteFilterExpTran AS(
			SELECT et.wExpCategory,et.wShopName,COUNT(1) AS wTotalCount,SUM(ISNULL(et.wAmount,0)) AS wTotalAmount
				FROM cteAllExpTran AS et
				WHERE et.wAgentCodeIn = @pAgentCodeIn AND et.wExpCategory = 'SHOPPING' --AND ISNULL(et.wShopName,'') <> '' 
				GROUP BY et.wExpCategory,et.wShopName
		 ),cteNumExpTran AS(
				SELECT *,	wNum = (ROW_NUMBER() OVER ( ORDER BY wTotalAmount DESC))	  FROM 
					cteFilterExpTran AS cfet			 				
			 )
		 INSERT INTO #sRtnTable
				 ( wExpCategory ,
				   wNum ,
				   wShopName ,
				   wTotalCount ,
				   wTotalAmount ,
				   wCompCName ,
				   wRoomNo ,
				   wExpTypeCode ,
				   wDepartureAirport ,
				   wArrivalAirport
				 )
	
		SELECT TOP(@pTopNum) fx.wExpCategory,fx.wNum,fx.wShopName,fx.wTotalCount,fx.wTotalAmount,
				NULL,NULL,NULL,NULL,NULL 
				FROM  cteNumExpTran AS fx
				ORDER BY fx.wNum
	 

	END

	--樂 (拎卡外消費, 消費5項:樂):
	IF  @pExpCategory = '' OR @pExpCategory = 'ENTERTAINMENT'
	BEGIN
		;WITH cteAllExpTran AS (
		  SELECT eet.RowID,  eet.wShopName,  eet.wCurCode, eet.wAmount, eet.wExpType, eet.wDate,  eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
		  eet.wExpCategory FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT vet.RowID,vet.wShopName,  vet.wCurCode, vet.wAmount, vet.wExpType,  vet.wDate,  vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
		   vet.wExpCategory FROM arch.vwExpTran AS vet WITH ( NOLOCK )
		),
		 cteFilterExpTran AS(
			SELECT et.wExpCategory,et.wShopName,COUNT(1) AS wTotalCount,SUM(ISNULL(et.wAmount,0)) AS wTotalAmount
				FROM cteAllExpTran AS et
				WHERE et.wAgentCodeIn = @pAgentCodeIn AND et.wExpCategory = 'ENTERTAINMENT' --AND ISNULL(et.wShopName,'') <> '' 
				GROUP BY et.wExpCategory,et.wShopName
		 ),cteNumExpTran AS(
				SELECT *,	wNum = (ROW_NUMBER() OVER ( ORDER BY wTotalAmount DESC))	  FROM 
					cteFilterExpTran AS cfet			 				
			 )
		 INSERT INTO #sRtnTable
				 ( wExpCategory ,
				   wNum ,
				   wShopName ,
				   wTotalCount ,
				   wTotalAmount ,
				   wCompCName ,
				   wRoomNo ,
				   wExpTypeCode ,
				   wDepartureAirport ,
				   wArrivalAirport
				 )
	
		SELECT TOP(@pTopNum) fx.wExpCategory,fx.wNum,fx.wShopName,fx.wTotalCount,fx.wTotalAmount,
				NULL,NULL,NULL,NULL,NULL 
			FROM  cteNumExpTran AS fx
			ORDER BY fx.wNum
	 

	END

    IF(@pExpCategory = '' OR @pExpCategory = 'STAY')
	BEGIN
		--住 (拎消費管理):  1.名次, 3.總次數, 4.總消費金額,5.公司,6.房號,7.消費項目
		;WITH cteAllExpTran AS (
			  SELECT eet.RowID, eet.wCurDateTime, eet.wShopName, eet.wTranNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wRemark, eet.wDate, eet.wCustName, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode,
			  eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRoomCfmCode, eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
			  eet.wExpSite, eet.wAmountActual_CRM, eet.wInvoiceDateTime_CRM, eet.wExtUpdBy, eet.wExpDesc, eet.wExpCategory, eet.wUpdBy, eet.wPeriodCodeIn, eet.wCardCodeIn, eet.wExpTargetCode,
			  eet.wExpCode, eet.wExpSubCode1 FROM dbo.eExpTran AS eet WITH ( NOLOCK )
			  UNION ALL
			  SELECT vet.RowID, vet.wCurDateTime, vet.wShopName, vet.wTranNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wRemark, vet.wDate, vet.wCustName, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode,
			  vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRoomCfmCode, vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
			  vet.wExpSite, vet.wAmountActual_CRM, vet.wInvoiceDateTime_CRM, vet.wExtUpdBy, vet.wExpDesc, vet.wExpCategory, vet.wUpdBy, vet.wPeriodCodeIn, vet.wCardCodeIn, vet.wExpTargetCode,
			  vet.wExpCode, vet.wExpSubCode1 FROM arch.vwExpTran AS vet WITH ( NOLOCK )
			),
			 cteFilterExpTran AS(
				SELECT et.wExpCategory,c.wCName  AS wCompCName,et.wRoomNo,et.wExpTypeCode,COUNT(1) AS wTotalCount,SUM(ISNULL(et.wAmount,0)) AS wTotalAmount
					FROM cteAllExpTran AS et LEFT JOIN
						dbo.mCompany AS c ON et.wCompNo = c.wCompNo
					WHERE et.wAgentCodeIn = @pAgentCodeIn AND et.wExpCategory = 'STAY' 
					GROUP BY et.wExpCategory,c.wCName,et.wRoomNo, et.wExpTypeCode 
			 ),
			 cteNumExpTran AS(
				SELECT *,	wNum = (ROW_NUMBER() OVER ( ORDER BY wTotalAmount DESC))	  FROM 
					cteFilterExpTran AS cfet			 				
			 ),
			 cteExpTypeCName AS(
				SELECT me.wExpTypeCode, me.wCName FROM dbo.mExpense me WHERE me.wType = 'TYPE' AND me.wLevel = 0 GROUP BY me.wExpTypeCode, me.wCName
			 )
			 INSERT INTO #sRtnTable
					 ( wExpCategory ,
					   wNum ,
					   wShopName ,
					   wTotalCount ,
					   wTotalAmount ,
					   wCompCName ,
					   wRoomNo ,
					   wExpTypeCode ,
					   wDepartureAirport ,
					   wArrivalAirport
					 )
	
			SELECT TOP(@pTopNum) fx.wExpCategory,fx.wNum,NULL,fx.wTotalCount,fx.wTotalAmount,
					fx.wCompCName,fx.wRoomNo,IIF(fx.wExpTypeCode IS NULL OR fx.wExpTypeCode = 'DEPOSIT', N'什支', etcn.wCName),NULL,NULL 
				FROM  cteNumExpTran AS fx
				INNER JOIN cteExpTypeCName etcn ON etcn.wExpTypeCode = fx.wExpTypeCode
				ORDER BY fx.wNum

	END

	IF(@pExpCategory = '' OR @pExpCategory = 'TRAVEL')
	BEGIN
		--行 (只要機票):	  1.名次, 3.總次數, 4.總消費金額,8.出發機場, 9.抵達機場
			;WITH cteAllExpTran AS (
			  SELECT eet.RowID, eet.wRefRid,eet.wCurDateTime, eet.wShopName, eet.wTranNo, eet.wCurCode, eet.wAmount, eet.wExpType, eet.wRemark, eet.wDate, eet.wCustName, eet.wVoucherNo, eet.wRoomNo, eet.wExpTypeCode,
			  eet.wUnit, eet.wPrice, eet.wRoomExpAmt, eet.wRoomBookDt, eet.wRoomCheckInDt, eet.wRoomDeptDt, eet.wRoomCfmCode, eet.wVoucherDt,eet.wCompNo, eet.wCageCodeIn, eet.wAgentCodeIn, eet.wExpGroup,  
			  eet.wExpSite, eet.wAmountActual_CRM, eet.wInvoiceDateTime_CRM, eet.wExtUpdBy, eet.wExpDesc, eet.wExpCategory, eet.wUpdBy, eet.wPeriodCodeIn, eet.wCardCodeIn, eet.wExpTargetCode,
			  eet.wExpCode, eet.wExpSubCode1,eet.wBookingRid FROM dbo.eExpTran AS eet WITH ( NOLOCK )
			  UNION ALL
			  SELECT vet.RowID,vet.wRefRid, vet.wCurDateTime, vet.wShopName, vet.wTranNo, vet.wCurCode, vet.wAmount, vet.wExpType, vet.wRemark, vet.wDate, vet.wCustName, vet.wVoucherNo, vet.wRoomNo, vet.wExpTypeCode,
			  vet.wUnit, vet.wPrice, vet.wRoomExpAmt, vet.wRoomBookDt, vet.wRoomCheckInDt, vet.wRoomDeptDt, vet.wRoomCfmCode, vet.wVoucherDt,vet.wCompNo, vet.wCageCodeIn, vet.wAgentCodeIn, vet.wExpGroup,  
			  vet.wExpSite, vet.wAmountActual_CRM, vet.wInvoiceDateTime_CRM, vet.wExtUpdBy, vet.wExpDesc, vet.wExpCategory, vet.wUpdBy, vet.wPeriodCodeIn, vet.wCardCodeIn, vet.wExpTargetCode,
			  vet.wExpCode, vet.wExpSubCode1,vet.wBookingRid FROM arch.vwExpTran AS vet WITH ( NOLOCK )
			),
			cteFilterExp AS(
				SELECT eet.wExpCategory,eet.wAmount, 
						wDepartureAirportRid =(SELECT TOP 1 wDepartureAirportRid 
									FROM  [CRM].[dbo].[eAirTicketRouteDtl] etrd WHERE  etrd.wType = 'PASSENGER' AND etrd.wStatus = 'A' AND  etrd.wTypeRid = eet.wRefRid
									ORDER BY etrd.wTakeOffDt),
						wArrivalAirportRid = (SELECT TOP 1 etrd.wArrivalAirportRid 
									FROM  [CRM].[dbo].[eAirTicketRouteDtl] etrd WHERE  etrd.wType = 'PASSENGER' AND etrd.wStatus = 'A' AND  etrd.wTypeRid = eet.wRefRid
									ORDER BY etrd.wArrivalDt)
					FROM cteAllExpTran AS eet INNER JOIN
						 [CRM].[dbo].[eBooking] eb ON eet.wBookingRid = eb.RowID 
					WHERE eet.wExpCategory = 'TRAVEL' AND eb.wBookingType = 'AIRTICKET'
			),
			cteGroupExpTran AS(
				SELECT fexp.wExpCategory,fexp.wDepartureAirportRid,fexp.wArrivalAirportRid, COUNT(1) AS wTotalCount,SUM(ISNULL(fexp.wAmount,0)) AS wTotalAmount
					FROM cteFilterExp AS fexp
					GROUP BY fexp.wExpCategory,fexp.wDepartureAirportRid,fexp.wArrivalAirportRid
			),
			 cteNumExpTran AS(
				SELECT *,	wNum = (ROW_NUMBER() OVER ( ORDER BY wTotalAmount DESC))	  FROM 
					cteGroupExpTran AS cfet			 				
			 )
	       INSERT INTO #sRtnTable
	               ( wExpCategory ,
	                 wNum ,
	                 wShopName ,
	                 wTotalCount ,
	                 wTotalAmount ,
	                 wCompCName ,
	                 wRoomNo ,
	                 wExpTypeCode ,
	                 wDepartureAirport ,
	                 wArrivalAirport
	               )
	       SELECT TOP(@pTopNum) gxp.wExpCategory,gxp.wNum,NULL,gxp.wTotalCount,gxp.wTotalAmount,NULL,NULL,NULL,airda.wCName,airAr.wCName 
			 FROM  cteNumExpTran AS gxp LEFT JOIN
					[CRM].[dbo].[mAirport] AS airDa ON gxp.wDepartureAirportRid = airDa.RowID LEFT JOIN
                    [CRM].[dbo].[mAirport] AS airAr  ON gxp.wArrivalAirportRid = airAr.RowID
				ORDER BY gxp.wNum;
	END		

	
	SELECT *  FROM #sRtnTable ORDER BY wExpCategory,wNum;

	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL BEGIN
		DROP TABLE #sRtnTable;
	END
END
GO
