
CREATE PROCEDURE [CRMspq].[GetGiftDtlLst]
	-- exec CRMspq.GetGiftDtlLst 10000000010002,10000000010001, '', '', 'Y'    -- For Combox Box
	-- exec CRMspq.GetGiftDtlLst 10000000010002,0, '', 'A', 'N'				 -- ALL Active Status only
	-- exec CRMspq.GetGiftDtlLst 0,0, '', 'S', 'N'				 -- ALL Suspend Status only
	-- exec CRMspq.GetGiftDtlLst -1,-1, '', '',  'N'				 -- ALL return
	(
		@pGiftRID BIGINT = 0,
		@pGiftDtlRID BIGINT = 0,		
		@pLineGrp NVARCHAR(10)='',
		@pStatus varchar(1)='',
		@pIncludeRowIDAndActive varchar(1)='N'		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	--dbml
	--declare @sRtnList as table
	--(
	--	wGiftRID		bigint,
	--	wGiftName		nvarchar(100),
	--	wGiftDtlRID		bigint,
	--	wGiftDtlName	nvarchar(100),		
	--	wLineGrp		nvarchar(10),		
	--	wStatus			char(1)			
	--)
	--select * from @sRtnList
	--return 
	

	create table #sRtnList
	(
		wGiftRID		bigint,
		wGiftName		nvarchar(100),
		wGiftDtlRID		bigint,
		wGiftDtlName	nvarchar(100),		
		wLineGrp		nvarchar(10),		
		wStatus			char(1)		
	)

	if (isnull(@pGiftRID,0)<>0 and  isnull(@pGiftDtlRID,0)<>0 and @pIncludeRowIDAndActive='Y')  -- For Combox case
	begin		
		insert into #sRtnList (wGiftRID, wGiftName, wGiftDtlRID, wGiftDtlName,  wLineGrp, wStatus)
		SELECT
			m.wGiftRID,
			g.wName as wGiftName,
			m.RowID as wGiftDtlRID, 
			m.wName as wGiftDtlName, 
			m.wLineGrp, 			
			m.wStatus				
		FROM
			dbo.mCRMGiftDtl m
		INNER JOIN
			dbo.mCRMGift g on g.RowID=m.wGiftRID
		where
			m.wGiftRID =@pGiftRID 
			AND m.RowID =@pGiftDtlRID
			AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)
		union
		SELECT
			m.wGiftRID,
			g.wName as wGiftName,
			m.RowID as wGiftDtlRID, 
			m.wName as wGiftDtlName, 
			m.wLineGrp, 			
			m.wStatus				
		FROM
			dbo.mCRMGiftDtl m
		INNER JOIN
			dbo.mCRMGift g on g.RowID=m.wGiftRID
		where
			m.RowID<>@pGiftDtlRID
			AND m.wGiftRID =@pGiftRID  
			AND m.wStatus='A'
			AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)

	end	
	else
	begin
		insert into #sRtnList (wGiftRID, wGiftName, wGiftDtlRID, wGiftDtlName,  wLineGrp, wStatus)
			SELECT
				m.wGiftRID,
				g.wName as wGiftName,
				m.RowID as wGiftDtlRID, 
				m.wName as wGiftDtlName, 
				m.wLineGrp, 				
				m.wStatus				
			FROM
				dbo.mCRMGiftDtl m
			INNER JOIN
				dbo.mCRMGift g on g.RowID=m.wGiftRID
			where
				(ISNULL(@pGiftRID, 0)=0 or m.wGiftRID=@pGiftRID)
				AND (ISNULL(@pGiftDtlRID, 0)=0 or m.RowID=@pGiftDtlRID)
				AND (isnull(@pStatus,'')='' or m.wStatus=@pStatus)
				AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)

	end
	Select * from #sRtnList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList

END