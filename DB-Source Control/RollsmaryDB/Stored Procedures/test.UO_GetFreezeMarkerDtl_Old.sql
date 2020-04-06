SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [test].[UO_GetFreezeMarkerDtl_Old]
(	
	/*
	Uo Apps 2015, 
	1.12   Get Freeze Marker Detail 凍結貸款明細
	*/
	-- exec apiGet.UO_GetFreezeMarkerDtl '1000010180', 'HKD', 'N'
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)='',
	@pShowSubsidiaryOnly varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(    	
		wStartDate				date, 
		wAgentCodeIn			varchar(14),
		wAgentCode				nvarchar(20),
		wAgentCode_Display		nvarchar(30),
		wIOUAgentCodeIn			varchar(14),
		wIOUAgentCode			nvarchar(20),
		wIOUAgentCode_Display	nvarchar(30),	
		wRefNo					varchar(15),
		wFreezeDay				int,
		wIOURid					bigint,
		wCurrCode				varchar(3),
		wCompNo					int,
		wCompCName				nvarchar(30),	
		wInOutType				varchar(2),
		wAction					nvarchar(10),
		wTranType				varchar(10),
		wIOUType				varchar(10),
		wFreezeAmt				numeric(18,4) default 0,
		wPenaltyAmt				numeric(18,4) default 0,
		wRemark					nvarchar(1500) 
	)
	select * from @sRtnLst
	return
	*/

	Create table #sAgentCodeIn (
		wAgentCodeIn VARCHAR(14) NOT NULL PRIMARY KEY
	)	   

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
    INSERT INTO #sAgentCodeIn (wAgentCodeIn) VALUES (@pAgentCodeIn)        

	;WITH cteData AS (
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


		), cteIOUInfo AS (			
			Select 
				max(iou.wCompNo) as wCompNo, max(iou.wTranType) as wTranType,  iou.wRefNo
				--, max(iou.wRemark) as wRemark 
			from 
				eIOUTran iou
			inner join 
				cteData f on f.wRefNo=iou.wRefNo 
			where f.wIOUType ='IOU' and right(iou.wTranType,1)='O'
			group by iou.wRefNo 
		), cteSpecialIOUInfo AS (			
			Select 
				max(iou.wCompNo) as wCompNo, max(iou.wTranType) as wTranType, iou.wRefNo
				--, max(iou.wRemark) as wRemark 
			from 
				eSpecialIOUTran iou
			inner join 
				cteData f on f.wRefNo=iou.wRefNo 
			where 
				f.wIOUType in ('F', 'Y') and right(iou.wTranType,1)='O'
			group by 
				iou.wRefNo 
		), cteFreezeDtl as (
			SELECT wStartDate, 
					cd.wAgentCodeIn, cd.wAgentCode, cd.wAgentCode_Display,
					cd.wIOUAgentCodeIn, cd.wIOUAgentCode, cd.wIOUAgentCode_Display, 
					cd.wRefNo, cd.wFreezeDay, cd.wIOURid, cd.wCurrCode,
				   (case when cd.wIOUType='IOU' then iou.wCompNo else spiou.wCompNo end) as wCompNo,	
				   (case when cd.wEndDate is null then 'CR' else 'CS' end ) as wInOutType, 			
				   (case when cd.wIOUType='IOU' then iou.wTranType else spiou.wTranType end) as wTranType,
				   cast((case when cd.wIOUType='IOU' then 'I' 
							  when cd.wIOUType='Y' then 'O'
							  else 'F' end) as varchar(10)) as wIOUType,
				   cd.wFreezeAmt				
			FROM cteData cd
			left join cteIOUInfo iou on iou.wRefNo=cd.wRefNo
			left join cteIOUInfo spiou on spiou.wRefNo=cd.wRefNo		
		), cteIOUPenalty as (
			Select	
				p.wAgentCodeIn, 
				f.wIOURid,
				f.wIOUType,
				f.wCurrCode, 
				sum(p.wInAmt - p.wTotSettleAmt) as wPenaltyAmt
			from
				eIOUPenalty p 
			inner join 
				cteFreezeDtl f on 
					f.wIOUAgentCodeIn=p.wAgentCodeIn and 
					f.wIOURid=p.wIOURid and f.wIOUType=p.wMType
			where 
				p.wStatus='O'
			group by 
				p.wAgentCodeIn, 
				f.wCurrCode, f.wIOURid, f.wIOUType
		)
		Select	f.*,
				cast((case f.wInOutType
				when 'CS' then N'存入' 
				else N'提取' end) as nvarchar(10)) as wAction,
				comp.wCName as wCompCName,
				isnull(p.wPenaltyAmt,0) as wPenaltyAmt,
				cast('' as nvarchar(1500)) as wRemark
		from 
			cteFreezeDtl f
		inner join 
			mCompany comp on f.wCompNo =comp.wCompNo 
		left join 
			cteIOUPenalty p on 
			f.wIOUAgentCodeIn=p.wAgentCodeIn and 
			f.wIOURid=p.wIOURid and f.wIOUType=p.wIOUType
		where 
			(@pCurrCode='' or f.wCurrCode =@pCurrCode)
		ORDER BY 
			wStartDate Desc
		
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
		DROP TABLE #sAgentCodeIn
END
GO
