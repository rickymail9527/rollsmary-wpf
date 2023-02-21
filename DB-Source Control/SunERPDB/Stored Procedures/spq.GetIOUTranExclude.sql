SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetIOUTranExclude]
    (
			@pIOUTranExcludeRID BIGINT,
			@pAgentCodeIn VARCHAR(14),
			@pRefNo  VARCHAR(15),
            @pStartDatetime DATETIME2(7),
			@pEndDatetime DATETIME2(7),
			@pRecStatus VARCHAR(1)
    )
AS

    BEGIN	  

		;WITH cteAllIOUTran AS (
				  SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
					wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wBPlayRefNo, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
					eit.wSourceCurrCode, eit.wSourceFxRate
					FROM RollsMary.dbo.eIOUTran AS eit
				  UNION ALL
				  SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
					wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wBPlayRefNo, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
					vit.wSourceCurrCode, vit.wSourceFxRate
					FROM RollsMary.arch.vwIOUTran AS vit
			),cteAllSpecialIOUTran AS (
				SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
				wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wType, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus,
				esit.wSourceCurrCode,esit.wSourceFxRate
				FROM RollsMary.dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCompNo, wCageCodeIn, wCustomerRid, wCurDateTime, wCheckOutDateTime, wRefNo, wIOUType,
				wConditionType, wCurrCode, wTranType, wAmount, wTotSetAmt, wType, wCreditDay, wRateType, wFxRate, wIsVoid, wStatus ,
				vsit.wSourceCurrCode, vsit.wSourceFxRate
				FROM RollsMary.arch.vwSpecialIOUTran AS vsit
			), cteIOUTran AS (
			SELECT   wRefNo,wCurrCode,wAmount,wTranType,wStatus,wIsVoid,wCurDateTime
			FROM cteAllIOUTran iou
			WHERE RIGHT(iou.wTranType, 1) = 'O' 
					AND	ISNULL(iou.wIsVoid,'N') = 'N'    
			UNION all
			SELECT TOP 100  wRefNo,wCurrCode,wAmount,wTranType,wStatus,wIsVoid ,wCurDateTime
			FROM cteAllSpecialIOUTran siou
			WHERE  siou.wType In ('F','Y')
					AND siou.wTranType IN ('SO','IO','CIO')	
		)
		SELECT ite.RowID IOUTranExcludeRID,
               ite.AgentCodeIn,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wAgentCode as AgentCode,
			   ma.wAgentCode_Old AS AgentCode_Old,
               ite.RefNo,
               ite.RefRid,
			   eiout.wCurrCode AS CurrCode,
			   eiout.wAmount/10000 AS Amount,
               ite.Amount/10000 AS ExcludeAmount,
               ite.Remark,
               ite.RecStatus,
               ite.CrtTimestamp,
               ite.UpdBy,
			   ISNULL(mu.wCName,'') AS UpdByName, 
               ite.UpdDT
		FROM  dbo.IOUTranExclude AS  ite
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=ite.AgentCodeIn
		INNER JOIN cteIOUTran eiout ON eiout.wRefNo=ite.RefNo
		 LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ite.UpdBy
		WHERE 	
		(ite.RowID=@pIOUTranExcludeRID OR ISNULL(@pIOUTranExcludeRID,0)=0) AND 
		(ite.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')='') AND 
	 	(ite.RefNo=@pRefNo OR ISNULL(@pRefNo,'')='') AND
        (eiout.wCurDateTime >@pStartDatetime OR ISNULL(@pStartDatetime,'')='') AND 
	    (eiout.wCurDateTime <@pEndDatetime OR ISNULL(@pEndDatetime,'')='')  AND
        (ite.RecStatus=@pRecStatus OR ISNULL(@pRecStatus,'')='')
	--	AND eiout.wStatus = 'O'  





    END;

GO
