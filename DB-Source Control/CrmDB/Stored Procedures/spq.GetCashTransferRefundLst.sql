SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashTransferRefundLst] 
    (
      @pRefNo VARCHAR(30),
	  @pInAgentCodeIn NVARCHAR(50),
	  @pOutAgentCodeIn NVARCHAR(50),
	  @pCrtFmDate DATE,
	  @pCrtToDate DATE,
	  @pCashTransferRefNo VARCHAR(30),
	  @pTransferFmDate DATE,
	  @pTransferToDate DATE,
	  @pStatus VARCHAR(1),    
	  @pInCounterRid BIGINT,
	  @pRefundCounterRid BIGINT,   
	  @pPageNum INT ,
      @pPageSize INT
    )
AS
    BEGIN
        SET NOCOUNT ON;

		DECLARE
		  @sRefNo VARCHAR(30) = ISNULL(@pRefNo,''),
		  @sInAgentCodeIn VARCHAR(14) = '',
		  @sOutAgentCodeIn VARCHAR(14) = '',
		  @sCrtFmDate DATE = @pCrtFmDate,
		  @sCrtToDate DATE = @pCrtToDate,
		  @sCashTransferRefNo VARCHAR(30) = ISNULL(@pCashTransferRefNo,''),
		  @sTransferFmDate DATE = @pTransferFmDate,
		  @sTransferToDate DATE = @pTransferToDate,
		  @sStatus VARCHAR(1) = ISNULL(@pStatus, ''),
		  @sInCounterRid BIGINT = ISNULL(@pInCounterRid,0),
		  @sRefundCounterRid BIGINT = ISNULL(@pRefundCounterRid,0)


		  IF (ISNULL(@pInAgentCodeIn, '') <> '')
		  BEGIN
		      SELECT @sInAgentCodeIn = ma.wAgentCodeIn FROM RollsMary.dbo.mAgent AS ma
			  WHERE (ma.wAgentCode = @pInAgentCodeIn Or ma.wAgentCode_Old = @pInAgentCodeIn Or ma.wAgentCode_Src = @pInAgentCodeIn Or ma.wAgentCode_Display = @pInAgentCodeIn)
			  AND ma.wType = 'Agent'
			  AND ma.wStatus <> 'T'

			  IF @sInAgentCodeIn = ''
				BEGIN
					SET @sInAgentCodeIn = NULL
				END
		  END

		  IF (ISNULL(@pOutAgentCodeIn, '') <> '')
		  BEGIN
		      SELECT @sOutAgentCodeIn = ma.wAgentCodeIn FROM RollsMary.dbo.mAgent AS ma
			  WHERE (ma.wAgentCode = @pOutAgentCodeIn Or ma.wAgentCode_Old = @pOutAgentCodeIn Or ma.wAgentCode_Src = @pOutAgentCodeIn Or ma.wAgentCode_Display = @pOutAgentCodeIn)
			  AND ma.wType IN ('Agent', 'Store')
			  AND ma.wStatus <> 'T'

			  IF @sOutAgentCodeIn = ''
				BEGIN SET @sOutAgentCodeIn = NULL
			  END	
		  END

		;WITH tResult AS  (
			SELECT  ctf.RowID,
					ctf.wRefNo,
					ctf.wRefRID,
					ctf.wInAgentCodeIn,
					ctf.wOutAgentCodeIn,
					ctf.wCurrCode,
					ctf.wAmount,
					ctf.wType,
					ctf.wRemark,
					ctf.wStatus,
					ctf.wTransferGUID,
					ctf.wCrtBy,
					ctf.wCrtDt,
					ctf.wUpdBy,
					ctf.wUpdDt,
					ma.wAgentCode_Display AS wInAgentCode_Display,
					ma.wCName AS wInCName,
					ma2.wAgentCode_Display AS wOutAgentCode_Display,
					ma2.wCName AS wOutCName,
					mu.wCName AS wCrtByCName,
					mu2.wCName AS wUpdByCName, 
					ect.wRefNo AS wCashTransferRefNo,
					ect.wTranDt AS wDebitDt,
					msc2.wName AS wInCounter,
					ISNULL(msc.wName,'') AS wRefundCounter,
					ctf.wCancelReason
			FROM    dbo.eCashTransferRefund ctf
			INNER JOIN dbo.eCashTransfer ect
			ON ctf.wRefRID = ect.RowID
			INNER JOIN RollsMary.dbo.mAgent ma
			ON ctf.wInAgentCodeIn = ma.wAgentCodeIn
			INNER JOIN RollsMary.dbo.mAgent ma2
			ON ctf.wOutAgentCodeIn = ma2.wAgentCodeIn
			LEFT JOIN RollsMary.dbo.mUsr mu
			ON ctf.wCrtBy = mu.RowID
			LEFT JOIN RollsMary.dbo.mUsr mu2
			ON ctf.wUpdBy = mu2.RowID
			LEFT JOIN crm.dbo.mServiceCounter msc
			ON ctf.wCounterRid = msc.RowID
			LEFT JOIN crm.dbo.mServiceCounter msc2
			ON ect.wInCounterRid = msc2.RowID
			WHERE   (@sRefNo = '' OR ctf.wRefNo = @sRefNo)
			AND (@sCashTransferRefNo = '' OR ect.wRefNo = @sCashTransferRefNo)
			AND (@sInAgentCodeIn = '' OR ctf.wInAgentCodeIn = @sInAgentCodeIn)
			AND (@sOutAgentCodeIn = '' OR ctf.wOutAgentCodeIn = @sOutAgentCodeIn) 
			AND (@sStatus = '' OR ctf.wStatus = @sStatus) 
			AND (@sCrtFmDate IS NULL OR ctf.wCrtDt >= @sCrtFmDate)
			AND (@sCrtToDate IS NULL OR ctf.wCrtDt <= @sCrtToDate)
			AND (@sTransferFmDate IS NULL OR ect.wCrtDt >= @sTransferFmDate)
			AND (@sTransferToDate IS NULL OR ect.wCrtDt <= @sTransferToDate)
			AND (@sInCounterRid = 0 OR ect.wInCounterRid = @sInCounterRid)
			AND (@sRefundCounterRid = 0 OR ctf.wCounterRid = @sRefundCounterRid)
		),tCount AS ( SELECT   wRecordCount = COUNT(1)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY tResult.wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
		FETCH NEXT @pPageSize ROWS ONLY;


    END;






GO
