SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzClearUpDuplicatedCustomer]
(
	@pUpdate	BIT = 0

	--EXEC [util].[spzClearUpDuplicatedCustomer]  0
	--2020-07-01,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
SET NOCOUNT ON

	;WITH cteHasPhoto AS
	(
		--select wRefRID from mCustomerPhoto cp where 
		--cp.wIDCopy IS NOT NULL
		--OR
		--cp.wAppForm IS NOT NULL
		--OR
		--cp.wPassport IS NOT NULL
		--OR
		--cp.wPhoto IS NOT NULL
		SELECT DISTINCT wRefRID 
		FROM  RollsMary_Doc.dbo.eDocument
	    WHERE wRefTable ='mCustomer' 
			AND wStatus = 'A'
			AND wType IN ('PHOTO','ID','PASSPORT', 'APPLICATION')
		    AND wFileData IS NOT NULL 
	), 
	cteCustomerDuplicated AS
	(
		SELECT 
			c.wAgentCodeIn, c.wCustCName, COUNT(*) AS cnt
		FROM 
			mCustomer c
		WHERE
			c.wStatus='A' AND ISNULL(c.wFeatureRemark, '') = '' AND ISNULL(c.wLikeRemark,'') = '' AND ISNULL(c.wIDNo, '') = ''
		GROUP BY
			c.wAgentCodeIn, c.wCustCName
		HAVING
			COUNT(*) > 1
	), 
	cteCustomerDuplicatedWithRowID AS
	(
		SELECT
			ROW_NUMBER() OVER (Partition By c.wAgentCodeIn, c.wCustCName ORDER BY cnp.wRefRID, c.wAgentCodeIn, c.wCustCName) AS Row, 
			cd.cnt, c.*, CASE WHEN cnp.wRefRID IS NOT NULL THEN 1 ELSE 0 END AS wHasPhoto
		FROM
			mCustomer c
		INNER JOIN
			cteCustomerDuplicated cd ON c.wAgentCodeIn = cd.wAgentCodeIn AND c.wCustCName = cd.wCustCName
		LEFT JOIN
			cteHasPhoto cnp ON c.RowID = cnp.wRefRID
	)
	SELECT 
		t.*
	FROM 
		mCUstomer c 
	INNER JOIN
		cteCustomerDuplicatedWithRowID t ON c.RowID = t.RowID
	WHERE
		t.wHasPhoto = 0
	AND
		t.row != t.cnt
	ORDER BY 
		c.wAgentCodeIn, c.wCustCName
    
	-----------------------------------------------------
	IF @pUpdate = 1 BEGIN
		UPDATE 
			c
		SET
			wStatus = 'T'
		FROM 
			mCUstomer c 
		INNER JOIN
			cteCustomerDuplicatedWithRowID t ON c.RowID = t.RowID
		WHERE
			t.wHasPhoto = 0
		AND
			t.row != t.cnt
	END

END


GO
