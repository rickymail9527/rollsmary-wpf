SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUPenalty_Grp]
(
	/*	
		exec spqGetIOUPenalty_Grp '1000010016', null, null, 'Y','IOU', 'macau'
		exec spqGetIOUPenalty_Grp '7000013892', null, null, 'N','IOU', 'macau'
		exec spqGetIOUPenalty_Grp '7000013892', 7000023122, null, 'Y','IOU', 'macau'
		exec spqGetIOUPenalty_Grp '', null, 1000417774, 'N', 'IOU', 'macau'
		exec spqGetIOUPenalty_Grp '1000010180', null, null, 'Y','', 'macau'
	*/
	@pAgentCodeIn AS varchar(14) = '',
	@pIOURid as bigint = null,
	@pPenaltyRID as bigint = null,
	@pOutStandOnly as varchar(1) = 'Y',
	@pMType as VARCHAR(5) = 'IOU',
	@pLocation as VARCHAR(50)=''
)
AS
BEGIN

	 --use for generate class mode at wcf
	--Declare @sIOUList Table
 --   (
	--	wAgentCodeIn varchar(14),
	--	wAgentCode nvarchar(20),
	--	wCompNo int,
	--	wCompCName nvarchar(30),
	--	wIOURid BIGINT,
	--	wRefNo nvarchar(15),
	--	wCurrCode varchar(3),
	--	wOutstandAmt NUMERIC(18,4),
	--	wOutstandAmtHKD NUMERIC(18,4)
	--  wCageCName NVARCHAR(30)           
 --   );
	--SELECT * FROM @sIOUList
	--return;


	-- SHR_MODE ----------------------------------------------------------------
	Declare @sDefaultMainCompNo int, @sLocationGrp varchar(15)
	Declare @sYearMth varchar(6)
	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int
    )         
	
	SET @sLocationGrp = (Select top 1 wLocationGrp From mCompany Where wLocation = @pLocation)
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, @sLocationGrp)
	Select @sYearMth=wYear+wMonth from mSettlePeriod s
		inner Join (Select wDate from eCompShift Where wCompNo=@sDefaultMainCompNo And wComplete=0) f
		on f.wDate Between s.wStartDate And s.wEndDate And s.wCompNo=@sDefaultMainCompNo
	--
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn, wLvlAgentCodeIn, wShareLevel FROM dbo.fnGetLevelListWithFilter(null, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList
			Select wAgentCodeIn, wLvlAgentCodeIn, wShareLevel from mAgentLevel v 
        			Where (@pAgentCodeIn = '' Or (@pAgentCodeIn != ''  And wLvlAgentCodeIn = @pAgentCodeIn))	
							And v.wExpireYearMth='' And v.wAgentCodeIn=v.wLvlAgentCodeIn
	END
    --PRINT @sYearMth;
    --SELECT * FROM #sAgentCodeIn;
    --RETURN;	
    ----------------------------------------------------------------------------

	----------------------------------------------------------------------------
	if (@pPenaltyRID is not null) begin
		Select @pIOURid= wIOURid, @pAgentCodeIn = wAgentCodeIn
			From eIOUPenalty Where RowID = @pPenaltyRID
--Select wIOURid From eIOUPenalty Where RowID = @pPenaltyRID
	end
	else begin
		Set @pIOURid = isnull(@pIOURid, 0)
	end 

	-----------------------------------------------------------------------------
	-- Remark: if location is macau, then need to include foreign Penalty (in HKD)
	Select ip.wAgentCodeIn, ip.wAgentCode, isnull(c.wCompNo,0) as wCompNo, c.wCName as wCompCName, isnull(ip.wIOURid,0) as wIOURid, 
			wRefNo = CASE ip.wMType 
						WHEN 'IOU' THEN isnull(i.wRefNo,'')
						WHEN 'F' THEN isnull(siou.wRefNo,'')
						WHEN 'Y' THEN isnull(siou.wRefNo,'')
					END, 
			ip.wCurrCode,
			wOutstandAmt = sum((isnull(ip.wOutstandAmt,0))),
			wOutstandAmtHKD = sum(isnull(ip.wOutstandAmtHKD, ip.wOutstandAmt)),
			mcg.wCName AS wCageCName
			--wOutstandAmtHKD = sum((CASE WHEN c.wLocation=@pLocation And ip.wMType = 'IOU' THEN isnull(ip.wOutstandAmt,0) ELSE isnull(ip.wOutstandAmtHKD,0) END))
		From vwIOUPenalty ip
			inner join #sTmpLevelList v on v.wAgentCodeIn=ip.wAgentCodeIn
			Left Join eIOUTran i on i.RowID = ip.wIOURid
			LEFT JOIN eSpecialIOUTran siou ON siou.RowID = ip.wIOURid
			Left Join mCompany c on c.wCompNo = ISNULL(i.wCompNo, siou.wCompNo)
			LEFT JOIN dbo.mCage mcg ON mcg.wCageCodeIn = ISNULL(i.wCageCodeIn,siou.wCageCodeIn)
		Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1
			And (@pOutStandOnly = 'N' Or (@pOutStandOnly = 'Y' And ip.wStatus = 'O'))
			--And ip.wAgentCodeIn = @pAgentCodeIn
			And (@pIOURid=0 or (@pIOURid != 0 And ip.wIOURid = @pIOURid))
			--And (@pLocation =''  or c.wLocation =@pLocation)
			And (@pLocation In ('', 'macau') or c.wLocation =@pLocation)
			And ip.wMType = @pMType
		Group by ip.wAgentCodeIn, ip.wAgentCode, c.wCompNo, c.wCName, c.wSortSeq, isnull(ip.wIOURid,0), isnull(i.wRefNo,''), isnull(siou.wRefNo,''), ip.wMType,ip.wCurrCode,mcg.wCName
		Having sum(isnull(ip.wOutstandamt,0)) <> 0
		Order by ip.wAgentCodeIn, ip.wAgentCode, c.wSortSeq, isnull(i.wRefNo,'')

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END




GO
