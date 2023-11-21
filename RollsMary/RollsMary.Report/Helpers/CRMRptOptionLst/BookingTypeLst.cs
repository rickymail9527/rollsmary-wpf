using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class BookingTypeLst : OptionLstBase {
        public BookingTypeLst() {
            if (Options == null) {
                Options = new List<Option> {
                    new Option { Key = "ADDITIONALEXPENSES", Title = Lang.wAdditionalExp },
                    new Option { Key = "AIRTICKET", Title = Lang.typeAIR_TICKET_Core },
                    new Option { Key = "CHANGEHOTEL", Title = Lang.wHotelRoom },
                    new Option { Key = "CHK_IN_SVC", Title = Lang.typeCHECK_IN_SERVICE_Core },
                    new Option { Key = "FERRY", Title = Lang.wFerryTicket },
                    new Option { Key = "HELI", Title = Lang.typeCRMHELICOPTER_Core },
                    new Option { Key = "LEADING_SERVICE", Title = Lang.typeLEADINGSERVICE_Core },
                    new Option { Key = "PickUp_SERVICE", Title = Lang.wPickupService },
                    new Option { Key = "PP", Title = Lang.typePRIVATEPLANETICKET_Core },
                    new Option { Key = "SHOWTICKET", Title = Lang.wShowTicket },
                    new Option { Key = "TOUR", Title = Lang.wTourGuide },
                    new Option { Key = "TRAVEL_PACKAGE", Title = Lang.wTravelPackage },
                    new Option { Key = "Visa", Title = Lang.typeVISA_APPLICATION_Core }
                };
            }
        }
    }
}
