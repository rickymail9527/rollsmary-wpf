using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Resources;

namespace RollsMary.Marker.MarkerService {
   public partial class GetIOUTran_ByCageResult {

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

       public int? wDaysOverDue {
           get {
               if (wTranType == "SR" || wTranType == "IR" || wTranType == "CIR")
                   return null;
               //
               if (wDate == null)
                   return 0;
               else
                   //return DateTime.UtcNow.AddHours(8).Date.Subtract(wDate.AddDays(wCreditDay)).Days + 1;
                   return DateTime.UtcNow.AddHours(8).Date.Subtract(wCurDateTime.AddDays(wCreditDay)).Days + 1;   // expired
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

       public String wTranTypePrintOut {
           get {
               if (wTranType == "IO")
                   return "Lang.txtPrintIO";
               else if (wTranType == "SO")
                   return "Lang.txtPrintSO";
               else if (wTranType == "CIO")
                   return "Lang.txtPrintCIO";
               else return null;
           }
       }

       public decimal wOutstandingAmt {
           get { return (wAmount ?? 0) - (wTotSetAmt ?? 0); }
       }

    }
}
