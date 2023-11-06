USE CRM
GO
UPDATE dtl
SET dtl.wHotelRid=h.RowID
FROM eHotelRequestDtl dtl
INNER JOIN mHotel h ON dtl.wHotelCode=h.wCode
WHERE dtl.wHotelCode IS NOT NULL AND dtl.wHotelCode!='' 


