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

--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
-- CustomerHasData

	CREATE  TABLE #tempDocument 
    (
		wRefRid BIGINT ,
        wPhotoCount INT 
	);

	;WITH cteDocument AS (
	SELECT ed.wRefRid , 
	       (CASE WHEN ed.wType='PHOTO' THEN 1 ELSE 0 END) + (CASE WHEN ed.wType='ID' THEN 1 ELSE 0 END) +
		   (CASE WHEN ed.wType='PASSPORT' THEN 1 ELSE 0 END) + (CASE WHEN ed.wType='APPLICATION'THEN 1 ELSE 0 END) AS wPhotoCount
    FROM RollsMary_Doc.dbo.eDocument ed 
	WHERE ed.wRefTable ='mCustomer' 
		AND ed.wStatus = 'A'
		AND wType IN ('PHOTO','ID','PASSPORT', 'APPLICATION')
		AND wFileData IS NOT NULL 
	GROUP BY ed.wRefRid,ed.wType
	)INSERT INTO #tempDocument (wRefRid,wPhotoCount)
	SELECT  ced.wRefRid ,SUM(ced.wPhotoCount) AS wPhotoCount
	FROM  cteDocument ced
	GROUP BY  ced.wRefRid

	SELECT 
		wAgentCodeIn,wCustCName   into #CustomerHasData
	FROM 
		mCustomer as mcb 
		--left join mCustomerPhoto as mcpb 
		--on mcb.RowID=mcpb.wRefRid
		left join #tempDocument as ted 
		on mcb.RowID=ted.wRefRid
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
			--	mcpb.wPhoto is not null
			--or 
			--	mcpb.wIDCopy is not null
			--or 
			--	mcpb.wPassport is not null
			--or 
			--	mcpb.wAppForm is not null
			ted.wPhotoCount > 0
		)
						



 UPDATE mCustomer set wStatus='T' where RowID in
  	(
			Select 
				mca.RowID 
			From 
				mcustomer as mca  
				--left join mCustomerPhoto as mcpa 
				--on mca.RowID=mcpa.wRefRid
				left join #tempDocument as ted 
		        ON mca.RowID != ted.wRefRid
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
					--and 
					--	mcpa.wPhoto is  NULL 
					--and 
					--	mcpa.wIDCopy is  null 
					--and 
					--	mcpa.wPassport is  null 
					--and 
					--	mcpa.wAppForm is  null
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
					--left join mCustomerPhoto as mcpa 
					--on mca.RowID=mcpa.wRefRid
					left join #tempDocument as ted 
		            ON mca.RowID != ted.wRefRid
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
				--and 
				--	mcpa.wPhoto is  NULL 
				--and 
				--	mcpa.wIDCopy is  null 
				--and 
				--	mcpa.wPassport is  null 
				--and 
				--	mcpa.wAppForm is  null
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

	IF OBJECT_ID('tempdb..#tempDocument') IS NOT NULL
		DROP TABLE #tempDocument;

	END

GO
