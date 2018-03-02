using System;

namespace RollsMary.Marker.MarkerService {
    public partial class GetIOUTranForRoveRefNoResult {

        public int? wDaysPassed {
            get {
                if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR")
                    return null;
                //
                if (wDate == null)
                    return 0;
                else
                    //return DateTime.UtcNow.AddHours(8).Date.Subtract(wDate).Days + 1;
                    return DateTime.UtcNow.AddHours(8).Date.Subtract((wCheckOutDateTime ?? wCurDateTime).Date).Days + 1;  // expired
            }
        }

        public DateTime? wReturnDateTime {
            get {
                //  return (wCreditDay > 0) ? wCurDateTime.AddDays(wCreditDay - 1) : wCurDateTime;
                if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR")
                    return wCurDateTime;
                else
                    return null;
                //

            }
        }

        public DateTime? wBorrowDatetime {
            get {
                if (wTranType == "SO" || wTranType == "IO" || wTranType == "CIO")
                    return wCurDateTime;
                else
                    return null;
            }
        }

        public string wRoveRefNo_Prefix {
            get {
                if (!string.IsNullOrEmpty(wRoveRefNo) && wRoveRefNo.Contains("-"))
                    return wRoveRefNo.Split('-')[0] + "-";
                else return string.Empty;
            }
        }

        public string wRoveRefNo_ManualNo { get; set; }

        public string wIsModify { get; set; }
    }
}
