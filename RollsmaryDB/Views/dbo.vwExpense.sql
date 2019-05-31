SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [dbo].[vwExpense]
AS
Select  ex.*,
		c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq,
		p.wCName as wUpdCName, p.wName as wUpdEName
	From
	(
		Select e.RowID, e.wCompNo, e.wCageCodeIn, 
			   t.wExpTypeRowID, t.wExpTypeCageCodeIn, t.wExpTypeCode, t.wExpTypeCName, t.wExpTypeEName, t.wExpTypeSortNo,
			   e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wExpParentCode,e.wCurrCode,e.wFxRate,				
			   isnull(t.wExpTypeCName,'')+isnull(v1.wL1_CName,'')+isnull(v2.wL2_CName,'')+isnull(v3.wL3_CName,'') as wSrcCName,
			   isnull(t.wExpTypeEName,'')+isnull(v1.wL1_EName,'')+isnull(v2.wL2_EName,'')+isnull(v3.wL3_EName,'') as wSrcEName,
			   (isnull(v1.wL1_CName,'') + 
					(CASE WHEN isnull(v1.wL1_CName,'')<>'' And isnull(v2.wL2_CName,'')<>'' THEN ' - ' ELSE '' END) +
					(CASE WHEN v2.wL2_CName is not null THEN v2.wL2_CName ELSE '' END) +
					(CASE WHEN isnull(v2.wL2_CName,'')<>'' And isnull(v3.wL3_CName,'')<>'' THEN ' - ' ELSE '' END) +
					(CASE WHEN v3.wL3_CName is not null THEN v3.wL3_CName ELSE '' END)) as wExpDesc,
			   Convert(numeric(18,4),e.wPrice) as wPrice, e.wDeductType, e.wStatus, e.wTerminateDate, e.wUpdBy, e.wUpdDt, e.wSortNo, e.wPrtGrp, e.wLevel,
			   wL1_RowID, wL1_CageCodeIn, wL1_ExpCode, wL1_CName, wL1_EName, 
			   wL2_RowID, wL2_CageCodeIn, wL2_ExpCode, wL2_CName, wL2_EName, 
			   wL3_RowID, wL3_CageCodeIn, wL3_ExpCode, wL3_CName, wL3_EName	
		From mExpense e
		Left Join
			(Select RowID as wExpTypeRowID, wCompNo as wExpTypeCompNo, wCageCodeIn as wExpTypeCageCodeIn, wExpCode as wExpTypeCode, 
			    wCName as wExpTypeCName, wEName as wExpTypeEName, wSortNo as wExpTypeSortNo
			 From mExpense Where wLevel = 0 And wType ='TYPE') t 
			 on t.wExpTypeCompNo = e.wCompNo And t.wExpTypeCode = e.wExpTypeCode 
		Left Join
			(Select RowID as wL1_RowID, wCompNo as wL1_CompNo, wCageCodeIn as wL1_CageCodeIn, wExpCode as wL1_ExpCode, 
					wExpParentCode as wL1_ExpParentCode, wCName as wL1_CName, wEName as wL1_EName, wPrice as wL1_Price, wDeductType as wL1_DeductType, 
					wStatus as wL1_Status, wTerminateDate as wL1_TerminateDate, wUpdBy as wL1_UpdBy, wUpdDt as wL1_UpdDt, wSortNo as wL1_SortNo,
					wPrtGrp as wL1_PrtGrp
			 From mExpense Where wLevel = 1 And wType ='TARGET') v1 
			 on v1.wL1_CompNo = e.wCompNo And v1.wL1_ExpCode = e.wExpTargetCode
		Left Join
			 (Select RowID as wL2_RowID, wCompNo as wL2_CompNo, wCageCodeIn as wL2_CageCodeIn, wExpCode as wL2_ExpCode, 
					wExpParentCode as wL2_ExpParentCode, wCName as wL2_CName, wEName as wL2_EName, wPrice as wL2_Price, wDeductType as wL2_DeductType, 
					wStatus as wL2_Status, wTerminateDate as wL2_TerminateDate, wUpdBy as wL2_UpdBy, wUpdDt as wL2_UpdDt, wSortNo as wL2_SortNo,
					wPrtGrp as wL2_PrtGrp
			 From mExpense Where wLevel = 2 And wType ='EXPITEM') v2 
			 on v2.wL2_CompNo = e.wCompNo And v2.wL2_ExpCode = e.wExpCode
		Left Join
			 (Select RowID as wL3_RowID, wCompNo as wL3_CompNo, wCageCodeIn as wL3_CageCodeIn, wExpCode as wL3_ExpCode, 
					wExpParentCode as wL3_ExpParentCode, wCName as wL3_CName, wEName as wL3_EName, wPrice as wL3_Price, wDeductType as wL3_DeductType, 
					wStatus as wL3_Status, wTerminateDate as wL3_TerminateDate, wUpdBy as wL3_UpdBy, wUpdDt as wL3_UpdDt, wSortNo as wL3_SortNo,
					wPrtGrp as wL3_PrtGrp
			 From mExpense Where wLevel = 3 And wType ='EXPITEM') v3 
			 on v3.wL3_CompNo = e.wCompNo And v3.wL3_ExpCode = e.wExpSubCode1
			 
		Where wType='EXP'
	) AS ex
	Left Join mCompany c on c.wCompNo = ex.wCompNo
	Left Join mUsr p on p.RowId = ex.wUpdBy 
	Where ex.wExpCode is not null














GO
