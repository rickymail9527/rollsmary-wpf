SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSettleTranInstant]
	/*
		EXEC [test].[GetSettleTranInstant] @pYearMth = '201506', -- varchar(6)
		@pUserLineGrp = N'', -- nvarchar(10)
		@pAgentCodeIn = '', -- varchar(14)
		@pPaidCompNo = 43, -- int
		@pPaidCageCodeIn = '4300000001', -- varchar(14)
		@pAgentCName = N'', -- nvarchar(30)
		@pFromDt = NULL, -- datetime
		@pToDt = NULL, -- datetime
		@pType = '', -- varchar(50)
		@pSettleType = '', -- varchar(50)
		@pEliteMember = '' -- varchar(15)
	*/
	@pYearMth varchar(6),
	@pUserLineGrp nvarchar(10),
	@pAgentCodeIn varchar(14),
	@pPaidCompNo		INT,
	@pPaidCageCodeIn	VARCHAR(14),
	@pAgentCName		NVARCHAR(30),		
	@pFromDt			DATETIME,
	@pToDt				DATETIME,
	@pType				VARCHAR(50),			
	@pSettleType		VARCHAR(50),
	@pEliteMember		VARCHAR(15)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran VARCHAR(1),
				@sUseArchSettleTranInstant VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTranInstant';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTranInstant OUTPUT;	--varchar(1)

	SET @pUserLineGrp = ISNULL(@pUserLineGrp,'');
	DECLARE @tempLineGrp TABLE(
		wLineGrp nvarchar(10)
	)
	IF	@pUserLineGrp = ''
	BEGIN
		INSERT INTO @tempLineGrp
		Select * from dbo.fnSettleExcludeLineGrp('', @pYearMth,'')
	END;

	--Create table for remain same result set
	CREATE TABLE #Result (
		RowID	bigint,
		wCompNo	int,
		wCageCodeIn	varchar(14),
		wSettleTranNo	varchar(20),
		wYearMth	varchar(6),
		wDate	date,
		wCurDateTime	datetime2,
		wShift	char(1),
		wSettleType	varchar(2),
		wAgentCodeIn	varchar(14),
		wCurrCode	varchar(3),
		wFxRate	numeric,
		wC_Roll	numeric,
		wC_Comm	numeric,
		wC_Drink	numeric,
		wS_Roll	numeric,
		wS_Comm	numeric,
		wS_Drink	numeric,
		wI_Roll	numeric,
		wI_Comm	numeric,
		wI_Drink	numeric,
		wCI_Roll	numeric,
		wCI_Comm	numeric,
		wCI_Drink	numeric,
		wBFDrink	numeric,
		wBFDrinkDeduct	numeric,
		wBFExp	numeric,
		wBFExpDeduct	numeric,
		wPenalty	numeric,
		wPenaltyDeduct	numeric,
		wCurTotComm	numeric,
		wCurTotDrink	numeric,
		wCurTotExp	numeric,
		wCurTotExp_Card	numeric,
		wDrinkToNextMonth	numeric,
		wDrinkToCash	numeric,
		wDrinkRemain	numeric,
		wExpRemain	numeric,
		wCommission	numeric,
		wCommissionCutoff	numeric,
		wSettleCurrCode	varchar(3),
		wSettleFxRate	numeric,
		wSettleCommissionCutoff	numeric,
		wPaidAtMacau	char(1),
		wStatus	CHAR(1),
		wPaidCompNo	int,
		wPaidDate	DATE,
		wPaidShift	VARCHAR(50),
		wPaidBy	BIGINT,
		wPaidDt	datetime2,
		wUpdBy	bigint,
		wUpdDt	datetime2,
		wSettleLineGrp	nvarchar(10),
		wPaidByCName	NVARCHAR(30),
		wPaidCompCName	NVARCHAR(30),
		wAgentCode	nvarchar(20),
		wAgentCName	nvarchar(30),
		wLineGrp	nvarchar(10),
		wViewGrp	nvarchar(10),
		wIOUAmt	int,
		wAgentCode_Display	nvarchar(30),
		wVoidCompNo	int,
		wVoidCompCName	nvarchar(30),
		wVoidDate	date,
		wVoidDateTime	datetime2,
		wVoidShift	char(10),
		wVoidUpdBy	bigint,
		wVoidByCName	nvarchar(30),
		wVoidUpdDt	datetime2,
		wType	varchar(50),
		wRefSettleTranNo	varchar(50),
		wToAgentCodeIn	varchar(14),
		wToAgentCode	nvarchar(20),
		wToAgentCName	nvarchar(30),
		wIsRunMonthEnd	INT,
		wLastCompShiftYearMth	varchar(6),
		wCompLocationGrp	varchar(15),
		wCustomerRid	bigint,
		wRecByCName	nvarchar(30),
		wRemark	nvarchar(100),
		wAgentEName	nvarchar(40),
		wLocationName	nvarchar(50),
		wLocationEName	varchar(30),
		wPaidByEName	nvarchar(40),
		wPaidCompEName	nvarchar(40),
		wRemarkCancel	nvarchar(100),
		wCommissionCutoffHKD	numeric,
		wEliteMember VARCHAR(15),
		wEliteMemberName	NVARCHAR(15),
		wInstantVersion	varchar(5),
		wCommDtlSum_Display	nvarchar(200)
	)

	;WITH cteAllSettleTranInstantDtlSum AS (
		SELECT RowID, wSettleTranNo, wTranType, wComm, wPt_SettleCurrCode, wPt_FxRateDaily FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (nolock)
		UNION ALL
		SELECT RowID, wSettleTranNo, wTranType, wComm, wPt_SettleCurrCode, wPt_FxRateDaily FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (nolock)
	), cteAllSettleTranInstant AS (
		SELECT esti.RowID, esti.wSettleTranNo, esti.wCompNo, esti.wCageCodeIn, esti.wYearMth, esti.wDate, esti.wCurDateTime, esti.wShift,
		esti.wSettleType, esti.wAgentCodeIn, esti.wType, esti.wPaidCompNo, esti.wVoidDate, esti.wStatus, esti.wPaidDate, esti.wVoidShift,
		esti.wPaidShift, esti.wVoidUpdBy, esti.wPaidBy, esti.wVoidUpdDt, esti.wPaidDt, esti.wSettleLineGrp, esti.wRemark, esti.wRemarkCancel,
		esti.wSettleCurrCode, esti.wCommissionCutoff, esti.wEliteMember, esti.wToAgentCodeIn, esti.wVoidCompNo, esti.wCustomerRid
		FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT vsti.RowID, vsti.wSettleTranNo, vsti.wCompNo, vsti.wCageCodeIn, vsti.wYearMth, vsti.wDate, vsti.wCurDateTime, vsti.wShift,
		vsti.wSettleType, vsti.wAgentCodeIn, vsti.wType, vsti.wPaidCompNo, vsti.wVoidDate, vsti.wStatus, vsti.wPaidDate, vsti.wVoidShift,
		vsti.wPaidShift, vsti.wVoidUpdBy, vsti.wPaidBy, vsti.wVoidUpdDt, vsti.wPaidDt, vsti.wSettleLineGrp, vsti.wRemark, vsti.wRemarkCancel,
		vsti.wSettleCurrCode, vsti.wCommissionCutoff, vsti.wEliteMember, vsti.wToAgentCodeIn, vsti.wVoidCompNo, vsti.wCustomerRid
		FROM arch.vwSettleTranInstant AS vsti WITH (nolock) WHERE @sUseArchSettleTranInstant = 'Y'
	), cteAllSettleTran AS (
		 SELECT wYearMth, wAgentCodeIn FROM dbo.eSettleTran AS est with (nolock)
		 UNION ALL
		 SELECT wYearMth, wAgentCodeIn FROM arch.vwSettleTran AS vst with (nolock) WHERE @sUseArchSettleTran = 'Y'
	),
	cteView
		AS
		(
		SELECT
			st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, 
			(case when st.wType='VOID' then 'X' else st.wStatus end) as wStatus, 
			st.wPaidCompNo, 
			(case when st.wType='VOID' then st.wVoidDate  else st.wPaidDate end) as wPaidDate, 
			(case when st.wType='VOID' then st.wVoidShift else st.wPaidShift end) as wPaidShift, 
			(case when st.wType='VOID' then st.wVoidUpdBy else st.wPaidBy end) as wPaidBy, 
			(case when st.wType='VOID' then st.wVoidUpdDt else st.wPaidDt end) as wPaidDt, 
			(case when st.wType='VOID' then vu.wCName else u.wCName end) AS wPaidByCName,
			(case when st.wType='VOID' then v.wCName else c.wCName end)  AS wPaidCompCName,
			a.wAgentCode, 
			a.wCName AS wAgentCName,
			st.wSettleLineGrp AS wLineGrp,
			a.wAgentCode_Display,
			st.wType,
			b.wAgentCode as wToAgentCode, 
			(case when isnull(mthend.wCount,0)>=1 then 1 else 0 end) as wIsRunMonthEnd,
			c1.wLocationGrp AS wCompLocationGrp,
			cust.wCustCName AS wRecByCName,
			st.wRemark AS wRemark,
			st.wRemarkCancel
			,cast((case when SILog.wSettleTranNo is not null then 'V3' ELSE case when DtlSum.wSettleTranNo is not null then 'V2' else 'V1' end END) as varchar(5) ) as wInstantVersion
			,cast(isnull(DtlSum_HD.wCommDtlSum_Display, st.wSettleCurrCode +':'+ dbo.FormatNumber(st.wCommissionCutoff/10000, 4, 0))   as nvarchar(200)) as wCommDtlSum_Display,
			ISNULL(st.wEliteMember,'') as wEliteMember,
			a.wViewGrp
		FROM
			cteAllSettleTranInstant st with (nolock)
		LEFT JOIN
			dbo.mAgent a with (nolock) ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mAgent b with (nolock) ON st.wToAgentCodeIn = b.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u with (nolock) ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mUsr vu with (nolock) ON st.wVoidUpdBy = vu.RowID
		LEFT JOIN
			dbo.mCompany c with (nolock) ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN
			dbo.mCompany v with (nolock) ON st.wVoidCompNo = v.wCompNo
		LEFT JOIN
			dbo.mCompany c1 with (nolock) ON st.wCompNo = c1.wCompNo
		LEFT JOIN
			dbo.mCustomer cust with (nolock) ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(
			SELECT wYearMth,
				wAgentCodeIn, 
				count(*) as wCount 
			FROM cteAllSettleTran
			GROUP BY 
			wYearMth, wAgentCodeIn 
			) AS mthend on mthend.wAgentCodeIn =st.wAgentCodeIn and mthend.wYearMth=st.wYearMth 
		Left Join
			(SELECT 
				wSettleTranNo
			 FROM
    			cteAllSettleTranInstantDtlSum with (nolock)
			 WHERE
				wTranType='RPT'
			 GROUP BY
    			wSettleTranNo			 
			) AS DtlSum ON DtlSum.wSettleTranNo = st.wSettleTranNo
		LEFT JOIN
			(SELECT
				wSettleTranNo
			 FROM
				eSettleInstantLog with (nolock)
			 GROUP BY
				wSettleTranNo
			) AS SILog ON SILog.wSettleTranNo = st.wSettleTranNo
		LEFT JOIN 
			( 
				SELECT h.wSettleTranNo,
					STUFF((SELECT ', ' + ds.wPt_SettleCurrCode +': '+  dbo.FormatNumber(ds.wComm/10000,  4, 0) 
					FROM (
							Select
								wSettleTranNo, wPt_SettleCurrCode, wCurrCode, sum(wComm / wPt_FxRateDaily) as wComm
							FROM 
								eSettleTranInstantDtlSum with (nolock)
							where							
								wTranType='HD' AND wSettleTranNo = '43_20170306_000011'
							group by 
								wSettleTranNo, wPt_SettleCurrCode, wCurrCode
						  ) as ds			
					WHERE 
						ds.wSettleTranNo = h.wSettleTranNo	
					FOR XML PATH('')), 1, 1, '') as wCommDtlSum_Display
				FROM
					dbo.eSettleTranInstant h with (nolock)
				WHERE H.wSettleTranNo = '43_20170306_000011'
					GROUP BY h.wSettleTranNo
			) AS DtlSum_HD ON DtlSum_HD.wSettleTranNo = st.wSettleTranNo
		)		
		INSERT INTO #Result
		        ( RowID ,
		          wCompNo ,
		          wCageCodeIn ,
		          wSettleTranNo ,
		          wYearMth ,
		          wDate ,
		          wCurDateTime ,
		          wShift ,
		          wSettleType ,
		          wAgentCodeIn ,
		          wCurrCode ,
		          wFxRate ,
		          wC_Roll ,
		          wC_Comm ,
		          wC_Drink ,
		          wS_Roll ,
		          wS_Comm ,
		          wS_Drink ,
		          wI_Roll ,
		          wI_Comm ,
		          wI_Drink ,
		          wCI_Roll ,
		          wCI_Comm ,
		          wCI_Drink ,
		          wBFDrink ,
		          wBFDrinkDeduct ,
		          wBFExp ,
		          wBFExpDeduct ,
		          wPenalty ,
		          wPenaltyDeduct ,
		          wCurTotComm ,
		          wCurTotDrink ,
		          wCurTotExp ,
		          wCurTotExp_Card ,
		          wDrinkToNextMonth ,
		          wDrinkToCash ,
		          wDrinkRemain ,
		          wExpRemain ,
		          wCommission ,
		          wCommissionCutoff ,
		          wSettleCurrCode ,
		          wSettleFxRate ,
		          wSettleCommissionCutoff ,
		          wPaidAtMacau ,
		          wStatus ,
		          wPaidCompNo ,
		          wPaidDate ,
		          wPaidShift ,
		          wPaidBy ,
		          wPaidDt ,
		          wUpdBy ,
		          wUpdDt ,
		          wSettleLineGrp ,
		          wPaidByCName ,
		          wPaidCompCName ,
		          wAgentCode ,
		          wAgentCName ,
		          wLineGrp ,
		          wViewGrp ,
		          wIOUAmt ,
		          wAgentCode_Display ,
		          wVoidCompNo ,
		          wVoidCompCName ,
		          wVoidDate ,
		          wVoidDateTime ,
		          wVoidShift ,
		          wVoidUpdBy ,
		          wVoidByCName ,
		          wVoidUpdDt ,
		          wType ,
		          wRefSettleTranNo ,
		          wToAgentCodeIn ,
		          wToAgentCode ,
		          wToAgentCName ,
		          wIsRunMonthEnd ,
		          wLastCompShiftYearMth ,
		          wCompLocationGrp ,
		          wCustomerRid ,
		          wRecByCName ,
		          wRemark ,
		          wAgentEName ,
		          wLocationName ,
		          wLocationEName ,
		          wPaidByEName ,
		          wPaidCompEName ,
		          wRemarkCancel ,
		          wCommissionCutoffHKD ,
		          wEliteMember ,
		          wEliteMemberName ,
		          wInstantVersion ,
		          wCommDtlSum_Display
		        )
		SELECT DISTINCT 
			0 , -- RowID - bigint
		    v.wCompNo , -- wCompNo - int
		    v.wCageCodeIn , -- wCageCodeIn - varchar(14)
		    v.wSettleTranNo , -- wSettleTranNo - varchar(20)
		    v.wYearMth , -- wYearMth - varchar(6)
		    v.wDate , -- wDate - date
		    v.wCurDateTime , -- wCurDateTime - datetime2
		    v.wShift , -- wShift - char(1)
		    v.wSettleType , -- wSettleType - varchar(2)
		    v.wAgentCodeIn , -- wAgentCodeIn - varchar(14)
		    '' , -- wCurrCode - varchar(3)
		    NULL , -- wFxRate - numeric
		    NULL , -- wC_Roll - numeric
		    NULL , -- wC_Comm - numeric
		    NULL , -- wC_Drink - numeric
		    NULL , -- wS_Roll - numeric
		    NULL , -- wS_Comm - numeric
		    NULL , -- wS_Drink - numeric
		    NULL , -- wI_Roll - numeric
		    NULL , -- wI_Comm - numeric
		    NULL , -- wI_Drink - numeric
		    NULL , -- wCI_Roll - numeric
		    NULL , -- wCI_Comm - numeric
		    NULL , -- wCI_Drink - numeric
		    NULL , -- wBFDrink - numeric
		    NULL , -- wBFDrinkDeduct - numeric
		    NULL , -- wBFExp - numeric
		    NULL , -- wBFExpDeduct - numeric
		    NULL , -- wPenalty - numeric
		    NULL , -- wPenaltyDeduct - numeric
		    NULL , -- wCurTotComm - numeric
		    NULL , -- wCurTotDrink - numeric
		    NULL , -- wCurTotExp - numeric
		    NULL , -- wCurTotExp_Card - numeric
		    NULL , -- wDrinkToNextMonth - numeric
		    NULL , -- wDrinkToCash - numeric
		    NULL , -- wDrinkRemain - numeric
		    NULL , -- wExpRemain - numeric
		    NULL , -- wCommission - numeric
		    NULL , -- wCommissionCutoff - numeric
		    '' , -- wSettleCurrCode - varchar(3)
		    NULL , -- wSettleFxRate - numeric
		    NULL , -- wSettleCommissionCutoff - numeric
		    '' , -- wPaidAtMacau - char(1)
		    v.wStatus , -- wStatus - char(1)
		    v.wPaidCompNo , -- wPaidCompNo - int
		    v.wPaidDate , -- wPaidDate - date
		    v.wPaidShift , -- wPaidShift - varchar(50)
		    v.wPaidBy , -- wPaidBy - bigint
		    v.wPaidDt , -- wPaidDt - datetime2
		    0 , -- wUpdBy - bigint
		    SYSDATETIME() , -- wUpdDt - datetime2
		    N'' , -- wSettleLineGrp - nvarchar(10)
		    v.wPaidByCName , -- wPaidByCName - nvarchar(30)
		    v.wPaidCompCName , -- wPaidCompCName - nvarchar(30)
		    v.wAgentCode , -- wAgentCode - nvarchar(20)
		    v.wAgentCName , -- wAgentCName - nvarchar(30)
		    v.wLineGrp , -- wLineGrp - nvarchar(10)
		    v.wViewGrp , -- wViewGrp - nvarchar(10)
		    0 , -- wIOUAmt - int
		    v.wAgentCode_Display , -- wAgentCode_Display - nvarchar(30)
		    0 , -- wVoidCompNo - int
		    N'' , -- wVoidCompCName - nvarchar(30)
		    GETDATE() , -- wVoidDate - date
		    SYSDATETIME() , -- wVoidDateTime - datetime2
		    '' , -- wVoidShift - char(10)
		    0 , -- wVoidUpdBy - bigint
		    N'' , -- wVoidByCName - nvarchar(30)
		    SYSDATETIME() , -- wVoidUpdDt - datetime2
		    v.wType , -- wType - varchar(50)
		    '' , -- wRefSettleTranNo - varchar(50)
		    '' , -- wToAgentCodeIn - varchar(14)
		    v.wToAgentCode , -- wToAgentCode - nvarchar(20)
		    N'' , -- wToAgentCName - nvarchar(30)
		    v.wIsRunMonthEnd, -- wIsRunMonthEnd - int
		    '' , -- wLastCompShiftYearMth - varchar(6)
		    v.wCompLocationGrp , -- wCompLocationGrp - varchar(15)
		    0 , -- wCustomerRid - bigint
		    v.wRecByCName , -- wRecByCName - nvarchar(30)
		    v.wRemark , -- wRemark - nvarchar(100)
		    N'' , -- wAgentEName - nvarchar(40)
		    N'' , -- wLocationName - nvarchar(50)
		    '' , -- wLocationEName - varchar(30)
		    N'' , -- wPaidByEName - nvarchar(40)
		    N'' , -- wPaidCompEName - nvarchar(40)
		    v.wRemarkCancel , -- wRemarkCancel - nvarchar(100)
		    NULL , -- wCommissionCutoffHKD - numeric
		    v.wEliteMember , -- wEliteMember - varchar(15)
		    N'' , -- wEliteMemberName - nvarchar(15)
		    v.wInstantVersion , -- wInstantVersion - varchar(5)
		    v.wCommDtlSum_Display -- wCommDtlSum_Display - nvarchar(200) 
		FROM cteView v
		WHERE ((@pUserLineGrp = '' AND  v.wLineGrp NOT IN(SELECT wLineGrp FROM @tempLineGrp))OR 
				@pUserLineGrp <>'' AND ( v.wLineGrp = @pUserLineGrp OR v.wViewGrp = @pUserLineGrp)) AND
				(v.wYearMth = @pYearMth) AND
				(ISNULL(@pAgentCodeIn,'') = '' OR v.wAgentCodeIn = @pAgentCodeIn) AND
				(ISNULL(@pPaidCompNo,0)=0 OR v.wPaidCompNo = @pPaidCompNo) AND
				(ISNULL(@pPaidCageCodeIn,'')='' OR v.wCageCodeIn = @pPaidCageCodeIn) AND
				(ISNULL(@pAgentCName,'')='' OR v.wAgentCName = @pAgentCName) AND
				(@pFromDt IS NULL OR v.wPaidDt >= @pFromDt) AND
				(@pToDt IS NULL OR v.wPaidDt <= @pToDt) AND
				(ISNULL(@pType,'') = '' OR v.wType = @pType) AND
				(ISNULL(@pSettleType,'') ='' OR v.wSettleType = @pSettleType) AND
				(ISNULL(@pEliteMember,'') = '' OR v.wEliteMember = @pEliteMember)

		SELECT
			RowID ,
		    wCompNo ,
		    wCageCodeIn ,
		    wSettleTranNo ,
		    wYearMth ,
		    wDate ,
		    wCurDateTime ,
		    wShift ,
		    wSettleType ,
		    wAgentCodeIn ,
		    wCurrCode ,
		    wFxRate ,
		    wC_Roll ,
		    wC_Comm ,
		    wC_Drink ,
		    wS_Roll ,
		    wS_Comm ,
		    wS_Drink ,
		    wI_Roll ,
		    wI_Comm ,
		    wI_Drink ,
		    wCI_Roll ,
		    wCI_Comm ,
		    wCI_Drink ,
		    wBFDrink ,
		    wBFDrinkDeduct ,
		    wBFExp ,
		    wBFExpDeduct ,
		    wPenalty ,
		    wPenaltyDeduct ,
		    wCurTotComm ,
		    wCurTotDrink ,
		    wCurTotExp ,
		    wCurTotExp_Card ,
		    wDrinkToNextMonth ,
		    wDrinkToCash ,
		    wDrinkRemain ,
		    wExpRemain ,
		    wCommission ,
		    wCommissionCutoff ,
		    wSettleCurrCode ,
		    wSettleFxRate ,
		    wSettleCommissionCutoff ,
		    wPaidAtMacau ,
		    wStatus ,
		    wPaidCompNo ,
		    wPaidDate ,
		    wPaidShift ,
		    wPaidBy ,
		    wPaidDt ,
		    wUpdBy ,
		    wUpdDt ,
		    wSettleLineGrp ,
		    wPaidByCName ,
		    wPaidCompCName ,
		    wAgentCode ,
		    wAgentCName ,
		    wLineGrp ,
		    wViewGrp ,
		    wIOUAmt ,
		    wAgentCode_Display ,
		    wVoidCompNo ,
		    wVoidCompCName ,
		    wVoidDate ,
		    wVoidDateTime ,
		    wVoidShift ,
		    wVoidUpdBy ,
		    wVoidByCName ,
		    wVoidUpdDt ,
		    wType ,
		    wRefSettleTranNo ,
		    wToAgentCodeIn ,
		    wToAgentCode ,
		    wToAgentCName ,
		    wIsRunMonthEnd ,
		    wLastCompShiftYearMth ,
		    wCompLocationGrp ,
		    wCustomerRid ,
		    wRecByCName ,
		    wRemark ,
		    wAgentEName ,
		    wLocationName ,
		    wLocationEName ,
		    wPaidByEName ,
		    wPaidCompEName ,
		    wRemarkCancel ,
		    wCommissionCutoffHKD ,
		    wEliteMember ,
		    wEliteMemberName ,
		    wInstantVersion ,
		    wCommDtlSum_Display
		FROM #Result r
		ORDER BY r.wPaidDt
END
GO
