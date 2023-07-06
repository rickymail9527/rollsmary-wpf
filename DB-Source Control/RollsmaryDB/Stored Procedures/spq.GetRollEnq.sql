SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------------------------------
/* 
	1. 轉碼查詢 -> 列印 (wRecType == "H")
	2.  轉碼查詢 -> 列印轉碼細數表 (wRecType == "D")
*/

CREATE PROCEDURE [spq].[GetRollEnq]
(
	/*轉碼查詢*/
	/*
		exec spqGetRollEnq '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '04/01/2014', '04/30/2014', '', 0, '', '', 'mac01', ''
		exec spqGetRollEnq '', '10,40,50,90,16,19,21,22,60,70,18,15,23,25', '', '', '201404', 0, '', '', 'mac01', ''

		exec [spq].[GetRollEnq] '', '10,10,62,40,50,18,61,70,90,16,86,21,29,23,25,28,80,85,27,35,42,31,51,30,33,34,39,36,37,41,38,95,97,96,60,22,26,24,19,15',
		'1000000001,1000000002,6200000001,4000000001,5000000001,1800000001,6100000001,7000000001,9000000001,1600000001,8600000001,2100000001,2900000001,2300000001,2500000001,2800000001,8000000001,8500000001,2700000001,3500000001,4200000001,3100000001,5100000001,3000000001,3300000001,3400000001,3900000001,3600000001,3700000001,4100000001,3800000001,9500000001,9700000001,9600000001,6000000001,2200000001,2600000001,2400000001,1900000001,1500000001',
		null,null,'201206',0,'','','','','','','','','N'
		exec [spq].[GetRollEnq] '', '10,10,62,40,50,18,61,70,90,16,86,21,29,23,25,28,80,85,27,35,42,31,51,30,33,34,39,36,37,41,38,95,97,96,60,22,26,24,19,15',
		'1000000001,1000000002,6200000001,4000000001,5000000001,1800000001,6100000001,7000000001,9000000001,1600000001,8600000001,2100000001,2900000001,2300000001,2500000001,2800000001,8000000001,8500000001,2700000001,3500000001,4200000001,3100000001,5100000001,3000000001,3300000001,3400000001,3900000001,3600000001,3700000001,4100000001,3800000001,9500000001,9700000001,9600000001,6000000001,2200000001,2600000001,2400000001,1900000001,1500000001',
		null,null,'201206',0,'','','','','','','','','Y'

		EXEC spq.GetRollEnq @pAgentCodeIn = '',                 -- varchar(14)
                    @pCompNo = '10,10,62,40,50,18,61,70,90,16,86,21,29,23,25,28,80,85,27,35,42,31,51,30,33,34,39,36,37,41,38,95,97,96,60,22,26,24,19,15',                      -- varchar(500)
                    @pCageCodeIn = '1000000001,1000000002,6200000001,4000000001,5000000001,1800000001,6100000001,7000000001,9000000001,1600000001,8600000001,2100000001,2900000001,2300000001,2500000001,2800000001,8000000001,8500000001,2700000001,9500000001,6000000001,2200000001,2600000001,2400000001,1900000001,1500000001',                 -- nvarchar(1000)
                    @pFromDate = '', -- datetime
                    @pToDate = '',   -- datetime
                    @pYearMth = '202008',                     -- varchar(6)
                    @pRollingAmt = 0,                -- numeric(22, 4)
                    @pLineGrp = N'',                    -- nvarchar(10)
                    @pRtnCur = '',                      -- varchar(3)
                    @pLocationGrp = '',                 -- varchar(15)
                    @pChipCode = '',                    -- varchar(10)
                    @pCurrCode = 'HKD',                    -- varchar(3)
                    @pPlayType = '',                    -- varchar(10)
                    @pCustType = '',                    -- varchar(1)
                    @pChipType = '',                    -- varchar(1)
                    @pIncludeRollingInstant = 'N',       -- varchar(1)
                    @pIncludeLineGrpType = 'N',          -- varchar(1)
                    @pSettleCurrCode = '',              -- varchar(3)
                    @pExcludePropsChipAcct = 'N',        -- varchar(1)
                    @pIncludeDownAgent = 'N',            -- varchar(1)
                    @pIncludeProgramRolling = 'N' ,       -- varchar(1)
					@pIncludeIsCheckOutSettle = 'Y'        -- varchar(1)
					@pWithHiddenPlay = 'N',
					@pIsNormalEnq = 'Y'

(

    2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食,  
		1.A數 BE 包偷食, 判斷:開數 Agent wRatio =0, 有B數單
		2.B數 BE不包偷食, 判斷: 除了包偷食的
	2019-04-10 @pExcludePropsChipAcct 轉碼查詢 加上一個CHECKBOX 叫 "不包括柴戶口轉碼" Y : 不包括柴戶口,  N:包括柴戶口
	2019-08-22 18:35:22 轉碼Join #sTmpAgentLevel時用wAgentCodeIn Join 有重複, 這個Temp Table加上mal.wLvlAgentCodeIn = mal.wAgentCodeIn去掉重複
	*/
	@pAgentCodeIn AS 	varchar(14) = '',	
    @pCompNo	  AS	VARCHAR(500) = NULL,  
	@pCageCodeIn		AS			NVARCHAR(1000) = NULL,  
    @pFromDate	  AS	DATETIME = NULL,
	@pToDate	  AS	DATETIME = NULL,
	@pYearMth 	  AS 	varchar(6),
	@pRollingAmt  AS	NUMERIC(22,4) = 0,
	@pLineGrp 	  AS 	nvarchar(10) = '',
	@pRtnCur	  AS	VARCHAR(3) = 'HKD',
	@pLocationGrp AS 	varchar(15) = 'mac01',
	@pChipCode 	  AS 	varchar(10) = '',
	@pCurrCode 	  AS 	varchar(3) = '',
	@pPlayType	  AS	VARCHAR(10) = '',
	@pCustType	  AS	VARCHAR(1) = '',
	@pChipType	  AS	VARCHAR(1) = '',
	@pIncludeRollingInstant AS	VARCHAR(1) = 'N',
	@pIncludeLineGrpType AS VARCHAR(1) = 'N',
	@pSettleCurrCode AS VARCHAR(3) = '', --OP#25229，報表加入"結算貨幣"
	@pExcludePropsChipAcct VARCHAR(1) = 'N', -- 2019-04-10 轉碼查詢 加上一個CHECKBOX 叫 "不包括柴戶口轉碼" Y : 不包括柴戶口,  N:包括柴戶口
	@pIncludeDownAgent AS VARCHAR(1) = 'N',
	@pIncludeProgramRolling AS VARCHAR(1)='N' , --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
	@pIncludeIsCheckOutSettle AS VARCHAR(1)='N' , --OP#44579, 轉碼查詢加入現金客即出Filter  Y:包括現金客  N:不包括現金客  O:只顯示現金客
	@pWithHiddenPlay  AS VARCHAR(1)='N' , --OP#44927, [Mary] 系統加入保密玩
	@pIsNormalEnq AS VARCHAR(1)='N'--the name of option handling 保密玩, 現金客即出 and Program數 case
)
WITH RECOMPILE
AS
BEGIN
	SET NOCOUNT ON
	--SET TRANSACTION ISOLATION LEVEL Read uncommitted  	

	DECLARE @sCompList TABLE
	(
		wCompNo Int
	);

	DECLARE @sRollList table
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(50),
		wLineGrp nvarchar(10),
		wYearMth varchar(6),
		wDate datetime,		
		wChipCode varchar(10),
		wCurCode varchar(3),
		wSettleCurrCode VARCHAR(3),
		wPlayType varchar(10),
		wCustType varchar(1),
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wMIOURoll NUMERIC(22,4) DEFAULT 0,
        wRecType varchar(2)
    );
		
	--dbml
	/*
	Select r.wRowID, r.wAgentCodeIn, m.wAgentCode, m.wCName as wAgentCName, m.wLineGrp, r.wYearMth,
	r.wDate, r.wCurCode, r.wSettleCurrCode,r.wTotRollAmt, r.wCashRollS, r.wCashRollC, r.wIOURoll, r.wCIOURoll,r.wMIOURoll, wRecType, m.wAgentCode_Display
	from @sRollList r
	Left Join mAgent m  WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
	Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
	Order by m.wCurAgentCode, Cast(m.wCurAgentCodeIn as int), m.wAgentCode
	RETURN*/
		
    --DECLARE @sRollListTwo TABLE  
	--@sRollList已经存在，所以用@sRollListTwo
	Create table #sRollList
    (
		wRowID int IDENTITY(1,1) NOT NULL,
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(50),
		wLineGrp nvarchar(10),
		wYearMth varchar(6),
		wDate datetime,		
		wChipCode varchar(10),
		wCurCode varchar(3),
		wSettleCurrCode VARCHAR(3),
		wPlayType varchar(10),
		wCustType varchar(1),
        wTotRollAmt NUMERIC(22,4) default 0,
		wCashRollS NUMERIC(22,4) default 0,
		wCashRollC NUMERIC(22,4) default 0,
		wIOURoll NUMERIC(22,4) default 0,
		wCIOURoll NUMERIC(22,4) default 0,
		wMIOURoll NUMERIC(22,4) default 0,
        wRecType varchar(2)
    );

    ---------------------------------------------------------------------
    Declare @sYear varchar(4), @sMonth varchar(2)
    Set @sYear = left(@pYearMth,4);
    Set @sMonth = substring(@pYearMth,5,2);
    ---------------------------------------------------------------------
    Insert into @sCompList Select distinct item from dbo.fnSplit(@pCompNo, ',');
    Delete from @sCompList Where wCompNo is null

	Select distinct CAST(item AS NVARCHAR(20)) as wCageCodeIn
	into #sCageList_RollEnq
	from dbo.fnSplit(@pCageCodeIn, ',');
    Delete from #sCageList_RollEnq Where wCageCodeIn is null

	-- Create Company List	
	Select wCompNo, wLocationGrp 
	INTO #sCompany_RollEnq
	From dbo.mCompany 
	Where wCompNo In (Select wCompNo From @sCompList)

	--------------------------------------------------------------
	--2019-04-10 "不包括柴戶口轉碼"  @pExcludePropsChipAcct Y : 不包括柴戶口,  N:包括柴戶口
	DECLARE @sPropsChipAcct VARCHAR(14), -- 柴戶口 
			@sPropsChipAcctSCMv3  VARCHAR(14);--柴戶口SCMv3 

	SELECT @sPropsChipAcct = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PROPS_CHIP_ACCT'
	SELECT @sPropsChipAcctSCMv3 = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'PROPS_CHIP_ACCT_SCMV3'

	--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
	SELECT tt.AdmissionID
	INTO #TelebetTranAPlayBEX --取得開數 Agent wRatio =0, 有B數單爲偷食
	FROM SUNERP.dbo.TelebetTran tt
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
	GROUP BY tt.AdmissionID;

	CREATE TABLE #sTmpAgentLevel
	(
		wAgentCodeIn varchar(14),
		wAgentLevel int,
		wLvlAgentCodeIn varchar(14),
		wType varchar(10),
		wEffectYearMth varchar(6),
		wExpireYearMth varchar(6)
	)

	IF @pIncludeDownAgent = 'N'
		INSERT INTO #sTmpAgentLevel
		SELECT wAgentCodeIn,wAgentLevel,
			wLvlAgentCodeIn,wType,wEffectYearMth,wExpireYearMth 
		FROM dbo.mAgentLevel AS mal
		WHERE (@pAgentCodeIn = '' or mal.wLvlAgentCodeIn = @pAgentCodeIn) AND (@pAgentCodeIn = '' or mal.wAgentCodeIn = @pAgentCodeIn) AND mal.wExpireYearMth = ''
			 AND mal.wLvlAgentCodeIn = mal.wAgentCodeIn ;--2019-08-22 18:35:22 轉碼Join #sTmpAgentLevel時用wAgentCodeIn Join 有重複, 這個Temp Table加上mal.wLvlAgentCodeIn = mal.wAgentCodeIn去掉重複
	ELSE
		INSERT INTO #sTmpAgentLevel
		SELECT wAgentCodeIn,wAgentLevel,
			wLvlAgentCodeIn,wType,wEffectYearMth,wExpireYearMth 
		FROM dbo.mAgentLevel AS mal
		WHERE(@pAgentCodeIn = '' or mal.wLvlAgentCodeIn = @pAgentCodeIn) AND mal.wExpireYearMth = '';
	
	-- handle for enquiry of 保密玩, 現金客即出 and Program數  (simplify checkbox)
		-- Y = Yes /no
		-- N = only no
		-- O = only yes
	IF @pIsNormalEnq = 'N'  
		BEGIN
			IF @pIncludeProgramRolling ='Y'
			SET @pIncludeProgramRolling ='O' 
		 
			IF @pIncludeIsCheckOutSettle ='Y'
			SET @pIncludeIsCheckOutSettle = 'O' 

			IF @pWithHiddenPlay ='Y'
			SET @pWithHiddenPlay = 'O'
		END

	IF @pIsNormalEnq = 'N' AND @pIncludeProgramRolling ='N' AND @pIncludeIsCheckOutSettle ='N' AND @pIncludeIsCheckOutSettle ='N'
	--to result display
	BEGIN
		GOTO Result
	END

    -- Create Detail Record
	if @pYearMth <> '' begin 
		;With 
		cteAgentInLineGroup AS(
		    SELECT ma2.wAgentCodeIn
			    FROM dbo.mAgent AS ma
                   INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn AND mal.wExpireYearMth = ''
                   INNER JOIN dbo.mAgent AS ma2 ON mal.wAgentCodeIn = ma2.wAgentCodeIn
                WHERE ma.wAgentCode_Old IN (N'ZCD')
		),
		cteAllRoll AS 
		(
			Select rd.wAgentCodeIn, rd.wCompNo, rd.wCageCodeIn, rd.wDate, rd.wYear, rd.wMonth, rd.wFxRate, rd.wFxRateChip, rt.wChipCode, rt.wCurrCode, rt.wPlayType, rt.wCustType, 
					rr.wRollRatio, rr.wRollTypeCode, mc.wLocationGrp, rd.wSettleCurrCode
				From eRollTranDtl rd  WITH (NOLOCK)
					inner Join dbo.eRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
					inner Join dbo.eRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
					inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
					INNER JOIN #sTmpAgentLevel AS stal ON stal.wAgentCodeIn = rd.wAgentCodeIn 
				    left JOIN cteAgentInLineGroup cailg WITH (NOLOCK) ON cailg.wAgentCodeIn = rd.wAgentCodeIn 
					inner Join #sCompany_RollEnq mc on mc.wCompNo = rd.wCompNo
					inner Join #sCageList_RollEnq cg on cg.wCageCodeIn = rd.wCageCodeIn
					Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
					LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				Where
					(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
					AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or a.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
					--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				    AND ( @pChipType = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
					/*AND (@pChipType = '' OR 
								 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
								(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))*/
					AND mc.wCompNo is not null 
					AND rd.wYear = @sYear And rd.wMonth = @sMonth
					AND (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn OR stal.wAgentCodeIn = rd.wAgentCodeIn)
					--2019-04-10 "不包括柴戶口轉碼"  @pNotIncludePropsChipAcct N:包括柴戶口, Y : 不包括柴戶口
					AND (@pAgentCodeIn <> '' OR @pExcludePropsChipAcct = 'N' OR (@pExcludePropsChipAcct = 'Y' AND rt.wAgentCodeIn NOT IN(@sPropsChipAcct,@sPropsChipAcctSCMv3)))
					And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
					And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
					And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
					And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
					And rr.wRollRatio <> 0
					And (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									--And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									And ISNULL(rd.wSettleInstantTranNo, '') = '' -- OP#45459 當唔tick公司相關戶口時, 唔理公司相關戶口
									))
					And (@pSettleCurrCode = '' Or ISNULL(rd.wSettleCurrCode,'') = @pSettleCurrCode) --OP#25229，報表加入"結算貨幣
					AND (
							(@pIncludeProgramRolling='Y') 
							OR (@pIncludeProgramRolling='N' AND ISNULL(rt.wProgramCentreRID,0)=0) 
							OR (@pIncludeProgramRolling='O' AND ISNULL(rt.wProgramCentreRID,0)<>0)
						)  --OP#36774,介面&報表加入Program數Section顯示
					AND (
							(@pIncludeIsCheckOutSettle='Y') 
							OR (@pIncludeIsCheckOutSettle='N' AND (rt.wIsCheckOutSettle = 'N' OR ISNULL(rt.wProgramCentreRID,0)<>0))
							OR (@pIncludeIsCheckOutSettle='O' AND rt.wIsCheckOutSettle = 'Y' AND ISNULL(rt.wProgramCentreRID,0)=0)
						) --OP#44579, 轉碼查詢加入現金客即出Filter
					AND (
							(@pWithHiddenPlay='Y') 
							OR (@pWithHiddenPlay='N' AND (rt.wIsHiddenPlay = 'N'))
							OR (@pWithHiddenPlay='O' AND (rt.wIsHiddenPlay = 'Y'))
						)--OP#44927,  系統加入保密玩
							
			UNION ALL
			Select rd.wAgentCodeIn, rd.wCompNo, rd.wCageCodeIn, rd.wDate, rd.wYear, rd.wMonth, rd.wFxRate, rd.wFxRateChip, rt.wChipCode, rt.wCurrCode, rt.wPlayType, rt.wCustType, 
					rr.wRollRatio, rr.wRollTypeCode, mc.wLocationGrp, rd.wSettleCurrCode
				From arch.vwRollTranDtl rd  WITH (NOLOCK)
					inner Join arch.vwRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
					inner Join arch.vwRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
					inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
					INNER JOIN #sTmpAgentLevel AS stal ON stal.wAgentCodeIn = rd.wAgentCodeIn
					left JOIN cteAgentInLineGroup cailg WITH (NOLOCK) ON cailg.wAgentCodeIn = rd.wAgentCodeIn 
					inner Join #sCompany_RollEnq mc on mc.wCompNo = rd.wCompNo
					inner Join #sCageList_RollEnq cg on cg.wCageCodeIn = rd.wCageCodeIn
					Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
					LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				Where
					(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
					AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or a.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
					--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				    AND ( @pChipType = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
					/*AND (@pChipType = '' OR 
								 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
								(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))*/
					AND mc.wCompNo is not null 
					AND rd.wYear = @sYear And rd.wMonth = @sMonth
					AND (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn OR stal.wAgentCodeIn = rd.wAgentCodeIn)
					--2019-04-10 "不包括柴戶口轉碼"  @pNotIncludePropsChipAcct N:包括柴戶口, Y : 不包括柴戶口
					AND (@pAgentCodeIn <> '' OR @pExcludePropsChipAcct = 'N' OR (@pExcludePropsChipAcct = 'Y' AND rt.wAgentCodeIn NOT IN(@sPropsChipAcct,@sPropsChipAcctSCMv3)))
					And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
					And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
					And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
					And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
					And rr.wRollRatio <> 0
					And (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									--And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									And ISNULL(rd.wSettleInstantTranNo, '') = '' -- OP#45459 當唔tick公司相關戶口時, 唔理公司相關戶口
									))
					And (@pSettleCurrCode = '' Or ISNULL(rd.wSettleCurrCode,'') = @pSettleCurrCode) --OP#25229，報表加入"結算貨幣
					AND (
							(@pIncludeProgramRolling='Y') 
							OR (@pIncludeProgramRolling='N' AND ISNULL(rt.wProgramCentreRID,0)=0) 
							OR (@pIncludeProgramRolling='O' AND ISNULL(rt.wProgramCentreRID,0)<>0)
						)  --OP#36774,介面&報表加入Program數Section顯示
					AND (
							(@pIncludeIsCheckOutSettle='Y') 
							OR (@pIncludeIsCheckOutSettle='N' AND (rt.wIsCheckOutSettle = 'N' OR ISNULL(rt.wProgramCentreRID,0)<>0))
							OR (@pIncludeIsCheckOutSettle='O' AND rt.wIsCheckOutSettle = 'Y' AND ISNULL(rt.wProgramCentreRID,0)=0)
						) --OP#44579, 轉碼查詢加入現金客即出Filter
					AND (
							(@pWithHiddenPlay='Y') 
							OR (@pWithHiddenPlay='N' AND (rt.wIsHiddenPlay = 'N'))
							OR (@pWithHiddenPlay='O' AND (rt.wIsHiddenPlay = 'Y'))
						)--OP#44927,  系統加入保密玩		
		)


		,RollSum as (
			Select r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wDate, r.wYear, r.wMonth, 
				(CASE WHEN @pChipCode='' THEN '' ELSE  r.wChipCode END)  as wChipCode,	
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  r.wCurrCode END)  as wCurrCode,
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  r.wSettleCurrCode END) AS wSettleCurrCode,													
				(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(r.wPlayType,'') END)  as wPlayType,
				(CASE WHEN @pCustType='' THEN '' ELSE  isnull(r.wCustType,'N') END)  as wCustType,
				Sum((CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END) ) as wTotRollAmt,
				Sum((CASE WHEN r.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END) ELSE 0 END)) as wCashRollS,
				Sum((CASE WHEN r.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wCashRollC,
				Sum((CASE WHEN r.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wIOURoll,
				Sum((CASE WHEN r.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wCIOURoll,
				Sum((CASE WHEN r.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wMIOURoll
			From cteAllRoll r
			Group by r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wDate , r.wYear, r.wMonth,r.wCurrCode,r.wLocationGrp
					,r.wChipCode,r.wCurrCode,r.wPlayType,r.wCustType, r.wSettleCurrCode
		 )
		Insert into #sRollList
			Select rs.wAgentCodeIn, '' as wAgentCode, '' as wCName, '' as wLineGrp, @pYearMth, rs.wDate,
				rs.wChipCode,
				rs.wCurrCode,
				rs.wSettleCurrCode,
				rs.wPlayType,
				rs.wCustType,
				Sum(wTotRollAmt),
				Sum(wCashRollS),
				Sum(wCashRollC),
				Sum(wIOURoll),
				Sum(wCIOURoll),
				SUM(wMIOURoll), 'D'	
			From RollSum rs
			--	inner Join @sCompList c on c.wCompNo = rs.wCompNo		
			--Where c.wCompNo is not null and rs.wYear = @sYear And rs.wMonth = @sMonth and
			--  (@pAgentCodeIn = '' or rs.wAgentCodeIn = @pAgentCodeIn)
			Group by rs.wAgentCodeIn, rs.wDate,rs.wCurrCode, rs.wSettleCurrCode,rs.wChipCode,rs.wCurrCode,rs.wPlayType,rs.wCustType
	END
    


	else begin
		;With cteAgentInLineGroup AS(
		    SELECT ma2.wAgentCodeIn
			    FROM dbo.mAgent AS ma
                   INNER JOIN dbo.mAgentLevel AS mal ON ma.wAgentCodeIn = mal.wLvlAgentCodeIn AND mal.wExpireYearMth = ''
                   INNER JOIN dbo.mAgent AS ma2 ON mal.wAgentCodeIn = ma2.wAgentCodeIn
                WHERE ma.wAgentCode_Old IN (N'ZCD')
		),
		 cteAllRoll AS 
		(
			Select rd.wAgentCodeIn, rd.wCompNo, rd.wCageCodeIn, rd.wDate, rd.wFxRate, rd.wFxRateChip, rt.wChipCode, rt.wCurrCode, rt.wPlayType, rt.wCustType, 
					rr.wRollRatio, rr.wRollTypeCode, mc.wLocationGrp, rd.wSettleCurrCode
				From eRollTranDtl rd WITH (NOLOCK)
					inner Join eRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
					inner Join eRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
					inner join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
					INNER JOIN #sTmpAgentLevel AS stal ON stal.wAgentCodeIn = rd.wAgentCodeIn
					left JOIN cteAgentInLineGroup cailg WITH (NOLOCK) ON cailg.wAgentCodeIn = rd.wAgentCodeIn 
					inner Join #sCompany_RollEnq mc on mc.wCompNo = rd.wCompNo
					inner Join #sCageList_RollEnq cg on cg.wCageCodeIn = rd.wCageCodeIn
					Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
					LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				Where
					(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
					AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or a.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
					--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				    AND ( @pChipType = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
					/*AND (@pChipType = '' OR 
								 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
								(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))*/
					AND (@pFromDate is null or rd.wDate >= @pFromDate) 
					And (@pToDate is null or rd.wDate <= @pToDate) 
					And (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn OR stal.wAgentCodeIn = rd.wAgentCodeIn)
					--2019-04-10 "不包括柴戶口轉碼"  @pNotIncludePropsChipAcct N:包括柴戶口, Y : 不包括柴戶口
					AND (@pAgentCodeIn <> '' OR @pExcludePropsChipAcct = 'N' OR (@pExcludePropsChipAcct = 'Y' AND rt.wAgentCodeIn NOT IN(@sPropsChipAcct,@sPropsChipAcctSCMv3)))
					And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
					And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
					And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
					And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
					And rr.wRollRatio <> 0
					And (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									--And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									And ISNULL(rd.wSettleInstantTranNo, '') = '' -- OP#45459 當唔tick公司相關戶口時, 唔理公司相關戶口
									))
					And (@pSettleCurrCode = '' Or ISNULL(rd.wSettleCurrCode,'') = @pSettleCurrCode) --OP#25229，報表加入"結算貨幣
					AND (
							(@pIncludeProgramRolling='Y') 
							OR (@pIncludeProgramRolling='N' AND ISNULL(rt.wProgramCentreRID,0)=0) 
							OR (@pIncludeProgramRolling='O' AND ISNULL(rt.wProgramCentreRID,0)<>0)
						)  --OP#36774,介面&報表加入Program數Section顯示
					AND (
							(@pIncludeIsCheckOutSettle='Y') 
							OR (@pIncludeIsCheckOutSettle='N' AND (rt.wIsCheckOutSettle = 'N' OR ISNULL(rt.wProgramCentreRID,0)<>0))
							OR (@pIncludeIsCheckOutSettle='O' AND rt.wIsCheckOutSettle = 'Y' AND ISNULL(rt.wProgramCentreRID,0)=0)
						) --OP#44579, 轉碼查詢加入現金客即出Filter
					AND (
							(@pWithHiddenPlay='Y') 
							OR (@pWithHiddenPlay='N' AND (rt.wIsHiddenPlay = 'N'))
							OR (@pWithHiddenPlay='O' AND (rt.wIsHiddenPlay = 'Y'))
						)--OP#44927,  系統加入保密玩
			UNION ALL
			Select rd.wAgentCodeIn, rd.wCompNo, rd.wCageCodeIn, rd.wDate, rd.wFxRate, rd.wFxRateChip, rt.wChipCode, rt.wCurrCode, rt.wPlayType, rt.wCustType, 
					rr.wRollRatio, rr.wRollTypeCode, mc.wLocationGrp, rd.wSettleCurrCode
				From arch.vwRollTranDtl rd WITH (NOLOCK)
					inner Join arch.vwRollTranDtlRatio rr  WITH (NOLOCK) on rd.RowID = rr.wReferRid
					inner Join arch.vwRollTran rt  WITH (NOLOCK) on rt.wTranNo = rd.wTranNo
					INNER join dbo.mAgent a WITH (NOLOCK) on a.wAgentCodeIn = rd.wAgentCodeIn
					INNER JOIN #sTmpAgentLevel AS stal ON stal.wAgentCodeIn = rd.wAgentCodeIn
					left JOIN cteAgentInLineGroup cailg WITH (NOLOCK) ON cailg.wAgentCodeIn = rd.wAgentCodeIn					
					inner Join #sCompany_RollEnq mc on mc.wCompNo = rd.wCompNo
					inner Join #sCageList_RollEnq cg on cg.wCageCodeIn = rd.wCageCodeIn
					Left Join dbo.mAgentExt ae WITH (NOLOCK) on ae.wAgentCodeIn = rd.wAgentCodeIn
					LEFT JOIN #TelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID --2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				Where
					(@pLineGrp = '' Or a.wLineGrp = @pLineGrp Or a.wViewGrp = @pLineGrp)
					AND (@pIncludeLineGrpType = 'N' Or (@pIncludeLineGrpType = 'Y' AND (cailg.wAgentCodeIn IS NOT NULL or a.wLineGrp IN (N'F',N'P',N'Q',N'V',N'R',N'外OW'))))
					--2019-04-10 E城碼特別Handle BE A數 B數 包不包偷食
				    AND ( @pChipType = '' OR
						--1.A數 BE 包偷食
						(@pChipType = 'A' AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL) )) OR
						--2.B數 BE不包偷食
						(@pChipType = 'B' AND (ISNULL(rt.wShowType,'') in ('B','BG') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS  NULL) )))
					/*AND (@pChipType = '' OR 
								 (@pChipType = 'A' AND ISNULL(rt.wShowType,'') in ('','BX','E')) OR
								(@pChipType = 'B' AND ISNULL(rt.wShowType,'') in ('B','BG','BE')))*/
					AND (@pFromDate is null or rd.wDate >= @pFromDate) 
					And (@pToDate is null or rd.wDate <= @pToDate) 
					And (@pAgentCodeIn = '' or rt.wAgentCodeIn = @pAgentCodeIn OR stal.wAgentCodeIn = rt.wAgentCodeIn)
					--2019-04-10 "不包括柴戶口轉碼"  @pNotIncludePropsChipAcct N:包括柴戶口, Y : 不包括柴戶口
					AND (@pAgentCodeIn <> '' OR @pExcludePropsChipAcct = 'N' OR (@pExcludePropsChipAcct = 'Y' AND rt.wAgentCodeIn NOT IN(@sPropsChipAcct,@sPropsChipAcctSCMv3)))
					And (@pChipCode = '' Or ISNULL(rt.wChipCode,'') = @pChipCode)
					And (@pCurrCode = '' Or ISNULL(rt.wCurrCode,'') = @pCurrCode)
					And (@pPlayType = '' Or CASE WHEN ISNULL(rt.wPlayType,'') = '' THEN 'LIVE' ELSE ISNULL(rt.wPlayType,'') END = @pPlayType)
					And (@pCustType = '' Or ISNULL(rt.wCustType,'N') = @pCustType)
					And rr.wRollRatio <> 0
					And (@pIncludeRollingInstant = 'N' 
								Or (@pIncludeRollingInstant = 'Y' 
									--And ((ISNULL(rd.wSettleInstantTranNo, '') = '' And ISNULL(ae.wAgentCodeIn_CompRelate, '') <> '') OR ISNULL(ae.wAgentCodeIn_CompRelate, '') = '')
									And ISNULL(rd.wSettleInstantTranNo, '') = '' -- OP#45459 當唔tick公司相關戶口時, 唔理公司相關戶口
									))
					And (@pSettleCurrCode = '' Or ISNULL(rd.wSettleCurrCode,'') = @pSettleCurrCode) --OP#25229，報表加入"結算貨幣
					AND (
							(@pIncludeProgramRolling='Y') 
							OR (@pIncludeProgramRolling='N' AND ISNULL(rt.wProgramCentreRID,0)=0) 
							OR (@pIncludeProgramRolling='O' AND ISNULL(rt.wProgramCentreRID,0)<>0)
						)  --OP#36774,介面&報表加入Program數Section顯示
					AND (
							(@pIncludeIsCheckOutSettle='Y') 
							OR (@pIncludeIsCheckOutSettle='N' AND (rt.wIsCheckOutSettle = 'N' OR ISNULL(rt.wProgramCentreRID,0)<>0))
							OR (@pIncludeIsCheckOutSettle='O' AND rt.wIsCheckOutSettle = 'Y' AND ISNULL(rt.wProgramCentreRID,0)=0)
						) --OP#44579, 轉碼查詢加入現金客即出Filter
					AND (
							(@pWithHiddenPlay='Y') 
							OR (@pWithHiddenPlay='N' AND (rt.wIsHiddenPlay = 'N'))
							OR (@pWithHiddenPlay='O' AND (rt.wIsHiddenPlay = 'Y'))
						)--OP#44927,  系統加入保密玩
		)
		,RollSum as (
			Select r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wDate,
				(CASE WHEN @pChipCode='' THEN '' ELSE  r.wChipCode END)  as wChipCode,
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  r.wCurrCode END)  as wCurrCode,
				(CASE WHEN @pRtnCur = 'HKD' THEN 'HKD' ELSE  r.wSettleCurrCode END) AS wSettleCurrCode,
				(CASE WHEN @pPlayType='' THEN '' ELSE  isnull(r.wPlayType,'') END)  as wPlayType,
				(CASE WHEN @pCustType='' THEN '' ELSE  isnull(r.wCustType,'N') END)  as wCustType,	
				Sum((CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END) ) as wTotRollAmt,
				Sum((CASE WHEN r.wRollTypeCode In ('S') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END) ELSE 0 END)) as wCashRollS,
				Sum((CASE WHEN r.wRollTypeCode In ('C') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wCashRollC,
				Sum((CASE WHEN r.wRollTypeCode In ('I') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wIOURoll,
				Sum((CASE WHEN r.wRollTypeCode In ('CI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wCIOURoll,
				Sum((CASE WHEN r.wRollTypeCode In ('MI') THEN (CASE WHEN @pRtnCur = 'HKD' THEN r.wRollRatio * r.wFxRate * r.wFxRateChip ELSE r.wRollRatio END)  ELSE 0 END)) as wMIOURoll
			From cteAllRoll r
			Group by r.wAgentCodeIn, r.wCompNo, r.wCageCodeIn, r.wDate,r.wCurrCode, r.wLocationGrp
					,r.wChipCode,r.wCurrCode,r.wPlayType,r.wCustType,r.wSettleCurrCode
		 )
		Insert into #sRollList
			Select rs.wAgentCodeIn, '' as wAgentCode, '' as wCName, '' as wLineGrp, @pYearMth, rs.wDate,
				rs.wChipCode,
				rs.wCurrCode,
				rs.wSettleCurrCode,
				rs.wPlayType,
				rs.wCustType,
				Sum(wTotRollAmt),
				Sum(wCashRollS),
				Sum(wCashRollC),
				Sum(wIOURoll),
				Sum(wCIOURoll),
				SUM(wMIOURoll), 'D'	
			From RollSum rs 
			--	inner Join @sCompList c on c.wCompNo = rs.wCompNo		
			--Where (@pFromDate is null or rs.wDate >= @pFromDate) And
			--	(@pToDate is null or rs.wDate <= @pToDate) And
			--	(@pAgentCodeIn = '' or rs.wAgentCodeIn = @pAgentCodeIn)
			Group by rs.wAgentCodeIn, rs.wDate,rs.wCurrCode,rs.wChipCode,rs.wCurrCode,rs.wSettleCurrCode,rs.wPlayType,rs.wCustType
	end
	-- Create Header Record
Result:
	Insert into #sRollList
		Select wAgentCodeIn, '' as wAgentCode, '' as wAgentCName,  '' as wLineGrp, '', null, 
			   wChipCode, wCurCode, wSettleCurrCode, wPlayType, wCustType, 
			   sum(wTotRollAmt), sum(wCashRollS), sum(wCashRollC),
			   sum(wIOURoll), sum(wCIOURoll),SUM(wMIOURoll), 'H'
		From #sRollList 
		Group by wAgentCodeIn,wCurCode, wSettleCurrCode,wChipCode,wCurCode,wPlayType,wCustType


	---------------------------------------------------------------------
	Select r.wRowID, r.wAgentCodeIn, m.wAgentCode, m.wCName as wAgentCName, m.wLineGrp, r.wYearMth,
			r.wDate, r.wCurCode, r.wSettleCurrCode,r.wTotRollAmt, r.wCashRollS, r.wCashRollC, r.wIOURoll, r.wCIOURoll,r.wMIOURoll, wRecType ,wAgentCode_Display
		from #sRollList r
		Left Join mAgent m  WITH (NOLOCK) on m.wAgentCodeIn = r.wAgentCodeIn
		Where wRecType = 'D' Or (wRecType = 'H' And (@pRollingAmt = 0 or wTotRollAmt >= @pRollingAmt))
		Order by m.wCurAgentCode, Cast(m.wCurAgentCodeIn as int), m.wAgentCode
	


	--drop table #sRollList 

	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL
		DROP TABLE #sCompList
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#tmpLocation') IS NOT NULL
		DROP TABLE #tmpLocation
	IF OBJECT_ID('tempdb..#TelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #TelebetTranAPlayBEX;
	IF OBJECT_ID('tempdb..#sCageList_RollEnq') IS NOT NULL
		DROP TABLE #sCageList_RollEnq
	IF OBJECT_ID('tempdb..#sCompany_RollEnq') IS NOT NULL
		DROP TABLE #sCompany_RollEnq;
	IF OBJECT_ID('tempdb..#sTmpAgentLevel') IS NOT NULL
		DROP TABLE #sTmpAgentLevel;
END

GO
