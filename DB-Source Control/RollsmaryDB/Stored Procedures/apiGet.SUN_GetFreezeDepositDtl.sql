SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SUN_GetFreezeDepositDtl]
(	
	/*
	Uo Apps 2015, 
	1.11   Get Deposit Detail
	凍結存款 明細
	*/
	-- exec apiGet.SUN_GetFreezeDepositDtl '2600021534', ''

	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)=''	
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(
	--	wAction_TT		varchar(50),						-- wAction Translate type
	--	wAction			nvarchar(10),
	--	wCurDateTime	datetime2,
	--	wCompNo_TT		varchar(50),						-- wCompNo Translate type
	--	wCompNo			int,
	--	wCompCName		nvarchar(30),
	--	wDepositor		nvarchar(50),
	--	wRefNo			varchar(15),
	--	wCurrCode_TT	varchar(50),						-- wCurrCode Translate type
	--	wCurrCode		varchar(3),
	--	wHoldChipAmt	NUMERIC(18, 4),
	--	wRemark			nvarchar(1500)		    	
	--)
	--Select * from @sRtnLst 
	--return
	
	;WITH cteExcludeLineGrp AS (
		SELECT mclg.wCompNo FROM dbo.mCompanyLineGrp mclg
		INNER JOIN dbo.mAgent ma
			ON ma.wLineGrp = mclg.wLineGrp
		WHERE 
			mclg.wExpireYearMth = ''
			AND mclg.wHaveCounter = 1
			AND ma.wAgentCodeIn = @pAgentCodeIn
	)
	select 	
		'TT_TRAN_TYPE' as wAction_TT,	
		cast((case ct.wTranType
			when 'CS' then N'存入' 
			else N'提取' end) as nvarchar(10)) as wAction,		-- 存/取
		ct.wCurDateTime, 
		'TT_CURRENCY' as wCurrCode_TT,
		ct.wCurrCode, 
		'TT_COMPANY' as wCompNo_TT,
		ct.wCompNo, 
		comp.wCName as wCompCName,
		ct.wDepositor, 
		ct.wRefNo, 
		--CAST(ct.wGrpTotAmt AS NUMERIC(18, 4)) as wHoldChipAmt, 
		CAST(ct.wAmount AS NUMERIC(18, 4)) as wHoldChipAmt, 
		ct.wRemark
	from 
		eCapitalTran ct
	inner join 
		mCompany comp with (nolock) on comp.wCompNo=ct.wCompNo
	LEFT JOIN cteExcludeLineGrp cel
		ON cel.wCompNo = ct.wCompNo	
	where 
		ct.wType='H' 
		--and ct.wStatus ='O'
		and ct.wAgentCodeIn = @pAgentCodeIn 
		and (@pCurrCode='' or ct.wCurrCode=@pCurrCode)
		AND cel.wCompNo IS NULL
	order by wCurDateTime desc
END

GO
