SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
Create PROCEDURE [spq].[GetCashTransferRefund] 
    (
      @pRefNo VARCHAR(30),
	  @pInAgentCodeIn VARCHAR(14),
	  @pOutAgentCodeIn VARCHAR(14),
	  @pCrtFmDate DATE,
	  @pCrtToDate DATE,
	  @pCashTransferRefNo VARCHAR(30),
	  @pTransferFmDate DATE,
	  @pTransferToDate DATE,
	  @pStatus VARCHAR(1)  
    )
AS
    BEGIN
        SET NOCOUNT ON;

		DECLARE
		  @sRefNo VARCHAR(30) = ISNULL(@pRefNo,''),
		  @sInAgentCodeIn VARCHAR(14) = ISNULL(@pInAgentCodeIn,''),
		  @sOutAgentCodeIn VARCHAR(14) = ISNULL(@pOutAgentCodeIn,''),
		  @sCrtFmDate DATE = @pCrtFmDate,
		  @sCrtToDate DATE = @pCrtToDate,
		  @sCashTransferRefNo VARCHAR(30) = ISNULL(@pCashTransferRefNo,''),
		  @sTransferFmDate DATE = @pTransferFmDate,
		  @sTransferToDate DATE = @pTransferToDate,
		  @sStatus VARCHAR(1) = ISNULL(@pStatus, '')
		  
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
                ctf.wCashTransferStatus,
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
				ect.wRefNo AS wCashTransferRefNo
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
        WHERE   (@sRefNo = '' OR ctf.wRefNo = @sRefNo)
		AND (@sCashTransferRefNo = '' OR ect.wRefNo = @sCashTransferRefNo)
		AND (@sInAgentCodeIn = '' OR ctf.wInAgentCodeIn = @sInAgentCodeIn)
		AND (@sOutAgentCodeIn = '' OR ctf.wOutAgentCodeIn = @sOutAgentCodeIn) 
		AND (@sStatus = '' OR ctf.wStatus = @sStatus) 
		AND (@sCrtFmDate IS NULL OR ctf.wCrtDt >= @sCrtFmDate)
		AND (@sCrtToDate IS NULL OR ctf.wCrtDt <= @sCrtToDate)
		AND (@sTransferFmDate IS NULL OR ect.wCrtDt >= @sTransferFmDate)
		AND (@sTransferToDate IS NULL OR ect.wCrtDt <= @sTransferToDate)


    END;



GO
