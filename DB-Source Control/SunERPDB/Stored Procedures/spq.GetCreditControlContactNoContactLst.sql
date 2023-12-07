SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlContactNoContactLst]
(
	/*
		exec spq.GetCreditControlContactNoContactLst '10000010000', 1, 20
	*/
	
	@pAgentCodeIn	    varchar(14),
	@pPageNum			INT,
	@pPageSize			INT 
)
AS
BEGIN
	SET NOCOUNT ON	

	DECLARE 
	@sAgentCodeIn	VARCHAR(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

		/*
    DECLARE @sRtnLst TABLE
    (
    ContactDate			DATE,
	ToDate				DATE
	ResponseStatus		VARCHAR(30),
	IOUOutstanding		NUMERIC(18, 4),
	IOUOutstandingF		NUMERIC(18, 4),
	IOUOutstandingY		NUMERIC(18, 4),
	NoContactDay		INT,	
        
	);
	SELECT * FROM @sRtnLst return
	--*/
	

	CREATE TABLE #sCannotContactList(
	RowID				INT IDENTITY(1, 1) ,
	ContactDate			DATE,
	ResponseStatus		VARCHAR(30),
	IOUOutstanding		NUMERIC(18, 4),
	IOUOutstandingF		NUMERIC(18, 4),
	IOUOutstandingY		NUMERIC(18, 4),
	CrtTimestamp		DATETIME2(7),
	NoContactDay		INT,
	ToDate				DATE
	)

	


	INSERT INTO #sCannotContactList ( 
	                                  ContactDate ,
	                                  ResponseStatus ,
	                                  IOUOutstanding ,
	                                  IOUOutstandingF ,
	                                  IOUOutstandingY ,
	                                  CrtTimestamp, 
									  NoContactDay,
									  ToDate)
	SELECT ContactDate, ResponseStatus, IOUOutstanding, IOUOutstandingF, IOUOutstandingY, CrtTimestamp , 0, CAST(NULL AS DATE)
	FROM dbo.CreditControlContact 
	WHERE AgentCodeIn = @sAgentCodeIn
	AND ResponseStatus NOT IN ('RECEIVECALL', 'OTHERPPLRECEIVECALL', 'TEXTREPLAY')
	AND ISNULL(ResponseStatus, '') <> '' 

	DECLARE @sLoopStart INT  = 1,@sLoopCount INT,@sCurrDateTime AS DATETIME2,@sResponseCurrDateTime AS DATETIME2,@sResponseDate AS DATE
	SELECT @sLoopCount  = COUNT(*) FROM #sCannotContactList

				
		WHILE @sLoopStart <= @sLoopCount 
		BEGIN		
			IF (SELECT COUNT(*) FROM #sCannotContactList WHERE RowId = @sLoopStart ) > 0 BEGIN
				SELECT @sCurrDateTime = CrtTimestamp FROM #sCannotContactList WHERE RowID = @sLoopStart
				SET @sResponseDate = NULL
				SET @sResponseCurrDateTime = null

					--get the next record which are answered
					SELECT  TOP 1 @sResponseDate = ccc.ContactDate ,@sResponseCurrDateTime = ccc.CrtTimestamp FROM dbo.CreditControlContact AS ccc WITH (nolock)
					WHERE AgentCodeIn = @sAgentCodeIn
					AND ResponseStatus IN ('RECEIVECALL', 'OTHERPPLRECEIVECALL', 'TEXTREPLAY')
					AND ccc.CrtTimestamp > @sCurrDateTime 
					ORDER BY ccc.CrtTimestamp 
					
				
				IF @sResponseDate IS NOT NULL BEGIN
					UPDATE  #sCannotContactList SET ToDate = @sResponseDate,NoContactDay = DATEDIFF(DAY,ContactDate,@sResponseDate) WHERE RowID = @sLoopStart
					--拎走已覆蓋的時間段
				
					DELETE #sCannotContactList WHERE CrtTimestamp > @sCurrDateTime AND CrtTimestamp < @sResponseCurrDateTime
					
				END 
				--SELECT * FROM #Rtn
			END 

			SET  @sLoopStart =  @sLoopStart + 1;
		END;
		
		DELETE #sCannotContactList WHERE CrtTimestamp > (SELECT TOP 1 CrtTimestamp FROM #sCannotContactList  WHERE ContactDate IS NULL ORDER BY CrtTimestamp)
		UPDATE #sCannotContactList SET ToDate = dbo.fnUTC8Now() ,NoContactDay = DATEDIFF(DAY,ContactDate,CAST (dbo.fnUTC8Now() AS DATE)) WHERE ToDate IS NULL

		;WITH rtn AS ( SELECT
				ContactDate ,
				ToDate,
				ResponseStatus ,
				IOUOutstanding ,
				IOUOutstandingF ,
				IOUOutstandingY ,
				NoContactDay             
			FROM #sCannotContactList
		), rtnCnt AS (
			SELECT COUNT(*) AS RecordCount FROM rtn
		)
		SELECT 
				ContactDate ,
				ToDate,
				ResponseStatus ,
				IOUOutstanding ,
				IOUOutstandingF ,
				IOUOutstandingY ,
				NoContactDay,
				rtnCnt.RecordCount 
		FROM rtn, rtnCnt        
		ORDER BY ContactDate desc
		OFFSET @sPageSize * (@sPageNum - 1) ROWS

		FETCH NEXT @sPageSize ROWS ONLY


		IF OBJECT_ID('tempdb..#sCannotContactList') IS NOT NULL
		DROP TABLE #sCannotContactList

END






GO
