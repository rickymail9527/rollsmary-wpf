SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzCustomerFix]
(
	/*
		1. Change Status to 'A' if same AgentCodeIn, same Customer Name but all Terminate (if photo existed, is first choose)
		2. Create Customer Record if Customer Exist at IOU, Chip, Credit, Win/Loss Entry but not at mCustomer Table
	*/
	/*
		-- Preview
			exec util.spzCustomerFix 'Y'
		-- Process
			exec util.spzCustomerFix 'N'
	*/	
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 

	@pPreview nvarchar(1) = 'Y'
)
AS
BEGIN
	SET NOCOUNT ON 
	DECLARE @sTmpCust TABLE
    (
		wRID bigint NOT NULL,
        wAgentCodeIn varchar(14),
        wCustCName nvarchar(30),
        wPhotoCount smallint,
		wStatus varchar(2)
	);
	DECLARE @sTmpCustNew TABLE
    (		
        wAgentCodeIn varchar(14),
        wCustCName nvarchar(30)
	);
	--------------------------------------------------------------------------------------------
	/***** Fix Current mCustomer *****/
	-- Add Problem customer to temp Table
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
	)
	Insert into @sTmpCust (wRID, wAgentCodeIn, wCustCName, wPhotoCount, wStatus)
		Select c.RowID as wCustRID, c.wAgentCodeIn, c.wCustCName ,
			--(CASE WHEN cp.wPhoto is not null THEN 1 ELSE 0 END) + (CASE WHEN cp.wIDCopy is not null THEN 1 ELSE 0 END) +
			--(CASE WHEN cp.wPassport is not null THEN 1 ELSE 0 END) + (CASE WHEN cp.wAppForm is not null THEN 1 ELSE 0 END) as wPhotoCount,
			 COUNT(wPhotoCount) as wPhotoCount,
			c.wStatus
		From dbo.mCustomer c
			Left join (Select * from dbo.mCustomer Where wStatus='A') c1 on c1.wAgentCodeIn = c.wAgentCodeIn and c1.wCustCName = c.wCustCName
			--Left Join dbo.mCustomerPhoto cp on cp.wRefRid = c.RowID
			Left JOIN cteDocument ed ON ed.wRefRid = c.RowID 
			Where c.wStatus ='T' and c1.RowID is NULL
        GROUP BY  c.RowID, c.wAgentCodeIn, c.wCustCName ,c.wStatus
	-- Update the customer status to 'A' when photo count is larger
	;With TmpCustHavePhoto as 
		(Select c.wAgentCodeIn, c.wCustCName, max(c.wPhotoCount) as wPhotoCount from @sTmpCust c Where c.wPhotoCount > 0
		 group by c.wAgentCodeIn, c.wCustCName)
	,TmpCustUpd as
		(Select Max(c.wRID) as wRID, c.wAgentCodeIn, c.wCustCName
			From @sTmpCust c 
				inner join TmpCustHavePhoto cp on cp.wAgentCodeIn=c.wAgentCodeIn and cp.wCustCName=c.wCustCName and cp.wPhotoCount=c.wPhotoCount
		 group by c.wAgentCodeIn, c.wCustCName)
	Update c Set c.wStatus='A'
		From @sTmpCust c
		inner join TmpCustUpd cp on cp.wAgentCodeIn=c.wAgentCodeIn and cp.wCustCName=c.wCustCName and cp.wRID=c.wRID
	-- Update the customer status to 'A' when photo count is zero and find the max rid
	;With TmpCustHaveNoPhoto as
		(Select Max(c.wRID) as wRID, c.wAgentCodeIn, c.wCustCName
			From @sTmpCust c Left join 
				(Select * from @sTmpCust Where wStatus='A') c1 on c1.wAgentCodeIn=c.wAgentCodeIn And c1.wCustCName=c.wCustCName
			Where c.wStatus='T' And c.wPhotoCount = 0 And c1.wRID is null
		 group by c.wAgentCodeIn, c.wCustCName)
	Update c Set c.wStatus='A'
		From @sTmpCust c 
		inner join TmpCustHaveNoPhoto cp on cp.wAgentCodeIn=c.wAgentCodeIn and cp.wCustCName=c.wCustCName and cp.wRID=c.wRID
	--------------------------------------------------------------------------------------------
	/***** Add Non-Exist mCustomer *****/
	;With cteAllRollTran AS (
		  SELECT ert.wTranNo, ert.wAgentCodeIn FROM dbo.eRollTran AS ert
		  UNION ALL
		  SELECT vrt.wTranNo, vrt.wAgentCodeIn FROM arch.vwRollTran AS vrt
		), 
		cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wBorrower, wCustomerRid FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wBorrower, wCustomerRid FROM arch.vwIOUTran AS vit
		),
		cteAllChipTran AS (
		  SELECT wAgentCodeIn, wDepositor, wCustomerRid FROM dbo.eChipTran AS ect
		  UNION ALL
		  SELECT wAgentCodeIn, wDepositor, wCustomerRid FROM arch.vwChipTran AS vct
		),
		cteAllCapitalTran AS (
		  SELECT wAgentCodeIn, wDepositor, wCustomerRid FROM dbo.eCapitalTran AS ect
		  UNION ALL
		  SELECT wAgentCodeIn, wDepositor, wCustomerRid FROM arch.vwCapitalTran AS vct
		),
		cteAllCustWinLossTran AS (
		  SELECT wCustName, wRollTranNo, wCustomerRid FROM dbo.eCustWinLossTran AS ecwlt
		  UNION ALL
		  SELECT wCustName, wRollTranNo, wCustomerRid FROM arch.vwCustWinLossTran AS vcwlt
		),
		TmpCust as (
			 SELECT wAgentCodeIn as wAgentCodeIn, wBorrower as wCustCName from cteAllIOUTran
				Where isnull(wCustomerRid,'') ='' and isnull(wBorrower,'') !='' Group by wAgentCodeIn, wBorrower
			 union 
			 select wAgentCodeIn, wDepositor from cteAllChipTran
				Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !='' Group by wAgentCodeIn, wDepositor
			 union 
			 select wAgentCodeIn, wDepositor from cteAllCapitalTran
				Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !='' Group by wAgentCodeIn, wDepositor
			 union 
			 select r.wAgentCodeIn, w.wCustName from cteAllCustWinLossTran w inner join cteAllRollTran r on r.wTranNo=w.wRollTranNo
				Where isnull(w.wCustomerRid,'') ='' and isnull(w.wCustName,'') !='' Group by r.wAgentCodeIn, w.wCustName
		)
	Insert into @sTmpCustNew (wAgentCodeIn, wCustCName)
		Select c.wAgentCodeIn, c.wCustCName 
			From TmpCust c
			Left join (Select max(RowID) as wCustomeRid, wAgentCodeIn, wCustCName From dbo.mCustomer Group by wAgentCodeIn, wCustCName) mc 
				on mc.wAgentCodeIn = c.wAgentCodeIn And mc.wCustCName = c.wCustCName
			Where mc.wCustomeRid is null
		Group by c.wAgentCodeIn, c.wCustCName
	-------------------------------------------------------------------------------------------
	if (@pPreview ='N') begin
		declare @sCurrDateTime datetime = GETDATE();
		-- Update mCustomer Record
		Update c Set c.wStatus=t.wStatus, c.wUpdBy=1000000001, c.wUpdDt=@sCurrDateTime
			From dbo.mCustomer c inner join @sTmpCust t on t.wRID=c.RowID
			Where t.wStatus='A'
		-- Add mCustomer Record		
		Declare @sRecCount int, @sRID bigint, @sStartRID bigint, @sCompNoMain int, @sCageCodeIn varchar(14)
		SET @sCompNoMain = 10
		Select @sCageCodeIn = wCageCodeIn From dbo.mCage Where wCompNo= @sCompNoMain;
		---
		Select @sRecCount = count(*)+1 From @sTmpCustNew
		EXEC dbo.spaGetRowID @sCompNoMain, 'mCustomer', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		--- 
		Insert into dbo.mCustomer
				(RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName, wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY c.wAgentCodeIn)), 
				   @sCompNoMain, @sCageCodeIn, c.wAgentCodeIn, c.wCustCName, null, null, null, null, 'A', 'CHIP', 1000000001, @sCurrDateTime, null, null
			From @sTmpCustNew c
	end
	-------------------------------------------------------------------------------------------
	Select * from @sTmpCust Where wStatus='A' Order by wAgentCodeIn, wCustCName, wStatus
	Select * from @sTmpCustNew Order by wAgentCodeIn, wCustCName

	--------------------------------------------------------------------------------------------
	/*
		select m.RowID, c.wCustomerRid, r.wAgentCodeIn, * from eCustWinLossTran c 
			inner join eRollTran r on c.wRollTranNo=r.wTranNo
			Left Join mCustomer m on m.wAgentCodeIn=r.wAgentCodeIn and m.wCustCName=c.wCustName
			Where wCustName !='' and wCustomerRid is null order by c.wdate desc
		select * from mCustomer where wCustCName ='張宇涵'
		------------------------------
		select 'eiouTran', count(*) from eioutran Where isnull(wCustomerRid,'') ='' and isnull(wBorrower,'') !=''
		select 'eChipTran', count(*) from eChipTran Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !=''
		select 'eCapitalTran', count(*) from eCapitalTran Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !=''
		select 'eSpecialIOUTran', count(*) from eSpecialIOUTran Where isnull(wCustomerRid,'') ='' 
		select 'eCustWinLossTran', count(*) from eCustWinLossTran c inner join eRollTran r on r.wTranNo=c.wRollTranNo 
			Where isnull(wCustomerRid,'') ='' and isnull(wCustName,'') !='' And r.RowId is not null
		------------------------------
		;With TmpCust as 
			(select wAgentCodeIn as wAgentCodeIn, wBorrower as wCustCName from eioutran 
				Where isnull(wCustomerRid,'') ='' and isnull(wBorrower,'') !='' Group by wAgentCodeIn, wBorrower
			 union 
			 select wAgentCodeIn, wDepositor from eChipTran 
				Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !='' Group by wAgentCodeIn, wDepositor
			 union 
			 select wAgentCodeIn, wDepositor from eCapitalTran 
				Where isnull(wCustomerRid,'') ='' and isnull(wDepositor,'') !='' Group by wAgentCodeIn, wDepositor
			 union 
			 select wAgentCodeIn, wCustName from eCustWinLossTran w inner join eRollTran r on r.wTranNo=w.wRollTranNo
				Where isnull(wCustomerRid,'') ='' and isnull(wCustName,'') !='' Group by wAgentCodeIn, wCustName
			)
		Select c.*, mc.wCustomeRid from TmpCust c
			Left join (Select max(RowID) as wCustomeRid, wAgentCodeIn, wCustCName From mCustomer Group by wAgentCodeIn, wCustCName) mc 
			on mc.wAgentCodeIn = c.wAgentCodeIn And mc.wCustCName = c.wCustCName
			Where mc.wCustomeRid is null
	*/
END







GO
