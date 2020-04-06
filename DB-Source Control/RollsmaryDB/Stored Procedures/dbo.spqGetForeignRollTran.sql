SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetForeignRollTran]
(	
	/*
		-- first add (在場 OperateTran)
			exec dbo.spqGetOperateRollTran '', ''
			exec dbo.spqGetOperateRollTran '1000010283', ''
		-- have RollTranNo, already selected by eOperateTranDtl, show all 加彩detail
			exec dbo.spqGetOperateRollTran '', '2300192483'
	*/
	@pAgentCodeIn varchar(14),
	@pRollTranNo varchar(14)	-- if RollTranNo != '', means it selected by eOperateTranDtl, then show need to return all 加彩Detail
)
AS
BEGIN
	SET NOCOUNT ON	
    ----------------------------------------------------------------------------------------------------------------------
	IF @pRollTranNo = '' BEGIN		-- select RollTran at first add (在場 ForeignTran)
		;With TmpRollTran as (
			Select wTranNo From eRollTran
			 
				Where (isnull(wIsOperateTran,'') ='Y' or wCardCode ='Y') 
					And isnull(wStatus, '') <> 'C' And isnull(wStatus_Place,'') <> 'C'
					And (@pAgentcodeIn = '' Or wAgentCodeIn = @pAgentCodeIn)
					And wTranNo Not In (Select wRollTranNo From eForeignTranDtl)
		)
		,TmpRollRefNo as (
			select ertdi.wTranNo, ertdi.wIOURefNo
			From  eRollTranDtl rd  				
			INNER join TmprollTran r on r.wTranNo = rd.wTranNo
		    LEFT JOIN dbo.eRollTranDtlIOU ertdi  ON rd.RowID=ertdi.wReferRID
			Where wSetType = 'KEY' And isnull(ertdi.wIOURefNo,'') != ''
		)
		,TmpRollCapital as (
			select ertdi.wTranNo, sum(isnull(wRolling,0)) as wCapitalAmt, 
				(SELECT wIOURefNo + ', ' FROM TmpRollRefNo WHERE wTranNo = ertdi.wTranNo FOR XML PATH('')) as wIOURefNo
			From dbo.eRollTranDtlIOU ertdi 
			INNER JOIN eRollTranDtl rd ON rd.RowID=ertdi.wReferRID		
			 inner join TmprollTran r on r.wTranNo = rd.wTranNo
			Where wSetType = 'KEY'
			Group by ertdi.wTranNo
		)
		Select r.wCompNo, c.wCName as wCompCName, 
			   r.wInDateTime as wRollDateTime, r.wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, isnull(r.wAgentStaffName, '') as wAgentStaffName, 
			   isnull(rd.wCapitalAmt ,0) as wCapitalAmt, isnull(rd.wIOURefNo,'') as wIOURefNo, r.wTranNo as wRollTranNo 
			From eRollTran r	
			inner join TmpRollTran rt on rt.wTranNo = r.wTranNo
			inner join TmpRollCapital rd on rd.wTranNo = r.wTranNo
			inner join mAgent a on a.wAgentCodeIn = r.wAgentCodeIn
			inner join mCompany c on c.wCompNo = r.wCompNo
			Order by c.wSortSeq, r.wInDateTime desc
	END 
	ELSE BEGIN			--- have RollTranNo, already selected by eForeignTranDtl, show all 加彩detail
		;With TmpRollTran as (
			Select wAgentCodeIn, wTranNo From eRollTran 
				Where (wIsOperateTran ='Y' or wCardCode ='Y') 
					And wTranNo = @pRollTranNo
					-- And wTranNo In (Select wRollTranNo From eForeignTranDtl)
		)
		,TmpRollCapital as (
			select rd.RowID, rd.wTranNo, r.wAgentCodeIn, isnull(wRolling,0) as wCapitalAmt, isnull(ertdi.wIOURefNo,'') as wIOURefNo
			FROM   eRollTranDtl rd  			
			INNER join TmprollTran r on r.wTranNo = rd.wTranNo
			left JOIN   dbo.eRollTranDtlIOU ertdi  ON rd.RowID=ertdi.wReferRID	
			Where wSetType = 'KEY'
		)
		Select r.wCompNo, c.wCName as wCompCName, 
			   r.wInDateTime as wRollDateTime, r.wAgentCodeIn, a.wAgentCode_Display, a.wCName as wAgentCName, isnull(r.wAgentStaffName, '') as wAgentStaffName, 
			   isnull(rd.wCapitalAmt ,0) as wCapitalAmt, isnull(rd.wIOURefNo,'') as wIOURefNo, r.wTranNo as wRollTranNo 
			From eRollTran r
			inner join TmpRollTran rt on rt.wTranNo = r.wTranNo
			inner join TmpRollCapital rd on rd.wTranNo = r.wTranNo
			inner join mAgent a on a.wAgentCodeIn = r.wAgentCodeIn
			inner join mCompany c on c.wCompNo = r.wCompNo
		Order by c.wSortSeq, r.wInDateTime desc
	END
END









GO
