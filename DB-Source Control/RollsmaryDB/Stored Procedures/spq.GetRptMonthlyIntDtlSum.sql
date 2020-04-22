SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [spq].[GetRptMonthlyIntDtlSum]
(
/*
	版面:		報表:   月息&即出積分調配報表 
	Remark:		OP#4953  月息&即出積分調配報表 
	exec  [spq].[GetRptMonthlyIntDtlSum] '201802','','',''
*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn	VARCHAR(14) = '',
	@pLineGrp NVARCHAR(10) = '' ,	
	@pLocationGrp VARCHAR(15) = ''
)
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

		DECLARE @sResult AS TABLE(
				wRowNum		INT,
				wIsTotal	INT,		--0表示Detail,1表示總計;用於排序
				wType	VARCHAR(1), --M表示月息;Q表示即出;
				wAgentCodeIn	VARCHAR(14),
				wAgentCName	NVARCHAR(50),
				wAgentNo	NVARCHAR(20),
				 --馬尼拉匯出積分至澳門
				wRpt_ManilaToMacau_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至越南
				wRpt_ManilaToViet_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToViet_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToViet_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToViet_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至澳洲
				wRpt_ManilaToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至韓國
				wRpt_ManilaToKorea_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至柬埔寨
				wRpt_ManilaToCambodia_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToCambodia_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToCambodia_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToCambodia_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至馬尼拉
				wRpt_MacauToManila_Point_HKD NUMERIC(18,4),
				wRpt_MacauToManila_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至越南
				wRpt_MacauToVietnam_Point_HKD NUMERIC(18,4),
				wRpt_MacauToVietnam_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至澳洲
				wRpt_MacauToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_MacauToAustralia_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至韓國
				wRpt_MacauToKorea_Point_HKD NUMERIC(18,4),
				wRpt_MacauToKorea_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至柬埔寨
				wRpt_MacauToCambodia_Point_HKD NUMERIC(18,4),
				wRpt_MacauToCambodia_Point_CNY NUMERIC(18,4),

				--越南匯出積分至澳門
				wRpt_VietnamToMacau_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToMacau_Point_CNY NUMERIC(18,4),

				--越南匯出積分至馬尼拉
				wRpt_VietnamToManila_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToManila_Point_CNY NUMERIC(18,4),

				--越南匯出積分至澳洲
				wRpt_VietnamToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToAustralia_Point_CNY NUMERIC(18,4),

				--越南匯出積分至韓國
				wRpt_VietnamToKorea_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToKorea_Point_CNY NUMERIC(18,4),

				--越南匯出積分至柬埔寨
				wRpt_VietnamToCambodia_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToCambodia_Point_CNY NUMERIC(18,4),

				--澳洲匯出積分至澳門
				wRpt_AustraliaToMacau_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToMacau_Point_CNY NUMERIC(18,4),
				wRpt_AustraliaToMacau_Point_AUD NUMERIC(18,4), --2018-06-15 澳洲匯出積分部份加回AUD

				--澳洲匯出積分至馬尼拉
				wRpt_AustraliaToManila_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToManila_Point_CNY NUMERIC(18,4),
				wRpt_AustraliaToManila_Point_AUD NUMERIC(18,4), --2018-06-15 澳洲匯出積分部份加回AUD

				--澳洲匯出積分至越南
				wRpt_AustraliaToVietnam_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToVietnam_Point_CNY NUMERIC(18,4),
				wRpt_AustraliaToVietnam_Point_AUD NUMERIC(18,4),--2018-06-15 澳洲匯出積分部份加回AUD

				--澳洲匯出積分至韓國
				wRpt_AustraliaToKorea_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToKorea_Point_CNY NUMERIC(18,4),
				wRpt_AustraliaToKorea_Point_AUD NUMERIC(18,4),--2018-06-15 澳洲匯出積分部份加回AUD

				--澳洲匯出積分至柬埔寨
				wRpt_AustraliaToCambodia_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToCambodia_Point_CNY NUMERIC(18,4),
				wRpt_AustraliaToCambodia_Point_AUD NUMERIC(18,4),--2018-06-15 澳洲匯出積分部份加回AUD

				--柬埔寨匯出積分至澳門			
				wRpt_CambodiaToMacau_Point_HKD NUMERIC(18,4),
				wRpt_CambodiaToMacau_Point_CNY NUMERIC(18,4),
				wRpt_CambodiaToMacau_Point_USD NUMERIC(18,4),

				--柬埔寨匯出積分至馬尼拉			
				wRpt_CambodiaToManila_Point_HKD NUMERIC(18,4),
				wRpt_CambodiaToManila_Point_CNY NUMERIC(18,4),
				wRpt_CambodiaToManila_Point_USD NUMERIC(18,4),

				--柬埔寨匯出積分至越南			
				wRpt_CambodiaToVietnam_Point_HKD NUMERIC(18,4),
				wRpt_CambodiaToVietnam_Point_CNY NUMERIC(18,4),
				wRpt_CambodiaToVietnam_Point_USD NUMERIC(18,4),

				--柬埔寨匯出積分至澳洲			
				wRpt_CambodiaToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_CambodiaToAustralia_Point_CNY NUMERIC(18,4),
				wRpt_CambodiaToAustralia_Point_USD NUMERIC(18,4),

				--柬埔寨匯出積分至韓國		
				wRpt_CambodiaToKorea_Point_HKD NUMERIC(18,4),
				wRpt_CambodiaToKorea_Point_CNY NUMERIC(18,4),
				wRpt_CambodiaToKorea_Point_USD NUMERIC(18,4)

		)
	
		--for DBML	
		--SELECT * FROM @sResult ; 
		--RETURN;
		

		DECLARE @sLineGrpLst TABLE
		(
			wLineGrp nvarchar(2)
		);

		SET @pYearMth = ISNULL(@pYearMth,'');
		SET @pLineGrp = ISNULL(@pLineGrp,'');
		SET @pLocationGrp = ISNULL(@pLocationGrp,'');
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');


		SELECT mc.wCurrCode, 
		   wTitle = ISNULL(ml.wTitle,mc.wLocation),
		   mc.wLocation, 
		   wLocationGrp = ISNULL(mc.wLocationGrp, '')
		into #sLocGrp
		FROM 
			mCompany mc 
		LEFT JOIN 
			mLookUp ml on mc.wLocation=ml.wCode 
		WHERE 
			ml.wType='COUNTRY' 
		and 
			ml.wActive='Y'
		and
			mc.wStatus= 'A'
		AND (@pLocationGrp = '' Or wLocationGrp = @pLocationGrp)
		GROUP BY 
		   mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp

		IF (@pLineGrp = '')
		BEGIN
			INSERT INTO @sLineGrpLst
				Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
		END
		ELSE
		BEGIN
			INSERT INTO @sLineGrpLst SELECT @pLineGrp
		END



		;WITH  cteMonthlyIntDtlSum AS (
			SELECT 
			--count(eMIDS.RowID) over (partition by wCompNo,wRelateKey) as wRecordToRemove, 
			CONVERT(VARCHAR(255),count(eMIDS.RowID) over (partition by wCompNo,wRelateKey)) + ''+ wRelateKey as wRecordToCombine, 
			--Case when (Row_Number() over (partition by wRelateKey order by RowID)) = 1 then 'S' else 'D' end as SD, --Source/Destination 
			CASE WHEN wProcessType = 'CUR_POINT' THEN 'S' ELSE 'D' END AS SD,
			--(Row_Number() over (partition by wRelateKey order by RowID)) as SD1, --Source/Destination 
			[wAgentCodeIn],[wYearMth],eMIDS.[wCompNo],[wCageCodeIn] ,[wTranType],eMIDS.[wCurrCode],[wInterest],[wPoint]
			,[wDeductAmt],[wSettleCurrCode],[wFxRate],[wRemark],[wCurDateTime],[wRefNo],[wBFSettleRid],eMIDS.[wDrinkGrp],[wProcessType],[wRelateKey] 
			FROM 
				eMonthlyIntDtlSum eMIDS  
			WHERE 
				 wYearMth =  Case when isnull(@pYearMth,'') = '' then wYearMth else @pYearMth end
				 and 
				 wAgentCodeIn =  Case when isnull(@pAgentCodeIn,'') = '' then wAgentCodeIn else @pAgentCodeIn end 
				 and
				 wTranType = 'H_PointDeExp'
		),
		cteSettleInfo AS (
			SELECT 
				0 AS wIsTotal,
				'M' AS wType,
				s.wAgentCodeIn,
				ma.wCName AS wAgentCName,
				ma.wAgentCode_Old AS wAgentNo,									 
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND s.wCurrCode = 'PHP'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToMacau_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND s.wCurrCode = 'TWD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToMacau_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToMacau_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToViet_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'PHP'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToViet_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'TWD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToViet_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToViet_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND s.wCurrCode = 'PHP'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND s.wCurrCode = 'TWD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND s.wCurrCode = 'PHP'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToKorea_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND s.wCurrCode = 'TWD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToKorea_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToKorea_Point_CNY,
				--馬尼拉匯出積分至柬埔寨
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToCambodia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'PHP'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToCambodia_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'TWD'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToCambodia_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END)) AS wRpt_ManilaToCambodia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'manila' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'manila' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToManila_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToVietnam_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToVietnam_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'australia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'australia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToAustralia_Point_CNY,
				--澳洲匯出積分至柬埔寨
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToCambodia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToCambodia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'korea' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'korea' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_MacauToKorea_Point_CNY,


				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'macau' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'macau' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToMacau_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'manila' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'manila' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToManila_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'australia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'australia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToAustralia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'korea' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'korea' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToKorea_Point_CNY,
				--越南匯出積分至柬埔寨
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToCambodia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_VietnamToCambodia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToMacau_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'AUD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToMacau_Point_AUD,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToManila_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'AUD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToManila_Point_AUD,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToVietnam_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToVietnam_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'AUD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToVietnam_Point_AUD,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToKorea_Point_CNY,	
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'AUD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToKorea_Point_AUD,
				
				--澳洲匯出積分至柬埔寨
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToCambodia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToCambodia_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'cambodia' AND s.wCurrCode = 'AUD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_AustraliaToCambodia_Point_AUD,

				--柬埔寨匯出積分至澳門			
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToMacau_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'macau' AND s.wCurrCode = 'USD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToMacau_Point_USD,

				--柬埔寨匯出積分至馬尼拉			
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToManila_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'manila' AND s.wCurrCode = 'USD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToManila_Point_USD,

				--柬埔寨匯出積分至越南	
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToVietnam_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToVietnam_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'vietnam' AND s.wCurrCode = 'USD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToVietnam_Point_USD,

				--柬埔寨匯出積分至澳洲		
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'australia' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'australia' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToAustralia_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'australia' AND s.wCurrCode = 'USD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToAustralia_Point_USD,

				--柬埔寨匯出積分至韓國	
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'HKD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'CNY'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToKorea_Point_CNY,
				SUM((CASE WHEN l.wLocation = 'cambodia' AND l2.wLocation = 'korea' AND s.wCurrCode = 'USD'  THEN s.wInterest + s.wPoint ELSE 0 END))  AS wRpt_CambodiaToKorea_Point_USD
			FROM 
				cteMonthlyIntDtlSum s 
				left join mCompany l on  s.[wCompNo] = l.wCompNo
				left join cteMonthlyIntDtlSum d on s.wRecordToCombine = d.wRecordToCombine 
				left join magent ma on s.wAgentCodeIn = ma.wAgentCodeIn
				left join mCompany l2 on d.[wCompNo] = l2.wCompNo
			where
				--s.wRecordToRemove = 1 and 
				s.SD = 'S' and d.SD = 'D'
			GROUP BY s.wAgentCodeIn, ma.wCName,ma.wAgentCode_Old
		)


		--SELECT * from cteMonthlyIntDtlSum

		INSERT INTO @sResult
		        (wRowNum, 
					wIsTotal, wType, wAgentCodeIn, wAgentCName,wAgentNo,
					 wRpt_ManilaToMacau_Point_HKD, wRpt_ManilaToMacau_Point_PHP, wRpt_ManilaToMacau_Point_TWD, wRpt_ManilaToMacau_Point_CNY, --馬尼拉匯出積分至澳門
					wRpt_ManilaToViet_Point_HKD, wRpt_ManilaToViet_Point_PHP, wRpt_ManilaToViet_Point_TWD, wRpt_ManilaToViet_Point_CNY, --馬尼拉匯出積分至越南
					wRpt_ManilaToAustralia_Point_HKD, wRpt_ManilaToAustralia_Point_PHP,wRpt_ManilaToAustralia_Point_TWD, wRpt_ManilaToAustralia_Point_CNY, --馬尼拉匯出積分至澳洲
					wRpt_ManilaToKorea_Point_HKD, wRpt_ManilaToKorea_Point_PHP, wRpt_ManilaToKorea_Point_TWD, wRpt_ManilaToKorea_Point_CNY, --馬尼拉匯出積分至韓國
					wRpt_ManilaToCambodia_Point_HKD,wRpt_ManilaToCambodia_Point_PHP,wRpt_ManilaToCambodia_Point_TWD,wRpt_ManilaToCambodia_Point_CNY,--馬尼拉匯出積分至柬埔寨
					wRpt_MacauToManila_Point_HKD, wRpt_MacauToManila_Point_CNY, --澳門匯出積分至馬尼拉
					wRpt_MacauToVietnam_Point_HKD, wRpt_MacauToVietnam_Point_CNY, --澳門匯出積分至越南
					wRpt_MacauToAustralia_Point_HKD, wRpt_MacauToAustralia_Point_CNY, --澳門匯出積分至澳洲
					wRpt_MacauToKorea_Point_HKD, wRpt_MacauToKorea_Point_CNY, --澳門匯出積分至韓國
					wRpt_MacauToCambodia_Point_HKD, wRpt_MacauToCambodia_Point_CNY, --澳門匯出積分至柬埔寨
					wRpt_VietnamToMacau_Point_HKD, wRpt_VietnamToMacau_Point_CNY, --越南匯出積分至澳門
					wRpt_VietnamToManila_Point_HKD, wRpt_VietnamToManila_Point_CNY, --越南匯出積分至馬尼拉
					wRpt_VietnamToAustralia_Point_HKD, wRpt_VietnamToAustralia_Point_CNY,--越南匯出積分至澳洲
					wRpt_VietnamToKorea_Point_HKD, wRpt_VietnamToKorea_Point_CNY, --越南匯出積分至韓國
					wRpt_VietnamToCambodia_Point_HKD,wRpt_VietnamToCambodia_Point_CNY,--越南匯出積分至柬埔寨
					wRpt_AustraliaToMacau_Point_HKD, wRpt_AustraliaToMacau_Point_CNY, wRpt_AustraliaToMacau_Point_AUD, --澳洲匯出積分至澳門
					wRpt_AustraliaToManila_Point_HKD, wRpt_AustraliaToManila_Point_CNY, wRpt_AustraliaToManila_Point_AUD, --澳洲匯出積分至馬尼拉
					wRpt_AustraliaToVietnam_Point_HKD, wRpt_AustraliaToVietnam_Point_CNY, wRpt_AustraliaToVietnam_Point_AUD, --澳洲匯出積分至越南
					wRpt_AustraliaToKorea_Point_HKD, wRpt_AustraliaToKorea_Point_CNY, wRpt_AustraliaToKorea_Point_AUD, --澳洲匯出積分至韓國
					wRpt_AustraliaToCambodia_Point_HKD, wRpt_AustraliaToCambodia_Point_CNY, wRpt_AustraliaToCambodia_Point_AUD,  --澳洲匯出積分至柬埔寨		
					wRpt_CambodiaToMacau_Point_HKD, wRpt_CambodiaToMacau_Point_CNY ,wRpt_CambodiaToMacau_Point_USD ,--柬埔寨匯出積分至澳門
					wRpt_CambodiaToManila_Point_HKD, wRpt_CambodiaToManila_Point_CNY ,wRpt_CambodiaToManila_Point_USD ,--柬埔寨匯出積分至馬尼拉
					wRpt_CambodiaToVietnam_Point_HKD, wRpt_CambodiaToVietnam_Point_CNY ,wRpt_CambodiaToVietnam_Point_USD ,--柬埔寨匯出積分至越南
					wRpt_CambodiaToAustralia_Point_HKD, wRpt_CambodiaToAustralia_Point_CNY ,wRpt_CambodiaToAustralia_Point_USD ,--柬埔寨匯出積分至澳洲
					wRpt_CambodiaToKorea_Point_HKD, wRpt_CambodiaToKorea_Point_CNY ,wRpt_CambodiaToKorea_Point_USD --柬埔寨匯出積分至韓國

		)	
		SELECT ROW_NUMBER()OVER(ORDER BY wAgentCodeIn) AS wRowNum,
					wIsTotal, wType, wAgentCodeIn, wAgentCName,wAgentNo,

					wRpt_ManilaToMacau_Point_HKD, wRpt_ManilaToMacau_Point_PHP, wRpt_ManilaToMacau_Point_TWD, wRpt_ManilaToMacau_Point_CNY, --馬尼拉匯出積分至澳門
					wRpt_ManilaToViet_Point_HKD, wRpt_ManilaToViet_Point_PHP, wRpt_ManilaToViet_Point_TWD, wRpt_ManilaToViet_Point_CNY, --馬尼拉匯出積分至越南
					wRpt_ManilaToAustralia_Point_HKD, wRpt_ManilaToAustralia_Point_PHP,wRpt_ManilaToAustralia_Point_TWD, wRpt_ManilaToAustralia_Point_CNY, --馬尼拉匯出積分至澳洲
					wRpt_ManilaToKorea_Point_HKD, wRpt_ManilaToKorea_Point_PHP, wRpt_ManilaToKorea_Point_TWD, wRpt_ManilaToKorea_Point_CNY, --馬尼拉匯出積分至韓國
					wRpt_ManilaToCambodia_Point_HKD,wRpt_ManilaToCambodia_Point_PHP,wRpt_ManilaToCambodia_Point_TWD,wRpt_ManilaToCambodia_Point_CNY,--馬尼拉匯出積分至柬埔寨
					wRpt_MacauToManila_Point_HKD, wRpt_MacauToManila_Point_CNY, --澳門匯出積分至馬尼拉
					wRpt_MacauToVietnam_Point_HKD, wRpt_MacauToVietnam_Point_CNY, --澳門匯出積分至越南
					wRpt_MacauToAustralia_Point_HKD, wRpt_MacauToAustralia_Point_CNY, --澳門匯出積分至澳洲
					wRpt_MacauToKorea_Point_HKD, wRpt_MacauToKorea_Point_CNY, --澳門匯出積分至韓國
					wRpt_MacauToCambodia_Point_HKD, wRpt_MacauToCambodia_Point_CNY, --澳門匯出積分至柬埔寨
					wRpt_VietnamToMacau_Point_HKD, wRpt_VietnamToMacau_Point_CNY, --越南匯出積分至澳門
					wRpt_VietnamToManila_Point_HKD, wRpt_VietnamToManila_Point_CNY, --越南匯出積分至馬尼拉
					wRpt_VietnamToAustralia_Point_HKD, wRpt_VietnamToAustralia_Point_CNY,--越南匯出積分至澳洲
					wRpt_VietnamToKorea_Point_HKD, wRpt_VietnamToKorea_Point_CNY, --越南匯出積分至韓國
					wRpt_VietnamToCambodia_Point_HKD,wRpt_VietnamToCambodia_Point_CNY,--越南匯出積分至柬埔寨
					wRpt_AustraliaToMacau_Point_HKD, wRpt_AustraliaToMacau_Point_CNY, wRpt_AustraliaToMacau_Point_AUD, --澳洲匯出積分至澳門
					wRpt_AustraliaToManila_Point_HKD, wRpt_AustraliaToManila_Point_CNY, wRpt_AustraliaToManila_Point_AUD, --澳洲匯出積分至馬尼拉
					wRpt_AustraliaToVietnam_Point_HKD, wRpt_AustraliaToVietnam_Point_CNY, wRpt_AustraliaToVietnam_Point_AUD, --澳洲匯出積分至越南
					wRpt_AustraliaToKorea_Point_HKD, wRpt_AustraliaToKorea_Point_CNY, wRpt_AustraliaToKorea_Point_AUD, --澳洲匯出積分至韓國
					wRpt_AustraliaToCambodia_Point_HKD, wRpt_AustraliaToCambodia_Point_CNY, wRpt_AustraliaToCambodia_Point_AUD,  --澳洲匯出積分至柬埔寨		
					wRpt_CambodiaToMacau_Point_HKD, wRpt_CambodiaToMacau_Point_CNY ,wRpt_CambodiaToMacau_Point_USD ,--柬埔寨匯出積分至澳門
					wRpt_CambodiaToManila_Point_HKD, wRpt_CambodiaToManila_Point_CNY ,wRpt_CambodiaToManila_Point_USD ,--柬埔寨匯出積分至馬尼拉
					wRpt_CambodiaToVietnam_Point_HKD, wRpt_CambodiaToVietnam_Point_CNY ,wRpt_CambodiaToVietnam_Point_USD ,--柬埔寨匯出積分至越南
					wRpt_CambodiaToAustralia_Point_HKD, wRpt_CambodiaToAustralia_Point_CNY ,wRpt_CambodiaToAustralia_Point_USD ,--柬埔寨匯出積分至澳洲
					wRpt_CambodiaToKorea_Point_HKD, wRpt_CambodiaToKorea_Point_CNY ,wRpt_CambodiaToKorea_Point_USD --柬埔寨匯出積分至韓國

				FROM cteSettleInfo s 
                WHERE 
					(wRpt_ManilaToMacau_Point_HKD + wRpt_ManilaToMacau_Point_PHP + wRpt_ManilaToMacau_Point_TWD + wRpt_ManilaToMacau_Point_CNY + --馬尼拉匯出積分至澳門
					wRpt_ManilaToViet_Point_HKD + wRpt_ManilaToViet_Point_PHP + wRpt_ManilaToViet_Point_TWD + wRpt_ManilaToViet_Point_CNY + --馬尼拉匯出積分至越南
					wRpt_ManilaToAustralia_Point_HKD + wRpt_ManilaToAustralia_Point_PHP +wRpt_ManilaToAustralia_Point_TWD + wRpt_ManilaToAustralia_Point_CNY + --馬尼拉匯出積分至澳洲
					wRpt_ManilaToKorea_Point_HKD + wRpt_ManilaToKorea_Point_PHP + wRpt_ManilaToKorea_Point_TWD + wRpt_ManilaToKorea_Point_CNY + --馬尼拉匯出積分至韓國
					wRpt_ManilaToCambodia_Point_HKD +wRpt_ManilaToCambodia_Point_PHP +wRpt_ManilaToCambodia_Point_TWD +wRpt_ManilaToCambodia_Point_CNY + --馬尼拉匯出積分至柬埔寨
					wRpt_MacauToManila_Point_HKD + wRpt_MacauToManila_Point_CNY + --澳門匯出積分至馬尼拉
					wRpt_MacauToVietnam_Point_HKD + wRpt_MacauToVietnam_Point_CNY + --澳門匯出積分至越南
					wRpt_MacauToAustralia_Point_HKD + wRpt_MacauToAustralia_Point_CNY + --澳門匯出積分至澳洲
					wRpt_MacauToKorea_Point_HKD + wRpt_MacauToKorea_Point_CNY + --澳門匯出積分至韓國
					wRpt_MacauToCambodia_Point_HKD + wRpt_MacauToCambodia_Point_CNY + --澳門匯出積分至柬埔寨
					wRpt_VietnamToMacau_Point_HKD + wRpt_VietnamToMacau_Point_CNY + --越南匯出積分至澳門
					wRpt_VietnamToManila_Point_HKD + wRpt_VietnamToManila_Point_CNY + --越南匯出積分至馬尼拉
					wRpt_VietnamToAustralia_Point_HKD + wRpt_VietnamToAustralia_Point_CNY +--越南匯出積分至澳洲
					wRpt_VietnamToKorea_Point_HKD + wRpt_VietnamToKorea_Point_CNY + --越南匯出積分至韓國
					wRpt_VietnamToCambodia_Point_HKD + wRpt_VietnamToCambodia_Point_CNY + --越南匯出積分至柬埔寨
					wRpt_AustraliaToMacau_Point_HKD + wRpt_AustraliaToMacau_Point_CNY + wRpt_AustraliaToMacau_Point_AUD + --澳洲匯出積分至澳門
					wRpt_AustraliaToManila_Point_HKD + wRpt_AustraliaToManila_Point_CNY + wRpt_AustraliaToManila_Point_AUD + --澳洲匯出積分至馬尼拉
					wRpt_AustraliaToVietnam_Point_HKD + wRpt_AustraliaToVietnam_Point_CNY + wRpt_AustraliaToVietnam_Point_AUD + --澳洲匯出積分至越南
					wRpt_AustraliaToKorea_Point_HKD + wRpt_AustraliaToKorea_Point_CNY + wRpt_AustraliaToKorea_Point_AUD + --澳洲匯出積分至韓國
					wRpt_AustraliaToCambodia_Point_HKD + wRpt_AustraliaToCambodia_Point_CNY + wRpt_AustraliaToCambodia_Point_AUD +  --澳洲匯出積分至柬埔寨		
					wRpt_CambodiaToMacau_Point_HKD + wRpt_CambodiaToMacau_Point_CNY +wRpt_CambodiaToMacau_Point_USD + --柬埔寨匯出積分至澳門
					wRpt_CambodiaToManila_Point_HKD + wRpt_CambodiaToManila_Point_CNY  +wRpt_CambodiaToManila_Point_USD + --柬埔寨匯出積分至馬尼拉
					wRpt_CambodiaToVietnam_Point_HKD + wRpt_CambodiaToVietnam_Point_CNY  +wRpt_CambodiaToVietnam_Point_USD + --柬埔寨匯出積分至越南
					wRpt_CambodiaToAustralia_Point_HKD + wRpt_CambodiaToAustralia_Point_CNY + wRpt_CambodiaToAustralia_Point_USD + --柬埔寨匯出積分至澳洲
					wRpt_CambodiaToKorea_Point_HKD + wRpt_CambodiaToKorea_Point_CNY + wRpt_CambodiaToKorea_Point_USD) > 0
		UNION ALL
		SELECT	NULL AS wRowNum,
					1 AS  wIsTotal,'M' AS wType, NULL AS  wAgentCodeIn,  N'總計' AS  wAgentCName, NULL AS wAgentNo,

					
					SUM(wRpt_ManilaToMacau_Point_HKD) As wRpt_ManilaToMacau_Point_HKD, SUM(wRpt_ManilaToMacau_Point_PHP) As wRpt_ManilaToMacau_Point_PHP, SUM(wRpt_ManilaToMacau_Point_TWD) As wRpt_ManilaToMacau_Point_TWD, SUM(wRpt_ManilaToMacau_Point_CNY) As wRpt_ManilaToMacau_Point_CNY, --馬尼拉匯出積分至澳門
					SUM(wRpt_ManilaToViet_Point_HKD) As wRpt_ManilaToViet_Point_HKD, SUM(wRpt_ManilaToViet_Point_PHP) As wRpt_ManilaToViet_Point_PHP, SUM(wRpt_ManilaToViet_Point_TWD) As wRpt_ManilaToViet_Point_TWD, SUM(wRpt_ManilaToViet_Point_CNY) As wRpt_ManilaToViet_Point_CNY, --馬尼拉匯出積分至越南
					SUM(wRpt_ManilaToAustralia_Point_HKD) As wRpt_ManilaToAustralia_Point_HKD, SUM(wRpt_ManilaToAustralia_Point_PHP) As wRpt_ManilaToAustralia_Point_PHP ,SUM(wRpt_ManilaToAustralia_Point_TWD) As wRpt_ManilaToAustralia_Point_TWD, SUM(wRpt_ManilaToAustralia_Point_CNY) As wRpt_ManilaToAustralia_Point_CNY, --馬尼拉匯出積分至澳洲
					SUM(wRpt_ManilaToKorea_Point_HKD) As wRpt_ManilaToKorea_Point_HKD, SUM(wRpt_ManilaToKorea_Point_PHP) as wRpt_ManilaToKorea_Point_PHP, SUM(wRpt_ManilaToKorea_Point_TWD) As wRpt_ManilaToKorea_Point_TWD, SUM(wRpt_ManilaToKorea_Point_CNY) As wRpt_ManilaToKorea_Point_CNY , --馬尼拉匯出積分至韓國
					SUM(wRpt_ManilaToCambodia_Point_HKD) As  wRpt_ManilaToCambodia_Point_HKD, SUM(wRpt_ManilaToCambodia_Point_PHP) As wRpt_ManilaToCambodia_Point_PHP, SUM(wRpt_ManilaToCambodia_Point_TWD) As wRpt_ManilaToCambodia_Point_TWD, SUM(wRpt_ManilaToCambodia_Point_CNY) As wRpt_ManilaToCambodia_Point_CNY,--馬尼拉匯出積分至柬埔寨
					SUM(wRpt_MacauToManila_Point_HKD) As wRpt_MacauToManila_Point_HKD , SUM(wRpt_MacauToManila_Point_CNY) As wRpt_MacauToManila_Point_HKD, --澳門匯出積分至馬尼拉
					SUM(wRpt_MacauToVietnam_Point_HKD) As wRpt_MacauToVietnam_Point_HKD, SUM(wRpt_MacauToVietnam_Point_CNY) As wRpt_MacauToVietnam_Point_CNY, --澳門匯出積分至越南
					SUM(wRpt_MacauToAustralia_Point_HKD) As wRpt_MacauToAustralia_Point_HKD, SUM(wRpt_MacauToAustralia_Point_CNY) As wRpt_MacauToAustralia_Point_CNY, --澳門匯出積分至澳洲
					SUM(wRpt_MacauToKorea_Point_HKD) As wRpt_MacauToKorea_Point_HKD, SUM(wRpt_MacauToKorea_Point_CNY) As wRpt_MacauToKorea_Point_CNY, --澳門匯出積分至韓國
					SUM(wRpt_MacauToCambodia_Point_HKD) As wRpt_MacauToCambodia_Point_HKD, SUM(wRpt_MacauToCambodia_Point_CNY) As wRpt_MacauToCambodia_Point_CNY, --澳門匯出積分至柬埔寨
					SUM(wRpt_VietnamToMacau_Point_HKD) As wRpt_VietnamToMacau_Point_HKD, SUM(wRpt_VietnamToMacau_Point_CNY) As wRpt_VietnamToMacau_Point_CNY, --越南匯出積分至澳門
					SUM(wRpt_VietnamToManila_Point_HKD) As wRpt_VietnamToManila_Point_HKD, SUM(wRpt_VietnamToManila_Point_CNY) As wRpt_VietnamToManila_Point_CNY, --越南匯出積分至馬尼拉
					SUM(wRpt_VietnamToAustralia_Point_HKD) As wRpt_VietnamToAustralia_Point_HKD, SUM(wRpt_VietnamToAustralia_Point_CNY) As wRpt_VietnamToAustralia_Point_CNY,--越南匯出積分至澳洲
					SUM(wRpt_VietnamToKorea_Point_HKD) As wRpt_VietnamToKorea_Point_HKD, SUM(wRpt_VietnamToKorea_Point_CNY) As wRpt_VietnamToKorea_Point_CNY, --越南匯出積分至韓國
					SUM(wRpt_VietnamToCambodia_Point_HKD) As wRpt_VietnamToCambodia_Point_HKD, SUM(wRpt_VietnamToCambodia_Point_CNY) As wRpt_VietnamToCambodia_Point_CNY,--越南匯出積分至柬埔寨
					SUM(wRpt_AustraliaToMacau_Point_HKD) As wRpt_AustraliaToMacau_Point_HKD, SUM(wRpt_AustraliaToMacau_Point_CNY) As wRpt_AustraliaToMacau_Point_CNY, SUM(wRpt_AustraliaToMacau_Point_AUD) As wRpt_AustraliaToMacau_Point_AUD, --澳洲匯出積分至澳門
					SUM(wRpt_AustraliaToManila_Point_HKD) As wRpt_AustraliaToManila_Point_HKD, SUM(wRpt_AustraliaToManila_Point_CNY) As wRpt_AustraliaToManila_Point_CNY, SUM(wRpt_AustraliaToManila_Point_AUD) As wRpt_AustraliaToManila_Point_AUD, --澳洲匯出積分至馬尼拉
					SUM(wRpt_AustraliaToVietnam_Point_HKD) As wRpt_AustraliaToVietnam_Point_HKD, SUM(wRpt_AustraliaToVietnam_Point_CNY) As wRpt_AustraliaToVietnam_Point_CNY, SUM(wRpt_AustraliaToVietnam_Point_AUD) As wRpt_AustraliaToVietnam_Point_AUD,--澳洲匯出積分至越南
					SUM(wRpt_AustraliaToKorea_Point_HKD) As wRpt_AustraliaToKorea_Point_HKD, SUM(wRpt_AustraliaToKorea_Point_CNY) As wRpt_AustraliaToKorea_Point_CNY, SUM(wRpt_AustraliaToKorea_Point_AUD) As wRpt_AustraliaToKorea_Point_AUD,--澳洲匯出積分至韓國
					SUM(wRpt_AustraliaToCambodia_Point_HKD) As wRpt_AustraliaToCambodia_Point_HKD, SUM(wRpt_AustraliaToCambodia_Point_CNY) As wRpt_AustraliaToCambodia_Point_CNY, SUM(wRpt_AustraliaToCambodia_Point_AUD) As wRpt_AustraliaToCambodia_Point_AUD, --澳洲匯出積分至柬埔寨		
					SUM(wRpt_CambodiaToMacau_Point_HKD) As wRpt_CambodiaToMacau_Point_HKD, SUM(wRpt_CambodiaToMacau_Point_CNY) As  wRpt_CambodiaToMacau_Point_CNY, SUM(wRpt_CambodiaToMacau_Point_USD) As wRpt_CambodiaToMacau_Point_USD ,--柬埔寨匯出積分至澳門
					SUM(wRpt_CambodiaToManila_Point_HKD) As wRpt_CambodiaToManila_Point_HKD, SUM(wRpt_CambodiaToManila_Point_CNY) As wRpt_CambodiaToManila_Point_CNY ,SUM(wRpt_CambodiaToManila_Point_USD) As wRpt_CambodiaToManila_Point_USD ,--柬埔寨匯出積分至馬尼拉
					SUM(wRpt_CambodiaToVietnam_Point_HKD) As wRpt_CambodiaToVietnam_Point_HKD, SUM(wRpt_CambodiaToVietnam_Point_CNY) As wRpt_CambodiaToVietnam_Point_CNY ,SUM(wRpt_CambodiaToVietnam_Point_USD) As wRpt_CambodiaToVietnam_Point_USD ,--柬埔寨匯出積分至越南
					SUM(wRpt_CambodiaToAustralia_Point_HKD) As wRpt_CambodiaToAustralia_Point_HKD, SUM(wRpt_CambodiaToAustralia_Point_CNY) As wRpt_CambodiaToAustralia_Point_CNY ,SUM(wRpt_CambodiaToAustralia_Point_USD) As wRpt_CambodiaToAustralia_Point_USD ,--柬埔寨匯出積分至澳洲
					SUM(wRpt_CambodiaToKorea_Point_HKD) As wRpt_CambodiaToKorea_Point_HKD, SUM(wRpt_CambodiaToKorea_Point_CNY) As wRpt_CambodiaToKorea_Point_CNY ,SUM(wRpt_CambodiaToKorea_Point_USD) As wRpt_CambodiaToKorea_Point_USD --柬埔寨匯出積分至韓國


			    FROM cteSettleInfo s


		SELECT * FROM @sResult;


		IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
			DROP TABLE #sLocGrp;
END
		 


GO
