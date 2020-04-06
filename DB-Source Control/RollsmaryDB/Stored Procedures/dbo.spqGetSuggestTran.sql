SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetSuggestTran]
  (
  @pType		VARCHAR(3),
  @pFDate		DATETIME,
  @pTDate		DATETIME,
  @pFAgentCode	NVARCHAR(20),
  @pTAgentCode	NVARCHAR(20),
  @pCompNo		INT,
  @pCageCodeIn 	varchar(14),
  @pLocation	NVARCHAR(20),
  @pAgentCodeIn varchar(14),
  @pRemark		NVARCHAR(500),
  @pLineGrp 	nvarchar(10)
  )
  AS
  BEGIN
  	DECLARE @sCount				INT
	DECLARE @sRowID				BIGINT
	DECLARE @sTranNoRowID		BIGINT
	DECLARE @sTranNo varchar(14)
	DECLARE @sSyncQ_Filter		NVARCHAR(MAX)
	DECLARE @sSyncQ_LastUpdDt	DATETIME
	
	IF @pType = 'ADD'
	BEGIN
		IF RTRIM(@pRemark) <> ''
		BEGIN
			EXEC [spaGetRowID] @pCompNo,'eSuggestTran',0,@sRowID OUTPUT

			INSERT INTO  eSuggestTran(RowID, wCompNo, wCageCodeIn, wLocation, wCurDateTime, wAgentCodeIn, wRemark)
			SELECT @sRowID,@pCompNo,@pCageCodeIn,@pLocation ,GETDATE(),@pAgentCodeIn ,@pRemark 

			--Add SynQ, not in used anymore
			--SET @sSyncQ_Filter = 'wCompNo=' + CONVERT(NVARCHAR,@pCompNo) + ' And ' +
			--+ ' wTranNo=' + CONVERT(NVARCHAR,@sTranNo) 
			--SET @sSyncQ_LastUpdDt = getdate();
			
			--EXEC spaInsertSyncQ @pCompNo, 'eSuggestTran', @sSyncQ_Filter , 0, 0, @sSyncQ_LastUpdDt;
		END
	END
	
	IF @pFAgentCode = ''
	BEGIN
		SET @pFAgentCode = (SELECT MIN(wAgentCode) FROM mAgent)
	END
	IF @pTAgentCode = ''
	BEGIN
		SET @pTAgentCode = (SELECT MAX(wAgentCode) FROM mAgent)
	END

	SELECT     a.RowID, a.wCompNo, a.wCageCodeIn,wAgentCode,wCName ,wEName ,wLocation, wCurDateTime, a.wAgentCodeIn, a.wRemark
	FROM         eSuggestTran a LEFT JOIN mAgent b ON a.wAgentCodeIn = b.wAgentCodeIn 
	WHERE wCurDateTime BETWEEN @pFDate AND @pTDate 
	AND wAgentCode BETWEEN @pFAgentCode AND @pTAgentCode
	AND (@pLocation IS NULL OR wLocation = @pLocation ) AND a.wCompNo = @pCompNo 
	
  END



GO
