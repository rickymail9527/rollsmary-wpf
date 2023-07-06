SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[SCM_GetTelebetTranInfo]
(/*
  版面:WebAPI-> SCM
	OP#15556  [SCM] 入場記錄加入資料  

	EXEC [apiGet].[SCM_GetTelebetTranInfo] '100002','V1'
	EXEC [apiGet].[SCM_GetTelebetTranInfo] '100002','V2'
*/
	@pSessionID BIGINT,--eBPlayTran.wTelebetSessionID
	@pVersion VARCHAR(5) --V1/V2  (V1=電投,  V2=好e投)
	)
AS
BEGIN
	--DBML
	/*
	DECLARE @sRtn AS TABLE (
		wSessionID BIGINT,
		wVersion  VARCHAR(5),
		wType  varchar(5),--MAIN/DTL,  MAIN=取wRatio,wRealCapital 實際本金, DTL取wRefNo
		wRatio  numeric(18,4),
		wRealCapital numeric(18,4),
		wRefNo  VARCHAR(50));

		select *  from @sRtn
		RETURN;
		*/

	CREATE TABLE #sRtn (
		wSessionID BIGINT,
		wVersion  VARCHAR(5),
		wType  varchar(5),--MAIN/DTL,  MAIN=取wRatio,wRealCapital 實際本金, DTL取wRefNo
		wRatio  numeric(18,4),
		wRealCapital numeric(18,4),
		wRefNo  VARCHAR(50)
	);

	DECLARE @sRatio   numeric(18,4),
			@sRealCapital  numeric(18,4),
			@sAgentCodeIn  VARCHAR(14);


	--好E投
	IF @pVersion = 'V2'
	BEGIN
		SELECT @sRatio = ett.wRatio
			FROM dbo.eTelebetTran ett
			WHERE ett.wSessionID = @pSessionID
					
		 SELECT  @sRealCapital =  ettd.wAmount * CASE WHEN ISNULL(ett.wRatio,0) = 0 THEN 1 ELSE (ett.wRatio/100) END --實際本金
			   FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
			 ON ettd.wTelebetTranRid = ett.RowID
			WHERE ett.wSessionID = @pSessionID
			AND ettd.wType = 'FUND_IN';


		INSERT INTO #sRtn(wSessionID,wVersion,wType,wRatio,wRealCapital)
		VALUES(@pSessionID,@pVersion,'MAIN',@sRatio,@sRealCapital);

		INSERT INTO #sRtn(wSessionID,wVersion,wType,wRefNo)
		SELECT ett.wSessionID,@pVersion,'DTL',iou.wRefNo
			FROM dbo.eTelebetTran ett 
			INNER JOIN dbo.eTelebetTranDtl ettd
			 ON ettd.wTelebetTranRid = ett.RowID
			INNER JOIN dbo.eIOUTran AS iou 
			ON ettd.wIOUGuid = iou.wGuid AND iou.wTranType IN('CIO','IO','SO','PO') AND iou.wStatus = 'O'
			WHERE ett.wSessionID = @pSessionID  AND ISNULL(ettd.wIOUGuid,'') <> ''
			AND ettd.wType = 'FUND_IN'
			GROUP BY ett.wSessionID,iou.wRefNo;
		
	END
	ELSE
	BEGIN
		--V1 電投
		print('n電投');
		DECLARE @sBPlayTranRID BIGINT,
				@sCapital NUMERIC(18,4),
				@sBPlayRefNo VARCHAR(20);


		SELECT	@sCapital = SUM(ISNULL(mctl.wRolling,0)) 
			FROM dbo.mCustomerTelebetLog mctl
				WHERE mctl.wType IN ( 'BUYCHIP', 'BUYCHIPONCE')
				AND mctl.wRequestStatus = 'S'
				AND mctl.wSessionID = @pSessionID;

		SELECT @sAgentCodeIn = wAgentCodeIn,
			   @sBPlayTranRID = RowID,
			--   @sCapital = wCapital,SESSION ID 的本金改為從mCustomerTelebetLog取
			   @sBPlayRefNo = wRefNo
			FROM dbo.eBPlayTran bt WHERE bt.wTelebetSessionID = @pSessionID;



	   SELECT @sRatio = wRatio
			FROM  dbo.eBPlayTranAgent bta WHERE bta.wBPlayTranRID = @sBPlayTranRID AND bta.wAgentCodeIn = @sAgentCodeIn;

		IF ISNULL(@sRatio,0) = 0
		BEGIN
			SELECT @sRealCapital =  @sCapital;
		END
		ELSE
		BEGIN
			SELECT @sRealCapital = @sRatio/100 * @sCapital;
		END
		INSERT INTO #sRtn(wSessionID,wVersion,wType,wRatio,wRealCapital)
		VALUES(@pSessionID,@pVersion,'MAIN',@sRatio,@sRealCapital);

		INSERT INTO #sRtn(wSessionID,wVersion,wType,wRefNo)
		VALUES (@pSessionID,@pVersion,'DTL',@sBPlayRefNo);		
		INSERT INTO #sRtn(wSessionID,wVersion,wType,wRefNo)
		SELECT @pSessionID,@pVersion,'DTL',iou.wRefNo
		FROM dbo.eIOUTran iou
			WHERE iou.wTelebetSessionID = @pSessionID
				 AND iou.wStatus = 'O'
				AND iou.wIOUType = 'IOU'
				AND iou.wTranType IN('CIO','IO','SO','PO');
	END

  SELECT *  FROM #sRtn WHERE wRefNo IS NOT NULL OR wType = 'MAIN';

  IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	DROP TABLE #sRtn

END

GO
