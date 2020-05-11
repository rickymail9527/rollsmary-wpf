SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckMthEndBPlay]
(
	/*		
		-- Preview
		exec util.spzCheckMthEndBPlay '201602','201603', 'N'
		
		-- Process
		exec util.spzCheckMthEndBPlay '201602','201603', 'Y'

	
	*/
	@pYearMth AS VARCHAR(6),
	@pNextYearMth AS VARCHAR(6),
	@pUpdate AS VARCHAR(1) 
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	

--SELECT * FROM dbo.mRollCombo
--Check eRollTran 無阻 BPlayRefNo 但eRollTranDtlBplay 有 and Update 番
SELECT 'eRollTranMissingBPlayRefNo',er.wTranNo,erdb.wBPlayTranRefNo FROM dbo.eRollTran er INNER JOIN (SELECT wTranNo,wSettleInstantTranNo FROM dbo.eRollTranDtl GROUP BY wTranNo,wSettleInstantTranNo) erd ON er.wTranNo = erd.wTranNo

INNER JOIN dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo

 WHERE ISNULL(wShowType,'') != '' AND wRefNoBPlay ='' AND ISNULL(erd.wSettleInstantTranNo,'') ='' AND er.wPeriodCodeIn LIKE '%' + @pYearMth +'%'
 IF @pUpdate  = 'Y' BEGIN

UPDATE er SET  wRefNoBPlay = erdb.wBPlayTranRefNo FROM dbo.eRollTran er 
INNER JOIN (SELECT wTranNo,wSettleInstantTranNo FROM dbo.eRollTranDtl GROUP BY wTranNo,wSettleInstantTranNo) erd ON er.wTranNo = erd.wTranNo

INNER JOIN dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo

 WHERE ISNULL(wShowType,'') != '' AND wRefNoBPlay ='' AND ISNULL(erd.wSettleInstantTranNo,'') ='' AND er.wPeriodCodeIn LIKE '%' + @pYearMth +'%'

 END 

 --Check eRollTran 有 BPlayRefNo 但eRollTranDtlBplay 無 and Insert 番
SELECT 'eRollTranDtlBplayMissingRecord',er.wTranNo,er.wRefNoBPlay FROM dbo.eRollTran er INNER JOIN (SELECT wTranNo,wSettleInstantTranNo FROM dbo.eRollTranDtl GROUP BY wTranNo,wSettleInstantTranNo) erd ON er.wTranNo = erd.wTranNo

LEFT JOIN dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo

 WHERE ISNULL(wShowType,'') != '' AND wRefNoBPlay !='' AND ISNULL(erd.wSettleInstantTranNo,'') ='' AND er.wPeriodCodeIn LIKE '%' + @pYearMth +'%' AND erdb.RowID IS NULL


 IF @pUpdate = 'Y' BEGIN

 INSERT INTO dbo.eRollTranDtlBPlay
         ( wTranNo ,
           wReferRID ,
           wBPlayTranRefNo ,
           wBPlayTranDtlRID ,
           wUpdBy ,
           wUpdDt
         )

 SELECT er.wTranNo AS wTranNo,erd.RowID AS wReferRID,er.wRefNoBPlay AS wBPlayTranRefNo,ebpd.RowID AS wBPlayTranDtlRID,erd.wUpdBy AS wUpdBy,erd.wUpdDt AS wUpdDt FROM dbo.eRollTran er INNER JOIN dbo.eRollTranDtl erd ON er.wTranNo = erd.wTranNo 
 INNER JOIN dbo.eBPlayTran ebp ON ebp.wRefNo = er.wRefNoBPlay
 INNER JOIN dbo.eBPlayTranDtl ebpd ON ebp.RowID = wBPlayTranRID
 WHERE   erd.wSeqNo = 1 AND ebpd.wSeqNo = 1
 AND wRefNo
 IN
 (
 SELECT er.wRefNoBPlay FROM dbo.eRollTran er INNER JOIN (SELECT wTranNo,wSettleInstantTranNo FROM dbo.eRollTranDtl GROUP BY wTranNo,wSettleInstantTranNo) erd ON er.wTranNo = erd.wTranNo

LEFT JOIN dbo.eRollTranDtlBPlay erdb ON erdb.wTranNo = er.wTranNo

 WHERE ISNULL(wShowType,'') != '' AND wRefNoBPlay !='' AND ISNULL(erd.wSettleInstantTranNo,'') ='' AND er.wPeriodCodeIn LIKE '%' + @pYearMth +'%' AND erdb.RowID IS NULL
 )

 END


 
			SELECT 'CheckBPlay誇月結萛問題',wRefNo,wRollTranYearMth,rdd.wYearMth
			From eBPlayTranSettle bps
					inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					--inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
					inner join eRollTran rt on rt.wTranNo = rd.wTranNo
					INNER JOIN (SELECT wTranNo,MAX(wYear+wMonth) AS wYearMth FROM dbo.eRollTranDtl  GROUP BY wTranNo)rdd ON rt.wTranNo = rdd.wTranNo
				Where (bps.wRollTranYearMth =@pYearMth OR bps.wRollTranYearMth = @pNextYearMth)
						And isnull(bps.wSettleInstantTranNo,'') =''
						AND bps.wType='MTHCOMM'
						And ((ISNULL(rt.wShowType,'')='B' And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						AND wRollTranYearMth != rdd.wYearMth
				Group by wRefNo,wRollTranYearMth,rdd.wYearMth
END




GO
