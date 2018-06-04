SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


/*
		Update Duplicate Customer Status to 'T'
*/
CREATE PROCEDURE [util].[spzDuplicateCustomer]

AS

BEGIN
/*
	Update status to 'T' 重覆Agent In and CustName 資料當中所有空白資料


*/

-- CustomerHasData

	SELECT 
		wAgentCodeIn,wCustCName   into #CustomerHasData
	FROM 
		mCustomer as mcb 
		left join mCustomerPhoto as mcpb 
		on mcb.RowID=mcpb.wRefRid
	where 
			wAgentCodeIn!='' 
		and 
		(
				isnull( mcb.wCustEName,'') != ''
			or 
				isnull( mcb.wNickName,'') != ''
			or 
				isnull( mcb.wFeatureRemark,'') != ''
			or 
				isnull( mcb.wLikeRemark,'') != ''
			or 
				isnull( mcb.wIDNo,'') != ''
			or 
				mcpb.wPhoto is not null
			or 
				mcpb.wIDCopy is not null
			or 
				mcpb.wPassport is not null
			or 
				mcpb.wAppForm is not null
		)
						



 UPDATE mCustomer set wStatus='T' where RowID in
  	(
			Select 
				mca.RowID 
			From 
				mcustomer as mca  
				left join mCustomerPhoto as mcpa 
				on mca.RowID=mcpa.wRefRid
			where 
				(
						isnull( mca.wCustEName,'') = ''
					and 
						isnull( mca.wNickName,'') = ''
					and 
						isnull( mca.wFeatureRemark,'') = ''
					and 
						isnull( mca.wLikeRemark,'') = ''
					and 
						isnull( mca.wIDNo,'') = ''
					and 
						mcpa.wPhoto is  NULL 
					and 
						mcpa.wIDCopy is  null 
					and 
						mcpa.wPassport is  null 
					and 
						mcpa.wAppForm is  null
				)
				and 
					EXISTS
					(
						select 
							mcb.wAgentCodeIn,mcb.wCustCName 
						FROM 
							mCustomer as mcb 
							inner join  #CustomerHasData as CHD 
							on mcb.wAgentCodeIn=CHD.wAgentCodeIn and mcb.wCustCName=CHD.wCustCName
						where 
								mca.wAgentCodeIn=mcb.wAgentCodeIn
							and
								mca.wCustCName=mcb.wCustCName
						group by	
							mcb.wAgentCodeIn,mcb.wCustCName 
							having count(mcb.wCustCName)>1

					)

			)



		/*
		
			Update 所有相同名字及Agent Code (只包含有該名字及Agent Code 沒有相片及其他資料)的資料
		*/




	UPDATE  mCustomer set wStatus='T' where 
			RowID Not in (
				Select 
					Min(RowID) 
				From
					mCustomer
				GROUP by 
					wAgentCodeIn,wCustCName 
					)
		and 
			RowID in 
			(
				select 
					mca.RowID 
				from 
					mcustomer as mca  
					left join mCustomerPhoto as mcpa 
					on mca.RowID=mcpa.wRefRid
				where 
				(
					isnull( mca.wCustEName,'') = ''
				and 
					isnull( mca.wNickName,'') = ''
				and 
					isnull( mca.wFeatureRemark,'') = ''
				and 
					isnull( mca.wLikeRemark,'') = ''
				and 
					isnull( mca.wIDNo,'') = ''
				and 
					mcpa.wPhoto is  NULL 
				and 
					mcpa.wIDCopy is  null 
				and 
					mcpa.wPassport is  null 
				and 
					mcpa.wAppForm is  null
				)

			and 
				Not EXISTS
					(
						select 
							mcb.wAgentCodeIn,mcb.wCustCName 
						FROM 
							mCustomer as mcb 
							inner join  #CustomerHasData as CHD 
							on mcb.wAgentCodeIn=CHD.wAgentCodeIn and mcb.wCustCName=CHD.wCustCName
						where 
								mca.wAgentCodeIn=mcb.wAgentCodeIn
							and
								mca.wCustCName=mcb.wCustCName
						group by	
							mcb.wAgentCodeIn,mcb.wCustCName 
							having count(mcb.wCustCName)>1
					)
				)

	END



GO
