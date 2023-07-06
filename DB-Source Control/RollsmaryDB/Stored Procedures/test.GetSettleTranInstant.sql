SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSettleTranInstant]
	/*
		EXEC [test].[GetSettleTranInstant] @pYearMth = '201510', -- varchar(6)
		@pUserLineGrp = N'', -- nvarchar(10)
		@pAgentCodeIn = '', -- varchar(14)
		@pPaidCompNo = 10, -- int
		@pPaidCageCodeIn = '', -- varchar(14)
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

	--For dbml
	/*
	DECLARE @dbml AS TABLE(
		wCompNo INT,
		wCageCodeIn varchar(14),
		wSettleTranNo varchar(20),
		wYearMth  varchar(6),
		wDate DATE,
		wCurDateTime DATETIME2,
		wShift char(1),
		wSettleType varchar(2),
		wAgentCodeIn varchar(14),
		wStatus char(1),
		wPaidCompNo INT,
		wPaidDate DATE,
		wPaidShift varchar(50),
		wPaidBy BIGINT,
		wPaidDt DATETIME2,
		wPaidByCName nvarchar(30),
		wAuthCName nvarchar(30),---OP# 44932 即出交易詳細增加顯示即出授權人
		wPaidCompCName nvarchar(30),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),    
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
		wAgentCode_Display nvarchar(30),
		wType varchar(50),
		wToAgentCode nvarchar(20),
		wIsRunMonthEnd Int,
		wCompLocationGrp  varchar(15),
		wRecByCName  nvarchar(30),
		wRemark  nvarchar(100),
		wRemarkCancel  nvarchar(100),
		wEliteMember  varchar(15),
		wInstantVersion  varchar(5),
		wCommDtlSum_Display  nvarchar(200),
		wCommissionCutoff NUMERIC(18,4),
		wATARefNo VARCHAR(14),
		wBatchGuid VARCHAR(30)
	)
	SELECT * FROM  @dbml
	RETURN 
	--*/	
	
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
		wCompNo INT,
		wCageCodeIn varchar(14),
		wSettleTranNo varchar(20),
		wYearMth  varchar(6),
		wDate DATE,
		wCurDateTime DATETIME2,
		wShift char(1),
		wSettleType varchar(2),
		wAgentCodeIn varchar(14),
		wStatus char(1),
		wPaidCompNo INT,
		wPaidDate DATE,
		wPaidShift varchar(50),
		wPaidBy BIGINT,
		wPaidDt DATETIME2,
		wPaidByCName nvarchar(30),
		wAuthCName nvarchar(30), ---OP# 44932 即出交易詳細增加顯示即出授權人
		wPaidCompCName nvarchar(30),
		wAgentCode nvarchar(20),
		wAgentCName nvarchar(30),
		wLineGrp nvarchar(10),
		wViewGrp nvarchar(10),
		wAgentCode_Display nvarchar(30),
		wType varchar(50),
		wToAgentCode nvarchar(20),
		wIsRunMonthEnd Int,
		wCompLocationGrp  varchar(15),
		wRecByCName  nvarchar(30),
		wRemark  nvarchar(100),
		wRemarkCancel  nvarchar(100),
		wEliteMember  varchar(15),
		wInstantVersion  varchar(5),
		wCommDtlSum_Display  nvarchar(200),
		wCommissionCutoff	NUMERIC(18,4),
		wATARefNo VARCHAR(14),
		wBatchGuid VARCHAR(30)
	)

	SELECT 
			esti.wCompNo, 
			esti.wCageCodeIn, 
			esti.wSettleTranNo, 
			esti.wYearMth, 
			esti.wDate, 
			esti.wCurDateTime, 
			esti.wShift, 
			esti.wSettleType, 
			esti.wAgentCodeIn,
			esti.wToAgentCodeIn,
			esti.wType,
			esti.wStatus,
			esti.wVoidCompNo,
			esti.wVoidDate,
			esti.wVoidShift,
			esti.wVoidUpdBy,
			esti.wVoidUpdDt,
			esti.wPaidCompNo,
			esti.wPaidDate,
			esti.wPaidShift,
			esti.wPaidBy,
			iif (esti.wAuthBy is NULL OR esti.wAuthBy = 0, 1000000000, esti.wAuthBy) AS wAuthBy, ---OP# 44932 即出交易詳細增加顯示即出授權人
			esti.wPaidDt,
			esti.wSettleLineGrp,
			esti.wRemark,
			esti.wRemarkCancel,
			esti.wSettleCurrCode,
			esti.wCommissionCutoff,
			esti.wEliteMember,
			esti.wCustomerRid
		FROM dbo.eSettleTranInstant esti
		WHERE 
			(
				(@pUserLineGrp = '' AND  esti.wSettleLineGrp NOT IN(SELECT wLineGrp FROM @tempLineGrp))OR 
				@pUserLineGrp <>'' AND ( esti.wSettleLineGrp = @pUserLineGrp OR esti.wSettleLineGrp = @pUserLineGrp)) 
		--	AND	(esti.wYearMth = @pYearMth) 
		--	AND	(ISNULL(@pAgentCodeIn,'') = '' OR esti.wAgentCodeIn = @pAgentCodeIn) 
		--	AND	(ISNULL(@pPaidCompNo,0)=0 OR esti.wPaidCompNo = @pPaidCompNo) 
		--	AND	(ISNULL(@pPaidCageCodeIn,'')='' OR esti.wCageCodeIn = @pPaidCageCodeIn) 
		--	AND	(ISNULL(@pType,'') = '' OR esti.wType = @pType) 
		--	AND	(ISNULL(@pSettleType,'') ='' OR esti.wSettleType = @pSettleType) 
		--	AND	(ISNULL(@pEliteMember,'') = '' OR esti.wEliteMember = @pEliteMember)

	;WITH cteInstantList AS (
		SELECT 
			esti.wCompNo, 
			esti.wCageCodeIn, 
			esti.wSettleTranNo, 
			esti.wYearMth, 
			esti.wDate, 
			esti.wCurDateTime, 
			esti.wShift, 
			esti.wSettleType, 
			esti.wAgentCodeIn,
			esti.wToAgentCodeIn,
			esti.wType,
			esti.wStatus,
			esti.wVoidCompNo,
			esti.wVoidDate,
			esti.wVoidShift,
			esti.wVoidUpdBy,
			esti.wVoidUpdDt,
			esti.wPaidCompNo,
			esti.wPaidDate,
			esti.wPaidShift,
			esti.wPaidBy,
			iif (esti.wAuthBy is NULL OR esti.wAuthBy = 0, 1000000000, esti.wAuthBy) AS wAuthBy, ---OP# 44932 即出交易詳細增加顯示即出授權人
			esti.wPaidDt,
			esti.wSettleLineGrp,
			esti.wRemark,
			esti.wRemarkCancel,
			esti.wSettleCurrCode,
			esti.wCommissionCutoff,
			esti.wEliteMember,
			esti.wCustomerRid
		FROM dbo.eSettleTranInstant esti
		WHERE 
			(
				(@pUserLineGrp = '' AND  esti.wSettleLineGrp NOT IN(SELECT wLineGrp FROM @tempLineGrp))OR 
				@pUserLineGrp <>'' AND ( esti.wSettleLineGrp = @pUserLineGrp OR esti.wSettleLineGrp = @pUserLineGrp)) 
			AND	(esti.wYearMth = @pYearMth) 
			AND	(ISNULL(@pAgentCodeIn,'') = '' OR esti.wAgentCodeIn = @pAgentCodeIn) 
			AND	(ISNULL(@pPaidCompNo,0)=0 OR esti.wPaidCompNo = @pPaidCompNo) 
			AND	(ISNULL(@pPaidCageCodeIn,'')='' OR esti.wCageCodeIn = @pPaidCageCodeIn) 
			AND	(ISNULL(@pType,'') = '' OR esti.wType = @pType) 
			AND	(ISNULL(@pSettleType,'') ='' OR esti.wSettleType = @pSettleType) 
			AND	(ISNULL(@pEliteMember,'') = '' OR esti.wEliteMember = @pEliteMember)
	), 
	cteSettleMth AS (
		SELECT 
			wYearMth,
			wAgentCodeIn, 
			count(*) as wCount 
		FROM dbo.eSettleTran
		WHERE 
			(wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
			AND (wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
		GROUP BY 
			wYearMth, wAgentCodeIn
	), 
	cteInstantDtlSumList AS (
		SELECT 
			estids.wSettleTranNo,
			estids.wReferRID,
			estids.wTranType
		FROM dbo.eSettleTranInstantDtlSum estids with (nolock)
		INNER JOIN cteInstantList ci
			ON ci.wSettleTranNo = estids.wSettleTranNo
			AND ci.wAgentCodeIn = estids.wAgentCodeIn
		WHERE
			wTranType IN ('RPT', 'D')
		GROUP BY
    		estids.wSettleTranNo,
			estids.wReferRID,
			estids.wTranType
	),
	cteRollCentreDtl AS (
		SELECT 
			DISTINCT
			erc.wRefNo,
			ercd.wBatchGuid,
			ci.wSettleTranNo
		FROM dbo.eRollingCentreDtl ercd
		INNER JOIN dbo.eRollingCentre erc
			ON erc.wBatchGuid = ercd.wBatchGuid
		INNER JOIN cteInstantDtlSumList ci
			ON CAST(ci.wReferRID AS VARCHAR(14)) = ercd.wRefNo
			AND ci.wTranType = 'D'
		WHERE 
			ercd.wType = 'ROLLING'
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
			au.wCName AS wAuthCName,---OP# 44932 即出交易詳細增加顯示即出授權人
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
			ISNULL(st.wRemarkCancel, '') AS wRemarkCancel
			,cast((case when SILog.wSettleTranNo is not NULL AND SILog.wPage <> 'SetSettleInstantV2' then 'V3' ELSE case when DtlSum.wSettleTranNo is not null then 'V2' else 'V1' end END) as varchar(5) ) as wInstantVersion
			,cast(isnull(DtlSum_HD.wCommDtlSum_Display, st.wSettleCurrCode +':'+ dbo.FormatNumber(st.wCommissionCutoff/10000, 4, 0))   as nvarchar(200)) as wCommDtlSum_Display,
			ISNULL(st.wEliteMember,'') as wEliteMember,
			ISNULL(a.wViewGrp, '') AS wViewGrp,
			st.wCommissionCutoff,
			crcd.wRefNo,
			crcd.wBatchGuid
		FROM
			cteInstantList st with (nolock)
		LEFT JOIN
			dbo.mAgent a with (nolock) ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mAgent b with (nolock) ON st.wToAgentCodeIn = b.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u with (nolock) ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mUsr vu with (nolock) ON st.wVoidUpdBy = vu.RowID
		LEFT JOIN
			dbo.mUsr au with (nolock) ON st.wAuthBy = au.RowID ---OP# 44932 即出交易詳細增加顯示即出授權人
		LEFT JOIN
			dbo.mCompany c with (nolock) ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN
			dbo.mCompany v with (nolock) ON st.wVoidCompNo = v.wCompNo
		LEFT JOIN
			dbo.mCompany c1 with (nolock) ON st.wCompNo = c1.wCompNo
		LEFT JOIN
			dbo.mCustomer cust with (nolock) ON st.wCustomerRid = cust.RowID
		LEFT JOIN cteSettleMth AS mthend 
			ON mthend.wAgentCodeIn = st.wAgentCodeIn 
			AND mthend.wYearMth = st.wYearMth 
		Left JOIN cteInstantDtlSumList AS DtlSum 
			ON DtlSum.wSettleTranNo = st.wSettleTranNo
			AND DtlSum.wTranType = 'RPT'
		Left JOIN cteRollCentreDtl crcd
			ON crcd.wSettleTranNo = st.wSettleTranNo
		LEFT JOIN
			(SELECT
				wSettleTranNo, wPage
			 FROM
				eSettleInstantLog with (nolock)
			 WHERE 
				(wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
				AND (wYearMth = @pYearMth OR ISNULL(@pYearMth, '') = '')
				AND wSettleTranNo <> ''
			 GROUP BY
				wSettleTranNo, wPage
			) AS SILog ON SILog.wSettleTranNo = st.wSettleTranNo
		LEFT JOIN 
			( 
				SELECT h.wSettleTranNo,
					STUFF((SELECT ', ' + ds.wPt_SettleCurrCode +': '+  dbo.FormatNumber(ds.wComm/10000,  4, 0) 
					FROM (
							Select
								wSettleTranNo, wPt_SettleCurrCode, wCurrCode, SUM(wComm) as wComm
							FROM 
								eSettleTranInstantDtlSum with (nolock)
							where							
								wTranType='HD'
							group by 
								wSettleTranNo, wPt_SettleCurrCode, wCurrCode
						  ) as ds			
					WHERE 
						ds.wSettleTranNo = h.wSettleTranNo	
					FOR XML PATH('')), 1, 1, '') as wCommDtlSum_Display
				FROM
					dbo.eSettleTranInstant h with (nolock)
				GROUP BY h.wSettleTranNo
			) AS DtlSum_HD ON DtlSum_HD.wSettleTranNo = st.wSettleTranNo
		)		
		INSERT INTO #Result
		        ( 
		          wCompNo ,
		          wCageCodeIn ,
		          wSettleTranNo ,
		          wYearMth ,
		          wDate ,
		          wCurDateTime ,
		          wShift ,
		          wSettleType ,
		          wAgentCodeIn ,
		          wStatus ,
		          wPaidCompNo ,
		          wPaidDate ,
		          wPaidShift ,
		          wPaidBy ,
		          wPaidDt ,
		          wPaidByCName ,
				  wAuthCName, ---OP# 44932 即出交易詳細增加顯示即出授權人
		          wPaidCompCName ,
		          wAgentCode ,
		          wAgentCName ,
		          wLineGrp ,
		          wViewGrp ,
		          wAgentCode_Display ,
		          wType ,	
		          wToAgentCode ,
		          wIsRunMonthEnd ,
		          wCompLocationGrp ,
		          wRecByCName ,
		          wRemark ,
		          wRemarkCancel ,
		          wEliteMember ,
		          wInstantVersion ,
		          wCommDtlSum_Display,
				  wCommissionCutoff,
				  wATARefNo,
				  wBatchGuid
		        )
		SELECT 
		    v.wCompNo , -- wCompNo - int
		    v.wCageCodeIn , -- wCageCodeIn - varchar(14)
		    v.wSettleTranNo , -- wSettleTranNo - varchar(20)
		    v.wYearMth , -- wYearMth - varchar(6)
		    v.wDate , -- wDate - date
		    v.wCurDateTime , -- wCurDateTime - datetime2
		    v.wShift , -- wShift - char(1)
		    v.wSettleType , -- wSettleType - varchar(2)
		    v.wAgentCodeIn , -- wAgentCodeIn - varchar(14)
		    v.wStatus , -- wStatus - char(1)
		    v.wPaidCompNo , -- wPaidCompNo - int
		    v.wPaidDate , -- wPaidDate - date
		    v.wPaidShift , -- wPaidShift - varchar(50)
		    v.wPaidBy , -- wPaidBy - bigint
		    v.wPaidDt , -- wPaidDt - datetime2
		    v.wPaidByCName , -- wPaidByCName - nvarchar(30)
			v.wAuthCName , -- wAuthCName - nvarchar(30) ---OP# 44932 即出交易詳細增加顯示即出授權人
		    v.wPaidCompCName , -- wPaidCompCName - nvarchar(30)
		    v.wAgentCode , -- wAgentCode - nvarchar(20)
		    v.wAgentCName , -- wAgentCName - nvarchar(30)
		    v.wLineGrp , -- wLineGrp - nvarchar(10)
		    v.wViewGrp , -- wViewGrp - nvarchar(10)
		    v.wAgentCode_Display , -- wAgentCode_Display - nvarchar(30)
		    v.wType , -- wType - varchar(50)
		    v.wToAgentCode , -- wToAgentCode - nvarchar(20)
		    v.wIsRunMonthEnd, -- wIsRunMonthEnd - int
		    v.wCompLocationGrp , -- wCompLocationGrp - varchar(15)
		    v.wRecByCName , -- wRecByCName - nvarchar(30)
		    v.wRemark , -- wRemark - nvarchar(100)
		    v.wRemarkCancel , -- wRemarkCancel - nvarchar(100)
		    v.wEliteMember , -- wEliteMember - varchar(15)
		    v.wInstantVersion , -- wInstantVersion - varchar(5)
		    v.wCommDtlSum_Display, -- wCommDtlSum_Display - nvarchar(200) ,
			SUM(v.wCommissionCutoff) AS wCommissionCutoff,
			v.wRefNo,
			v.wBatchGuid
		FROM cteView v
		WHERE 
			(ISNULL(@pAgentCName,'')='' OR v.wAgentCName = @pAgentCName) AND
			(@pFromDt IS NULL OR v.wPaidDt >= @pFromDt) AND
			(@pToDt IS NULL OR v.wPaidDt <= @pToDt)
		GROUP BY
			v.wCompNo, -- wCompNo - int
		    v.wCageCodeIn, -- wCageCodeIn - varchar(14)
		    v.wSettleTranNo, -- wSettleTranNo - varchar(20)
		    v.wYearMth, -- wYearMth - varchar(6)
		    v.wDate, -- wDate - date
		    v.wCurDateTime, -- wCurDateTime - datetime2
		    v.wShift, -- wShift - char(1)
		    v.wSettleType, -- wSettleType - varchar(2)
		    v.wAgentCodeIn, -- wAgentCodeIn - varchar(14)
		    v.wStatus, -- wStatus - char(1)
		    v.wPaidCompNo, -- wPaidCompNo - int
		    v.wPaidDate, -- wPaidDate - date
		    v.wPaidShift, -- wPaidShift - varchar(50)
		    v.wPaidBy, -- wPaidBy - bigint
		    v.wPaidDt, -- wPaidDt - datetime2
		    v.wPaidByCName, -- wPaidByCName - nvarchar(30)
			v.wAuthCName, --wAuthCName - nvarchar(30)
		    v.wPaidCompCName, -- wPaidCompCName - nvarchar(30)
		    v.wAgentCode, -- wAgentCode - nvarchar(20)
		    v.wAgentCName, -- wAgentCName - nvarchar(30) ---OP# 44932 即出交易詳細增加顯示即出授權人
		    v.wLineGrp, -- wLineGrp - nvarchar(10)
		    v.wViewGrp, -- wViewGrp - nvarchar(10)
		    v.wAgentCode_Display, -- wAgentCode_Display - nvarchar(30)
		    v.wType, -- wType - varchar(50)
		    v.wToAgentCode , -- wToAgentCode - nvarchar(20)
		    v.wIsRunMonthEnd, -- wIsRunMonthEnd - int
		    v.wCompLocationGrp, -- wCompLocationGrp - varchar(15)
		    v.wRecByCName, -- wRecByCName - nvarchar(30)
		    v.wRemark, -- wRemark - nvarchar(100)
		    v.wRemarkCancel , -- wRemarkCancel - nvarchar(100)
		    v.wEliteMember, -- wEliteMember - varchar(15)
		    v.wInstantVersion , -- wInstantVersion - varchar(5)
		    v.wCommDtlSum_Display,
			v.wRefNo,
			v.wBatchGuid

		SELECT
		    wCompNo ,
		    wCageCodeIn ,
		    wSettleTranNo ,
		    wYearMth ,
		    wDate ,
		    wCurDateTime ,
		    wShift ,
		    wSettleType ,
		    wAgentCodeIn ,
		    wCommissionCutoff ,
		    wStatus ,
		    wPaidCompNo ,
		    wPaidDate ,
		    wPaidShift ,
		    wPaidBy ,
		    wPaidDt ,
		    wPaidByCName ,
			wAuthCName,
		    wPaidCompCName ,
		    wAgentCode ,
		    wAgentCName , ---OP# 44932 即出交易詳細增加顯示即出授權人
		    wLineGrp ,
		    wViewGrp ,
		    wAgentCode_Display ,
		    wType ,
		    wToAgentCode ,
		    wIsRunMonthEnd ,
		    wCompLocationGrp ,
		    wRecByCName ,
		    wRemark ,
		    wRemarkCancel ,
		    wEliteMember ,
		    wInstantVersion ,
		    wCommDtlSum_Display ,
			wCommissionCutoff ,
			wATARefNo,
			wBatchGuid
		FROM #Result r
		ORDER BY r.wPaidDt

	IF OBJECT_ID('tempdb..#Result') IS NOT NULL
		DROP TABLE #Result
END

GO
