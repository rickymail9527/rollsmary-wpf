using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Marker.MarkerService {
    public partial class GetSpecialIOUTranByCageResult {
        private DateTime tmpCurDateTime;
        private string _wMType = "";

        public string wMType {
            get { return _wMType; }
            set { _wMType = value; }
        }

        public int? wDaysPassed {
            get {
                if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR" || wTranType == "TSR")
                    return null;
                //
                if (wDate == null)
                    return 0;
                else
                    //return DateTime.UtcNow.AddHours(8).Date.Subtract(wDate).Days + 1;
                    tmpCurDateTime = wCheckOutDateTime ?? DateTime.UtcNow.AddHours(8);

                return DateTime.UtcNow.AddHours(8).Date.Subtract(tmpCurDateTime.Date).Days + 1;  // expired
            }
        }

        public DateTime? wReturnDateTime {
            get {
                //  return (wCreditDay > 0) ? wCurDateTime.AddDays(wCreditDay - 1) : wCurDateTime;
                if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR" || wTranType == "TSR")
                    return wCheckOutDateTime == null ? wCurDateTime : wCheckOutDateTime;
                else
                    return null;
                //

            }
        }

        //public int? wDaysOverDue {
        //    get {
        //        if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR" || wTranType == "TSR")
        //            return null;
        //        //
        //        if (wDate == null)
        //            return 0;
        //        else
        //            //return DateTime.UtcNow.AddHours(8).Date.Subtract(wDate.AddDays(wCreditDay)).Days + 1;
        //            return DateTime.UtcNow.AddHours(8).Date.Subtract(wCurDateTime.AddDays(wCreditDay)).Days + 1;   // expired
        //    }
        //}

        public DateTime? wBorrowDatetime {
            get {
                if (wTranType == "SO" || wTranType == "IO" || wTranType == "CIO" || wTranType == "TSO")
                    return wCheckOutDateTime;
                else
                    return null;
            }
        }

        public decimal wOutstandingAmt {
            get { return (wAmount ?? 0) - wTotSetAmt; }
        }

        public decimal wExpriedDay {
            get {
                return wCreditDay - (wDaysPassed ?? 0);
            }
        }
    }
}
