SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetPreferenceFormDetail]
(
     @pReferRid bigint,
	 @pType     varchar(15)

)
AS
BEGIN
	SET NOCOUNT ON
	SET FMTONLY OFF
	

	create Table #tempPreferDetail
	(
		rowId             bigint,
		wType			  varchar(15) null,
		wCode			  varchar(15) null,
		wSeqNo			  smallint null,
		wTitle			  nvarchar(500) null,
		wDesc			  nvarchar(500) null,
		wDescr			  nvarchar(500) null,
		wActive	    	  varchar(2) not null,
		wUpdBy       	  bigint null,
		wUpdDt			  datetime null
		
	)
		
	
		INSERT INTO #tempPreferDetail(rowid,wType,wCode,wSeqNo,wDesc,wActive,wTitle,wDescr)
		SELECT  
		      rowid ,wType,wCode,wSeqNo,'' as wDesc,'N' as wSelected ,wTitle,wDescr
		FROM 
		      mLookup 
		WHERE   
		      wCode 
		NOT IN 
			  (SELECT wCode 
			   FROM  mPreferenceFormDetail 
			   WHERE wReferRid = @pReferRid and wType = @pType) and wType = @pType and wActive = 'Y'


		INSERT INTO mPreferenceFormDetail(wReferRid,wType,wCode,wSeqNo,wSelected,wDesc,wUpdBy,wUpdDt,wTitle,wDescr)
		  SELECT  @pReferRid,wType,wCode,wSeqNo,wActive,wDesc,0,getdate(),wTitle,wDescr FROM #tempPreferDetail

	

	SELECT RowID,wReferRid,wType,wCode,wSeqNo,wSelected,wDesc,wUpdBy,wUpdDt,wTitle,wDescr
	FROM   
	    mPreferenceFormDetail
	WHERE 
	    wType = @pType 
	AND
	    wReferRid = @pReferRid

	IF OBJECT_ID('tempdb..#tempPreferDetail') IS NOT NULL
		DROP TABLE #tempPreferDetail

END




GO
