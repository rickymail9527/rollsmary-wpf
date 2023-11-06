SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentPointExpCredit]
(
	@pAgentCodeIn AS VARCHAR(14)
	
	/*
	版面:查數易->積分概況  
	2019-10-18 10:34 OP#34202 Add消費總額度
	 消費總額度顯示按會籍層級設定的額度顯示:
		非凡股東S02、至尊A04、王者G06 -> 10萬額度
		股東S01 -> 5萬額度
		尊悅-星級G05、尊盈-卓越A03 -> 5萬
    2019-10-23 17:57 OP#34520 消費額度phase1 如果股東, 有欠M100 天, 都會顯示為 0
	2019-11-18 15:30 換用新方法,直接授信Agent的下線,排除其他直接授信或其下線
	2019-11-18 16:00 OP#35063 把現時"欠M100天"把消費總額度的條件清0的條件拿走. (12月31日)後才加回, 如果戶口有 "停M" 這個label, 便需要把 消費總額度的條件清0.
	2019-11-19 11:00 計算欠M100天，改為調用[spq].[GetAgentCreditLabel]
	2019-11-19 15:00 計算欠M100天,加上股東條件
	2019-11-21 17:00 FIX 有停M label，但額度不為0問題
	2020-01-07 14:24 OP#36258 [新會籍] 消費總額度優化 所有戶口, 只要有凍結服務 和 特批凍結服務, 消費總額便會清 : 0
	2020-01-07_18:34:04  G04是星級,額度5萬.

	exec [spq].[GetAgentPointExpCredit] '1000010180'
	*/
)
AS
    BEGIN
	  SET NOCOUNT ON;
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;  	  


	  DECLARE @sAgentAccountType VARCHAR(50),
		       @sExpCreditTotalAmt DECIMAL(18,2) = 0;
      DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now();

	  CREATE TABLE #sData_For_GetAgentCreditLabel(
		wAgentCodeIn VARCHAR(14),
		wLabel NVARCHAR(20),
		wSeq INT,
		wTextColor VARCHAR(20),
		wBGColor VARCHAR(20),
		wTitle NVARCHAR(100)
		);

	   --獲取戶口會員級別		
       SELECT @sAgentAccountType=a.wAccountType  
	      FROM RollsMary.dbo.mAgent a WHERE a.wAgentCodeIn = @pAgentCodeIn

	   IF @sAgentAccountType IN ('S02','A04','G06')
	      SET  @sExpCreditTotalAmt = 100000

	   ELSE IF @sAgentAccountType IN ('S01','G04','G05','A03') 
	      SET @sExpCreditTotalAmt = 50000
       ELSE
	      SET @sExpCreditTotalAmt = 0

	   --2019-11-19 計算欠M100天，改為調用[spq].[GetAgentCreditLabel]
	   INSERT INTO #sData_For_GetAgentCreditLabel(wAgentCodeIn, wLabel, wSeq, wTextColor, wBGColor, wTitle)
	    EXEC [spq].[GetAgentCreditLabel] @pAgentCodeIn

	   --2020-01-07 14:24 OP#36258 [新會籍] 消費總額度優化 所有戶口, 只要有凍結服務 和 特批凍結服務, 消費總額便會清 : 0 
	   IF @sExpCreditTotalAmt > 0 AND EXISTS(SELECT 1 FROM #sData_For_GetAgentCreditLabel WHERE wLabel IN( 'HOLDSERVICE','FREEZE_SERVICE') )   BEGIN  
			  SET @sExpCreditTotalAmt = 0
	   END

	   --2020-01-07 OP#36258 [新會籍] 消費總額度優化，因為凍結服務label已經包括停M和欠M100天和壞帳case,所以以下case去掉
       --IF @sExpCreditTotalAmt > 0  
	   --  AND @sCurDateTime >= '2020-01-01' --2019-11-18 OP#35063,因為老闆特批的關係, 我們需要把現時 "欠M100天" 把消費總額度的條件清0 的條件拿走. (12月31日)後才加回.
	   --  AND EXISTS(SELECT 1 FROM dbo.mAgentBal mab WHERE (ISNULL(mab.wCapitalAmt, 0) + ISNULL(mab.wForeignCapitalAmt, 0)) > 0 AND mab.wAgentCodeIn = @pAgentCodeIn) BEGIN
		  -- --2019-10-23 17:57 OP#34520 消費額度phase1 如果股東, 有欠M100 天, 都會顯示為 0
		  -- IF EXISTS(SELECT 1 FROM #sData_For_GetAgentCreditLabel WHERE wLabel = 'IOU_OVER100DAYS')   BEGIN  
			 -- SET @sExpCreditTotalAmt = 0
		  -- END
	   --END

	   ----2019-11-18 OP#35063,如果戶口有 "停M" 這個label, 便需要把 消費總額度的條件清0.
	   --IF @sExpCreditTotalAmt > 0 AND EXISTS(SELECT ma.wAgentCodeIn FROM mAgent ma 
				--	   INNER JOIN dbo.mAgentExt AS mae ON ma.wAgentCodeIn = mae.wAgentCodeIn
				--	   WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType IN ('AGENT', 'STORE') AND ISNULL(mae.wStopM, 'N') = 'Y') BEGIN
       --SET @sExpCreditTotalAmt = 0
	   --END

      ;WITH cteAgentExpCreditAmt AS ( 
		SELECT @sExpCreditTotalAmt AS ExpCreditTotalAmt
	   )
	   SELECT  ExpCreditTotalAmt FROM cteAgentExpCreditAmt


	  IF OBJECT_ID('tempdb..#sData_For_GetAgentCreditLabel') IS NOT NULL
		  DROP TABLE #sData_For_GetAgentCreditLabel;
END


GO
