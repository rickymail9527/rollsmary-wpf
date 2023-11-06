SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetRequestOrderList]
(
	/*
	
	Description:
	************
	 需求申請 list

	Remarks: 
	********
	

	Example Execution:
	******************
	EXEC apiGet.Supreme_GetRequestOrderList @pAgentCodeIn = '1000010844',    -- varchar(14)
                                       @pDialCode = '853',       -- varchar(5)
                                       @pTel = '44668822',            -- varchar(50)
                                       @pReqAgentCodeIn = '1000010844', -- varchar(14)
                                       @pType = 'COMPLETED'            -- varchar(20)

	
	*/

--DECLARE
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode			VARCHAR(5), 
	@pTel				VARCHAR(50), 
	@pReqAgentCodeIn	Varchar(14),
	@pType				VARCHAR(20)  --'COMPLETED', 'PROCESSING', 'CANCELLED'
	
)
AS
BEGIN

	SET NOCOUNT ON;
	---------------------------------------------------------------------------------------------------
	DECLARE

		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sDialCode				VARCHAR(5) = 	@pDialCode	, 
		@sTel					VARCHAR(50) =   @pTel,
		@sReqAgentCodeIn		VARCHAR(14) = @pReqAgentCodeIn,
		@sType					VARCHAR(20) = @pType

	/*
	DECLARE @sResult TABLE (
				BookingType,
			    RecTitle,
			    BookingCount,
			    BookingDT,
			    RefNo,
			    RecContent
	)

	SELECT * from @sResult;
	RETURN;
	--*/

	CREATE TABLE #sRtnLst
	( 
		BookingType		VARCHAR(30),
		RecTitle		NVARCHAR(2000),		--Title
		BookingCount	INT,				--客人數
		BookingDT		DATE,	
		RefNo			VARCHAR(30),		--訂單編號	
		RecContent		NVARCHAR(2000),		
	);

	--Limo
		BEGIN

		-- SupremeLimo
			SELECT sl.RowID, sl.AgentCodeIn, sl.DialCode, sl.Tel, sl.ReqAgentCodeIn, sl.PassengerNum, sl.BookingDT, sl.RefNo,sl.RecStatus
				INTO #sLimoOrder
				FROM dbo. SupremeLimo AS sl WITH (NOLOCK) 
				WHERE sl.AgentCodeIn = @sAgentCodeIn
				AND sl.DialCode = @sDialCode
				AND Tel = @sTel
				AND ReqAgentCodeIn = @sReqAgentCodeIn
				AND ((@sType = 'COMPLETED' AND  sl.RecStatus IN ('COMPLETED'))
				OR  (@sType = 'PROCESSING' AND sl.RecStatus IN ('PROCESSING'))
				OR  (@sType = 'CANCELLED' AND sl.RecStatus IN ('CANCELLED'))
				)

				--SELECT '#sLimoOrder', * FROM #sLimoOrder

		-- Get eLimoOrderDtl
			CREATE TABLE #tempRoute (
				LimoRid					BIGINT,
				Route					NVARCHAR(200),
			)

			INSERT INTO #tempRoute
			(
				LimoRid,
				Route
			)
			--SELECT DISTINCT
			--	sld.LimoRid,
			--	(
				SELECT r.LimoRid, STRING_AGG(r.pointName,' -> ' ) WITHIN GROUP (ORDER BY r.SeqNo)  FROM dbo.SupremeLimoDtl AS r 
				--INNER JOIN #sLimoOrder AS sl
				INNER JOIN dbo.SupremeLimo  AS sl
				ON sl.RowID = r.LimoRid
				AND sl.AgentCodeIn = @sAgentCodeIn
				AND sl.DialCode = @sDialCode
				AND Tel = @sTel
				AND ReqAgentCodeIn = @sReqAgentCodeIn

				GROUP BY r.LimoRid
			

			--SELECT '#tempRoute', * FROM  #tempRoute


			INSERT INTO #sRtnLst
			(
			    BookingType,
			    RecTitle,
			    BookingCount,
			    BookingDT,
			    RefNo,
			    RecContent
			)		
				SELECT 
					BookingType = 'LIMO',
					RecTitle = N'轎車接送',
					BookingCount = elo.PassengerNum,
					BookingDT = CONVERT(char(10), elo.BookingDT,126),
					RefNo = elo.RefNo,
					RecContent = CONCAT(tr.Route, CHAR(10) , CONVERT(VARCHAR(16),elo.BookingDT, 20))
					FROM #sLimoOrder AS elo 
					INNER JOIN #tempRoute AS tr ON tr.LimoRid = elo.RowID 
					

		END	


	-- reuslt

	SELECT		
				BookingType,
			    RecTitle,
			    BookingCount,
			    BookingDT,
			    RefNo,
			    RecContent
				FROM #sRtnLst ORDER BY BookingDT

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#tempRoute') IS NOT NULL
        DROP TABLE #tempRoute;


END
GO
