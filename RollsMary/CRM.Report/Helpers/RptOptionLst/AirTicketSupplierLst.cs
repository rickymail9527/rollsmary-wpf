using CRM.Report.Service;
using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Linq;

namespace CRM.Report.Helpers.RptOptionLst {
    public class AirTicketSupplierLst : OptionLstBase {
        public AirTicketSupplierLst() {
            if (Options == null) {
                var repository = new BookingRepository();
                var response = repository.GetTravelAgencyList();
                if (response.msg.Equals("OK") && response.wRecordCount > 0) {
                    Options = new List<Option> {
                        new Option { Title = string.Empty, Key = " " }
                    };
                    Options.AddRange(
                        response.wLst.Where(obj => obj.wIsAirTic == 'Y')
                                .Select(result => new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() })
                    );
                }
            }
        }
    }
}
