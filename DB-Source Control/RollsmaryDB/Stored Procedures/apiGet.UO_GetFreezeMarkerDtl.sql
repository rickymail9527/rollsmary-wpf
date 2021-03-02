SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[UO_GetFreezeMarkerDtl]
(	
	/*
	Uo Apps 2015, 
	4.5   Get Freeze Marker Detail 凍結貸款明細
	*/
	-- exec apiGet.UO_GetFreezeMarkerDtl '1000010180', '', 'N'
	-- exec apiGet.UO_GetFreezeMarkerDtl '1000010180', 'HKD', 'Y'
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)='',
	@pShowSubsidiaryOnly varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	
	--declare  @sRtnLst as TABLE
	--(    	
	--	wStartDate				date, 
	--	wAgentCodeIn			varchar(14),
	--	wAgentCode				nvarchar(20),
	--	wAgentCode_Display		nvarchar(30),
	--	wIOUAgentCodeIn			varchar(14),
	--	wIOUAgentCode			nvarchar(20),
	--	wIOUAgentCode_Display	nvarchar(30),	
	--	wRefNo					varchar(15),
	--	wFreezeDay				int,
	--	wIOURid					bigint,
	--	wCurrCode_TT			varchar(50),
	--	wCurrCode				varchar(3),
	--	wCompNo_TT				varchar(50),
	--	wCompNo					int,
	--	wCompCName				nvarchar(30),	
	--	wInOutType				varchar(2),
	--	wAction_TT				varchar(50),
	--	wAction					nvarchar(10),
	--	wTranType				varchar(10),
	--	wIOUType_TT				varchar(50),
	--	wIOUType				varchar(10),
	--	wFreezeAmt				numeric(18,4) default 0,
	--	wPenaltyAmt				numeric(18,4) default 0,
	--	wRemark					nvarchar(1500) 
	--)
	--select * from @sRtnLst
	--return
	

	--Create table #sAgentCodeIn (
	--	wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
	--)	   

	--IF @pShowSubsidiaryOnly = 'Y' BEGIN
 --   	INSERT INTO #sAgentCodeIn (wAgentCodeIn) 
	--		SELECT 
	--			wAgentCodeIn 
	--		FROM 
	--			mAgentLevel 
	--		WHERE 
	--			wLvlAgentCodeIn = @pAgentCodeIn 
	--			and wAgentCodeIn!=@pAgentCodeIn 
	--			AND wExpireYearMth = '' 
	--		GROUP BY wAgentCodeIn
 --   END
 --   ELSE
    --INSERT INTO #sAgentCodeIn (wAgentCodeIn) VALUES (@pAgentCodeIn)        
	create table #subAgentCodeIn (
		wAgentCodeIn	varchar(14)		
	)
	declare @sYearMth varchar(6) = convert(varchar(6), getdate(), 112)	
	
	if @pShowSubsidiaryOnly='N'
	begin
		insert into #subAgentCodeIn (wAgentCodeIn)
			Select @pAgentCodeIn
	end
	else
	begin
		insert INTO #subAgentCodeIn (wAgentCodeIn) 
			Select 
				wAgentCodeIn
			FROM 
				dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'N')
		
		delete from #subAgentCodeIn where wAgentCodeIn=@pAgentCodeIn
	end

	;WITH cteData AS (
		/*
			SELECT 
			crf.wIOURid,
			crf.wCurrCode,
			wFreezeAmt = (crf.wFreezeAmt - crf.wSettleAmt),		
			crf.wIOUType,			
			wRefNo = crf.wIOURefNo,
			crf.wStartDate,
			wFreezeDay=datediff(day, wStartDate , (case when crf.wEndDate is null then cast(getdate() as date) else crf.wEndDate end)),
			crf.wEndDate,
			wIOUAgentCodeIn = ag.wAgentCodeIn,
			wIOUAgentCode = ag.wAgentCode,
			wIOUAgentCode_Display = ag.wAgentCode_Display,
			wIOUCName = ag.wCName,
			wAgentCodeIn=(case when @pShowSubsidiaryOnly='N' then ag2.wAgentCodeIn else ag.wAgentCodeIn end),
			wAgentCode= (case when @pShowSubsidiaryOnly='N' then  ag2.wAgentCode else ag.wAgentCode end),
			wAgentCode_Display= (case when @pShowSubsidiaryOnly='N' then ag2.wAgentCode_Display else ag.wAgentCode_Display end),
			wCName= (case when @pShowSubsidiaryOnly='N' then ag2.wCName else ag.wCName end)			
			FROM dbo.eCapitalTranFreezeDtl crf
			INNER JOIN dbo.mAgent ag 
			ON crf.wIOUAgentCodeIn = ag.wAgentCodeIn

			INNER JOIN dbo.mAgent ag2
			ON crf.wAgentCodeIn = ag2.wAgentCodeIn

			INNER JOIN
				#sAgentCodeIn AS fil ON crf.wAgentCodeIn = fil.wAgentCodeIn
			where 
				(crf.wIOUAgentCodeIn=@pAgentCodeIn and @pShowSubsidiaryOnly='N' )
				or  (crf.wIOUAgentCodeIn!=@pAgentCodeIn and @pShowSubsidiaryOnly='Y')
		*/
			SELECT 
				wCompNo,			
				cap.wAgentCodeIn,
				wDate as wStartDate,
				wTranType,
				wIOURid,
				wIOURefNo,
				wCurrCode,
				wAmount,
				wIOUType,
				wRemark
				--,((case when wTranType='CS' then 1 else -1 end) * wAmount) as wInOutAmt
			FROM 
				dbo.eCapitalTran cap
			inner join 
				#subAgentCodeIn s on s.wAgentCodeIn=cap.wAgentCodeIn
			WHERE
				wType='F'
				--and wAgentCodeIn = @pAgentCodeIn
				and (wCurrCode =@pCurrCode or @pCurrCode ='')

		)
		, cteIOUInfo AS (			
			Select 
				max(iou.wAgentCodeIn) as wIOUAgentCodeIn,
				max(iou.wTranType) as wTranType,
				'IOU' as wIOUType,
				iou.wRefNo
			from 
				eIOUTran iou
			inner join 
				cteData f on f.wIOURefNo=iou.wRefNo 
			where 
				f.wIOUType ='IOU' and right(iou.wTranType,1)='O'
				--and ((@pShowSubsidiaryOnly='N' and iou.wAgentCodeIn = @pAgentCodeIn)
				--		or (@pShowSubsidiaryOnly='Y' and iou.wAgentCodeIn  != @pAgentCodeIn)
				--	)
			group by 
				iou.wRefNo 
		), cteSpecialIOUInfo AS (			
			Select 
				max(iou.wAgentCodeIn) as wIOUAgentCodeIn,
				max(iou.wTranType) as wTranType, 
				iou.wRefNo,
				max(iou.wType) as wIOUType
			from 
				eSpecialIOUTran iou
			inner join 
				cteData f on f.wIOURefNo=iou.wRefNo and iou.wType=f.wIOUType
			where 
				f.wIOUType in ('F', 'Y') and right(iou.wTranType,1)='O'
				--and ((@pShowSubsidiaryOnly='N' and iou.wAgentCodeIn = @pAgentCodeIn)
				--		or (@pShowSubsidiaryOnly='Y' and iou.wAgentCodeIn != @pAgentCodeIn)
				--	)
			group by 
				iou.wRefNo 
		
		), cteIOU AS (				
			Select wIOUAgentCodeIn,	wTranType, wRefNo, wIOUType	from cteIOUInfo
			union all
			Select wIOUAgentCodeIn,	wTranType, wRefNo, wIOUType	from cteSpecialIOUInfo				
		)

		Select								
			f.wStartDate,
			--wAgentCodeIn=(case when @pShowSubsidiaryOnly='N' then ag2.wAgentCodeIn else ag.wAgentCodeIn end),
			--wAgentCode= (case when @pShowSubsidiaryOnly='N' then  ag2.wAgentCode else ag.wAgentCode end),
			--wAgentCode_Display= (case when @pShowSubsidiaryOnly='N' then ag2.wAgentCode_Display else ag.wAgentCode_Display end),
			wAgentCodeIn=ag2.wAgentCodeIn,
			wAgentCode= ag2.wAgentCode,
			wAgentCode_Display= ag2.wAgentCode_Display,
			wIOUAgentCodeIn = ag.wAgentCodeIn,
			wIOUAgentCode = ag.wAgentCode,
			wIOUAgentCode_Display = ag.wAgentCode_Display,
			f.wIOURefNo as wRefNo,
			cast(0 as int) as wFreezeDay,
			f.wIOURid,
			'TT_CURRENCY' as wCurrCode_TT,
			f.wCurrCode,
			'TT_COMPANY' as wCompNo_TT,
			f.wCompNo,
			comp.wCName as wCompCName,
			cast('' as varchar(2)) as wInOutType,
			'TT_TRAN_TYPE' as wAction_TT,
			cast((case when f.wTranType='CS' then N'存入' else N'提取' end) as nvarchar(10)) as wAction,
			iou.wTranType,
			'TT_IOU_TYPE' as wIOUType_TT,			
			cast((case when f.wIOUType='IOU' then 'I' 
							when f.wIOUType='Y' then 'O'
							else 'F' end) as varchar(10)) as wIOUType,				
			f.wAmount as wFreezeAmt,
			cast(0  as numeric(18,4)) as wPenaltyAmt,
			f.wRemark
			--, f.wInOutAmt	
		from 
			cteData  f
		inner join 
			mCompany comp on f.wCompNo =comp.wCompNo 
		inner join
			cteIOU iou on iou.wRefNo =f.wIOURefNo and iou.wIOUType =f.wIOUType 
		inner join
			dbo.mAgent ag on iou.wIOUAgentCodeIn = ag.wAgentCodeIn
		inner join 
			dbo.mAgent ag2 on f.wAgentCodeIn = ag2.wAgentCodeIn
		where 
			(@pCurrCode='' or f.wCurrCode =@pCurrCode)
		ORDER BY 
			wStartDate Desc
		
	IF OBJECT_ID('tempdb..#subAgentCodeIn') IS NOT NULL
		DROP TABLE #subAgentCodeIn
END
GO
GRANT EXECUTE ON  [apiGet].[UO_GetFreezeMarkerDtl] TO [ITUserSU]
GO
