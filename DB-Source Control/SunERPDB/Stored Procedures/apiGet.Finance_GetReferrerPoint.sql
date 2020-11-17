SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetReferrerPoint] ( 
	/*
		Finance App
		30.5 Get Referrer Point 推薦人戶口概況-戶口積分/消費概況


		exec  [apiGet].[Finance_GetReferrerPoint] '4000029818', '201612'


	*/

	@pReferrerID		VARCHAR(14),
	@pYearMth			VARCHAR(6)
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML

	declare  @sRtnLst as TABLE
	(   	
		wTotalExpenseinHKD		 NUMERIC(18,4) default(0),
		wTotalSharePointinHKD	 NUMERIC(18,4) default(0),
		wTotalNonSharePointinHKD NUMERIC(18,4) default(0),
		wCurrCode_TT			VARCHAR(50),						-- wCurrCode Translate type
		wCurrCode				VARCHAR(3),							-- 貨幣					
		wShareNetPoint			numeric(18,4) default(0),
		wSharePoint				numeric(18,4) default(0),
		wSubTotShareExp			NUMERIC(18,4) default(0),
		wShareCurrentExp		numeric(18,4) default(0),
		wShareBFExp				numeric(18,4) default(0),
		wNonShareNetPoint		numeric(18,4) default(0),
		wNonSharePoint			numeric(18,4) default(0),
		wSubTotNonShareExp		NUMERIC(18,4) default(0),
		wNonShareCurrentExp		numeric(18,4) default(0),
		wNonShareBFExp			numeric(18,4) default(0)
    );

	INSERT INTO @sRtnLst
	VALUES
	( 23928.5330, 33153.7873, 0.0000, 'TT_CURRENCY', 'AUD', 560.0000, 2200.0000, 41500.0000, 1500.0000, 1213.0000, 23322.0000, 712000.0000, 5120000.0000, 8120000.0000, 1420000.0000 ), 
	( 23928.5330, 33153.7873, 0.0000, 'TT_CURRENCY', 'HKD', -1146.0000, 14084.0000, 15230.0000, 15230.0000, 2120000.0000, 4120000.0000, 6120000.0000, 8120000.0000, 5120000.0000, 4120000.0000 ), 
	( 23928.5330, 33153.7873, 0.0000, 'TT_CURRENCY', 'PHP', 36307.2000, 51234.0000, 5850.0000, 5850.0000, 3120000.0000, 5120000.0000, 7120000.0000, 1320000.0000, 6120000.0000, 2120000.0000 )


	select * from @sRtnLst; 



END


GO
